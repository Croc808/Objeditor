// oe_photon.h - ObjEditor v20.6 "Photon Host" data layer.  READ-ONLY.
// It only READS what every Photon client can already see: the lobby statistics, the room list, and the players of the room you are in.
// It never writes game/Photon state and never sends a network operation.
// Import this AFTER oe_skydiag.h (it uses SafeRead, ObjIs, KindOf, ClassName, IL2*, FieldList, ReadMStr, ArrAt, NameStripTags, MyPlayer, gIL2,
// LivePlayers, PlayerLabel, TK_MAX - all defined earlier in the main source).
// oe_photon_host.h must be imported right AFTER this file in the main source (it already is: #import "oe_photon.h" then #import "oe_photon_host.h").
// Photon's method names may be scrambled in this build, so every lookup tries several names (PUN 1 and PUN 2 spellings) and fails soft;
// "Photon diagnostics" prints what it found so the lookups can be tuned.
// v20.6: FIXED the "actor #0 ptr none" bug. Every PlayerBehavior on this build was searched for a field whose NAME contains
// "photonplayer" - but the diagnostics dump showed PlayerBehavior only ever has "_photonView" / "ownerPhotonView" fields, never one
// named like "photonplayer". So that search always found nothing, for every player including your own. The real PhotonPlayer
// reference lives one level deeper, on the player's PhotonView component (a class Photon does NOT rename here - KindOf(o,
// "PhotonView") already worked in diagnostics). The fix: find each player's PhotonView, then look at the view's OWN fields for one
// that points to an object matching the PhotonPlayer SHAPE (an int field named exactly "actorID" - confirmed present by diagnostics) -
// no field name guessing needed, since shape survives renaming the way names don't. If no such object exists (some PUN builds keep
// the owner as a plain int on the view instead of an object), the owner's actor number is still read from an int field on the view
// whose name suggests "owner"/"actor"/"controller", so the player is still listed (without a kickable object) instead of vanishing.
#pragma once
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <ctype.h>

static BOOL gPhOn = YES;                       // live monitor (1 s poll)
static void (^gPhUI)(void);                    // set by the panel: redraws the Photon Host tab
static NSString *gPhSclWhy;                    // v28.4: how the scrambled-PhotonNetwork player list resolved (set in oe_photon_host.h)
static NSArray *PhScrambledPlayers(void);      // v28.4: PhotonPlayer objects read through the scrambled PhotonNetwork class (defined in oe_photon_host.h)
static BOOL (^gPhOpen)(void);                  // v28.3: set by the Photon tab - YES only while that tab is really on screen (no polling otherwise = no lag)
static NSString *gPhRoom, *gPhLobNote, *gPhWhy;
static NSArray *gPhPlayers, *gPhRows;          // players of YOUR match / rooms of the lobby
static NSDictionary *gPhModes;                 // game mode -> @[rooms, players]
static int gPhLobP = -1, gPhLobR = -1, gPhLobM = -1, gPhLobIn = -1;   // Photon's own counters (-1 = unavailable)
static CFAbsoluteTime gPhLobT;
static NSMutableArray *gPhFeed;                // join / leave events
static NSMutableDictionary *gPhDB;             // persistent player database (NSUserDefaults "oe_ph_db")
static NSSet *gPhPrev; static NSDictionary *gPhPrevNames;
static BOOL gPhDirty; static CFAbsoluteTime gPhSaveT;

