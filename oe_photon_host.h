// oe_photon_host.h - ObjEditor v20.1 "Photon Host" ACTIONS layer.
// Import as the LAST line of oe_photon.h (it uses everything oe_photon.h defines: PhClass, PhCallAny, PhCallO, PhUnbox, PhValid,
// PhPlayersNow, PhFeedAdd, kRoom, kPList, kActor, ... plus ReadMStr, IL2*, gIL2, FieldList, KindOf, NameOf, GOOf, GetTransform, GetPos, GetRot, MyPlayer).
//
// What is "verified" here: nothing is sent on a guess. Every action re-checks at the moment you tap it:
//   KICK  -> you are in a room, you ARE the Master Client (Photon ignores everyone else), the target is a different player that still has a
//            live Photon player object, and PhotonNetwork.CloseConnection(<Player>) exists with exactly one parameter whose type name says "Player".
//   DROP  -> you are in a room, PhotonNetwork.Instantiate / InstantiateSceneObject exists with a string first parameter, and (scene mode) you are Master Client.
// The "Verify kick + spawn handlers" button prints all of this so you can see what the build really contains.
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <dlfcn.h>

static NSString *gPhSelID, *gPhArmID, *gPhSugJet, *gPhSugCash;   // selected player's SX- ID, armed-kick ID, prefab-name suggestions from the scene scan
static CFAbsoluteTime gPhArmT;
static BOOL gPhScene;                                             // drop as room scene object (Master Client only, stays for everyone)
static UITextField *gPhJetTf, *gPhCashTf, *gPhCashNTf;
static NSMutableArray *gPhLayout, *gPhPool;
static UILabel *gPhSelL;
static const char *const kPNMaster[] = { "get_isMasterClient", "get_IsMasterClient", NULL };

// ---------- il2cpp helpers ----------
static NSString *PhParamType(void *m, unsigned idx) {
    static void *(*gp)(void *, unsigned); static char *(*tn)(void *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&gp = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param"); *(void **)&tn = dlsym(RTLD_DEFAULT, "il2cpp_type_get_name"); }
    if (!gp || !tn || !m) return nil;
    void *t = gp(m, idx); if (!t) return nil;
    char *n = tn(t); return n ? [NSString stringWithUTF8String:n] : nil;
}
static int PhCountMethods(void *klass, const char *name, int pc) {
    int c = 0; void *it = NULL, *m;
    while ((m = gIL2.class_get_methods(klass, &it))) { const char *n = gIL2.method_get_name(m); if (n && !strcmp(n, name) && (int)gIL2.method_get_param_count(m) == pc) c++; }
    return c;
}
// First method called `name` with pcMin..pcMax parameters whose FIRST parameter type name contains `needle` (when type names are readable).
static void *PhFindMethod(void *klass, const char *name, int pcMin, int pcMax, const char *needle, BOOL *typeChecked) {
    if (typeChecked) *typeChecked = NO;
    void *it = NULL, *m;
    while ((m = gIL2.class_get_methods(klass, &it))) {
        const char *n = gIL2.method_get_name(m); if (!n || strcmp(n, name)) continue;
        int pc = (int)gIL2.method_get_param_count(m); if (pc < pcMin || pc > pcMax) continue;
        if (needle && pc > 0) {
            NSString *t = PhParamType(m, 0);
            if (t) { if (!strcasestr(t.UTF8String, needle)) continue; if (typeChecked) *typeChecked = YES; }
        }
        return m;
    }
    return NULL;
}
static NSString *PhExcMsg(void *exc) {
    void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL;
    NSString *s = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : nil;
    return s.length ? s : @"unknown error";
}
static void PhEachClass(void (^blk)(void *k, const char *cn)) {
    static unsigned long (*cnt)(void *); static void *(*get)(void *, unsigned long); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&cnt = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count"); *(void **)&get = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class"); }
    if (!cnt || !get || !IL2Ready()) return;
    static const char *asms[] = { "Assembly-CSharp", "Assembly-CSharp-firstpass" };
    for (size_t a = 0; a < 2; a++) {
        void *img = IL2Image(asms[a]); if (!img) continue;
        unsigned long n = cnt(img);
        for (unsigned long i = 0; i < n; i++) { void *k = get(img, i); const char *cn = k ? gIL2.class_get_name(k) : NULL; if (cn) blk(k, cn); }
    }
}

