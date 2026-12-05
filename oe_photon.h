// oe_photon.h - ObjEditor v20.0 "Photon Host" data layer.  READ-ONLY.
// It only READS what every Photon client can already see: the lobby statistics, the room list, and the players of the room you are in.
// It never writes game/Photon state and never sends a network operation.
// Import this AFTER oe_skydiag.h (it uses SafeRead, ObjIs, KindOf, ClassName, IL2*, FieldList, ReadMStr, ArrAt, NameStripTags, gIL2).
// Photon's method names are scrambled in this build, so every lookup tries several names (PUN 1 and PUN 2 spellings) and fails soft;
// the "Photon diagnostics" button prints what it found so the lookups can be tuned.
#import <Foundation/Foundation.h>

static BOOL gPhOn = YES;                       // live monitor (1 s poll)
static void (^gPhUI)(void);                    // set by the panel: redraws the Photon Host tab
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
    if (clean.length && ![names containsObject:clean]) {
        [names addObject:clean]; while (names.count > 6) [names removeObjectAtIndex:0]; gPhDirty = YES;
    }
    if (!e || ![e[@"id"] isEqual:pid] || gPhDirty) {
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
    neg[k] = @(now); return NULL;
}
static void *PhCall(void *obj, void *klass, const char *name) {   // 0-argument method (instance when obj != NULL, else static)
    if (!klass || !name) return NULL;
    void *m = IL2MethodUp(klass, name, 0); if (!m) return NULL;
    void *exc = NULL; void *r = gIL2.runtime_invoke(m, obj, NULL, &exc);
    return exc ? NULL : r;
}
static void *PhCallAny(void *obj, void *klass, const char *const *names) {
    for (; *names; names++) { void *r = PhCall(obj, klass, *names); if (r) return r; }
    return NULL;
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

static const char *const kNm[]       = { "get_name", "get_Name", "get_NickName", "get_nickName", NULL };
static const char *const kUser[]     = { "get_userId", "get_UserId", NULL };
static const char *const kActor[]    = { "get_ID", "get_Id", "get_ActorNumber", "get_actorNumber", NULL };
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
static NSArray *PhPlayersNow(NSString **roomOut, NSString **why) {
    *roomOut = nil; *why = nil;
    NSMutableArray *out = [NSMutableArray array];
    void *pn = PhClass("PhotonNetwork");
    void *room = pn ? PhCallAny(NULL, pn, kRoom) : NULL;
    if (pn && !room) return out;                 // not in a match
    if (!pn) *why = @"PhotonNetwork class not found - showing on-screen players only";
    // 1) in-game nicknames from every live PlayerBehavior (the lobby/match UI name), linked to their PhotonPlayer when possible
    NSMutableDictionary *nickByPtr = [NSMutableDictionary dictionary]; NSMutableArray *beh = [NSMutableArray array];
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o || !KindOf(o, "PlayerBehavior")) continue;
        NSString *nick = PhClean(PhNickOfBehaviour(o)); [beh addObject:nick ?: @""];
        for (NSArray *f in FieldList(o)) {
            if ([f[1] intValue] != 18 || !strcasestr([f[0] UTF8String], "photonplayer")) continue;
            void *p = NULL; if (SafeRead((char *)o + [f[2] intValue], &p, 8) && p) nickByPtr[[NSValue valueWithPointer:p]] = nick ?: @"";
        }
    }
    NSString *rname = room ? PhStrAny(room, kNm, "name") : nil;
    *roomOut = rname.length ? rname : (room ? @"(room)" : nil);
    // 2) Photon's own player list
    void *list = pn ? PhCallAny(NULL, pn, kPList) : NULL; long long len = PhArrLen(list);
    for (long long i = 0; i < len; i++) {
        void *p = ArrAt(list, i); if (!PhValid(p)) continue;
        NSString *pname = PhStrAny(p, kNm, NULL), *user = PhStrAny(p, kUser, NULL);
        NSString *nick = nickByPtr[[NSValue valueWithPointer:p]];
        NSString *name = PhClean(nick.length ? nick : pname);
        int actor = 0; PhUnbox(PhCallO(p, kActor), &actor, 4);
        [out addObject:@{ @"id": PhRecord(user, name), @"name": name.length ? name : @"?", @"actor": @(actor), @"master": @(PhBool(p, kMaster)), @"me": @(PhBool(p, kLocal)) }];
    }
    // 3) fallback: Photon's list unavailable -> use the on-screen players only
    if (!out.count && beh.count) {
        if (!*why) *why = @"Photon player list getter not found - showing on-screen players only";
        for (NSString *nm in beh) if (nm.length) [out addObject:@{ @"id": PhRecord(nil, nm), @"name": nm, @"actor": @0, @"master": @NO, @"me": @NO }];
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
    if (!pn) { gPhLobNote = @"PhotonNetwork class not found"; gPhLobP = gPhLobR = gPhLobM = gPhLobIn = -1; gPhRows = nil; gPhModes = nil; return; }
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
static void PhotonHostTick(void) {
    static CFAbsoluteTime last, lastLobby;
    if (!gPhOn || gVer != 656 || !IL2Ready()) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - last < 1.0) return; last = now;
    PhPollRoom();
    if (now - lastLobby > 3.0) { lastLobby = now; PhLobbyRead(); }
    if (gPhDirty && now - gPhSaveT > 10.0) { gPhSaveT = now; gPhDirty = NO; [NSUserDefaults.standardUserDefaults setObject:PhDB() forKey:@"oe_ph_db"]; }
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
// Everything the lookups found - paste this back when a number shows "-" so the names can be tuned.
static NSString *PhDiag(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    NSMutableString *s = [NSMutableString string];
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
        break;
    }
    return s;
}
