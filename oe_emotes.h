// oe_emotes.h - emotes (local) + fire / toxic / ice on YOUR player (others see them through the game's AddWeaponEffectRPC). 6.5.6 only.
static const char *kEmotes[] = { "Pushups","Sleep","Aggro","Knock","wave","praise","HeadBang","Floating","Lay","Dead_Lay",
  "Dead","Death","death_Burn","dead_Burn","death_Choke","dead_Choke","death_Freeze","dead_Freeze","death_Headshot","dead_Headshot",
  "downed","downedDead","downedDeath","standUp","Wake_Up","dropRoll","dropDown","Respawn","Falling","Jumping","Landing",
  "Hit_By_Car_Big","Hit_By_Car_Little","Idle","Walk","Slow_Walk","walkcasual","run","strafe","StrafeL","StrafeR","Backwards",
  "ladderUp","ladderIdle","ladderDown","swimIdle","swimRun","moto_idle","moto_lift","explore_demo","female_explore_demo",
  "female_walk","female_run","bodyidle","bodywalk" };
#define NEMOTE ((int)(sizeof kEmotes / sizeof *kEmotes))
static int gEmote = -1;
static void *AnimM(const char *cls, const char *m, int n) { return MethodOn("UnityEngine", "UnityEngine", cls, m, n); }
static void *FindClip(const char *name) {
    void *ty = TypeObj("UnityEngine", "UnityEngine", "AnimationClip"), *a[1] = { ty };
    void *arr = ty ? Inv(AnimM("Resources", "FindObjectsOfTypeAll", 1), NULL, a) : NULL; long long n = 0;
    if (!arr || !SafeRead((char *)arr + 0x18, &n, 8) || n > 20000) return NULL;
    for (long long i = 0; i < n; i++) { void *c = ArrAt(arr, i); if (c && [NameOf(c) isEqualToString:@(name)]) return c; }
    return NULL;
}
// play = YES starts the clip on layer 10 (above the game's own walk/idle), NO stops it. Returns how many Animation components took it.
static int EmoteApplyTo(void *p, int e, BOOL play) {
    if (!p || !IL2Ready() || e < 0) return 0;
    void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "UnityEngine", "UnityEngine", "Animation", &arr);
    void *str = gIL2.string_new(kEmotes[e]), *a1[1] = { str }; int done = 0;
    for (long long i = 0; i < n && arr; i++) {
        void *an = ArrAt(arr, i); if (!SafeObj(an)) continue;
        if (!play) { Inv(AnimM("Animation", "Stop", 1), an, a1); continue; }
        void *st = Inv(AnimM("Animation", "get_Item", 1), an, a1);
        if (!st) { void *clip = FindClip(kEmotes[e]); if (!clip) continue; void *a2[2] = { clip, str };
            Inv(AnimM("Animation", "AddClip", 2), an, a2); st = Inv(AnimM("Animation", "get_Item", 1), an, a1); }
        if (!st) continue;
        int layer = 10, loop = 2; void *l[1] = { &layer }, *w[1] = { &loop };
        Inv(AnimM("AnimationState", "set_layer", 1), st, l); Inv(AnimM("AnimationState", "set_wrapMode", 1), st, w);
        Inv(AnimM("Animation", "CrossFade", 1), an, a1); done++;
    }
    return done;
}

static int EmoteApply(int e, BOOL play) { return EmoteApplyTo(MyPlayer(), e, play); }

// ---- Effects. EffectType: Freeze 1, Fire 3, Toxic 5 ----
static const struct { const char *label, *field; int type; } kFx[3] = {
  { "On fire", "fireEffectPrefab", 3 }, { "Green toxic", "toxicEffectPrefab", 5 }, { "Frozen in ice", "freezeEffectPrefab", 1 } };
static BOOL gFx[3]; static void *gFxGO[3], *gFxK[3], *gFxOwner; static CFAbsoluteTime gFxSent[3];
static int gRpcPick; static NSString *gRpcMsg = @"not sent yet";