// ---------- players: pointers, master status ----------
static void *PhPtrForActor(int actor) {
    void *pn = PhClass("PhotonNetwork"); if (!pn) return NULL;
    void *list = PhCallAny(NULL, pn, kPList); long long n = PhArrLen(list);
    for (long long i = 0; i < n; i++) {
        void *p = ArrAt(list, i); if (!PhValid(p)) continue;
        int a = -1; if (PhUnbox(PhCallO(p, kActor), &a, 4) && a == actor) return p;
    }
    return NULL;
}
static void *PhBehaviourFor(void *photonPlayer) {   // the live PlayerBehavior whose *photonplayer* field points at this Photon player
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o || !KindOf(o, "PlayerBehavior")) continue;
        for (NSArray *f in FieldList(o)) {
            if ([f[1] intValue] != 18 || !strcasestr([f[0] UTF8String], "photonplayer")) continue;
            void *p = NULL; if (SafeRead((char *)o + [f[2] intValue], &p, 8) && p == photonPlayer) return o;
        }
    }
    return NULL;
}
// 1 = you are Master Client, 0 = you are not, -1 = can't tell
static int PhIsMaster(void) {
    void *pn = PhClass("PhotonNetwork"); if (!pn || !IL2Ready()) return -1;
    int v = 0; if (PhUnbox(PhCallAny(NULL, pn, kPNMaster), &v, 1)) return v == 1 ? 1 : 0;
    for (NSDictionary *d in gPhPlayers) if ([d[@"me"] boolValue]) return [d[@"master"] boolValue] ? 1 : 0;
    return -1;
}
static NSDictionary *PhSelected(void) {
    if (!gPhSelID) return nil;
    for (NSDictionary *d in gPhPlayers) if ([d[@"id"] isEqual:gPhSelID]) return d;
    return nil;
}

// ---------- KICK (Photon's own CloseConnection, Master Client only) ----------
static NSString *PhKick(NSString *sx) {
    if (gVer != 656 || !IL2Ready()) return @"Kick blocked: needs the 6.5.6 build with il2cpp reflection";
    void *pn = PhClass("PhotonNetwork"); if (!pn) return @"Kick blocked: PhotonNetwork class not found";
    if (!PhCallAny(NULL, pn, kRoom)) return @"Kick blocked: you are not in a room";
    int m = PhIsMaster();
    if (m == 0) return @"Kick blocked: you are not the Master Client. Photon only lets the Master Client kick, so the server would ignore it";
    if (m < 0) return @"Kick blocked: can't confirm you are Master Client (getter not found) - run Verify";
    NSString *room = nil, *why = nil; NSDictionary *t = nil;
    for (NSDictionary *d in PhPlayersNow(&room, &why)) if ([d[@"id"] isEqual:sx]) t = d;
    if (!t) return @"Kick blocked: that player is no longer in the room";
    if ([t[@"me"] boolValue] || [t[@"master"] boolValue]) return @"Kick blocked: that is you (the Master Client)";
    int actor = [t[@"actor"] intValue]; if (actor <= 0) return @"Kick blocked: no actor ID for this player (fallback list)";
    void *p = PhPtrForActor(actor); if (!p) return @"Kick blocked: this player has no live Photon player object";
    BOOL chk = NO; void *km = PhFindMethod(pn, "CloseConnection", 1, 1, "Player", &chk);
    if (!km) return @"Kick blocked: PhotonNetwork.CloseConnection(Player) not found";
    if (!chk && PhCountMethods(pn, "CloseConnection", 1) != 1) return @"Kick blocked: several CloseConnection overloads and parameter types unreadable";
    void *args[1] = { p }, *exc = NULL; void *r = gIL2.runtime_invoke(km, NULL, args, &exc);
    if (exc) return [@"Kick failed: " stringByAppendingString:PhExcMsg(exc)];
    int ok = 1; if (r && PhUnbox(r, &ok, 1) && ok == 0) return @"Photon refused the kick (CloseConnection returned false)";
    PhFeedAdd([NSString stringWithFormat:@"kick sent: %@ #%d %@", sx, actor, t[@"name"]]);
    return [NSString stringWithFormat:@"Kick sent: %@  actor #%d  %@", sx, actor, t[@"name"]];
}