// ---------- persistent IDs ----------
// The ID is a hash of the player's Photon UserId (or, when the game gives none, of the normalised in-game name), so the same player
// always gets the SAME ID - even if the saved list is wiped or the app is reinstalled. Names seen for that ID are remembered.
static NSMutableDictionary *PhDB(void) {
    if (!gPhDB) {
        NSDictionary *d = [NSUserDefaults.standardUserDefaults dictionaryForKey:@"oe_ph_db"];
        gPhDB = d ? [d mutableCopy] : [NSMutableDictionary dictionary];
    }
    return gPhDB;
}
static NSString *PhHashID(NSString *key) {
    uint32_t h = 2166136261u;
    for (const char *s = key.UTF8String; s && *s; s++) { h ^= (unsigned char)*s; h *= 16777619u; }
    return [NSString stringWithFormat:@"SX-%08X", h];
}
static NSString *PhClean(NSString *n) {
    return [NameStripTags(n ?: @"") stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
}
static NSString *PhRecord(NSString *userId, NSString *name) {
    NSString *clean = PhClean(name);
    if (!clean.length && !userId.length) return @"SX-????????";
    NSString *key = userId.length ? [@"u:" stringByAppendingString:userId] : [@"n:" stringByAppendingString:clean.lowercaseString];
    NSMutableDictionary *db = PhDB(); NSDictionary *e = db[key];
    NSString *pid = PhHashID(key);
    NSMutableArray *names = e[@"names"] ? [e[@"names"] mutableCopy] : [NSMutableArray array];
    BOOL changed = NO;
    if (clean.length && ![names containsObject:clean]) {
        [names addObject:clean]; while (names.count > 6) [names removeObjectAtIndex:0]; changed = YES;
    }
    if (!e || ![e[@"id"] isEqual:pid] || changed) {
        NSMutableDictionary *n = e ? [e mutableCopy] : [NSMutableDictionary dictionary];
        n[@"id"] = pid; n[@"names"] = names; if (!n[@"first"]) n[@"first"] = @([NSDate date].timeIntervalSince1970);
        if (userId.length) n[@"user"] = userId;
        db[key] = n; gPhDirty = YES;
    }
    return pid;
}
static NSString *PhNow(void) {
    static NSDateFormatter *df; if (!df) { df = [NSDateFormatter new]; df.dateFormat = @"HH:mm:ss"; }
    return [df stringFromDate:[NSDate date]];
}
static void PhFeedAdd(NSString *s) {
    if (!gPhFeed) gPhFeed = [NSMutableArray array];
    [gPhFeed addObject:[NSString stringWithFormat:@"[%@] %@", PhNow(), s]];
    while (gPhFeed.count > 80) [gPhFeed removeObjectAtIndex:0];
}

// ---------- safe reflection helpers ----------
static BOOL PhValid(void *o) {   // the pointer really is a managed object with a readable class name (guards against raw/struct pointers)
    void *k = NULL;
    if (!o || (uintptr_t)o < 0x100000000ULL || !SafeRead(o, &k, 8) || (uintptr_t)k < 0x100000000ULL) return NO;
    char n[16]; ClassName(o, n);
    return n[0] != 0;
}
// v20.2: last-resort lookup through EVERY loaded assembly (il2cpp_domain_get_assemblies), in case the Photon classes live in an
// assembly whose name is not in the fixed list below.
static void *PhClassAnyAsm(const char *name) {
    static void *(*getAsms)(void *, size_t *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&getAsms = dlsym(RTLD_DEFAULT, "il2cpp_domain_get_assemblies"); }
    if (!getAsms || !IL2Ready()) return NULL;
    void *dom = gIL2.domain_get(); if (!dom) return NULL;
    size_t n = 0; void **asms = (void **)getAsms(dom, &n);
    if (!asms || n == 0 || n > 4000) return NULL;
    static const char *nss[] = { "", "Photon.Pun", "Photon.Realtime", "Photon", "ExitGames.Client.Photon" };
    for (size_t i = 0; i < n; i++) {
        void *img = asms[i] ? gIL2.assembly_get_image(asms[i]) : NULL; if (!img) continue;
        for (size_t k = 0; k < sizeof nss / sizeof *nss; k++) { void *c = gIL2.class_from_name(img, nss[k], name); if (c) return c; }
    }
    return NULL;
}
static void *PhClass(const char *name) {
    static NSMutableDictionary *pos, *neg; if (!pos) { pos = [NSMutableDictionary dictionary]; neg = [NSMutableDictionary dictionary]; }
    if (!IL2Ready()) return NULL;
    NSString *k = [NSString stringWithUTF8String:name]; NSValue *v = pos[k]; if (v) return v.pointerValue;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); NSNumber *nt = neg[k];
    if (nt && now - nt.doubleValue < 5.0) return NULL;   // don't re-scan every second
    static const char *asms[] = { "Assembly-CSharp-firstpass", "Assembly-CSharp", "PhotonUnityNetworking", "PhotonRealtime", "Photon3Unity3D" };
    static const char *nss[] = { "", "Photon.Pun", "Photon.Realtime", "Photon" };
    for (size_t a = 0; a < sizeof asms / sizeof *asms; a++) {
        void *img = IL2Image(asms[a]); if (!img) continue;
        for (size_t n = 0; n < sizeof nss / sizeof *nss; n++) {
            void *c = gIL2.class_from_name(img, nss[n], name);
            if (c) { pos[k] = [NSValue valueWithPointer:c]; return c; }
        }
    }
    void *c = PhClassAnyAsm(name);
    if (c) { pos[k] = [NSValue valueWithPointer:c]; return c; }
    neg[k] = @(now); return NULL;
}
// v28.3: cached 0-argument method lookup (also remembers "not found"). IL2MethodUp walks every method of the class (PhotonNetwork has hundreds)
// and used to run several times per poll; the answer never changes, so it is looked up once per (class, name).
static void *PhMeth(void *klass, const char *name) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSString *k = [NSString stringWithFormat:@"%p|%s", klass, name]; id hit = cache[k];
    if (hit) return hit == (id)NSNull.null ? NULL : ((NSValue *)hit).pointerValue;
    void *m = IL2MethodUp(klass, name, 0);
    cache[k] = m ? (id)[NSValue valueWithPointer:m] : (id)NSNull.null;
    return m;
}
static void *PhCall(void *obj, void *klass, const char *name) {   // 0-argument method (instance when obj != NULL, else static)
    if (!klass || !name) return NULL;
    void *m = PhMeth(klass, name); if (!m) return NULL;
    void *exc = NULL; void *r = gIL2.runtime_invoke(m, obj, NULL, &exc);
    return exc ? NULL : r;
}
static void *PhCallAny(void *obj, void *klass, const char *const *names) {
    for (; *names; names++) { void *r = PhCall(obj, klass, *names); if (r) return r; }
    return NULL;
}
static BOOL PhHasAny(void *klass, const char *const *names) {   // does the class (or a parent) have ANY of these 0-argument methods?
    if (!klass) return NO;
    for (; *names; names++) if (PhMeth(klass, *names)) return YES;
    return NO;
}
static void *PhCallO(void *obj, const char *const *names) {
    if (!PhValid(obj)) return NULL;
    return PhCallAny(obj, gIL2.object_get_class(obj), names);
}
static BOOL PhUnbox(void *box, int *out, int bytes) {   // boxed Int32 / Byte / Boolean returned by runtime_invoke: the value sits at +0x10
    int v = 0; if (!box || !SafeRead((char *)box + 0x10, &v, 4)) return NO;
    *out = bytes == 1 ? (v & 0xFF) : v; return YES;
}
static NSString *PhString(void *s) { return (s && ObjIs(s, "String")) ? ReadMStr(s) : nil; }
static long long PhArrLen(void *arr) {
    long long n = 0;
    if (!arr || !SafeRead((char *)arr + 0x18, &n, 8) || n < 0 || n > 600) return -1;
    return n;
}
// Field fallbacks (used when a property getter can't be found): string / int field whose name contains `needle`.
static NSString *PhStrField(void *obj, const char *needle) {
    if (!PhValid(obj)) return nil;
    for (NSArray *f in FieldList(obj)) {
        if ([f[1] intValue] != 14 || !strcasestr([f[0] UTF8String], needle)) continue;
        void *s = NULL; if (SafeRead((char *)obj + [f[2] intValue], &s, 8) && s) { NSString *r = PhString(s); if (r) return r; }
    }
    return nil;
}
static BOOL PhIntField(void *obj, const char *needle, int *out) {
    if (!PhValid(obj)) return NO;
    for (NSArray *f in FieldList(obj)) {
        int t = [f[1] intValue]; if ((t != 8 && t != 9 && t != 5) || !strcasestr([f[0] UTF8String], needle)) continue;
        int v = 0; if (SafeRead((char *)obj + [f[2] intValue], &v, t == 5 ? 1 : 4)) { *out = t == 5 ? (v & 0xFF) : v; return YES; }
    }
    return NO;
}

