#!/usr/bin/env python3
# usage: python3 fix_emotes.py Tweak.xm   (edits the file in place; run once)
import sys
src = sys.argv[1]; s = open(src, encoding="utf-8").read()
def cut(a, b, new, include_b=False):
    global s
    i = s.find(a); j = s.find(b, i + len(a)) if i >= 0 else -1
    if i < 0 or j < 0: sys.exit("Anchor not found: %r ... %r" % (a, b))
    s = s[:i] + new + s[(j + len(b)) if include_b else j:]
def rep(old, new):
    global s
    if old not in s: sys.exit("Not found: %r" % old)
    s = s.replace(old, new, 1)

NEW = r'''// ---- Emotes v2: the player is a Mecanim Animator ("player_mecanim"), not legacy Animation. Prison emotes borrow the prison's Inmate_Controller; the rest are states of the player's own controller. ----
static const char *kEmotes[] = { "Pushups", "Sleep", "Aggro", "Knock", "Drop roll", "Drop down", "Hard drop", "Falling", "Jump", "Respawn", "Downed death", "Swim dead", "Death", "Swim", "Ladder", "Demo", "Pull" };
static const char *kEmState[] = { "Pushups", "Sleep", "Aggro", "Knock", "DropRoll", "DropDown", "DropDownMajor", "Falling", "Jump", "Respawn", "Downed Death", "Swim Dead", "Death", "Swim", "Ladder", "Demo", "Pull" };
#define NEMOTE ((int)(sizeof kEmotes / sizeof *kEmotes))
#define EM_PRISON 4   // the first 4 emotes come from the prison's Inmate_Controller
static int gEmote = -1;
static void *AnimM(const char *cls, const char *m, int n) { return MethodOn("UnityEngine", "UnityEngine", cls, m, n); }
static void *FindByName(const char *cls, const char *name) {
    void *ty = TypeObj("UnityEngine", "UnityEngine", cls), *a[1] = { ty };
    void *arr = ty ? Inv(AnimM("Resources", "FindObjectsOfTypeAll", 1), NULL, a) : NULL; long long n = 0;
    if (!arr || !SafeRead((char *)arr + 0x18, &n, 8) || n <= 0 || n > 20000) return NULL;
    for (long long i = 0; i < n; i++) { void *c = ArrAt(arr, i); if (c && [NameOf(c) isEqualToString:@(name)]) return c; }
    return NULL;
}
static void *AnimatorOf(void *p) {
    void *arr = NULL, *first = NULL; long long n = CompsInChildren(GetTransform(p), "UnityEngine", "UnityEngine", "Animator", &arr);
    for (long long i = 0; i < n && arr; i++) {
        void *c = ArrAt(arr, i); if (!SafeObj(c)) continue;
        if (!first) first = c;
        if ([NameOf(GOOf(c)).lowercaseString containsString:@"mecanim"]) return c;
    }
    return first;
}
static void *AnimPlayStr(void) {   // Animator.Play(string, int, float) - found by its parameter types because Play(int,int,float) also exists
    static void *m; if (m) return m;
    if (!IL2XReady()) return NULL;
    void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
    void *k = img ? gIL2.class_from_name(img, "UnityEngine", "Animator") : NULL, *it = NULL, *mm;
    while (k && (mm = gIL2.class_get_methods(k, &it))) {
        const char *n = gIL2.method_get_name(mm);
        if (n && !strcmp(n, "Play") && gIL2.method_get_param_count(mm) == 3 && gIL2.type_get_type(gX.method_get_param(mm, 0)) == 14) { m = mm; break; }
    }
    return m;
}
// play = YES keeps the emote's state running (re-entered if the game's own controller leaves it); NO gives the player back to the game.
static int EmoteApplyTo(void *p, int e, BOOL play) {
    static NSMutableDictionary *swapped; if (!swapped) swapped = [NSMutableDictionary dictionary];
    if (!p || !IL2Ready() || e < 0 || e >= NEMOTE) return 0;
    void *an = AnimatorOf(p); if (!an) return 0;
    NSValue *key = [NSValue valueWithPointer:an], *orig = swapped[key]; BOOL prison = e < EM_PRISON;
    int layer = 0; float t0 = 0;
    if ((!play || !prison) && orig) {   // put the player's own controller back
        void *a1[1] = { orig.pointerValue }; Inv(AnimM("Animator", "set_runtimeAnimatorController", 1), an, a1);
        [swapped removeObjectForKey:key]; orig = nil;
    }
    void *str = gIL2.string_new(kEmState[play ? e : 0]);
    if (!play) {
        if (!prison) { void *pa[3] = { gIL2.string_new("Idle"), &layer, &t0 }; Inv(AnimPlayStr(), an, pa); }
        return 1;
    }
    if (prison && !orig) {   // needs the prison map loaded once (it is kept loaded afterwards)
        void *ctl = FindByName("RuntimeAnimatorController", "Inmate_Controller"); if (!ctl) return 0;
        void *cur = Inv(AnimM("Animator", "get_runtimeAnimatorController", 0), an, NULL); if (!cur) return 0;
        void *a1[1] = { ctl }; Inv(AnimM("Animator", "set_runtimeAnimatorController", 1), an, a1);
        swapped[key] = [NSValue valueWithPointer:cur];
    }
    void *ha[1] = { str }, *la[1] = { &layer };
    void *hb = Inv(AnimM("Animator", "StringToHash", 1), NULL, ha), *info = Inv(AnimM("Animator", "GetCurrentAnimatorStateInfo", 1), an, la);
    int hash = 0, cur = 0; if (hb) SafeRead((char *)hb + 0x10, &hash, 4); if (info) SafeRead((char *)info + 0x10, &cur, 4);
    if (!(hb && info && cur == hash)) { void *pa[3] = { str, &layer, &t0 }; Inv(AnimPlayStr(), an, pa); }
    return 1;
}
static int EmoteApply(int e, BOOL play) { return EmoteApplyTo(MyPlayer(), e, play); }
'''
cut('static const char *kEmotes[] = {', 'static int EmoteApply(int e, BOOL play) { return EmoteApplyTo(MyPlayer(), e, play); }\n', NEW, include_b=True)
cut('// ---- Keep prison clips loaded after you leave the prison map', '// ---- Friends with this mod',
r'''// ---- Keep the prison's animator controller loaded after you leave the prison map (until the game restarts) ----
static void KeepClips(void) {
    static CFAbsoluteTime last; CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - last < 10) return; last = now;
    void *c = FindByName("RuntimeAnimatorController", "Inmate_Controller"); int keep = 32; void *a[1] = { &keep };   // DontUnloadUnusedAsset
    if (c) Inv(AnimM("Object", "set_hideFlags", 1), c, a);
}
''')
rep('if (now - last > 0.5) { last = now; if (gEmote >= 0) EmoteApply(gEmote, YES); WatchFriends(); }',
    'if (gEmote >= 0) EmoteApply(gEmote, YES);   // every 0.1 s so the game cannot pull you out of the emote\n    if (now - last > 0.5) { last = now; WatchFriends(); }')
open(src, "w", encoding="utf-8").write(s); print("Fixed", src)
