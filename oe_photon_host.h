// oe_photon_host.h - ObjEditor v20.2 "Photon Host" ACTIONS layer.
// Imported automatically by the last line of oe_photon.h (and it imports oe_photon.h itself, so either order works).
// Everything here is either READ-ONLY or a Master-Client-only Photon kick that is re-verified at the moment you tap it:
//   KICK  -> you are in a room, you ARE the Master Client (the Photon server ignores everyone else), the target is a different player that
//            still has a live Photon player object, and PhotonNetwork.CloseConnection(<Player>) exists with exactly one parameter whose
//            type name says "Player". If any check fails the status says exactly which one; nothing is sent.
//   PICKUP SPAWNING is NOT implemented (it would change other players' game state). PhDrop() only reports that it is unavailable.
#pragma once
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <ctype.h>
#import "oe_photon.h"

static NSString *gPhSelID, *gPhArmID, *gPhSugJet, *gPhSugCash;   // selected player's SX- ID, armed-kick ID, names seen by the read-only pickup scan
static CFAbsoluteTime gPhArmT;
static UILabel *gPhSelL;                                          // "selected player" label in the tab
static NSMutableArray *gPhLayout, *gPhPool;                       // tab layout order / reusable player rows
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
// 1 = you are Master Client, 0 = you are not, -1 = can't tell
static int PhIsMaster(void) {
    void *pn = PhClass("PhotonNetwork"); if (!pn || !IL2Ready()) return -1;
    int v = 0; if (PhUnbox(PhCallAny(NULL, pn, kPNMaster), &v, 1)) return v == 1 ? 1 : 0;
    for (NSDictionary *d in gPhPlayers) if ([d[@"me"] boolValue] && [d[@"actor"] intValue] > 0) return [d[@"master"] boolValue] ? 1 : 0;
    return -1;
}
static NSDictionary *PhSelected(void) {
    if (!gPhSelID) return nil;
    for (NSDictionary *d in gPhPlayers) if ([d[@"id"] isEqual:gPhSelID]) return d;
    return nil;
}

// ---------- KICK (Photon's own CloseConnection, Master Client only) ----------
static NSString *PhKick(NSString *sx) {
    if (gVer != 656 || !IL2Ready()) return @"Kick unavailable: needs the 6.5.6 build with il2cpp reflection";
    void *pn = PhClass("PhotonNetwork"); if (!pn) return @"Kick unavailable: PhotonNetwork class not found (run Photon diagnostics)";
    if (!PhCallAny(NULL, pn, kRoom)) return @"Kick unavailable: not in a room (or the room getter is missing)";
    int m = PhIsMaster();
    if (m == 0) return @"Kick unavailable: you are not the Master Client - the Photon server only honours the Master Client";
    if (m < 0) return @"Kick unavailable: can't confirm you are Master Client (getter not found) - run Verify";
    NSString *room = nil, *why = nil; NSDictionary *t = nil;
    for (NSDictionary *d in PhPlayersNow(&room, &why)) if ([d[@"id"] isEqual:sx]) t = d;
    if (!t) return @"Kick unavailable: that player is no longer in the room";
    if ([t[@"me"] boolValue] || [t[@"master"] boolValue]) return @"Kick unavailable: that is you (the Master Client)";
    int actor = [t[@"actor"] intValue]; if (actor <= 0) return @"Kick unavailable: no actor ID for this player (fallback list)";
    void *p = PhPtrForActor(actor); if (!p) return @"Kick unavailable: this player has no live Photon player object";
    BOOL chk = NO; void *km = PhFindMethod(pn, "CloseConnection", 1, 1, "Player", &chk);
    if (!km) return @"Kick unavailable: PhotonNetwork.CloseConnection(Player) not found in this build";
    if (!chk && PhCountMethods(pn, "CloseConnection", 1) != 1) return @"Kick unavailable: several CloseConnection overloads and parameter types unreadable";
    void *args[1] = { p }, *exc = NULL; void *r = gIL2.runtime_invoke(km, NULL, args, &exc);
    if (exc) return [@"Kick failed: " stringByAppendingString:PhExcMsg(exc)];
    int ok = 1; if (r && PhUnbox(r, &ok, 1) && ok == 0) return @"Photon refused the kick (CloseConnection returned false)";
    PhFeedAdd([NSString stringWithFormat:@"kick sent: %@ #%d %@", sx, actor, t[@"name"]]);
    return [NSString stringWithFormat:@"Kick sent: %@  actor #%d  %@", sx, actor, t[@"name"]];
}

// ---------- pickup spawning: intentionally NOT implemented ----------
// v20.1 called PhotonNetwork.Instantiate / InstantiateSceneObject here, which creates objects on OTHER players' games. That is network
// spawning, so it was removed. This function never calls Photon and never reports success.
static NSString *PhDrop(NSString *prefab, int count, NSString *forSelID) {
    (void)prefab; (void)count; (void)forSelID;
    return @"Pickup spawning is unavailable by design: it would create objects on other players' games. Use 'Find pickup names' for read-only info.";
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
            if (strcasestr(nm, "CloseConnection") || strcasestr(nm, "kick") || strcasestr(nm, "DestroyPlayer")) {
                unsigned pc = gIL2.method_get_param_count(m); [s appendFormat:@"%s(%u, first=%@) ", nm, pc, pc ? (PhParamType(m, 0) ?: @"?") : @"-"]; c++; }
        }
        BOOL chk = NO; BOOL kick = PhFindMethod(pn, "CloseConnection", 1, 1, "Player", &chk) != NULL;
        [s appendFormat:@"| kick handler %s%s | ", kick ? "OK" : "NOT FOUND", (kick && !chk) ? " (param type unreadable)" : ""];
    } else [s appendString:@"kick handler NOT FOUND (no PhotonNetwork class) | "];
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
// Lists live objects that look like pickups (jetpack / cash / coin / money / pickup / loot / bonus). READ-ONLY information.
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
    [s appendFormat:@"-> names seen: jetpack='%@' cash='%@' (information only; nothing is spawned)", gPhSugJet ?: @"-", gPhSugCash ?: @"-"];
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
    NSString *ms = m == 1 ? @"you are Master Client - kick available" : (m == 0 ? @"you are NOT Master Client - kick unavailable" : @"Master Client status unknown - kick unavailable");
    if (!d) return [NSString stringWithFormat:@"SELECTED: none\n%@", ms];
    NSString *extra = [d[@"actor"] intValue] > 0 ? @"" : @"  (no actor ID: on-screen list only)";
    return [NSString stringWithFormat:@"SELECTED: %@  actor #%@  %@%@\n%@", d[@"id"], d[@"actor"], d[@"name"], extra, ms];
}
static NSString *PhReportText2(void) {
    NSMutableString *s = [NSMutableString stringWithString:PhReportText()];
    [s appendString:@"\n\nPLAYERS (SX ID / actor / name):\n"];
    for (NSDictionary *d in gPhPlayers) [s appendFormat:@"%@  #%@  %@%@%@\n", d[@"id"], d[@"actor"], d[@"name"], [d[@"master"] boolValue] ? @"  [host]" : @"", [d[@"me"] boolValue] ? @"  (you)" : @""];
    return s;
}