static BOOL PhBoolField(void *obj, const char *needle) {   // v20.3: bool field whose name contains `needle` (used when the getter is scrambled)
    if (!PhValid(obj)) return NO;
    for (NSArray *f in FieldList(obj)) {
        if ([f[1] intValue] != 2 || !strcasestr([f[0] UTF8String], needle)) continue;
        unsigned char v = 0; if (SafeRead((char *)obj + [f[2] intValue], &v, 1) && v <= 1) return v == 1;
    }
    return NO;
}

// v20.4: exact-name field reads. Diagnostics on this build showed PhotonPlayer's REAL field names are readable even though the
// CLASS name is scrambled: actorID (int), nameField (string), isLocal (bool), <userId>k__BackingField (string, an auto-property).
// These are tried before the substring heuristics above, since an exact match is unambiguous.
static BOOL PhFieldOff(void *obj, const char *exact, int wantType, int *offOut) {
    if (!PhValid(obj)) return NO;
    for (NSArray *f in FieldList(obj)) {
        if (wantType >= 0 && [f[1] intValue] != wantType) continue;
        if (strcmp([f[0] UTF8String], exact)) continue;
        *offOut = [f[2] intValue]; return YES;
    }
    return NO;
}
static BOOL PhIntExact(void *obj, const char *exact, int *out) {
    int off; if (!PhFieldOff(obj, exact, 8, &off)) return NO;
    return SafeRead((char *)obj + off, out, 4);
}
static NSString *PhStrExact(void *obj, const char *exact) {
    int off; if (!PhFieldOff(obj, exact, 14, &off)) return nil;
    void *s = NULL; if (!SafeRead((char *)obj + off, &s, 8) || !s) return nil;
    return PhString(s);
}
static BOOL PhBoolExact(void *obj, const char *exact) {
    int off; if (!PhFieldOff(obj, exact, 2, &off)) return NO;
    unsigned char v = 0; if (!SafeRead((char *)obj + off, &v, 1) || v > 1) return NO;
    return v == 1;
}

static const char *const kNm[]       = { "get_name", "get_Name", "get_NickName", "get_nickName", NULL };
static const char *const kUser[]     = { "get_userId", "get_UserId", NULL };
static const char *const kActor[]    = { "get_ID", "get_Id", "get_ActorNumber", "get_actorNumber", "get_actorID", "get_ActorID", NULL };
static const char *const kMaster[]   = { "get_isMasterClient", "get_IsMasterClient", NULL };
static const char *const kLocal[]    = { "get_isLocal", "get_IsLocal", NULL };
static const char *const kRoom[]     = { "get_room", "get_Room", "get_CurrentRoom", NULL };
static const char *const kPList[]    = { "get_playerList", "get_PlayerList", NULL };
static const char *const kRooms[]    = { "GetRoomList", NULL };
static const char *const kCount[]    = { "get_playerCount", "get_PlayerCount", NULL };
static const char *const kMax[]      = { "get_maxPlayers", "get_MaxPlayers", NULL };
static const char *const kCProps[]   = { "get_customProperties", "get_CustomProperties", NULL };
static const char *const kFull[]     = { "ToStringFull", NULL };
static const char *const kOnline[]   = { "get_countOfPlayers", "get_CountOfPlayers", NULL };
static const char *const kRoomsN[]   = { "get_countOfRooms", "get_CountOfRooms", NULL };
static const char *const kMasterN[]  = { "get_countOfPlayersOnMaster", "get_CountOfPlayersOnMaster", NULL };
static const char *const kInRoomsN[] = { "get_countOfPlayersInRooms", "get_CountOfPlayersInRooms", NULL };

static NSString *PhStrAny(void *obj, const char *const *names, const char *fieldNeedle) {
    NSString *s = PhString(PhCallO(obj, names));
    if (!s.length && fieldNeedle) s = PhStrField(obj, fieldNeedle);
    return s;
}
static BOOL PhBool(void *obj, const char *const *names) { int v = 0; return PhUnbox(PhCallO(obj, names), &v, 1) && v == 1; }

// Builds one player row from a PhotonPlayer object, preferring exact field names, falling back to getters/heuristics.
static NSDictionary *PhPlayerFromObj(void *p, NSString *nickOverride, NSNumber *meOverride) {
    int actor = 0;
    if (!PhIntExact(p, "actorID", &actor) || actor <= 0) actor = 0;
    if (actor <= 0 && (!PhUnbox(PhCallO(p, kActor), &actor, 4) || actor <= 0)) actor = 0;
    if (actor <= 0) { if (!PhIntField(p, "actor", &actor)) PhIntField(p, "id", &actor); }
    if (actor < 0 || actor > 100000) actor = 0;
    if (actor <= 0) {   // last resort: the first plain int field, by declaration order
        for (NSArray *f in FieldList(p)) { if ([f[1] intValue] != 8) continue; int v = 0;
            if (SafeRead((char *)p + [f[2] intValue], &v, 4) && v > 0 && v < 100000) { actor = v; break; } }
    }
    NSString *user = PhStrExact(p, "<userId>k__BackingField") ?: PhStrAny(p, kUser, "userid");
    NSString *pname = PhStrExact(p, "nameField") ?: PhStrAny(p, kNm, "name");
    NSString *nm = PhClean(nickOverride.length ? nickOverride : pname);
    BOOL me = meOverride ? meOverride.boolValue : (PhBoolExact(p, "isLocal") || PhBool(p, kLocal) || PhBoolField(p, "islocal"));
    BOOL master = PhBool(p, kMaster) || PhBoolField(p, "master");
    return @{ @"id": PhRecord(user, nm), @"name": nm.length ? nm : @"?", @"actor": @(actor), @"master": @(master), @"me": @(me), @"ptr": [NSValue valueWithPointer:p] };
}