// ---------- DROP pickups (networked: PhotonNetwork.Instantiate / InstantiateSceneObject) ----------
// The prefab MUST live in a Resources folder of the game, otherwise Photon cannot create it for everyone.
static NSString *PhDrop(NSString *prefab, int count, NSString *forSelID) {
    if (gVer != 656 || !IL2Ready()) return @"Drop blocked: needs the 6.5.6 build with il2cpp reflection";
    prefab = [prefab stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!prefab.length) return @"Drop blocked: type the prefab name first (or run 'Find pickup prefab names')";
    void *pn = PhClass("PhotonNetwork"); if (!pn) return @"Drop blocked: PhotonNetwork class not found";
    if (!PhCallAny(NULL, pn, kRoom)) return @"Drop blocked: you are not in a room";
    if (gPhScene && PhIsMaster() != 1) return @"Drop blocked: scene objects need you to be Master Client";
    const char *mn = gPhScene ? "InstantiateSceneObject" : "Instantiate";
    BOOL chk = NO; void *im = PhFindMethod(pn, mn, 4, 5, "String", &chk);
    if (!im) return [NSString stringWithFormat:@"Drop blocked: PhotonNetwork.%s(string, ...) not found", mn];
    // where: at the selected player (not you), else 2.5 m in front of you
    V3 base = {0}; NSString *where = @"in front of you"; BOOL placed = NO;
    NSDictionary *sel = nil; for (NSDictionary *d in gPhPlayers) if ([d[@"id"] isEqual:forSelID]) sel = d;
    if (sel && ![sel[@"me"] boolValue] && [sel[@"actor"] intValue] > 0) {
        void *pp = PhPtrForActor([sel[@"actor"] intValue]); void *b = pp ? PhBehaviourFor(pp) : NULL; void *tr = b ? GetTransform(b) : NULL;
        if (tr) { base = GetPos(tr); base.y += 0.6f; where = @"at the selected player"; placed = YES; }
    }
    if (!placed) {
        void *me = MyPlayer(); void *tr = me ? GetTransform(me) : NULL; if (!tr) return @"Drop blocked: no player yet - start a mission";
        base = GetPos(tr); Q4 q = GetRot(tr);
        float fx = 2 * (q.x * q.z + q.w * q.y), fz = 1 - 2 * (q.x * q.x + q.y * q.y), l = sqrtf(fx * fx + fz * fz);
        if (l > 0.001f) { fx /= l; fz /= l; }
        base.x += fx * 2.5f; base.z += fz * 2.5f; base.y += 0.6f;
    }
    if (count < 1) count = 1; if (count > 25) count = 25;
    int made = 0; NSString *err = nil;
    for (int i = 0; i < count; i++) {
        float ang = count > 1 ? (float)(i * 2.0 * M_PI / count) : 0.f, rad = count > 1 ? 1.2f : 0.f;
        V3 pos = { base.x + cosf(ang) * rad, base.y, base.z + sinf(ang) * rad }; Q4 rot = { 0, 0, 0, 1 }; int grp = 0;
        void *s = gIL2.string_new(prefab.UTF8String); void *args[5] = { s, &pos, &rot, &grp, NULL }, *exc = NULL;
        void *r = gIL2.runtime_invoke(im, NULL, args, &exc);
        if (exc) { err = PhExcMsg(exc); break; }
        if (r) made++;
    }
    if (err) return [@"Drop failed: " stringByAppendingString:err];
    PhFeedAdd([NSString stringWithFormat:@"dropped %d x %@ %@", made, prefab, where]);
    if (!made) return [NSString stringWithFormat:@"Photon returned nothing for '%@' - the prefab is probably not in the game's Resources folder (check the exact name)", prefab];
    return [NSString stringWithFormat:@"Dropped %d/%d '%@' %@%@", made, count, prefab, where, gPhScene ? @" (scene object)" : @""];
}