static void *BoxNum(const char *cls, const char *txt) {   // Int32.Parse / Single.Parse return an already boxed value
    void *k = gIL2.class_from_name(gX.get_corlib(), "System", cls), *a[1] = { gIL2.string_new(txt) };
    return k ? Inv(IL2FindMethod(k, "Parse", 1), NULL, a) : NULL;
}
// Sends AddWeaponEffectRPC(type, damageType 0, duration 3 s, POWER 0 = no damage, killer -1) to OTHERS only.
static void FxSend(int type) {
    if (!IL2XReady()) { gRpcMsg = @"reflection exports missing"; return; }
    void *p = MyPlayer(); if (!p) return;
    void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "PhotonView", &arr);
    if (!n) n = CompsInChildren(GetTransform(p), "Assembly-CSharp-firstpass", "", "PhotonView", &arr);
    if (!n) { gRpcMsg = @"no PhotonView on your player"; return; }
    void *pv = ArrAt(arr, 0), *it = NULL, *m, *found[8]; int c = 0;
    void *k = gIL2.object_get_class(pv);
    while ((m = gIL2.class_get_methods(k, &it)) && c < 8) {   // RPC's name is scrambled: match (string, enum, object[])
        if (gIL2.method_get_param_count(m) != 3) continue;
        if (gIL2.type_get_type(gX.method_get_param(m, 0)) == 14 && gIL2.type_get_type(gX.method_get_param(m, 1)) == 17 &&
            gIL2.type_get_type(gX.method_get_param(m, 2)) == 29) found[c++] = m;
    }
    if (!c) { gRpcMsg = @"RPC method not found"; return; }
    void *objK = gIL2.class_from_name(gX.get_corlib(), "System", "Object");
    void *args = gX.array_new(objK, 5); if (!args) return;
    char t[8]; snprintf(t, sizeof t, "%d", type);
    void **el = (void **)((char *)args + 0x20);
    el[0] = BoxNum("Int32", t); el[1] = BoxNum("Int32", "0"); el[2] = BoxNum("Single", "3");
    el[3] = BoxNum("Single", "0"); el[4] = BoxNum("Int32", "-1");
    int others = 1; void *a[3] = { gIL2.string_new("AddWeaponEffectRPC"), &others, args }, *exc = NULL;
    gIL2.runtime_invoke(found[gRpcPick % c], pv, a, &exc);
    gRpcMsg = [NSString stringWithFormat:@"method %d of %d %@", gRpcPick % c + 1, c, exc ? @"threw an error" : @"called"];
}
static void FxClear(int i) {
    void *k = NULL;
    if (gFxGO[i] && gFxOwner == MyPlayer() && SafeRead(gFxGO[i], &k, 8) && k == gFxK[i]) ObjDestroy(gFxGO[i]);
    gFxGO[i] = NULL;
}
// Your own screen: spawn only the particle prefab and strip its scripts, so no damage and no control lock.
static void FxSpawn(int i, void *p) {
    void *arr = NULL, *w = NULL, *prefab = NULL;
    if (CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "WeaponEffectWatcher", &arr)) w = ArrAt(arr, 0);
    if (!w) w = FindWatcher(p);
    if (!w) return;
    for (NSArray *f in FieldList(w)) if (!strcmp([f[0] UTF8String], kFx[i].field)) SafeRead((char *)w + [f[2] intValue], &prefab, 8);
    ICALL(inst, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle");
    if (!prefab || !inst) return;
    void *pt = GetTransform(p); V3 pos = GetPos(pt); Q4 q = GetRot(pt);
    void *go = ((void *(*)(void *, V3 *, Q4 *))inst)(prefab, &pos, &q); if (!go) return;
    void *t = GOTransform(go), *sc = NULL;
    long long n = CompsInChildren(t, "UnityEngine", "UnityEngine", "MonoBehaviour", &sc);
    for (long long j = 0; j < n && sc; j++) ObjDestroyNow(ArrAt(sc, j));
    TSetParent(t, pt, YES);
    gFxGO[i] = go; SafeRead(go, &gFxK[i], 8);
}
// ---- Keep prison clips loaded after you leave the prison map (until the game restarts) ----
static void KeepClips(void) {
    static CFAbsoluteTime last; CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - last < 10) return; last = now;
    for (int i = 0; i < 4; i++) {   // Pushups, Sleep, Aggro, Knock
        void *c = FindClip(kEmotes[i]); int keep = 32; void *a[1] = { &keep };   // DontUnloadUnusedAsset
        if (c) Inv(AnimM("Object", "set_hideFlags", 1), c, a);
    }
}
// ---- Friends with this mod: the emote number travels in your name as an invisible tag [FE00nn][-] ----
static BOOL gShare;
// Every nickname string on a player: on the player, its PlayerNick, and its props object.
static void EachNick(void *pb, void (^fn)(void **slot, NSString *val)) {
    if (!SafeObj(pb)) return;
    NSMutableArray *objs = [NSMutableArray arrayWithObject:[NSValue valueWithPointer:pb]];
    void *arr = NULL; long long n = CompsInChildren(GetTransform(pb), "Assembly-CSharp", "", "PlayerNick", &arr);
    for (long long i = 0; i < n && arr; i++) [objs addObject:[NSValue valueWithPointer:ArrAt(arr, i)]];
    for (NSArray *f in FieldList(pb)) {
        void *o = NULL;
        if (strcasestr([f[0] UTF8String], "props") && SafeRead((char *)pb + [f[2] intValue], &o, 8) && SafeObj(o)) [objs addObject:[NSValue valueWithPointer:o]];
    }
    for (NSValue *v in objs) {
        void *o = v.pointerValue; if (!SafeObj(o)) continue;
        for (NSArray *f in FieldList(o)) {
            if ([f[1] intValue] != 14 || !strcasestr([f[0] UTF8String], "nick")) continue;
            void **slot = (void **)((char *)o + [f[2] intValue]), *s = NULL;
            if (!SafeRead(slot, &s, 8)) continue;
            NSString *val = ReadMStr(s); if (val.length) fn(slot, val);
        }
    }
}
static NSRegularExpression *TagRe(void) {
    return [NSRegularExpression regularExpressionWithPattern:@"\\[FE00([0-9A-F]{2})\\]\\[-\\]" options:0 error:nil];
}
static void SendTag(int e) {
    EachNick(MyPlayer(), ^(void **slot, NSString *val) {
        NSString *base = [TagRe() stringByReplacingMatchesInString:val options:0 range:NSMakeRange(0, val.length) withTemplate:@""];
        NSString *want = e >= 0 ? [base stringByAppendingFormat:@"[FE00%02X][-]", e] : base;
        if (![want isEqualToString:val]) *slot = gIL2.string_new(want.UTF8String);
    });
    IL2BroadcastName();
}
static void WatchFriends(void) {
    static NSMutableDictionary *playing; if (!playing) playing = [NSMutableDictionary dictionary];
    void *live[TK_MAX]; int n = gShare ? LivePlayers(live, TK_MAX) : 0;
    for (int i = 0; i < n; i++) {
        __block int e = -1;
        EachNick(live[i], ^(void **slot, NSString *val) {
            NSTextCheckingResult *m = [TagRe() firstMatchInString:val options:0 range:NSMakeRange(0, val.length)];
            unsigned x = 0;
            if (m && [[NSScanner scannerWithString:[val substringWithRange:[m rangeAtIndex:1]]] scanHexInt:&x] && (int)x < NEMOTE) e = (int)x;
        });
        NSValue *key = [NSValue valueWithPointer:live[i]]; NSNumber *old = playing[key];
        if (old && old.intValue != e) { EmoteApplyTo(live[i], old.intValue, NO); [playing removeObjectForKey:key]; }
        if (e >= 0) { EmoteApplyTo(live[i], e, YES); playing[key] = @(e); }
    }
}
// ---- Movement emotes: everyone sees these, because position and rotation sync ----
static const char *kMoves[] = { "Spin", "Hop", "Dance" };
static int gMove = -1; static float gMoveT, gMoveY; static Q4 gMoveQ; static void *gMoveP;
static void OEMoveTick(void) {   // 20 ms
    if (gMove < 0) { gMoveP = NULL; return; }
    void *p = MyPlayer(); void *t = p ? GetTransform(p) : NULL; if (!t) return;
    if (p != gMoveP) { gMoveP = p; gMoveT = 0; gMoveY = GetPos(t).y; gMoveQ = GetRot(t); }
    gMoveT += 0.02f;
    if (gMove != 1) SetRot(t, QMul(QAxis(1, gMove == 0 ? gMoveT * 540.f : 60.f * sinf(gMoveT * 6.f)), gMoveQ));
    if (gMove != 0) { V3 v = GetPos(t); v.y = gMoveY + 0.6f * fabsf(sinf(gMoveT * 6.f)); SetPos(t, v); }
}

static void OEEmoteTick(void) {   // 0.1 s
    if (gVer != 656 || !IL2Ready()) return;
    void *p = MyPlayer(); if (!p) return;
    if (p != gFxOwner) { memset(gFxGO, 0, sizeof gFxGO); gFxOwner = p; }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    for (int i = 0; i < 3; i++) {
        if (!gFx[i]) { if (gFxGO[i]) FxClear(i); continue; }
        if (!gFxGO[i]) FxSpawn(i, p);
        if (now - gFxSent[i] > 3.1) { gFxSent[i] = now; FxSend(kFx[i].type); }
    }
    static CFAbsoluteTime last;
    KeepClips();
    static CFAbsoluteTime sent;
    if (gShare && gEmote >= 0 && now - sent > 3) { sent = now; SendTag(gEmote); }
    if (now - last > 0.5) { last = now; if (gEmote >= 0) EmoteApply(gEmote, YES); WatchFriends(); }
}