// v20.6: PlayerBehavior does NOT hold a direct reference to a PhotonPlayer object on this build (diagnostics confirmed its only
// "photon..."-named fields are _photonView / ownerPhotonView). The real owner reference lives on the player's PhotonView component,
// which Photon does not rename here (KindOf(o, "PhotonView") already matches). PhViewOf walks a PlayerBehavior's OWN fields for a
// class-typed field whose runtime value is itself a PhotonView (checked by KindOf, not by field name, since the field's name turned
// out to be unreliable: "_photonView" worked, but relying on that exact spelling is fragile against further renaming/obfuscation).
static void *PhViewOf(void *pb) {
    for (NSArray *f in FieldList(pb)) {
        if ([f[1] intValue] != 18) continue;
        void *v = NULL; if (!SafeRead((char *)pb + [f[2] intValue], &v, 8) || !PhValid(v) || !KindOf(v, "PhotonView")) continue;
        return v;
    }
    return NULL;
}
// A PhotonPlayer-shaped object: has an int field named exactly "actorID" (confirmed present by diagnostics). Checking the SHAPE
// instead of a class or field name is what survives this build's renaming.
static BOOL PhLooksLikePlayerObj(void *o) {
    if (!PhValid(o)) return NO;
    int off; return PhFieldOff(o, "actorID", 8, &off);
}
// The owner of a PhotonView: first tries every class-typed field on the view for one that is itself PhotonPlayer-shaped (this is
// the normal PUN layout - a "<Owner>k__BackingField"-style auto-property, found here by shape rather than by that exact name).
// If no such object exists (some PUN builds keep only a plain actor-number int on the view, with no object), *actorOut is filled
// from an int field whose name suggests "owner"/"actor"/"controller", so the player can still be listed even without a kick target.
static void *PhOwnerOfView(void *view, int *actorOut) {
    *actorOut = 0;
    for (NSArray *f in FieldList(view)) {
        if ([f[1] intValue] != 18) continue;
        void *o = NULL; if (!SafeRead((char *)view + [f[2] intValue], &o, 8) || !PhLooksLikePlayerObj(o)) continue;
        PhIntExact(o, "actorID", actorOut);
        return o;
    }
    for (NSArray *f in FieldList(view)) {
        if ([f[1] intValue] != 8) continue;
        const char *fn = [f[0] UTF8String];
        if (!strcasestr(fn, "owner") && !strcasestr(fn, "actor") && !strcasestr(fn, "controller")) continue;
        int v = 0; if (SafeRead((char *)view + [f[2] intValue], &v, 4) && v > 0 && v < 100000) { *actorOut = v; break; }
    }
    // v28.4: diagnostics on this build showed the view only stores the owner's actor NUMBER (ownerId), no PhotonPlayer object. Photon's own
    // PhotonView.owner getter turns that number into the real object (PhotonPlayer.Find) - PhotonView is not renamed here, so try it.
    static const char *const kViewOwner[] = { "get_owner", "get_Owner", "get_Controller", "get_controller", NULL };
    void *oo = PhCallO(view, kViewOwner);
    if (PhLooksLikePlayerObj(oo)) { int a = 0; if (PhIntExact(oo, "actorID", &a) && a > 0) *actorOut = a; return oo; }
    return NULL;
}

// In-game nickname of a live PlayerBehavior: a string field containing "nick", or the same inside a props/profile/info object.
static NSString *PhNickOfBehaviour(void *pb) {
    NSString *s = PhStrField(pb, "nick"); if (s.length) return s;
    for (NSArray *f in FieldList(pb)) {
        if ([f[1] intValue] != 18) continue;
        const char *fn = [f[0] UTF8String];
        if (!strcasestr(fn, "prop") && !strcasestr(fn, "profile") && !strcasestr(fn, "info") && !strcasestr(fn, "data")) continue;
        void *o = NULL; if (!SafeRead((char *)pb + [f[2] intValue], &o, 8) || !PhValid(o)) continue;
        s = PhStrField(o, "nick"); if (s.length) return s;
    }
    return PhStrField(pb, "playername");
}