// ---------- read-only scans ----------
static NSString *PhKickVerify(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    NSMutableString *s = [NSMutableString string]; void *pn = PhClass("PhotonNetwork");
    [s appendFormat:@"PhotonNetwork:%s PhotonPlayer:%s Player:%s | ", pn ? "found" : "missing", PhClass("PhotonPlayer") ? "found" : "missing", PhClass("Player") ? "found" : "missing"];
    if (pn) {
        [s appendFormat:@"inRoom=%s master=%d (1 yes, 0 no, -1 unknown) | ", PhCallAny(NULL, pn, kRoom) ? "yes" : "no", PhIsMaster()];
        void *it = NULL, *m; int c = 0;
        while ((m = gIL2.class_get_methods(pn, &it)) && c < 40) {
            const char *nm = gIL2.method_get_name(m); if (!nm) continue;
            if (strcasestr(nm, "CloseConnection") || strcasestr(nm, "kick") || strcasestr(nm, "Instantiate") || strcasestr(nm, "DestroyPlayer")) {
                unsigned pc = gIL2.method_get_param_count(m); [s appendFormat:@"%s(%u, first=%@) ", nm, pc, pc ? (PhParamType(m, 0) ?: @"?") : @"-"]; c++; }
        }
        BOOL chk = NO; BOOL kick = PhFindMethod(pn, "CloseConnection", 1, 1, "Player", &chk) != NULL;
        [s appendFormat:@"| kick handler %s%s | ", kick ? "OK" : "NOT FOUND", (kick && !chk) ? " (param type unreadable)" : ""];
    }
    NSDictionary *sel = PhSelected();
    [s appendFormat:@"selected: %@ | ", sel ? [NSString stringWithFormat:@"%@ actor #%@ ptr %s", sel[@"id"], sel[@"actor"], PhPtrForActor([sel[@"actor"] intValue]) ? "ok" : "none"] : @"none"];
    [s appendString:@"game-side names: "];
    __block int c2 = 0; NSMutableString *g = [NSMutableString string];
    PhEachClass(^(void *k, const char *cn) {
        void *it = NULL, *m;
        while (c2 < 30 && (m = gIL2.class_get_methods(k, &it))) {
            const char *nm = gIL2.method_get_name(m);
            if (nm && (strcasestr(nm, "kick") || strcasestr(nm, "removeplayer"))) { [g appendFormat:@"%s::%s/%u, ", cn, nm, gIL2.method_get_param_count(m)]; c2++; }
        }
    });
    [s appendString:g.length ? g : @"none"];
    [s appendString:@" | (game-side kick code is only listed, never called)"];
    return s;
}
// Lists live objects that look like pickups (jetpack / cash / coin / money / pickup / loot / bonus) and suggests prefab names.
static NSString *PhPickupScan(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    static const char *terms[] = { "jetpack", "cash", "coin", "money", "pickup", "loot", "bonus" };
    NSMutableString *s = [NSMutableString string]; NSMutableSet *seen = [NSMutableSet set];
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, NO); int c = 0;
    gPhSugJet = gPhSugCash = nil;
    for (long long i = 0; i < n && arr && c < 50; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        NSString *cls = ObjClassName(o); if ([cls isEqualToString:@"JetpackBehavior"]) continue;
        void *go = GOOf(o); NSString *nm = go ? NameOf(go) : @"?";
        NSString *lc = [cls lowercaseString], *ln = [nm lowercaseString]; BOOL hit = NO;
        for (size_t t = 0; t < sizeof terms / sizeof *terms && !hit; t++) hit = [lc containsString:@(terms[t])] || [ln containsString:@(terms[t])];
        if (!hit) continue;
        NSString *key = [NSString stringWithFormat:@"%@|%@", cls, nm]; if ([seen containsObject:key]) continue; [seen addObject:key];
        BOOL clone = [nm hasSuffix:@"(Clone)"];
        NSString *base = clone ? [nm substringToIndex:nm.length - 7] : nm;
        if (!gPhSugJet && [ln containsString:@"jet"]) gPhSugJet = base;
        if (!gPhSugCash && ([ln containsString:@"cash"] || [ln containsString:@"money"] || [ln containsString:@"coin"])) gPhSugCash = base;
        [s appendFormat:@"%@ / '%@' %@ | ", cls, nm, clone ? @"(live clone)" : @"(prefab or scene original)"]; c++;
    }
    [s appendFormat:@"-> suggested jetpack='%@' cash='%@'. Only prefabs in the game's Resources folder can be spawned for other players.", gPhSugJet ?: @"-", gPhSugCash ?: @"-"];
    return c ? s : @"No pickup-like objects loaded right now - be in a mission where jetpacks/cash exist, then scan again";
}

// ---------- text ----------
static NSString *PhRoomHeader(void) {
    if (!gPhRoom.length) return @"CURRENT MATCH\nNot in a match. Join one and the players show up here in real time.";
    NSMutableString *s = [NSMutableString stringWithFormat:@"CURRENT MATCH: %@   (%lu players) - tap a player to select\n", gPhRoom, (unsigned long)gPhPlayers.count];
    if (gPhWhy) [s appendString:gPhWhy];
    return s;
}
static NSString *PhSelText(void) {
    NSDictionary *d = PhSelected(); int m = PhIsMaster();
    NSString *ms = m == 1 ? @"you are Master Client - kick available" : (m == 0 ? @"you are NOT Master Client - kick unavailable" : @"Master Client status unknown");
    if (!d) return [NSString stringWithFormat:@"SELECTED: none\n%@", ms];
    return [NSString stringWithFormat:@"SELECTED: %@  actor #%@  %@\n%@", d[@"id"], d[@"actor"], d[@"name"], ms];
}
static NSString *PhReportText2(void) {
    NSMutableString *s = [NSMutableString stringWithString:PhReportText()];
    [s appendString:@"\n\nPLAYERS (SX ID / actor / name):\n"];
    for (NSDictionary *d in gPhPlayers) [s appendFormat:@"%@  #%@  %@%@%@\n", d[@"id"], d[@"actor"], d[@"name"], [d[@"master"] boolValue] ? @"  [host]" : @"", [d[@"me"] boolValue] ? @"  (you)" : @""];
    return s;
}