// ---------- the players of the match you are in ----------
// v20.6: goes through each live player's PhotonView (PhViewOf) to its owner (PhOwnerOfView) instead of searching PlayerBehavior
// for a field literally named like "photonplayer" - that field never existed on this build, which is why every row showed
// "actor #0 ptr none" before. A player whose view yields a real PhotonPlayer object gets a full row (actor ID + a kickable
// pointer); one where only an actor NUMBER could be read (no object on the view) still gets listed with that actor number, just
// without a kick target yet; one where neither could be read falls back to name-only, as before.
static NSArray *PhPlayersNow(NSString **roomOut, NSString **why) {
    *roomOut = nil; *why = nil;
    NSMutableArray *out = [NSMutableArray array];
    void *pn = PhClass("PhotonNetwork");
    void *room = pn ? PhCallAny(NULL, pn, kRoom) : NULL;
    BOOL roomGetter = pn && PhHasAny(pn, kRoom);
    if (pn && roomGetter && !room) return out;     // the getter exists and says: not in a match
    if (!pn) *why = @"PhotonNetwork class not found - names read directly from each player; kick needs each player's own PhotonPlayer object";
    else if (!roomGetter) *why = @"Room getter not found (names scrambled) - names read directly from each player";

    void *myp = (gVer == 656 && IL2Ready()) ? MyPlayer() : NULL;
    void *live[TK_MAX]; int nl = myp ? LivePlayers(live, TK_MAX) : 0;
    void *allPB[TK_MAX + 1]; int nAll = 0;
    if (myp) allPB[nAll++] = myp;
    for (int i = 0; i < nl && nAll < TK_MAX + 1; i++) allPB[nAll++] = live[i];

    NSMutableDictionary *nickByPtr = [NSMutableDictionary dictionary]; NSMutableDictionary *meByPtr = [NSMutableDictionary dictionary];
    NSMutableDictionary *found = [NSMutableDictionary dictionary];   // pointer value -> the PhotonPlayer object pointer (dedup)
    NSMutableArray *behOnly = [NSMutableArray array];                // players with no reachable PhotonPlayer object: name (+ maybe actor) only
    for (int i = 0; i < nAll; i++) {
        void *o = allPB[i]; if (!o || !UAlive(o)) continue;   // v21.9
        BOOL isMe = (o == myp);
        NSString *nick = PlayerLabel(o);
        void *view = PhViewOf(o);
        int actorOnly = 0; void *ownPP = view ? PhOwnerOfView(view, &actorOnly) : NULL;
        if (ownPP) {
            NSValue *k = [NSValue valueWithPointer:ownPP];
            nickByPtr[k] = nick ?: @""; meByPtr[k] = @(isMe); found[k] = k;
        } else {
            NSMutableDictionary *b = [@{ @"name": nick.length ? nick : @"?", @"me": @(isMe) } mutableCopy];
            if (actorOnly > 0) b[@"actor"] = @(actorOnly);
            [behOnly addObject:b];
        }
    }

    NSString *rname = room ? PhStrAny(room, kNm, "name") : nil;
    *roomOut = rname.length ? rname : ((room || nAll) ? @"(current match)" : nil);

    // Photon's own player list, when PhotonNetwork is resolvable by name (gives a master-client flag the per-player objects alone can't)
    void *list = pn ? PhCallAny(NULL, pn, kPList) : NULL; long long len = PhArrLen(list);
    for (long long i = 0; i < len; i++) {
        void *p = ArrAt(list, i); if (!PhValid(p)) continue;
        NSValue *k = [NSValue valueWithPointer:p];
        [out addObject:PhPlayerFromObj(p, nickByPtr[k], meByPtr[k])];
    }
    if (!out.count && found.count) {
        for (NSValue *k in found.allValues) {
            void *p = k.pointerValue; if (!p || !PhValid(p)) continue;
            [out addObject:PhPlayerFromObj(p, nickByPtr[k], meByPtr[k])];
        }
        if (out.count && !*why) *why = @"Photon player list not readable - using each player's own PhotonView/PhotonPlayer object";
    }
    if (!out.count) {   // v28.4: PhotonNetwork has a scrambled name -> take the real PhotonPlayer objects from ITS player-list getter (found by return type)
        NSArray *sp = PhScrambledPlayers();
        if (sp.count) {
            NSMutableDictionary *nickByActor = [NSMutableDictionary dictionary], *meByActor = [NSMutableDictionary dictionary];
            for (NSDictionary *b in behOnly) if ([b[@"actor"] intValue] > 0) { nickByActor[b[@"actor"]] = b[@"name"]; meByActor[b[@"actor"]] = b[@"me"]; }
            for (NSValue *k in sp) {
                void *p = k.pointerValue; int a = 0; PhIntExact(p, "actorID", &a);
                NSString *nk = nickByPtr[k] ?: nickByActor[@(a)]; NSNumber *me = meByPtr[k] ?: meByActor[@(a)];
                [out addObject:PhPlayerFromObj(p, nk, me)];
            }
            if (!*why) *why = @"players read through the scrambled PhotonNetwork player list";
        }
    }
    NSMutableSet *have = [NSMutableSet set]; for (NSDictionary *d in out) if ([d[@"actor"] intValue] > 0) [have addObject:d[@"actor"]];
    for (NSDictionary *b in behOnly) {   // no PhotonPlayer object reachable for this one: still list it (actor number if we have one, else none; no kick)
        if ([b[@"actor"] intValue] > 0 && [have containsObject:b[@"actor"]]) continue;   // already listed through its real object
        [out addObject:@{ @"id": PhRecord(nil, b[@"name"]), @"name": b[@"name"], @"actor": b[@"actor"] ?: @0, @"master": @NO, @"me": b[@"me"] }];
    }
    return out;
}
static void PhPollRoom(void) {
    NSString *room = nil, *why = nil; NSArray *pl = PhPlayersNow(&room, &why); gPhWhy = why;
    if (room.length && ![room isEqualToString:gPhRoom ?: @""]) { PhFeedAdd([NSString stringWithFormat:@"== joined match: %@ ==", room]); gPhPrev = [NSSet set]; gPhPrevNames = @{}; }
    else if (!room.length && gPhRoom.length) { PhFeedAdd(@"== left the match =="); gPhPrev = [NSSet set]; gPhPrevNames = @{}; }
    gPhRoom = room;
    NSMutableSet *now = [NSMutableSet set]; NSMutableDictionary *names = [NSMutableDictionary dictionary];
    for (NSDictionary *d in pl) {
        NSString *pid = d[@"id"]; [now addObject:pid]; names[pid] = d[@"name"];
        if (![gPhPrev containsObject:pid]) PhFeedAdd([NSString stringWithFormat:@"+ %@  %@%@", pid, d[@"name"], [d[@"me"] boolValue] ? @"  (you)" : @""]);
    }
    for (NSString *pid in gPhPrev) if (![now containsObject:pid]) PhFeedAdd([NSString stringWithFormat:@"- %@  %@ left", pid, gPhPrevNames[pid] ?: @"?"]);
    gPhPrev = now; gPhPrevNames = names; gPhPlayers = pl;
}

// ---------- lobby statistics + room list (counts per game mode) ----------
static NSString *PhModeKey(void *ro, NSString *name) {
    void *cp = PhCallO(ro, kCProps);
    if (PhValid(cp)) {
        NSString *t = PhString(PhCallO(cp, kFull));
        if (t.length) {
            NSString *flat = [[NSRegularExpression regularExpressionWithPattern:@"\\([A-Za-z0-9_.\\[\\]]+\\)" options:0 error:nil]
                stringByReplacingMatchesInString:t options:0 range:NSMakeRange(0, t.length) withTemplate:@""];
            for (NSString *part in [flat componentsSeparatedByString:@", "]) {
                NSRange r = [part rangeOfString:@"="]; if (r.location == NSNotFound) continue;
                NSString *k = [[part substringToIndex:r.location] lowercaseString], *v = [[part substringFromIndex:r.location + 1] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
                if (!v.length) continue;
                if ([k containsString:@"mode"] || [k isEqualToString:@"gm"] || [k containsString:@"gametype"] || [k isEqualToString:@"type"]) return v;
            }
        }
    }
    NSString *nm = name ?: @""; NSUInteger i = 0;   // fallback: alphabetic prefix of the room name
    while (i < nm.length && [[NSCharacterSet letterCharacterSet] characterIsMember:[nm characterAtIndex:i]]) i++;
    if (i >= 2) return [[nm substringToIndex:i] lowercaseString];
    return nm.length ? [nm substringToIndex:MIN((NSUInteger)10, nm.length)] : @"(unnamed)";
}
static void PhLobbyRead(void) {
    gPhLobT = CFAbsoluteTimeGetCurrent();
    void *pn = PhClass("PhotonNetwork");
    if (!pn) { gPhLobNote = @"PhotonNetwork class not found - run Photon diagnostics"; gPhLobP = gPhLobR = gPhLobM = gPhLobIn = -1; gPhRows = nil; gPhModes = nil; return; }
    int v; gPhLobNote = nil;
    gPhLobP  = PhUnbox(PhCallAny(NULL, pn, kOnline), &v, 4)   && v >= 0 && v < 100000000 ? v : -1;
    gPhLobR  = PhUnbox(PhCallAny(NULL, pn, kRoomsN), &v, 4)   && v >= 0 && v < 100000000 ? v : -1;
    gPhLobM  = PhUnbox(PhCallAny(NULL, pn, kMasterN), &v, 4)  && v >= 0 && v < 100000000 ? v : -1;
    gPhLobIn = PhUnbox(PhCallAny(NULL, pn, kInRoomsN), &v, 4) && v >= 0 && v < 100000000 ? v : -1;
    void *arr = PhCallAny(NULL, pn, kRooms); long long n = PhArrLen(arr);
    NSMutableArray *rows = [NSMutableArray array]; NSMutableDictionary *modes = [NSMutableDictionary dictionary];
    for (long long i = 0; i < n; i++) {
        void *ro = ArrAt(arr, i); if (!PhValid(ro)) continue;
        NSString *name = PhStrAny(ro, kNm, "name"); int cnt = 0, mx = 0;
        if (!PhUnbox(PhCallO(ro, kCount), &cnt, 4) && !PhIntField(ro, "playercount", &cnt)) cnt = 0;
        if (!PhUnbox(PhCallO(ro, kMax), &mx, 1) && !PhIntField(ro, "maxplayers", &mx)) mx = 0;
        if (cnt < 0 || cnt > 1000) cnt = 0;
        NSString *mode = PhModeKey(ro, name);
        [rows addObject:@{ @"name": name ?: @"?", @"count": @(cnt), @"max": @(mx), @"mode": mode }];
        NSArray *m = modes[mode]; modes[mode] = @[ @([m[0] intValue] + 1), @([m[1] intValue] + cnt) ];
    }
    gPhRows = rows; gPhModes = modes;
    if (gPhLobP < 0 && gPhLobR < 0 && !arr) gPhLobNote = @"Photon counters and GetRoomList weren't found (names scrambled) - run Photon diagnostics";
}

// ---------- the tick (called from Enforce every 0.1 s, does real work once a second) ----------
// v28.3: the poll scans every live object in the scene (LivePlayers) and reads names, so doing it every second even with the menu closed
// made the game hitch once a second. Now it runs ONLY while the Photon tab is actually on screen, every 2 s (lobby every 10 s), and
// does one refresh the moment the tab opens. Closed menu = zero Photon work.
static void PhSaveDB(CFAbsoluteTime now) {
    if (gPhDirty && now - gPhSaveT > 10.0) { gPhSaveT = now; gPhDirty = NO; [NSUserDefaults.standardUserDefaults setObject:PhDB() forKey:@"oe_ph_db"]; }
}
static void PhotonHostTick(void) {
    static CFAbsoluteTime last, lastLobby; static BOOL wasOpen;
    if (!gPhOn || gVer != 656 || !IL2Ready()) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    BOOL open = gPhOpen ? gPhOpen() : NO;
    if (!open) { wasOpen = NO; PhSaveDB(now); return; }
    if (!wasOpen) { wasOpen = YES; last = 0; lastLobby = now - 8.0; }   // refresh players straight away, lobby ~2 s later (never both in one frame)
    if (now - last < 2.0) return; last = now;
    PhPollRoom();
    if (now - lastLobby > 10.0) { lastLobby = now; PhLobbyRead(); }
    PhSaveDB(now);
    if (gPhUI) gPhUI();
}

// ---------- text for the tab ----------
static NSString *PhLobbyText(void) {
    NSMutableString *s = [NSMutableString stringWithString:@"LIVE PHOTON ACTIVITY\n"];
    if (!gPhOn) return @"LIVE PHOTON ACTIVITY\nMonitor is OFF.";
    if (!gPhLobT) return @"LIVE PHOTON ACTIVITY\nWaiting for the first poll...";
    [s appendFormat:@"Players online: %@   Rooms open: %@   Players in rooms: %@   On master: %@\n",
        gPhLobP >= 0 ? @(gPhLobP) : @"-", gPhLobR >= 0 ? @(gPhLobR) : @"-", gPhLobIn >= 0 ? @(gPhLobIn) : @"-", gPhLobM >= 0 ? @(gPhLobM) : @"-"];
    if (gPhLobNote) [s appendFormat:@"%@\n", gPhLobNote];
    if (gPhModes.count) {
        [s appendString:@"By game mode (rooms / players):\n"];
        for (NSString *k in [gPhModes.allKeys sortedArrayUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
            return [gPhModes[b][1] compare:gPhModes[a][1]]; }])
            [s appendFormat:@"  %-14s %3d rooms  %4d players\n", k.UTF8String, [gPhModes[k][0] intValue], [gPhModes[k][1] intValue]];
        [s appendString:@"Rooms:\n"];
        int shown = 0;
        for (NSDictionary *r in gPhRows) { if (shown++ >= 14) { [s appendFormat:@"  ... +%lu more\n", (unsigned long)gPhRows.count - 14]; break; }
            [s appendFormat:@"  %@  %@/%@  [%@]\n", r[@"name"], r[@"count"], [r[@"max"] intValue] ? r[@"max"] : @"?", r[@"mode"]]; }
    } else [s appendString:@"No room list yet (it only fills while you are on the lobby / room-list screen).\n"];
    [s appendFormat:@"(updated %.0f s ago)", CFAbsoluteTimeGetCurrent() - gPhLobT];
    return s;
}
static NSString *PhRoomText(void) {
    NSMutableString *s = [NSMutableString string];
    if (!gPhRoom.length) return @"CURRENT MATCH\nNot in a match. Join one and the players show up here in real time.";
    [s appendFormat:@"CURRENT MATCH: %@   (%lu players)\n", gPhRoom, (unsigned long)gPhPlayers.count];
    if (gPhWhy) [s appendFormat:@"%@\n", gPhWhy];
    for (NSDictionary *d in gPhPlayers)
        [s appendFormat:@"  %@  %@%@%@\n", d[@"id"], d[@"name"], [d[@"master"] boolValue] ? @"  [host]" : @"", [d[@"me"] boolValue] ? @"  (you)" : @""];
    return s;
}
static NSString *PhFeedText(void) {
    if (!gPhFeed.count) return @"EVENTS\nNothing yet.";
    NSMutableString *s = [NSMutableString stringWithString:@"EVENTS (newest first)\n"];
    for (NSInteger i = (NSInteger)gPhFeed.count - 1, c = 0; i >= 0 && c < 25; i--, c++) [s appendFormat:@"%@\n", gPhFeed[i]];
    return s;
}
static NSString *PhReportText(void) {
    NSMutableString *s = [NSMutableString stringWithFormat:@"%@\n%@\n%@", PhLobbyText(), PhRoomText(), PhFeedText()];
    [s appendFormat:@"\nSaved player IDs on this device: %lu", (unsigned long)PhDB().count];
    return s;
}

// ---------- v20.2 diagnostics: where do the Photon classes really live? ----------
// Finds a live PhotonView, takes the assembly image it belongs to, and lists (a) classes there whose NAME looks Photon-related and
// (b) classes that own methods named like the Photon API (CloseConnection / GetRoomList / Instantiate / get_isMasterClient), so a
// renamed PhotonNetwork shows up under whatever name it really has. Read-only: it only reads class and method NAMES.
static NSString *PhImageDump(void) {
    static const char *(*imgName)(void *); static void *(*clsImg)(void *); static unsigned long (*cCount)(void *); static void *(*cGet)(void *, unsigned long); static BOOL ld;
    if (!ld) { ld = YES;
        *(void **)&imgName = dlsym(RTLD_DEFAULT, "il2cpp_image_get_name"); *(void **)&clsImg = dlsym(RTLD_DEFAULT, "il2cpp_class_get_image");
        *(void **)&cCount = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count"); *(void **)&cGet = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class"); }
    if (!clsImg || !cCount || !cGet) return @"image scan: il2cpp_class_get_image / image_get_class exports missing";
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, NO); void *pk = NULL;
    for (long long i = 0; i < n && arr && !pk; i++) { void *o = ArrAt(arr, i); if (o && KindOf(o, "PhotonView")) pk = gIL2.object_get_class(o); }
    if (!pk) return @"image scan: no live PhotonView yet (start a mission first)";
    void *img = clsImg(pk); if (!img) return @"image scan: PhotonView image not readable";
    NSMutableString *s = [NSMutableString stringWithFormat:@"PhotonView image=%s classes=%lu | ", imgName ? (imgName(img) ?: "?") : "?", cCount(img)];
    static const char *kw[] = { "photon", "room", "lobby", "network", "region", "masterclient" };
    static const char *api[] = { "CloseConnection", "GetRoomList", "Instantiate", "get_isMasterClient", "get_IsMasterClient", "get_playerList", "get_PlayerList", "get_room", "get_Room" };
    unsigned long total = cCount(img); int named = 0, withApi = 0, odd = 0;
    NSMutableString *byName = [NSMutableString string], *byApi = [NSMutableString string];
    for (unsigned long i = 0; i < total; i++) {
        void *k = cGet(img, i); const char *cn = k ? gIL2.class_get_name(k) : NULL; if (!cn) continue;
        if (!isalpha((unsigned char)cn[0]) || strlen(cn) <= 2) odd++;
        for (size_t t = 0; t < sizeof kw / sizeof *kw && named < 40; t++) if (strcasestr(cn, kw[t])) { [byName appendFormat:@"%s, ", cn]; named++; break; }
        if (withApi >= 20) continue;
        void *it = NULL, *m; NSMutableString *hit = nil;
        while ((m = gIL2.class_get_methods(k, &it))) {
            const char *mn = gIL2.method_get_name(m); if (!mn) continue;
            for (size_t a = 0; a < sizeof api / sizeof *api; a++) if (!strcmp(mn, api[a])) { if (!hit) hit = [NSMutableString string]; [hit appendFormat:@"%s ", mn]; }
        }
        if (hit) { [byApi appendFormat:@"%s{%@}, ", cn, [hit stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]]; withApi++; }
    }
    [s appendFormat:@"scrambled-looking names=%d | name matches: %@ | classes with Photon-API methods: %@", odd, byName.length ? byName : @"none", byApi.length ? byApi : @"none"];
    return s;
}
// v20.3: names of everything on a live PhotonPlayer object (class name, fields with il2cpp type numbers, methods with parameter counts).
static NSString *PhPlayerDump(void) {
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o || !KindOf(o, "PlayerBehavior")) continue;
        void *view = PhViewOf(o); int ao = 0; void *p = view ? PhOwnerOfView(view, &ao) : NULL;
        if (!p) continue;
        NSMutableString *s = [NSMutableString stringWithFormat:@"PhotonPlayer object class=%@ fields: ", ObjClassName(p)];
        for (NSArray *g in FieldList(p)) [s appendFormat:@"%@(t%@), ", g[0], g[1]];
        [s appendString:@"| methods: "];
        void *k = gIL2.object_get_class(p);
        for (int d = 0; k && d < 4; d++, k = gIL2.class_get_parent(k)) { void *it = NULL, *m; int c = 0;
            while ((m = gIL2.class_get_methods(k, &it)) && c < 70) { const char *mn = gIL2.method_get_name(m); if (mn) { [s appendFormat:@"%s/%u, ", mn, gIL2.method_get_param_count(m)]; c++; } } }
        return s;
    }
    return @"PhotonPlayer object: none found via any live player's PhotonView (join a match first)";
}
// v20.5/v20.6: how many of each the player-list scan actually sees, PLUS a raw field dump of a live PhotonView (every field on it,
// not just ones already guessed about) - this is what led to the v20.6 fix: the dump showed PhotonView's owner lives on a
// class-typed field reachable by SHAPE (PhLooksLikePlayerObj), not by any field name containing "photonplayer".
static NSString *PhCountsAndViewDump(void) {
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, NO);
    int nPB = 0, nPV = 0; void *samplePV = NULL;
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        if (KindOf(o, "PlayerBehavior")) nPB++;
        if (KindOf(o, "PhotonView")) { nPV++; if (!samplePV) samplePV = o; }
    }
    NSMutableString *s = [NSMutableString stringWithFormat:@"live now: %d PlayerBehavior, %d PhotonView | ", nPB, nPV];
    if (!samplePV) { [s appendString:@"no live PhotonView to dump"]; return s; }
    [s appendString:@"PhotonView fields: "];
    for (NSArray *f in FieldList(samplePV)) [s appendFormat:@"%@(t%@), ", f[0], f[1]];
    int ao = 0; void *owner = PhOwnerOfView(samplePV, &ao);
    [s appendFormat:@" | owner via shape: %s actor(from view int, if no object)=%d", owner ? "FOUND" : "none", ao];
    return s;
}
// v28.4: which owner-ish getters the live PhotonView really has, and whether the object lookups now work.
static NSString *PhViewMethodDump(void) {
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, NO); void *v = NULL;
    for (long long i = 0; i < n && arr && !v; i++) { void *o = ArrAt(arr, i); if (o && KindOf(o, "PhotonView")) v = o; }
    if (!v) return @"PhotonView getters: no live view";
    NSMutableString *s = [NSMutableString stringWithString:@"PhotonView owner-ish 0-arg methods: "]; int c = 0;
    void *k = gIL2.object_get_class(v);
    for (int d = 0; k && d < 4; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *m;
        while ((m = gIL2.class_get_methods(k, &it)) && c < 40) {
            const char *mn = gIL2.method_get_name(m);
            if (mn && gIL2.method_get_param_count(m) == 0 && (strcasestr(mn, "owner") || strcasestr(mn, "controller") || strcasestr(mn, "player") || strcasestr(mn, "actor"))) { [s appendFormat:@"%s, ", mn]; c++; }
        }
    }
    int ao = 0; void *own = PhOwnerOfView(v, &ao);
    [s appendFormat:@"| owner object via view: %s (actor %d) | scrambled player list: %lu object(s) - %@", own ? "FOUND" : "none", ao, (unsigned long)PhScrambledPlayers().count, gPhSclWhy ?: @"-"];
    return s;
}
// Everything the lookups found - paste this back when a number shows "-" so the names can be tuned.
static NSString *PhDiag(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    NSMutableString *s = [NSMutableString stringWithString:@"[photon files v28.4] "];   // if this tag is missing in the Log, the old Photon files are still in the build
    const char *want[] = { "PhotonNetwork", "PhotonPlayer", "Room", "RoomInfo", "PhotonView", "PlayerBehavior" };
    for (size_t i = 0; i < sizeof want / sizeof *want; i++) [s appendFormat:@"%s:%s | ", want[i], PhClass(want[i]) ? "found" : "missing"];
    void *pn = PhClass("PhotonNetwork");
    if (pn) {
        [s appendString:@"PhotonNetwork 0-arg methods: "];
        void *it = NULL, *m; int c = 0;
        while ((m = gIL2.class_get_methods(pn, &it)) && c < 110) {
            const char *nm = gIL2.method_get_name(m); if (!nm) continue;
            if (gIL2.method_get_param_count(m) == 0 && (!strncmp(nm, "get_", 4) || strcasestr(nm, "room") || strcasestr(nm, "list") || strcasestr(nm, "count"))) { [s appendFormat:@"%s, ", nm]; c++; }
        }
        [s appendFormat:@"| room=%s playerList=%lld GetRoomList=%lld | ", PhCallAny(NULL, pn, kRoom) ? "yes" : "no", PhArrLen(PhCallAny(NULL, pn, kPList)), PhArrLen(PhCallAny(NULL, pn, kRooms))];
    }
    [s appendFormat:@"counters p=%d r=%d master=%d inRooms=%d | ", gPhLobP, gPhLobR, gPhLobM, gPhLobIn];
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o || !KindOf(o, "PlayerBehavior")) continue;
        [s appendFormat:@"PlayerBehavior nick=\"%@\" string fields: ", PhNickOfBehaviour(o)];
        for (NSArray *f in FieldList(o)) if ([f[1] intValue] == 14) [s appendFormat:@"%@, ", f[0]];
        [s appendString:@"photon fields: "];
        for (NSArray *f in FieldList(o)) if (strcasestr([f[0] UTF8String], "photon")) [s appendFormat:@"%@, ", f[0]];
        [s appendString:@"| "];
        break;
    }
    [s appendString:PhPlayerDump()]; [s appendString:@" | "];
    [s appendString:PhCountsAndViewDump()]; [s appendString:@" | "];
    [s appendString:PhViewMethodDump()]; [s appendString:@" | "];
    [s appendString:PhImageDump()];
    return s;
}

// ---- end of oe_photon.h ----
