// ObjEditor v10 - in-game editor for Unity 5.3 IL2CPP, BCW 4.4.1 ("qwe.qwe.sdd") and 6.5.6 ("standard"), arm64. Offline single-player only.
// Open/close the menu by tapping the screen with THREE fingers at once.
// 4.4.1: every offset below was read from the 4.4.1 binary + global-metadata.dat (field offsets, method addresses). 4.4.1 has no il2cpp exports,
// so the player / GameController are found at runtime through the il2cpp class table, and strings are built by hand.
#import <UIKit/UIKit.h>
#import <mach-o/dyld.h>
#import <mach-o/loader.h>
#import <mach/mach.h>
#import <string.h>
#import <dlfcn.h>
#import <stdlib.h>

typedef struct { float x, y, z; } V3;
typedef struct { float x, y, z, w; } Q4;
typedef struct { float r, g, b, a; } Col;
typedef struct { V3 origin, dir; } Ray;
typedef struct { V3 point, normal; int faceID; float distance; float uv[2]; void *collider; } RaycastHit;

static intptr_t gSlide; static int gVer; // 656 = BCW 6.5.6 ("standard"), 441 = BCW 4.4.1 ("qwe.qwe.sdd")
static const struct mach_header_64 *gHdr;
static const char *kN[32] = {
    "UnityEngine.Camera::get_main", "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay",
    "UnityEngine.Camera::INTERNAL_get_backgroundColor", "UnityEngine.Camera::INTERNAL_set_backgroundColor",
    "UnityEngine.Camera::get_clearFlags", "UnityEngine.Camera::set_clearFlags",
    "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast", "UnityEngine.Physics::INTERNAL_CALL_OverlapSphere",
    "UnityEngine.Transform::INTERNAL_get_position", "UnityEngine.Transform::INTERNAL_set_position",
    "UnityEngine.Transform::INTERNAL_get_localScale", "UnityEngine.Transform::INTERNAL_set_localScale",
    "UnityEngine.Transform::INTERNAL_get_rotation", "UnityEngine.Transform::INTERNAL_set_rotation",
    "UnityEngine.Component::get_transform", "UnityEngine.Component::get_gameObject",
    "UnityEngine.Screen::get_width", "UnityEngine.Screen::get_height",
    "UnityEngine.BoxCollider::INTERNAL_get_size", "UnityEngine.BoxCollider::INTERNAL_set_size",
    "UnityEngine.BoxCollider::INTERNAL_get_center", "UnityEngine.BoxCollider::INTERNAL_set_center",
    "UnityEngine.Collider::set_enabled", "UnityEngine.Object::Destroy", "UnityEngine.Object::get_name",
    "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle", "UnityEngine.GameObject::SetActive",
    "UnityEngine.Time::set_timeScale", "UnityEngine.RenderSettings::set_fogDensity",
    "UnityEngine.RenderSettings::INTERNAL_get_fogColor", "UnityEngine.RenderSettings::INTERNAL_set_fogColor",
    "UnityEngine.RenderSettings::INTERNAL_set_ambientLight",
};
static const uintptr_t kA656[32] = {
    0x101828ccc, 0x101828c74, 0x101828750, 0x101828794, 0x101828a2c, 0x101828a54, 0x101663e2c, 0x101663b10,
    0x10182c0e4, 0x10182c12c, 0x10182c33c, 0x10182c37c, 0x10182c258, 0x10182c294, 0x10182abc0, 0x10182ac1c,
    0x10181f02c, 0x10181f048, 0x1016651c8, 0x101665208, 0x101665154, 0x101665194, 0x101664e68, 0x10182a768,
    0x10182a7d8, 0x10182a728, 0x10182b798, 0x10182ce50, 0x10181c374, 0x10181c304, 0x10181c338, 0x10181c440,
};
static const uintptr_t kA441[32] = {
    0x1010d7604, 0x1010d75ac, 0x1010d7110, 0x1010d7154, 0x1010d7364, 0x1010d738c, 0x100f4e654, 0x100f4e508,
    0x1010daa28, 0x1010daa70, 0x1010dac80, 0x1010dacc0, 0x1010dab9c, 0x1010dabd8, 0x1010d9770, 0x1010d97cc,
    0x1010cd938, 0x1010cd954, 0x100f4f6a4, 0x100f4f6e4, 0x100f4f630, 0x100f4f670, 0x100f4f378, 0x1010d9318,
    0x1010d9388, 0x1010d92d8, 0x1010da0c0, 0x1010db718, 0x1010cade4, 0x1010cad74, 0x1010cada8, 0x1010caeb0,
};
static void *IcallAddr(const char *n) {
    for (int i = 0; i < 32; i++) if (!strcmp(kN[i], n)) return (void *)((gVer == 441 ? kA441[i] : kA656[i]) + gSlide);
    return NULL;
}
#define ICALL(var, name) static void *var; if (!var) var = IcallAddr(name)

static void *MainCam(void) { ICALL(f, "UnityEngine.Camera::get_main"); return f ? ((void *(*)(void))f)() : NULL; }
static int ScreenW(void) { ICALL(f, "UnityEngine.Screen::get_width"); return f ? ((int (*)(void))f)() : 0; }
static int ScreenH(void) { ICALL(f, "UnityEngine.Screen::get_height"); return f ? ((int (*)(void))f)() : 0; }
static void *GetTransform(void *c) { ICALL(f, "UnityEngine.Component::get_transform"); return f ? ((void *(*)(void *))f)(c) : NULL; }
static void *GOOf(void *c) { ICALL(f, "UnityEngine.Component::get_gameObject"); return f ? ((void *(*)(void *))f)(c) : NULL; }

static V3 GetPos(void *t) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_position"); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
static void SetPos(void *t, V3 v) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_position"); if (f) ((void (*)(void *, V3 *))f)(t, &v); }
static V3 GetScale(void *t) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_localScale"); V3 v = {1,1,1}; if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
static void SetScale(void *t, V3 v) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_localScale"); if (f) ((void (*)(void *, V3 *))f)(t, &v); }
static Q4 GetRot(void *t) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_rotation"); Q4 q = {0,0,0,1}; if (f) ((void (*)(void *, Q4 *))f)(t, &q); return q; }
static void SetRot(void *t, Q4 q) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_rotation"); if (f) ((void (*)(void *, Q4 *))f)(t, &q); }
static Q4 QMul(Q4 a, Q4 b) {
    Q4 r = { a.w*b.x + a.x*b.w + a.y*b.z - a.z*b.y, a.w*b.y + a.y*b.w + a.z*b.x - a.x*b.z,
             a.w*b.z + a.z*b.w + a.x*b.y - a.y*b.x, a.w*b.w - a.x*b.x - a.y*b.y - a.z*b.z };
    return r;
}
static Q4 QAxis(int axis, float deg) {
    float h = deg * (float)M_PI / 360.f, s = sinf(h);
    Q4 q = { axis == 0 ? s : 0, axis == 1 ? s : 0, axis == 2 ? s : 0, cosf(h) };
    return q;
}

static BOOL SafeRead(const void *addr, void *buf, size_t n) {
    vm_size_t out = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)addr, n, (vm_address_t)buf, &out) == KERN_SUCCESS && out == n;
}
static void ClassName(void *obj, char *out) {
    out[0] = 0; void *k = NULL; const char *np = NULL; char b[16] = {0};
    if (!obj || !SafeRead(obj, &k, 8) || !k) return;
    if (!SafeRead((char *)k + 0x10, &np, 8) || !np) return;
    if (!SafeRead(np, b, 15)) return;
    strncpy(out, b, 15); out[15] = 0;
}
// is this Il2CppClass* called `n`?  (name pointer lives at klass+0x10)
static BOOL KIs(void *k, const char *n) {
    const char *np = NULL; char b[40] = {0};
    if (!k || (uintptr_t)k < 0x100000000ULL || !SafeRead((char *)k + 0x10, &np, 8) || !np || !SafeRead(np, b, 39)) return NO;
    b[39] = 0; return !strcmp(b, n);
}
// is this managed object an instance of class `n`?
static BOOL ObjIs(void *o, const char *n) { void *k = NULL; return o && SafeRead(o, &k, 8) && KIs(k, n); }
static BOOL IsBox(void *c) { char n[16]; ClassName(c, n); return !strcmp(n, "BoxCollider"); }
static V3 BoxGet(void *c, const char *nm) { void *f = IcallAddr(nm); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(c, &v); return v; }
static void BoxSet(void *c, const char *nm, V3 v) { void *f = IcallAddr(nm); if (f) ((void (*)(void *, V3 *))f)(c, &v); }
static NSString *NameOf(void *go) {
    ICALL(f, "UnityEngine.Object::get_name"); if (!f || !go) return @"?";
    void *s = ((void *(*)(void *))f)(go); int len = 0; unichar b[41];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len <= 0 || len > 40 || !SafeRead((char *)s + 0x14, b, len * 2)) return @"?";
    return [NSString stringWithCharacters:b length:len];
}
// managed string (UTF-16): length int @0x10, chars @0x14
static NSString *ReadMStr(void *s) {
    int len = 0; unichar b[64];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len < 0 || len > 63) return nil;
    if (len == 0) return @"";
    if (!SafeRead((char *)s + 0x14, b, len * 2)) return nil;
    return [NSString stringWithCharacters:b length:len];
}

// Enumerate live colliders with Physics.OverlapSphere (huge radius). Returns the count; *arr is the managed array.
static long long Overlap(V3 c, void **arr) {
    ICALL(f, "UnityEngine.Physics::INTERNAL_CALL_OverlapSphere"); *arr = NULL; if (!f) return 0;
    *arr = ((void *(*)(V3 *, float, int, int))f)(&c, 100000.f, -1, 2);
    long long len = 0;
    if (!*arr || !SafeRead((char *)*arr + 0x18, &len, 8) || len <= 0 || len > 4000) return 0;
    return len;
}
static void *ArrAt(void *arr, long long i) { void *p = NULL; return SafeRead((char *)arr + 0x20 + i * 8, &p, 8) ? p : NULL; }

// Hitbox groups: 0 = collidePointHead, 1 = collidePoint. Sizes are X,Y,Z.
static const float gDef[2][3] = { {0.55f, 0.5f, 0.55f}, {1.0f, 1.4f, 0.5f} };
static float gSz[2][3] = { {0.55f, 0.5f, 0.55f}, {1.0f, 1.4f, 0.5f} };
static BOOL gAuto = YES;
static void ApplyBoxes(int counts[2]) {
    counts[0] = counts[1] = 0; void *cam = MainCam(); if (!cam) return;
    void *arr; long long len = Overlap(GetPos(GetTransform(cam)), &arr);
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col || !IsBox(col)) continue;
        NSString *nm = NameOf(GOOf(col)).lowercaseString; int g = -1;
        if ([nm isEqualToString:@"collidepointhead"] || [nm isEqualToString:@"collidepointhead(clone)"]) g = 0;
        else if ([nm isEqualToString:@"collidepoint"] || [nm isEqualToString:@"collidepoint(clone)"]) g = 1;
        if (g < 0) continue;
        V3 sz = { gSz[g][0], gSz[g][1], gSz[g][2] };
        BoxSet(col, "UnityEngine.BoxCollider::INTERNAL_set_size", sz); counts[g]++;
    }
}

// ---- per-version layout (offsets from the binaries) ----
// pTC/pWM/pNick = offsets on PlayerBehavior (ThirdPersonController, WeaponManager, nick string).
// walk/trot/run/jump/jetAcc/jetpack = offsets on ThirdPersonController. hp..immortal = Mortal fields. wmSlots = WeaponManager.slots.
// ch/am/mch/mam = BaseWeapon _chargerAmmo/_ammo/maxChargerAmmo/maxAmmo.
static struct { int pTC, pWM, pNick, walk, trot, run, jump, jetAcc, jetpack, hp, maxhp, armor, maxarmor, immortal, wmSlots, ch, am, mch, mam, wDmg, wTbs, wSpread, wMin, wMax, wGrowth; } L;
typedef struct { int base, n, off[3]; BOOL on; float val, orig[3]; } FMod;
static FMod gMod[3];   // 0 = speed, 1 = jump height, 2 = jetpack speed
static BOOL gGod, gAmmo, gJet, gCash, gUnlock, gRapid, gNoSpread, gSuperSpread, gOneShot;
static NSString *gName;
static void InitLayout(void) {
    if (gVer == 441) {
        L.pTC = 320; L.pWM = 336; L.pNick = 416; L.walk = 168; L.trot = 172; L.run = 176; L.jump = 192; L.jetAcc = 96; L.jetpack = 112;
        L.hp = 100; L.maxhp = 112; L.armor = 116; L.maxarmor = 128; L.immortal = 140; L.wmSlots = 72; L.ch = 104; L.am = 108; L.mch = 112; L.mam = 116;
        L.wDmg = 148; L.wTbs = 196; L.wSpread = 172; L.wMin = 176; L.wMax = 180; L.wGrowth = 188;   // BaseWeapon (4.4.1 binary)
    } else {
        L.pTC = 544; L.pWM = 560; L.pNick = -1; L.walk = 172; L.trot = 176; L.run = 180; L.jump = 196; L.jetAcc = 104; L.jetpack = -1;
        L.hp = 124; L.maxhp = 136; L.armor = 140; L.maxarmor = 152; L.immortal = 168; L.wmSlots = 104; L.ch = 136; L.am = 140; L.mch = 144; L.mam = 148;
        L.wDmg = 188; L.wTbs = 248; L.wSpread = 212; L.wMin = 216; L.wMax = 224; L.wGrowth = 232;   // BaseWeapon (6.5.6 runtime field dump)
    }
    FMod s = { L.pTC, 3, { L.walk, L.trot, L.run }, NO, 1, { 0, 0, 0 } };
    FMod j = { L.pTC, 1, { L.jump, 0, 0 }, NO, 1, { 0, 0, 0 } };
    FMod a = { L.pTC, 1, { L.jetAcc, 0, 0 }, NO, 1, { 0, 0, 0 } };
    gMod[0] = s; gMod[1] = j; gMod[2] = a;
}
static void *G(uintptr_t a) { return (void *)(a + gSlide); }

// ---- 4.4.1 runtime discovery: il2cpp class table -> GameController -> your PlayerBehavior ----
// Class table candidates (index of the class in the table). Mode 0 = indexed by type definition, mode 1 = indexed by byval type.
static const int kIdx[2][5] = { { 1, 27, 2171, 4722, 4740 }, { 1, 64, 3602, 21821, 4682 } };  // Object, String, MonoBehaviour, GameController, PlayerBehavior
static void **gTT; static int gTTmode; static CFAbsoluteTime gTTlast;
static void FindTT(void) {
    if (gTT || gVer != 441 || !gHdr) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gTTlast < 2.0) return; gTTlast = now;
    uintptr_t ds = 0, dz = 0;
    const struct load_command *lc = (const struct load_command *)(gHdr + 1);
    for (uint32_t i = 0; i < gHdr->ncmds; i++) {
        if (lc->cmd == LC_SEGMENT_64) { const struct segment_command_64 *sg = (const struct segment_command_64 *)lc; if (!strcmp(sg->segname, "__DATA")) { ds = (uintptr_t)(sg->vmaddr + gSlide); dz = (uintptr_t)sg->vmsize; } }
        lc = (const struct load_command *)((const char *)lc + lc->cmdsize);
    }
    if (!ds) return;
    const uint64_t *q = (const uint64_t *)ds;
    for (size_t i = 0; i < dz / 8; i++) {
        uint64_t v = q[i];
        if (v < 0x100000000ULL || v > 0x1000000000ULL || (v & 7)) continue;
        for (int m = 0; m < 2; m++) {
            void *a = NULL, *b = NULL, *c = NULL;
            if (!SafeRead((void *)(v + 8 * kIdx[m][0]), &a, 8) || !a || !KIs(a, "Object")) continue;
            if (!SafeRead((void *)(v + 8 * kIdx[m][1]), &b, 8) || !b || !KIs(b, "String")) continue;
            if (!SafeRead((void *)(v + 8 * kIdx[m][2]), &c, 8) || !c || !KIs(c, "MonoBehaviour")) continue;
            gTT = (void **)v; gTTmode = m; return;
        }
    }
}
static void *KlassAt(int which) {   // which: 1 String, 3 GameController, 4 PlayerBehavior
    FindTT(); void *k = NULL;
    if (!gTT || !SafeRead((void *)((uintptr_t)gTT + 8 * kIdx[gTTmode][which]), &k, 8)) return NULL;
    return k;
}
static void *GameCtl(void) {
    void *k = KlassAt(3); if (!k) return NULL;
    for (int off = 0x60; off <= 0xD0; off += 8) {   // find static_fields: its first slot (GameController.thisScript) is an instance of this class
        void *sf = NULL, *obj = NULL, *ok = NULL;
        if (!SafeRead((char *)k + off, &sf, 8) || !sf || (uintptr_t)sf < 0x100000000ULL) continue;
        if (!SafeRead(sf, &obj, 8) || !obj) continue;
        if (!SafeRead(obj, &ok, 8) || ok != k) continue;
        return obj;
    }
    return NULL;
}
// your player: 6.5.6 = PlayerBehavior.get_MyPlayer (static); 4.4.1 = GameController.thisScript.playerScript (+104)
static void *MyPlayer(void) {
    if (!gSlide) return NULL;
    if (gVer == 656) { void *(*f)(void *) = (void *(*)(void *))G(0x1004cc1cc); return f(NULL); }
    if (gVer == 441) {
        void *gc = GameCtl(); if (!gc) return NULL;
        void *p = NULL; if (!SafeRead((char *)gc + 104, &p, 8) || !p || !ObjIs(p, "PlayerBehavior")) return NULL;
        return p;
    }
    return NULL;
}
// hand-built managed string (4.4.1 has no il2cpp_string_new): header + length + UTF-16, klass copied from the String class
static void *FakeStr(NSString *s) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSValue *v = cache[s]; if (v) return v.pointerValue;
    void *sk = KlassAt(1); NSUInteger n = s.length; if (!sk || n > 200) return NULL;
    unsigned char *m = (unsigned char *)calloc(1, 0x14 + (n + 1) * 2);
    *(void **)m = sk; *(int *)(m + 0x10) = (int)n; [s getCharacters:(unichar *)(m + 0x14) range:NSMakeRange(0, n)];
    cache[s] = [NSValue valueWithPointer:m]; return m;
}
// ---- game functions by address (4.4.1) ----
static void StorageSetInt(const char *key, int v) {      // Storager.setInt(string, int)
    if (gVer != 441) return; void *s = FakeStr([NSString stringWithUTF8String:key]); if (!s) return;
    ((void (*)(void *, int, void *))G(0x10005bc48))(s, v, NULL);
}
static void FullHealthAndArmor(void *p) { ((void (*)(void *, void *))G(0x100314174))(p, NULL); }   // Mortal.FullHealthAndArmor()
static void SaveFloatSet(void *o, float v) { ((void (*)(void *, float, void *))G(0x1000e96cc))(o, v, NULL); }   // SaveFloat.SetValue(float)

#define OFF_JBFUEL 48   // JetpackBehavior.fuel (SaveFloat)
#define K_CASH_VALUE 999999999

static float S2M(float s) { return 0.1f * powf(1000.f, s); }
static void *ModObj(int base) {
    void *p = MyPlayer(); if (!p) return NULL;
    void *c = NULL;
    return (SafeRead((char *)p + base, &c, 8) && c) ? c : NULL;
}
static BOOL FRead(FMod *f, float *out) {
    void *o = ModObj(f->base); if (!o) return NO;
    for (int i = 0; i < f->n; i++) if (!SafeRead((char *)o + f->off[i], &out[i], 4)) return NO;
    return YES;
}
static BOOL FApply(FMod *f, float mult) {
    void *o = ModObj(f->base); float t; if (!o) return NO;
    for (int i = 0; i < f->n; i++) {
        if (!SafeRead((char *)o + f->off[i], &t, 4)) return NO;
        *(float *)((char *)o + f->off[i]) = f->orig[i] * mult;
    }
    return YES;
}
static void SetImmortal(BOOL on) {
    void *p = MyPlayer(); if (!p) return;
    *(unsigned char *)((char *)p + L.immortal) = on ? 1 : 0;
}
static void GodTick(void) {
    void *p = MyPlayer(); if (!p) return;
    *(unsigned char *)((char *)p + L.immortal) = 1;
    int hp = 0, mh = 0, ar = 0, ma = 0;
    SafeRead((char *)p + L.hp, &hp, 4); SafeRead((char *)p + L.maxhp, &mh, 4); SafeRead((char *)p + L.armor, &ar, 4); SafeRead((char *)p + L.maxarmor, &ma, 4);
    if (gVer == 441) { if (hp < mh || ar < ma) FullHealthAndArmor(p); return; }   // the game's own setter keeps its anti-cheat copies in sync
    if (mh > 0 && mh < 1000000) *(int *)((char *)p + L.hp) = mh;
    if (ma > 0 && ma < 1000000) *(int *)((char *)p + L.armor) = ma;
}
// infinite jetpack (4.4.1): keep JetpackBehavior.fuel (a SaveFloat) high using the game's own SetValue
static void JetTick(void) {
    if (gVer != 441) return;
    void *p = MyPlayer(); if (!p) return;
    void *tc = NULL, *jb = NULL, *fuel = NULL;
    if (!SafeRead((char *)p + L.pTC, &tc, 8) || !tc || !SafeRead((char *)tc + L.jetpack, &jb, 8) || !jb || !ObjIs(jb, "JetpackBehavior")) return;
    if (!SafeRead((char *)jb + OFF_JBFUEL, &fuel, 8) || !fuel || !ObjIs(fuel, "SaveFloat")) return;
    SaveFloatSet(fuel, 1000.f);
}
// infinite currency (4.4.1): Storager keys keyKolCoins (cash) and keyMonetBCount (gold) + the keychain copy of cash
static void CashTick(void) {
    if (gVer != 441 || !KlassAt(1)) return;
    StorageSetInt("keyKolCoins", K_CASH_VALUE); StorageSetInt("keyKeychainKolCoins", K_CASH_VALUE); StorageSetInt("keyMonetBCount", K_CASH_VALUE);
}
// unlock all (experimental): sets the old keychain weapon flags and every weapon id in the game to 1
static const char *kUnlock[] = {
    "keyKeychainGun1", "keyKeychainGun2", "keyKeychainGun3", "keyKeychainGunBat", "keyKeychainGunSniper", "keyKeychainGunMinigun", "keyKeychainJetpack",
    "keyKeychainSpas12", "keyKeychainBrass", "keyKeychainRevolver", "keyKeychainKnife", "keyKeychainChainsaw", "keyKeychainGlock", "keyKeychainArmor",
    "SMG", "shotgun", "ak47", "SniperRifle", "molotov", "molotovPatrick", "Revolver", "Knife", "easterGrenade", "easterGrenade_v2", "Chainsaw", "glock18", "SPAS12", "Brass_knuckles", "Electroshock", "flamethrower", "thompson", "rpg", "ICS_190_GLM", "molotovStolichnaya", "Gun_grenade_Matroshka", "Snowball", "Petard", "FrostGrenade", "PatricksDrink", "Cloverball", "Brass_knuckles_up1", "Brass_knuckles_up2", "Club", "Police_Baton_up1", "GunKnife_up1", "GunElectroshock_up1", "GunChainSaw_up1", "Golf_Club", "Golf_Club_up1", "Golf_Club_up2", "AxeFire", "GunBat_up1", "GunBat_up2", "AxeGolden", "katana", "katana_up1", "AxeFire_up1", "Candy", "Lightsaber", "CloverBat", "eaglGold", "eaglGold_up1", "eagl_Glushak", "eaglGlushak_up1", "Revolver_Pritcel", "Revolver_Pritcel_up1", "Beretta", "Beretta_Dual", "KelTec_Dual", "KelTec_Dual_up1", "EagleGolg_Dual", "EagleGolg_Dual_up1", "Eagle_Dual", "KelTec", "Revolvers_Dual", "Revolvers_Dual_up1", "Glock_Dual", "Glock_Dual_up1", "Beretta_Dual_up1", "KelTec_up1", "Unica", "Unica_UP1", "Flaregun", "RailRevolver", "RailRevolver_up1", "RailRevolver_up2", "Blaster", "Blaster_up1", "GunAk47_up1", "GunAk47_up2", "SPAS12_up1", "m16", "GunM16_up1", "Thompson_up1", "obrez", "mp5", "Beretta_ARX_160", "GunARX160_up1", "M2_tactikal", "KelTec_KSG15", "KelTec_KSG15_up1", "SMG_Dual", "ak74_Gold", "ak74_Gold_UP1", "ak74_Gold_UP2", "P90", "Famas_UP0", "Famas_UP1", "Famas_UP2", "obrez_up1", "obrez_up2", "SMG_Dual_up1", "SMG_up1", "SMG_up2", "Vector", "Vector_UP1", "Vector_UP2", "GunRemington_up0", "GunRemington_up1", "GunRemington_up2", "GunMinigun_up1", "SniperRifle_up1", "SniperBarrett", "SniperBarrett_up1", "ICS_190_GLM_up1", "GunRpg_up1", "m249", "M249_up1", "M249_up2", "M202", "ICS_190_easter", "ICS_190_easter_up1", "ICS_190_easter_up2", "M_14", "M_14_up1", "M_14_up2", "ToxicFlame", "LMG_249", "SVD", "SniperBarrett_Up2", "M202_up1", "Railgun", "SniperRifle_up2", "GunMinigun_up2", "Railgun_up2", "Railgun_up1", "Christmaszooka", "GunCrossbow", "GunBowLove"
};
static void UnlockTick(void) {
    if (gVer != 441 || !KlassAt(1)) return;
    for (size_t i = 0; i < sizeof kUnlock / sizeof kUnlock[0]; i++) StorageSetInt(kUnlock[i], 1);
}

// ---- weapons / infinite ammo: fills EVERY weapon in EVERY slot (runs at 50 Hz from its own timer) ----
static int WeaponSlots(void **vals) {
    void *p = MyPlayer(), *wm = NULL, *dict = NULL, *v = NULL; int n = 0;
    if (!p || !SafeRead((char *)p + L.pWM, &wm, 8) || !wm || !SafeRead((char *)wm + L.wmSlots, &dict, 8) || !dict ||
        !SafeRead((char *)dict + 40, &v, 8) || !v || !SafeRead((char *)dict + 56, &n, 4) || n <= 0 || n > 16) return 0;
    *vals = v; return n;
}
static void AmmoFill(void *w) {
    int mc = 0, ma = 0, t = 0;
    if (SafeRead((char *)w + L.mch, &mc, 4) && mc > 0 && mc < 100000 && SafeRead((char *)w + L.ch, &t, 4)) *(int *)((char *)w + L.ch) = mc;
    if (SafeRead((char *)w + L.mam, &ma, 4) && ma > 0 && ma < 100000 && SafeRead((char *)w + L.am, &t, 4)) *(int *)((char *)w + L.am) = ma;
}
static void AmmoTick(void) {
    void *vals = NULL; int n = WeaponSlots(&vals);
    for (int i = 0; i < n; i++) {
        void *slot = ArrAt(vals, i), *w = NULL;
        if (slot && SafeRead((char *)slot + 40, &w, 8) && w) AmmoFill(w);
    }
}

// ---- weapon mods: rapid fire / no spread / super spread / one shot (every weapon in every slot) ----
// Originals are saved per weapon the first time a mod touches it and put back when the mod is switched off.
typedef struct { float o[6]; int applied; } WSave;   // o: damage, timeBetweenShots, spread, minSpread, maxSpread, spreadGrowth; applied: 1 dmg, 2 rate, 4 spread
static NSMutableDictionary *gWSave;
static void WRead(void *w, float *o) {
    int offs[6] = { L.wDmg, L.wTbs, L.wSpread, L.wMin, L.wMax, L.wGrowth };
    for (int i = 0; i < 6; i++) { o[i] = 0; SafeRead((char *)w + offs[i], &o[i], 4); }
}
static void WPut(void *w, int idx, float v) {
    int offs[6] = { L.wDmg, L.wTbs, L.wSpread, L.wMin, L.wMax, L.wGrowth }; float t;
    if (SafeRead((char *)w + offs[idx], &t, 4)) *(float *)((char *)w + offs[idx]) = v;
}
static void WeaponModsTick(void) {
    BOOL any = gRapid || gNoSpread || gSuperSpread || gOneShot;
    if (!gWSave) gWSave = [NSMutableDictionary dictionary];
    if (!any && !gWSave.count) return;
    void *vals = NULL; int n = WeaponSlots(&vals);
    for (int i = 0; i < n; i++) {
        void *slot = ArrAt(vals, i), *w = NULL;
        if (!slot || !SafeRead((char *)slot + 40, &w, 8) || !w) continue;
        NSValue *key = [NSValue valueWithPointer:w];
        NSMutableData *d = gWSave[key]; WSave *sv = d ? (WSave *)d.mutableBytes : NULL;
        if (!sv && any) { WSave z; memset(&z, 0, sizeof z); WRead(w, z.o); d = [NSMutableData dataWithBytes:&z length:sizeof z]; gWSave[key] = d; sv = (WSave *)d.mutableBytes; }
        if (!sv) continue;
        if (gOneShot) { WPut(w, 0, 99999999.f); sv->applied |= 1; }
        else if (sv->applied & 1) { WPut(w, 0, sv->o[0]); sv->applied &= ~1; }
        if (gRapid) { WPut(w, 1, MAX(sv->o[1] * 0.2f, 0.02f)); sv->applied |= 2; }
        else if (sv->applied & 2) { WPut(w, 1, sv->o[1]); sv->applied &= ~2; }
        if (gNoSpread || gSuperSpread) {
            float v = gNoSpread ? 0.f : 30.f;   // super spread: huge cone so bullets go in every direction
            WPut(w, 2, v); WPut(w, 3, v); WPut(w, 4, v); WPut(w, 5, 0.f); sv->applied |= 4;
        } else if (sv->applied & 4) { for (int k = 2; k < 6; k++) WPut(w, k, sv->o[k]); sv->applied &= ~4; }
        if (!any && !sv->applied) [gWSave removeObjectForKey:key];
    }
}
static void FastTick(void) { if (gAmmo) AmmoTick(); WeaponModsTick(); }

// ---- keyName (PlayerPrefs "keyName" = NSUserDefaults on iOS) ----
static void WriteKeyName(NSString *n) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:n forKey:@"keyName"]; [d setObject:n forKey:@"oe_name"]; [d synchronize];
}
// changes the name string on your live player. 4.4.1: PlayerBehavior.nick (+416). 6.5.6: PlayerBehavior.playerNickLableScript (+864) -> PlayerNick.nickname (+224).
// Returns nil on success.
static void *NewStr(NSString *n) {
    if (gVer == 656) {
        static void *(*snew)(const char *); static BOOL tried;
        if (!tried) { tried = YES; snew = (void *(*)(const char *))dlsym(RTLD_DEFAULT, "il2cpp_string_new"); }
        return snew ? snew(n.UTF8String) : NULL;
    }
    return FakeStr(n);
}
static NSString *SetNick(NSString *n) {
    void *p = MyPlayer(); if (!p) return @"no player yet";
    void *s = NewStr(n); if (!s) return @"string allocator not found yet";
    if (gVer == 441) { *(void **)((char *)p + L.pNick) = s; return nil; }
    void *pn = NULL;
    if (!SafeRead((char *)p + 864, &pn, 8) || !pn) return @"no name object yet";
    *(void **)((char *)pn + 224) = s; return nil;
}
// Runs ~10x per second so the game can't quietly put the values back (ammo has its own faster timer).
static void Enforce(void) {
    static int tick;
    for (int m = 0; m < 3; m++) if (gMod[m].on) FApply(&gMod[m], gMod[m].val);
    if (gGod) GodTick();
    if (gJet) JetTick();
    tick++;
    if (gCash && tick % 10 == 0) CashTick();
    if (gUnlock && tick % 200 == 0) UnlockTick();
    if (gName.length && tick % 10 == 0) {
        NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
        if (![[d stringForKey:@"keyName"] isEqualToString:gName]) { [d setObject:gName forKey:@"keyName"]; }
        void *p = MyPlayer(), *s = NULL, *pn = NULL;
        if (p && gVer == 441 && SafeRead((char *)p + L.pNick, &s, 8)) { NSString *cur = ReadMStr(s); if (!cur || ![cur isEqualToString:gName]) SetNick(gName); }
        else if (p && gVer == 656 && SafeRead((char *)p + 864, &pn, 8) && pn && SafeRead((char *)pn + 224, &s, 8)) { NSString *cur = ReadMStr(s); if (!cur || ![cur isEqualToString:gName]) SetNick(gName); }
    }
}

// ---- Sky presets: the game's own sky textures (average color of each, read from the game files) ----
// Camera background + fog color are set together. Index 0 in the menu = the game's own sky and fog (restore).
static const struct { const char *n; Col c; } kSky[5] = {
    { "Day  (skybox)",              { 0.380f, 0.776f, 0.945f, 1 } },
    { "Morning  (skybox_morning)",  { 0.498f, 0.580f, 0.631f, 1 } },
    { "Route 66  (skybox_route66)", { 0.616f, 0.475f, 0.471f, 1 } },
    { "Night  (sky_night_up)",      { 0.098f, 0.176f, 0.345f, 1 } },
    { "Night horizon  (sky_night_down)", { 0.145f, 0.235f, 0.439f, 1 } },
};
static BOOL gSkySaved; static int gOrigClear; static Col gOrigBg, gOrigFog;
static void SkySave(void) {
    if (gSkySaved) return; void *cam = MainCam(); if (!cam) return;
    ICALL(gcf, "UnityEngine.Camera::get_clearFlags"); ICALL(gbg, "UnityEngine.Camera::INTERNAL_get_backgroundColor"); ICALL(gfog, "UnityEngine.RenderSettings::INTERNAL_get_fogColor");
    if (gcf) gOrigClear = ((int (*)(void *))gcf)(cam);
    if (gbg) ((void (*)(void *, Col *))gbg)(cam, &gOrigBg);
    if (gfog) ((void (*)(Col *))gfog)(&gOrigFog);
    gSkySaved = YES;
}
static void SkySet(int clear, Col bg, Col fog) {
    void *cam = MainCam(); if (!cam) return;
    ICALL(scf, "UnityEngine.Camera::set_clearFlags"); ICALL(sbg, "UnityEngine.Camera::INTERNAL_set_backgroundColor"); ICALL(sfog, "UnityEngine.RenderSettings::INTERNAL_set_fogColor");
    if (scf) ((void (*)(void *, int))scf)(cam, clear);
    if (sbg) ((void (*)(void *, Col *))sbg)(cam, &bg);
    if (sfog) ((void (*)(Col *))sfog)(&fog);
}

static void *gCollider; static BOOL gColOn = YES;
static NSMutableArray *gUndo, *gHidden;
typedef struct { void *t; V3 p, s; Q4 r; } Snap;
static void Push(void *t) {
    if (!gUndo) gUndo = [NSMutableArray array];
    Snap s = { t, GetPos(t), GetScale(t), GetRot(t) };
    [gUndo addObject:[NSData dataWithBytes:&s length:sizeof s]];
    if (gUndo.count > 40) [gUndo removeObjectAtIndex:0];
}

// Raycast against ALL layers (invisible barriers) and include trigger colliders.
static BOOL Pick(CGPoint p, void **outT) {
    void *cam = MainCam(); if (!cam) return NO;
    ICALL(s2r, "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay");
    ICALL(rc, "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast");
    if (!s2r || !rc) return NO;
    float sx = (float)ScreenW() / UIScreen.mainScreen.bounds.size.width;
    float sy = (float)ScreenH() / UIScreen.mainScreen.bounds.size.height;
    V3 sp = { p.x * sx, ScreenH() - p.y * sy, 0 };
    Ray ray; RaycastHit hit; memset(&hit, 0, sizeof hit);
    ((void (*)(void *, V3 *, Ray *))s2r)(cam, &sp, &ray);
    BOOL ok = ((BOOL (*)(V3 *, V3 *, RaycastHit *, float, int, int))rc)(&ray.origin, &ray.dir, &hit, 1000.f, -1, 2);
    if (!ok || !hit.collider) return NO;
    gCollider = hit.collider; gColOn = YES;
    *outT = GetTransform(hit.collider);
    return *outT != NULL;
}

// ---------------- UI ----------------
static UIColor *RGB(int h) { return [UIColor colorWithRed:((h >> 16) & 255) / 255.0 green:((h >> 8) & 255) / 255.0 blue:(h & 255) / 255.0 alpha:1]; }
static BOOL gDark;
static UIColor *cBg(void) { return gDark ? RGB(0x101312) : RGB(0xDADDE7); }
static UIColor *cSide(void) { return gDark ? RGB(0x181B1A) : RGB(0xE7E9F1); }
static UIColor *cBox(void) { return gDark ? RGB(0x1F2024) : RGB(0xF8F9FE); }
static UIColor *cTxt(void) { return gDark ? RGB(0x8A8F9C) : RGB(0x8C91A4); }
static UIColor *cSel(void) { return gDark ? RGB(0x25262B) : RGB(0xFAFBFF); }
static UIColor *cThumb(void) { return gDark ? RGB(0x3A3C45) : RGB(0xD0D0D3); }
static UIImage *ThumbImg(void) {
    static UIImage *im;
    if (!im) {
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(12, 24), NO, 0); [RGB(0x3A3C45) setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 12, 24) cornerRadius:6] fill];
        im = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
    }
    return im;
}

@interface OEBtn : UIButton
@property (nonatomic, copy) void (^act)(void);
@property (nonatomic, strong) UIView *box;
@property (nonatomic, strong) UILabel *mark;
@end
@implementation OEBtn - (void)fire { if (self.act) self.act(); } @end

// slider row: [reset square][slider with dark pill][typed number box]. logm = log scale (for 0.1x-100x multipliers).
@interface OESldRow : UIView <UITextFieldDelegate>
@property (nonatomic, strong) UISlider *s; @property (nonatomic, strong) UITextField *tf; @property (nonatomic, strong) OEBtn *rs;
@property (nonatomic) float def, tmax, lo, hi, cur; @property (nonatomic) BOOL logm; @property (nonatomic, copy) void (^act)(float);
- (void)setV:(float)v fire:(BOOL)f;
@end
@implementation OESldRow
- (float)valOf:(float)pos { return self.logm ? self.lo * powf(self.hi / self.lo, pos) : pos; }
- (float)posOf:(float)v { v = MIN(MAX(v, self.lo), self.hi); return self.logm ? logf(v / self.lo) / logf(self.hi / self.lo) : v; }
- (instancetype)initWithFrame:(CGRect)f min:(float)mn max:(float)mx def:(float)d tmax:(float)tm log:(BOOL)lg act:(void (^)(float))a {
    if (!(self = [super initWithFrame:f])) return nil;
    self.def = d; self.tmax = tm; self.act = a; self.lo = mn; self.hi = mx; self.logm = lg; self.layer.cornerRadius = 8;
    CGFloat w = f.size.width, h = f.size.height;
    self.rs = [OEBtn buttonWithType:UIButtonTypeCustom]; self.rs.frame = CGRectMake(4, 4, h - 8, h - 8); self.rs.layer.cornerRadius = 6;
    [self.rs setTitle:@"\u21BA" forState:UIControlStateNormal]; self.rs.titleLabel.font = [UIFont systemFontOfSize:12];
    __unsafe_unretained OESldRow *me = self; self.rs.act = ^{ [me setV:me.def fire:YES]; };
    [self.rs addTarget:self.rs action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    self.s = [[UISlider alloc] initWithFrame:CGRectMake(h + 2, 0, w - h - 66, h)];
    self.s.minimumValue = lg ? 0 : mn; self.s.maximumValue = lg ? 1 : mx;
    self.s.minimumTrackTintColor = UIColor.clearColor; self.s.maximumTrackTintColor = UIColor.clearColor;
    [self.s setThumbImage:ThumbImg() forState:UIControlStateNormal];
    [self.s addTarget:self action:@selector(moved) forControlEvents:UIControlEventValueChanged];
    self.tf = [[UITextField alloc] initWithFrame:CGRectMake(w - 62, 0, 58, h)];
    self.tf.textAlignment = NSTextAlignmentCenter; self.tf.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    self.tf.keyboardType = UIKeyboardTypeNumbersAndPunctuation; self.tf.returnKeyType = UIReturnKeyDone; self.tf.delegate = self;
    [self addSubview:self.rs]; [self addSubview:self.s]; [self addSubview:self.tf];
    [self setV:d fire:NO];
    return self;
}
- (void)moved { float v = [self valOf:self.s.value]; self.cur = v; self.tf.text = [NSString stringWithFormat:@"%.3g", v]; if (self.act) self.act(v); }
- (void)setV:(float)v fire:(BOOL)f {
    self.cur = v; self.s.value = [self posOf:v]; self.tf.text = [NSString stringWithFormat:@"%.3g", v];
    if (f && self.act) self.act(v);
}
- (BOOL)textFieldShouldReturn:(UITextField *)t {
    float v = [t.text floatValue]; v = MIN(MAX(v, self.lo), self.tmax);
    [t resignFirstResponder]; [self setV:v fire:YES]; return YES;
}
@end

@interface OEPickLayer : UIView @end
@interface OEPanel : UIView <UIScrollViewDelegate, UITextFieldDelegate> {
    void *_sel; float _step; int _page; CGFloat _cy[5], _cw;
    NSMutableArray *_scrolls, *_tracks, *_thumbs, *_tabs, *_boxes, *_texts, *_checks, *_sliders, *_stepBtns, *_colRows, *_hRows, *_hTf, *_typed, *_mRows, *_skyChecks;
    UIView *_side, *_title; UILabel *_ttl, *_hud, *_editInfo; UITextField *_nameTf; OEBtn *_noSpreadB, *_superB; CADisplayLink *_dl; int _frames; CFTimeInterval _last;
}
+ (instancetype)shared;
- (void)selectTransform:(void *)t;
@end

@implementation OEPickLayer
- (void)touchesEnded:(NSSet *)t withEvent:(UIEvent *)e {
    void *tr = NULL;
    if (Pick([t.anyObject locationInView:self], &tr)) [[OEPanel shared] selectTransform:tr];
    [self removeFromSuperview];
}
@end

@implementation OEPanel
+ (instancetype)shared {
    static OEPanel *m; static dispatch_once_t o;
    dispatch_once(&o, ^{
        CGRect b = UIApplication.sharedApplication.windows.firstObject.bounds;
        CGFloat W = MAX(b.size.width, b.size.height), H = MIN(b.size.width, b.size.height);
        CGFloat pw = MIN(W * 0.66, 640), ph = H * 0.92;
        m = [[OEPanel alloc] initWithFrame:CGRectMake((W - pw) / 2, (H - ph) / 2, pw, ph)];
    });
    return m;
}
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    _step = 0.5f; _scrolls = [NSMutableArray array]; _tracks = [NSMutableArray array]; _thumbs = [NSMutableArray array]; _tabs = [NSMutableArray array];
    _boxes = [NSMutableArray array]; _texts = [NSMutableArray array]; _checks = [NSMutableArray array]; _sliders = [NSMutableArray array];
    _stepBtns = [NSMutableArray array]; _colRows = [NSMutableArray array]; _hRows = [NSMutableArray array]; _hTf = [NSMutableArray array];
    _typed = [NSMutableArray array]; _mRows = [NSMutableArray array]; _skyChecks = [NSMutableArray array];
    self.layer.cornerRadius = 12; self.clipsToBounds = YES;
    CGFloat W = f.size.width, H = f.size.height, th = 26, sw = MIN(54, MAX(42, W * 0.1));
    // title bar (also shows status text)
    _title = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, th)]; _title.backgroundColor = RGB(0x2B4A8B); [self addSubview:_title];
    _ttl = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, W - 50, th)]; _ttl.text = @"ObjEditor  -  three-finger tap closes this menu";
    _ttl.textColor = UIColor.whiteColor; _ttl.font = [UIFont boldSystemFontOfSize:10]; [_title addSubview:_ttl];
    UIButton *x = [UIButton buttonWithType:UIButtonTypeSystem]; x.frame = CGRectMake(W - 34, 0, 34, th);
    [x setTitle:@"\u00D7" forState:UIControlStateNormal]; [x setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [x addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside]; [_title addSubview:x];
    [_title addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    // sidebar with five icon tabs (General is the top one)
    _side = [[UIView alloc] initWithFrame:CGRectMake(8, th + 8, sw, H - th - 16)]; _side.layer.cornerRadius = 12; [self addSubview:_side];
    NSArray *sym = @[@"person.fill", @"lock.fill", @"car.fill", @"tray.full.fill", @"gear"]; NSArray *fb = @[@"G", @"E", @"H", @"W", @"*"];
    __unsafe_unretained OEPanel *me = self;
    CGFloat tb = sw - 10;
    for (int i = 0; i < 5; i++) {
        OEBtn *t = [OEBtn buttonWithType:UIButtonTypeSystem]; t.frame = CGRectMake(5, 8 + i * (tb + 10), tb, tb); t.layer.cornerRadius = 10;
        UIImage *im = [[UIImage systemImageNamed:sym[i]] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        if (im) [t setImage:im forState:UIControlStateNormal]; else [t setTitle:fb[i] forState:UIControlStateNormal];
        t.act = ^{ [me showPage:i]; }; [t addTarget:t action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [_side addSubview:t]; [_tabs addObject:t];
    }
    // content scroll views + custom scrollbars
    CGFloat x0 = 8 + sw + 10, y0 = th + 8, cw = W - x0 - 8, ch = H - th - 16;
    _cw = cw - 24;
    for (int i = 0; i < 5; i++) {
        UIScrollView *sv = [[UIScrollView alloc] initWithFrame:CGRectMake(x0, y0, cw - 20, ch)];
        sv.showsVerticalScrollIndicator = NO; sv.delegate = self; sv.alwaysBounceVertical = YES; [self addSubview:sv]; [_scrolls addObject:sv];
        UIView *tr = [[UIView alloc] initWithFrame:CGRectMake(x0 + cw - 16, y0, 16, ch)]; tr.layer.cornerRadius = 8; [self addSubview:tr]; [_tracks addObject:tr];
        UIView *tm = [[UIView alloc] initWithFrame:CGRectMake(2, 2, 12, 40)]; tm.layer.cornerRadius = 6; [tr addSubview:tm]; [_thumbs addObject:tm];
        _cy[i] = 4;
    }
    NSArray *ax = @[@"X", @"Y", @"Z"];
    // ===== Page 0: General (name first, then mods) =====
    [self nameRowPg:0];
    [self note:@"Mods are for OFFLINE single-player missions and need a running mission (the player must exist). Speed/jump/jetpack speed are multipliers - slide or type a number. Jetpack fuel, currency and unlock are 4.4.1 only." pg:0];
    [_mRows addObject:[self slider:@"Player speed (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:0 value:v]; }]];
    [self action:@"Reset speed" pg:0 act:^{ [me resetMod:0]; }];
    [_mRows addObject:[self slider:@"Player jump height (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:1 value:v]; }]];
    [self action:@"Reset jump" pg:0 act:^{ [me resetMod:1]; }];
    [self check:@"God mode (immortal + full health/armor)" pg:0 on:NO act:^(BOOL on) { [me setGod:on]; }];
    [self check:@"Infinite ammo (every weapon stays full)" pg:0 on:NO act:^(BOOL on) { [me setAmmo:on]; }];
    [self check:@"Rapid fire (fast bullet shooting)" pg:0 on:NO act:^(BOOL on) { [me setRapid:on]; }];
    _noSpreadB = [self check:@"No spread (bullets straight, reticle still)" pg:0 on:NO act:^(BOOL on) { [me setNoSpread:on]; }];
    _superB = [self check:@"Super spread (bullets go every direction)" pg:0 on:NO act:^(BOOL on) { [me setSuperSpread:on]; }];
    [self check:@"One shot (99999999 damage on every weapon)" pg:0 on:NO act:^(BOOL on) { [me setOneShot:on]; }];
    [self check:@"Infinite jetpack (fuel never runs out)" pg:0 on:NO act:^(BOOL on) { [me setJet:on]; }];
    [_mRows addObject:[self slider:@"Jetpack speed (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:2 value:v]; }]];
    [self action:@"Reset jetpack speed" pg:0 act:^{ [me resetMod:2]; }];
    [self check:@"Infinite currency (cash + gold)" pg:0 on:NO act:^(BOOL on) { [me setCash:on]; }];
    [self check:@"Unlock all weapons (experimental)" pg:0 on:NO act:^(BOOL on) { [me setUnlock:on]; }];
    [self slider:@"Time Scale" pg:0 min:0.05f max:3.f def:1.f tmax:10.f act:^(float v) { ICALL(f, "UnityEngine.Time::set_timeScale"); if (f) ((void (*)(float))f)(v); }];
    [self slider:@"Fog Density" pg:0 min:0.f max:0.1f def:0.f tmax:1.f act:^(float v) { ICALL(f, "UnityEngine.RenderSettings::set_fogDensity"); if (f) ((void (*)(float))f)(v); }];
    [self slider:@"Ambient Light" pg:0 min:0.f max:2.f def:1.f tmax:4.f act:^(float v) {
        ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); Col c = {v, v, v, 1}; if (f) ((void (*)(Col *))f)(&c); }];
    [self check:@"FPS / position overlay" pg:0 on:NO act:^(BOOL on) { [me setHud:on]; }];
    [self check:@"Auto-sync hitboxes" pg:0 on:YES act:^(BOOL on) { gAuto = on; }];
    for (int i = 0; i < 3; i++)
        [self stepper:[@"Free camera " stringByAppendingString:ax[i]] pg:0 minus:^{ [me cam:i d:-1]; } plus:^{ [me cam:i d:1]; }];
    // ===== Page 1: Object editor - original button grid, new design =====
    {
        UIScrollView *sv = _scrolls[1];
        _editInfo = [[UILabel alloc] initWithFrame:CGRectMake(4, _cy[1], _cw - 4, 32)]; _editInfo.numberOfLines = 2;
        _editInfo.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium]; _editInfo.text = @"Nothing selected. Tap Select, then tap an object (invisible barriers too).";
        [sv addSubview:_editInfo]; [_texts addObject:_editInfo]; _cy[1] += 38; sv.contentSize = CGSizeMake(_cw, _cy[1] + 8);
    }
    [self gbtn:@"Select" pg:1 col:0 span:2 act:^{ [me startPick]; }];
    [self gbtn:@"Undo" pg:1 col:2 span:1 act:^{ [me undo]; }];
    [self gbtn:@"Duplicate" pg:1 col:3 span:1 act:^{ [me dup]; }]; [self endRow:1];
    [self gbtn:@"X-" pg:1 col:0 span:1 act:^{ [me move:0 d:-1]; }]; [self gbtn:@"X+" pg:1 col:1 span:1 act:^{ [me move:0 d:1]; }];
    [self gbtn:@"Y-" pg:1 col:2 span:1 act:^{ [me move:1 d:-1]; }]; [self gbtn:@"Y+" pg:1 col:3 span:1 act:^{ [me move:1 d:1]; }]; [self endRow:1];
    [self gbtn:@"Z-" pg:1 col:0 span:1 act:^{ [me move:2 d:-1]; }]; [self gbtn:@"Z+" pg:1 col:1 span:1 act:^{ [me move:2 d:1]; }];
    [self gbtn:@"Size -" pg:1 col:2 span:1 act:^{ [me scale:0.9f]; }]; [self gbtn:@"Size +" pg:1 col:3 span:1 act:^{ [me scale:1.1f]; }]; [self endRow:1];
    [self gbtn:@"Rot X-" pg:1 col:0 span:1 act:^{ [me rot:0 d:-1]; }]; [self gbtn:@"Rot X+" pg:1 col:1 span:1 act:^{ [me rot:0 d:1]; }];
    [self gbtn:@"Rot Y-" pg:1 col:2 span:1 act:^{ [me rot:1 d:-1]; }]; [self gbtn:@"Rot Y+" pg:1 col:3 span:1 act:^{ [me rot:1 d:1]; }]; [self endRow:1];
    [self gbtn:@"Rot Z-" pg:1 col:0 span:1 act:^{ [me rot:2 d:-1]; }]; [self gbtn:@"Rot Z+" pg:1 col:1 span:1 act:^{ [me rot:2 d:1]; }];
    [self gbtn:@"Step x2" pg:1 col:2 span:1 act:^{ [me setStep:me->_step * 2]; }]; [self gbtn:@"Step /2" pg:1 col:3 span:1 act:^{ [me setStep:me->_step / 2]; }]; [self endRow:1];
    [self gbtn:@"Hide" pg:1 col:0 span:1 act:^{ [me hide]; }]; [self gbtn:@"Unhide" pg:1 col:1 span:1 act:^{ [me unhide]; }];
    [self gbtn:@"Delete" pg:1 col:2 span:1 act:^{ [me del]; }];
    [self gbtn:@"Col on/off" pg:1 col:3 span:1 act:^{
        ICALL(f, "UnityEngine.Collider::set_enabled");
        if (f && gCollider) { gColOn = !gColOn; ((void (*)(void *, BOOL))f)(gCollider, gColOn);
            [me setInfo:(gColOn ? @"Collider ON (collides again)" : @"Collider OFF (you can walk through it)")]; }
        else [me setInfo:@"Select an object first"];
    }]; [self endRow:1];
    [self gbtn:@"Tp to enemy" pg:1 col:0 span:2 act:^{ [me tpEnemy]; }];
    [self gbtn:@"Tp to selected" pg:1 col:2 span:2 act:^{ [me tpSel]; }]; [self endRow:1];
    // ===== Page 2: Hitbox (sliders with number boxes + a row of X / Y / Z text boxes) + picked box collider =====
    for (int g = 0; g < 2; g++) {
        NSMutableArray *rows = [NSMutableArray array];
        for (int i = 0; i < 3; i++) {
            NSString *nm = [NSString stringWithFormat:@"%@ hitbox %@", g ? @"Body" : @"Head", ax[i]];
            OESldRow *r = [self slider:nm pg:2 min:0.1f max:55.f def:gDef[g][i] tmax:200.f act:^(float v) { gSz[g][i] = v; [me applyGroup:g]; }];
            [rows addObject:r];
        }
        [_hRows addObject:rows];
        [self typedRow:g pg:2];
        [self action:[NSString stringWithFormat:@"Apply typed %@ values", g ? @"body" : @"head"] pg:2 act:^{ [me commitTyped:g]; }];
        [self action:(g ? @"Reset body hitbox" : @"Reset head hitbox") pg:2 act:^{ [me resetGroup:g]; }];
    }
    [self action:@"Load picked box collider values (pick one on the Edit tab)" pg:2 act:^{ [me loadCol]; }];
    NSArray *cn = @[@"Box Size X", @"Box Size Y", @"Box Size Z", @"Box Center X", @"Box Center Y", @"Box Center Z"];
    for (int i = 0; i < 6; i++) {
        OESldRow *r = [self slider:cn[i] pg:2 min:(i < 3 ? 0.05f : -10.f) max:(i < 3 ? 20.f : 10.f) def:(i < 3 ? 1.f : 0.f) tmax:100.f act:^(float v) { [me colChanged]; }];
        [_colRows addObject:r];
    }
    // ===== Page 3: World (the game's own skies + slots) =====
    {
        OEBtn *b0 = [self check:@"Default sky + fog (the game's own)" pg:3 on:YES act:^(BOOL on) {
            for (int j = 1; j < 6; j++) { OEBtn *o = me->_skyChecks[j]; o.selected = NO; [me styleCheck:o]; }
            OEBtn *d = me->_skyChecks[0]; d.selected = YES; [me styleCheck:d]; [me skyReset]; }];
        [_skyChecks addObject:b0];
    }
    for (int i = 0; i < 5; i++) {
        OEBtn *b = [self check:[NSString stringWithFormat:@"%s + matching fog", kSky[i].n] pg:3 on:NO act:^(BOOL on) {
            for (int j = 0; j < 6; j++) if (j != i + 1) { OEBtn *o = me->_skyChecks[j]; o.selected = NO; [me styleCheck:o]; }
            if (on) [me sky:i]; else { OEBtn *d = me->_skyChecks[0]; d.selected = YES; [me styleCheck:d]; [me skyReset]; } }];
        [_skyChecks addObject:b];
    }
    for (int i = 0; i < 4; i++) [self action:[NSString stringWithFormat:@"Save slot %d (selected object)", i + 1] pg:3 act:^{ [me saveSlot:i]; }];
    for (int i = 0; i < 4; i++) [self action:[NSString stringWithFormat:@"Load slot %d (onto selected)", i + 1] pg:3 act:^{ [me loadSlot:i]; }];
    // ===== Page 4: Settings =====
    [self check:@"Dark theme" pg:4 on:NO act:^(BOOL on) { gDark = on; [me applyTheme]; }];
    [self action:@"Close menu" pg:4 act:^{ [me closeMenu]; }];
    if (gName.length) _nameTf.text = gName;
    [self applyTheme]; [self showPage:0];
    return self;
}
// ---- row builders ----
- (OEBtn *)rowWithTitle:(NSString *)t pg:(int)pg on:(BOOL)on {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(0, y, _cw, 34);
    b.box = [[UIView alloc] initWithFrame:CGRectMake(3, 3, 28, 28)]; b.box.layer.cornerRadius = 8; b.box.userInteractionEnabled = NO;
    b.mark = [[UILabel alloc] initWithFrame:b.box.bounds]; b.mark.text = @"\u2713"; b.mark.textAlignment = NSTextAlignmentCenter;
    b.mark.textColor = UIColor.whiteColor; b.mark.font = [UIFont boldSystemFontOfSize:14]; [b.box addSubview:b.mark];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(42, 0, _cw - 44, 34)]; l.text = t;
    l.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; l.userInteractionEnabled = NO; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.7;
    [b addSubview:b.box]; [b addSubview:l]; b.selected = on;
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:b]; [_checks addObject:b]; [_texts addObject:l];
    _cy[pg] = y + 38; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return b;
}
- (OEBtn *)check:(NSString *)t pg:(int)pg on:(BOOL)on act:(void (^)(BOOL))a {
    OEBtn *b = [self rowWithTitle:t pg:pg on:on];
    __unsafe_unretained OEBtn *wb = b; __unsafe_unretained OEPanel *me = self;
    b.act = ^{ wb.selected = !wb.selected; [me styleCheck:wb]; if (a) a(wb.selected); };
    return b;
}
- (OEBtn *)action:(NSString *)t pg:(int)pg act:(void (^)(void))a {
    OEBtn *b = [self rowWithTitle:t pg:pg on:NO];
    __unsafe_unretained OEBtn *wb = b; __unsafe_unretained OEPanel *me = self;
    b.act = ^{ wb.selected = YES; [me styleCheck:wb]; if (a) a();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.18 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ wb.selected = NO; [me styleCheck:wb]; }); };
    return b;
}
// 4-column button grid (the original object editor layout)
- (OEBtn *)gbtn:(NSString *)t pg:(int)pg col:(int)c span:(int)sp act:(void (^)(void))a {
    UIScrollView *sv = _scrolls[pg]; CGFloat gap = 6, w = (_cw - 3 * gap) / 4.0;
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(c * (w + gap), _cy[pg], w * sp + gap * (sp - 1), 34); b.layer.cornerRadius = 8;
    [b setTitle:t forState:UIControlStateNormal]; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium]; b.act = a;
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:b]; [_boxes addObject:b]; [_stepBtns addObject:b];
    return b;
}
- (void)endRow:(int)pg { UIScrollView *sv = _scrolls[pg]; _cy[pg] += 40; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8); }
- (void)note:(NSString *)t pg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 40)]; l.text = t; l.numberOfLines = 3;
    l.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium]; [sv addSubview:l]; [_texts addObject:l];
    _cy[pg] = y + 44; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (OESldRow *)slider:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm act:(void (^)(float))a {
    return [self slider:t pg:pg min:mn max:mx def:d tmax:tm log:NO act:a];
}
- (OESldRow *)slider:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm log:(BOOL)lg act:(void (^)(float))a {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = t;
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv addSubview:l]; [_texts addObject:l];
    OESldRow *r = [[OESldRow alloc] initWithFrame:CGRectMake(0, y + 18, _cw, 30) min:mn max:mx def:d tmax:tm log:lg act:a];
    [sv addSubview:r]; [_sliders addObject:r];
    _cy[pg] = y + 54; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return r;
}
// keyName row: text field + Set button (top of the General tab)
- (void)nameRowPg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = @"Force set keyName (saved, and re-applied every second)";
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv addSubview:l]; [_texts addObject:l];
    UITextField *tf = [[UITextField alloc] initWithFrame:CGRectMake(0, y + 18, _cw - 96, 30)];
    tf.layer.cornerRadius = 8; tf.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium]; tf.placeholder = @"type a name";
    tf.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 1)]; tf.leftViewMode = UITextFieldViewModeAlways;
    tf.returnKeyType = UIReturnKeyDone; tf.autocorrectionType = UITextAutocorrectionTypeNo; tf.autocapitalizationType = UITextAutocapitalizationTypeNone;
    tf.delegate = self; tf.tag = 200; [sv addSubview:tf]; [_typed addObject:tf]; _nameTf = tf;
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(_cw - 90, y + 18, 90, 30); b.layer.cornerRadius = 8;
    [b setTitle:@"Set name" forState:UIControlStateNormal]; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    __unsafe_unretained OEPanel *me = self; b.act = ^{ [me nameApply]; };
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:b]; [_boxes addObject:b]; [_stepBtns addObject:b];
    _cy[pg] = y + 54; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (void)typedRow:(int)g pg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg], fw = (_cw - 8) / 3.0;
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)];
    l.text = [NSString stringWithFormat:@"%@ hitbox - type X / Y / Z, then press Done or Apply", g ? @"Body" : @"Head"];
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv addSubview:l]; [_texts addObject:l];
    NSMutableArray *tfs = [NSMutableArray array]; NSArray *ax = @[@"X", @"Y", @"Z"];
    for (int i = 0; i < 3; i++) {
        UITextField *tf = [[UITextField alloc] initWithFrame:CGRectMake(i * (fw + 4), y + 18, fw, 30)];
        tf.layer.cornerRadius = 8; tf.textAlignment = NSTextAlignmentCenter; tf.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
        tf.placeholder = ax[i]; tf.keyboardType = UIKeyboardTypeNumbersAndPunctuation; tf.returnKeyType = UIReturnKeyDone;
        tf.delegate = self; tf.tag = 100 + g; tf.text = [NSString stringWithFormat:@"%.3g", gSz[g][i]];
        [sv addSubview:tf]; [tfs addObject:tf]; [_typed addObject:tf];
    }
    [_hTf addObject:tfs];
    _cy[pg] = y + 54; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (void)stepper:(NSString *)t pg:(int)pg minus:(void (^)(void))m plus:(void (^)(void))p {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 90, 34)]; l.text = t;
    l.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; [sv addSubview:l]; [_texts addObject:l];
    NSArray *tt = @[@"\u2212", @"+"]; void (^acts[2])(void) = { m, p };
    for (int i = 0; i < 2; i++) {
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(_cw - 80 + i * 40, y + 3, 36, 28); b.layer.cornerRadius = 8;
        [b setTitle:tt[i] forState:UIControlStateNormal]; b.titleLabel.font = [UIFont boldSystemFontOfSize:16]; b.act = acts[i];
        [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [sv addSubview:b]; [_boxes addObject:b]; [_stepBtns addObject:b];
    }
    _cy[pg] = y + 38; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
// ---- theme / tabs / scrollbars ----
- (void)styleCheck:(OEBtn *)b { b.box.backgroundColor = b.selected ? RGB(0x2B4A8B) : cBox(); b.mark.hidden = !b.selected; }
- (void)applyTheme {
    self.backgroundColor = cBg(); _side.backgroundColor = cSide();
    for (UIView *v in _boxes) v.backgroundColor = cBox();
    for (UILabel *l in _texts) l.textColor = cTxt();
    for (OEBtn *b in _stepBtns) [b setTitleColor:cTxt() forState:UIControlStateNormal];
    for (OEBtn *b in _checks) [self styleCheck:b];
    for (OESldRow *r in _sliders) { r.backgroundColor = cBox(); r.tf.textColor = cTxt(); r.rs.backgroundColor = cSide(); [r.rs setTitleColor:cTxt() forState:UIControlStateNormal]; }
    for (UITextField *t in _typed) { t.backgroundColor = cBox(); t.textColor = cTxt(); }
    for (UIView *t in _tracks) t.backgroundColor = cBox();
    for (UIView *t in _thumbs) t.backgroundColor = cThumb();
    [self styleTabs];
}
- (void)styleTabs {
    for (int i = 0; i < 5; i++) {
        OEBtn *t = _tabs[i]; BOOL on = (i == _page);
        t.backgroundColor = on ? cSel() : UIColor.clearColor;
        UIColor *c = on ? (gDark ? RGB(0xE2E5EE) : RGB(0x3A3F4E)) : RGB(0x8A90A0);
        t.tintColor = c; [t setTitleColor:c forState:UIControlStateNormal];
    }
}
- (void)updBar:(int)i {
    UIScrollView *sv = _scrolls[i]; UIView *tr = _tracks[i], *tm = _thumbs[i];
    CGFloat c = sv.contentSize.height, v = sv.bounds.size.height; BOOL show = (c > v + 1) && (i == _page);
    tr.hidden = !show; if (i != _page) return; if (!show) return;
    CGFloat inner = tr.bounds.size.height - 4, h = MAX(34, inner * v / c);
    CGFloat p = (c - v) > 0 ? MIN(MAX(sv.contentOffset.y / (c - v), 0), 1) : 0;
    tm.frame = CGRectMake(2, 2 + (inner - h) * p, 12, h);
}
- (void)scrollViewDidScroll:(UIScrollView *)sv { NSUInteger i = [_scrolls indexOfObject:sv]; if (i != NSNotFound) [self updBar:(int)i]; }
- (void)showPage:(int)pg {
    [self endEditing:YES]; _page = pg; [self styleTabs];
    for (int i = 0; i < 5; i++) { ((UIView *)_scrolls[i]).hidden = (i != pg); ((UIView *)_tracks[i]).hidden = (i != pg); }
    [self updBar:pg];
}
- (void)setInfo:(NSString *)s { _ttl.text = s; _editInfo.text = s; }
- (void)closeMenu { [self endEditing:YES]; [self removeFromSuperview]; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + p.x, self.center.y + p.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
// ---- keyName ----
- (void)nameApply {
    NSString *n = [_nameTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]; [self endEditing:YES];
    if (!n.length) { [self setInfo:@"Type a name first"]; return; }
    if (n.length > 60) n = [n substringToIndex:60];
    WriteKeyName(n); gName = n;
    NSString *err = SetNick(n);
    [self setInfo:err ? [NSString stringWithFormat:@"keyName '%@' saved and will be kept (%@)", n, err] : [NSString stringWithFormat:@"keyName '%@' saved, and applied to your live player", n]];
}
// ---- general mods ----
- (void)setMod:(int)m value:(float)v {
    FMod *f = &gMod[m]; NSString *nm = m == 2 ? @"Jetpack speed" : (m ? @"Jump" : @"Speed");
    if (!f->on) {
        float cur[3] = {0, 0, 0};
        if (!FRead(f, cur)) { [self setInfo:@"No player yet - start a mission first"]; return; }
        memcpy(f->orig, cur, sizeof cur); f->on = YES;
    }
    f->val = v; FApply(f, v);
    [self setInfo:[NSString stringWithFormat:@"%@ x%.3g (original %.3g)", nm, v, f->orig[0]]];
}
- (void)resetMod:(int)m {
    FMod *f = &gMod[m]; NSString *nm = m == 2 ? @"Jetpack speed" : (m ? @"Jump" : @"Speed");
    [(OESldRow *)_mRows[m] setV:1.f fire:NO];
    if (!f->on) { [self setInfo:[NSString stringWithFormat:@"%@ is already normal", nm]]; return; }
    FApply(f, 1.f); f->on = NO; f->val = 1.f;
    [self setInfo:[NSString stringWithFormat:@"%@ reset to normal", nm]];
}
- (void)setGod:(BOOL)on {
    gGod = on; if (on) GodTick(); else SetImmortal(NO);
    [self setInfo:on ? (MyPlayer() ? @"God mode ON" : @"God mode ON - starts once a mission is running") : @"God mode OFF"];
}
- (void)setAmmo:(BOOL)on {
    gAmmo = on; if (on) AmmoTick();
    [self setInfo:on ? (MyPlayer() ? @"Infinite ammo ON (all weapons)" : @"Infinite ammo ON - starts once a mission is running") : @"Infinite ammo OFF"];
}
- (void)setRapid:(BOOL)on { gRapid = on; WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"Rapid fire ON" : @"Rapid fire ON - starts once a mission is running") : @"Rapid fire OFF (original fire rate restored)"]; }
- (void)setNoSpread:(BOOL)on {
    gNoSpread = on; if (on) { gSuperSpread = NO; _superB.selected = NO; [self styleCheck:_superB]; }
    WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"No spread ON" : @"No spread ON - starts once a mission is running") : @"No spread OFF (original spread restored)"];
}
- (void)setSuperSpread:(BOOL)on {
    gSuperSpread = on; if (on) { gNoSpread = NO; _noSpreadB.selected = NO; [self styleCheck:_noSpreadB]; }
    WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"Super spread ON" : @"Super spread ON - starts once a mission is running") : @"Super spread OFF (original spread restored)"];
}
- (void)setOneShot:(BOOL)on { gOneShot = on; WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"One shot ON (99999999 damage)" : @"One shot ON - starts once a mission is running") : @"One shot OFF (original damage restored)"]; }
- (void)setJet:(BOOL)on {
    gJet = on; if (on) JetTick();
    [self setInfo:on ? (gVer == 441 ? @"Infinite jetpack ON (needs a jetpack equipped)" : @"Infinite jetpack is 4.4.1 only") : @"Infinite jetpack OFF"];
}
- (void)setCash:(BOOL)on {
    gCash = on; if (on) CashTick();
    [self setInfo:on ? (gVer == 441 ? @"Infinite currency ON (cash + gold set to 999,999,999)" : @"Infinite currency is 4.4.1 only") : @"Infinite currency OFF"];
}
- (void)setUnlock:(BOOL)on {
    gUnlock = on; if (on) UnlockTick();
    [self setInfo:on ? (gVer == 441 ? @"Unlock all ON (experimental) - reopen the shop/arsenal to check" : @"Unlock all is 4.4.1 only") : @"Unlock all OFF"];
}
// ---- sky ----
- (void)sky:(int)i {
    SkySave(); if (!gSkySaved) { [self setInfo:@"No camera yet - load into a map first"]; return; }
    SkySet(2, kSky[i].c, kSky[i].c); [self setInfo:[NSString stringWithFormat:@"Sky: %s (fog color matched; raise Fog Density to see it)", kSky[i].n]];
}
- (void)skyReset {
    if (!gSkySaved) { [self setInfo:@"Already the game's own sky"]; return; }
    SkySet(gOrigClear, gOrigBg, gOrigFog); [self setInfo:@"Sky and fog restored to the game's originals"];
}
// ---- teleports (offline testing; the game may snap you back) ----
- (void)tpEnemy {
    void *me = MyPlayer(); if (!me) { [self setInfo:@"No player found (start a mission first)"]; return; }
    void *mt = GetTransform(me); if (!mt) return; V3 mp = GetPos(mt);
    void *arr; long long len = Overlap(mp, &arr); float best = 1e30f; V3 bp = {0}; NSString *bn = nil;
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        NSString *nm = NameOf(GOOf(col)).lowercaseString;
        if (![nm hasPrefix:@"enemy"] && ![nm hasPrefix:@"collidepoint"]) continue;
        V3 p = GetPos(GetTransform(col)); float dx = p.x - mp.x, dy = p.y - mp.y, dz = p.z - mp.z, dd = dx*dx + dy*dy + dz*dz;
        if (dd < 4.f) continue;
        if (dd < best) { best = dd; bp = p; bn = nm; }
    }
    if (!bn) { [self setInfo:@"No enemy found nearby"]; return; }
    Push(mt); bp.y += 1.5f; SetPos(mt, bp); [self setInfo:[NSString stringWithFormat:@"Teleported to %@", bn]];
}
- (void)tpSel {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    void *me = MyPlayer(); void *mt = me ? GetTransform(me) : NULL; if (!mt) { [self setInfo:@"No player found"]; return; }
    V3 p = GetPos(_sel); p.y += 2.f; Push(mt); SetPos(mt, p); [self setInfo:@"Teleported to the selected object"];
}
// ---- hitbox groups ----
- (void)syncTyped:(int)g { for (int i = 0; i < 3; i++) ((UITextField *)_hTf[g][i]).text = [NSString stringWithFormat:@"%.3g", gSz[g][i]]; }
- (void)applyGroup:(int)g {
    int c[2]; ApplyBoxes(c); [self syncTyped:g];
    [self setInfo:[NSString stringWithFormat:@"%@ hitbox %.3g x %.3g x %.3g applied to %d box(es)", g ? @"Body" : @"Head", gSz[g][0], gSz[g][1], gSz[g][2], c[g]]];
}
- (void)commitTyped:(int)g {
    for (int i = 0; i < 3; i++) {
        float v = [((UITextField *)_hTf[g][i]).text floatValue];
        if (v > 0) gSz[g][i] = MIN(MAX(v, 0.01f), 200.f);
        [(OESldRow *)_hRows[g][i] setV:gSz[g][i] fire:NO];
    }
    [self endEditing:YES]; [self applyGroup:g];
}
- (void)resetGroup:(int)g {
    for (int i = 0; i < 3; i++) { gSz[g][i] = gDef[g][i]; [(OESldRow *)_hRows[g][i] setV:gDef[g][i] fire:NO]; }
    [self endEditing:YES]; [self applyGroup:g];
}
- (BOOL)textFieldShouldReturn:(UITextField *)tf {
    if (tf.tag == 200) [self nameApply];
    else if (tf.tag >= 100) [self commitTyped:(int)tf.tag - 100];
    else [tf resignFirstResponder];
    return YES;
}
// ---- editing ----
- (void)selectTransform:(void *)t {
    _sel = t; V3 p = GetPos(t), s = GetScale(t); char ct[16]; ClassName(gCollider, ct);
    [self setInfo:[NSString stringWithFormat:@"%@ [%s]  |  pos %.2f %.2f %.2f\nscale %.2f %.2f %.2f   step %.2f", NameOf(GOOf(t)), ct, p.x, p.y, p.z, s.x, s.y, s.z, _step]];
}
- (void)setStep:(float)s { _step = s; [self setInfo:[NSString stringWithFormat:@"Move step %.3g", s]]; }
- (void)startPick {
    [self setInfo:@"Tap the object (invisible barriers work too)"];
    OEPickLayer *l = [[OEPickLayer alloc] initWithFrame:self.superview.bounds];
    l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.01];
    [self.superview insertSubview:l belowSubview:self];
}
- (void)move:(int)i d:(float)d {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    Push(_sel); V3 p = GetPos(_sel); float v = d * _step;
    if (i == 0) p.x += v; else if (i == 1) p.y += v; else p.z += v;
    SetPos(_sel, p); [self selectTransform:_sel];
}
- (void)scale:(float)k {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    Push(_sel); V3 s = GetScale(_sel); s.x *= k; s.y *= k; s.z *= k; SetScale(_sel, s); [self selectTransform:_sel];
}
- (void)rot:(int)i d:(float)d {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    Push(_sel); SetRot(_sel, QMul(QAxis(i, d * 15.f), GetRot(_sel)));
}
- (void)undo {
    if (!gUndo.count) return; Snap s; [gUndo.lastObject getBytes:&s length:sizeof s]; [gUndo removeLastObject];
    SetPos(s.t, s.p); SetScale(s.t, s.s); SetRot(s.t, s.r); [self selectTransform:s.t];
}
- (void)dup {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    ICALL(f, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (!f) return;
    V3 p = GetPos(_sel); p.x += _step; Q4 q = GetRot(_sel);
    ((void *(*)(void *, V3 *, Q4 *))f)(GOOf(_sel), &p, &q);
    [self setInfo:@"Duplicate placed +X from the original. Select it to edit it."];
}
- (void)del {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    ICALL(f, "UnityEngine.Object::Destroy"); if (!f) return;
    NSString *nm = NameOf(GOOf(_sel));
    ((void (*)(void *, float))f)(GOOf(_sel), 0.f); _sel = NULL; gCollider = NULL;
    [self setInfo:[NSString stringWithFormat:@"Deleted '%@' (comes back when the map reloads)", nm]];
}
- (void)hide {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    ICALL(f, "UnityEngine.GameObject::SetActive"); if (!f) return;
    if (!gHidden) gHidden = [NSMutableArray array];
    void *go = GOOf(_sel); [gHidden addObject:[NSValue valueWithPointer:go]];
    ((void (*)(void *, BOOL))f)(go, NO); _sel = NULL; [self setInfo:@"Hidden (use Unhide to bring it back)"];
}
- (void)unhide {
    if (!gHidden.count) return; ICALL(f, "UnityEngine.GameObject::SetActive"); if (!f) return;
    void *go = [gHidden.lastObject pointerValue]; [gHidden removeLastObject];
    ((void (*)(void *, BOOL))f)(go, YES);
}
- (void)cam:(int)i d:(float)d {
    void *t = GetTransform(MainCam()); if (!t) return;
    V3 p = GetPos(t); float v = d * _step;
    if (i == 0) p.x += v; else if (i == 1) p.y += v; else p.z += v;
    SetPos(t, p);
}
- (void)setHud:(BOOL)on {
    if (!on) { [_dl invalidate]; _dl = nil; [_hud removeFromSuperview]; _hud = nil; return; }
    _hud = [[UILabel alloc] initWithFrame:CGRectMake(70, 4, 300, 32)];
    _hud.numberOfLines = 2; _hud.font = [UIFont boldSystemFontOfSize:11]; _hud.textColor = UIColor.greenColor;
    _hud.userInteractionEnabled = NO; [self.superview addSubview:_hud];
    _frames = 0; _last = CACurrentMediaTime();
    _dl = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)]; [_dl addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}
- (void)tick {
    _frames++; CFTimeInterval now = CACurrentMediaTime();
    if (now - _last < 0.5) return;
    void *t = GetTransform(MainCam()); V3 p = t ? GetPos(t) : (V3){0};
    _hud.text = [NSString stringWithFormat:@"FPS %.0f\ncam %.1f %.1f %.1f", _frames / (now - _last), p.x, p.y, p.z];
    _frames = 0; _last = now;
}
- (NSString *)key:(int)i { return [NSString stringWithFormat:@"oe_slot_%d", i]; }
- (void)saveSlot:(int)i {
    if (!_sel) { [self setInfo:@"Select an object first (Edit tab)"]; return; }
    V3 p = GetPos(_sel), s = GetScale(_sel); Q4 r = GetRot(_sel);
    [NSUserDefaults.standardUserDefaults setObject:@[@(p.x), @(p.y), @(p.z), @(s.x), @(s.y), @(s.z), @(r.x), @(r.y), @(r.z), @(r.w)] forKey:[self key:i]];
    [self setInfo:[NSString stringWithFormat:@"Saved slot %d", i + 1]];
}
- (void)loadSlot:(int)i {
    NSArray *a = [NSUserDefaults.standardUserDefaults objectForKey:[self key:i]];
    if (!_sel || a.count != 10) { [self setInfo:@"Select an object (Edit tab) and pick a saved slot"]; return; }
    Push(_sel);
    V3 p = { [a[0] floatValue], [a[1] floatValue], [a[2] floatValue] }, s = { [a[3] floatValue], [a[4] floatValue], [a[5] floatValue] };
    Q4 r = { [a[6] floatValue], [a[7] floatValue], [a[8] floatValue], [a[9] floatValue] };
    SetPos(_sel, p); SetScale(_sel, s); SetRot(_sel, r);
    [self setInfo:[NSString stringWithFormat:@"Loaded slot %d", i + 1]];
}
- (void)loadCol {
    char n[16]; ClassName(gCollider, n);
    if (!gCollider) { [self setInfo:@"Select an object first (Edit tab)"]; return; }
    if (!IsBox(gCollider)) { [self setInfo:[NSString stringWithFormat:@"Collider type '%s' - need a BoxCollider", n]]; return; }
    V3 sz = BoxGet(gCollider, "UnityEngine.BoxCollider::INTERNAL_get_size"), c = BoxGet(gCollider, "UnityEngine.BoxCollider::INTERNAL_get_center");
    float v[6] = { sz.x, sz.y, sz.z, c.x, c.y, c.z };
    for (int i = 0; i < 6; i++) [(OESldRow *)_colRows[i] setV:v[i] fire:NO];
    [self setInfo:@"BoxCollider loaded: use the Box sliders below"];
}
- (void)colChanged {
    if (!gCollider || !IsBox(gCollider)) { [self setInfo:@"Pick a BoxCollider first, then 'Load picked box collider values'"]; return; }
    float v[6]; for (int i = 0; i < 6; i++) v[i] = ((OESldRow *)_colRows[i]).cur;
    V3 sz = { v[0], v[1], v[2] }, c = { v[3], v[4], v[5] };
    BoxSet(gCollider, "UnityEngine.BoxCollider::INTERNAL_set_size", sz);
    BoxSet(gCollider, "UnityEngine.BoxCollider::INTERNAL_set_center", c);
}
@end

// ---- three-finger tap opens/closes the menu (no on-screen icon) ----
@interface OEOpener : NSObject <UIGestureRecognizerDelegate> @property (nonatomic, weak) UIWindow *w; @end
@implementation OEOpener
- (void)tap {
    OEPanel *p = [OEPanel shared];
    if (p.superview) [p removeFromSuperview]; else [self.w addSubview:p];
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)o { return YES; }
@end
static OEOpener *gOpener;

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        BOOL found = NO;
        for (uint32_t i = 0; i < _dyld_image_count(); i++) {
            const char *p = _dyld_get_image_name(i);
            if (!p) continue;
            if (strstr(p, ".app/standard")) { gVer = 656; gSlide = _dyld_get_image_vmaddr_slide(i); gHdr = (const struct mach_header_64 *)_dyld_get_image_header(i); found = YES; break; }
            if (strstr(p, ".app/qwe.qwe.sdd")) { gVer = 441; gSlide = _dyld_get_image_vmaddr_slide(i); gHdr = (const struct mach_header_64 *)_dyld_get_image_header(i); found = YES; break; }
        }
        if (!found) return;
        InitLayout();
        NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:@"oe_name"];   // name set in an earlier session
        if (saved.length) gName = saved;
        UIWindow *w = nil;
        for (UIWindow *c in UIApplication.sharedApplication.windows) if (c.isKeyWindow) { w = c; break; }
        if (!w) w = UIApplication.sharedApplication.windows.firstObject;
        if (!w) return;
        gOpener = [OEOpener new]; gOpener.w = w;
        UITapGestureRecognizer *g = [[UITapGestureRecognizer alloc] initWithTarget:gOpener action:@selector(tap)];
        g.numberOfTouchesRequired = 3; g.cancelsTouchesInView = NO; g.delaysTouchesEnded = NO; g.delegate = gOpener;
        [w addGestureRecognizer:g];
        // Auto-apply the head/body sizes to every live box, repeatedly, so new spawns are covered.
        [NSTimer scheduledTimerWithTimeInterval:1.5 repeats:YES block:^(NSTimer *t) {
            if (gAuto) { int c[2]; ApplyBoxes(c); }
        }];
        // Keep speed/jump/god/jetpack/currency/name pinned so the game can't reset them; ammo + weapon mods run much faster so rapid-fire weapons stay full.
        [NSTimer scheduledTimerWithTimeInterval:0.1 repeats:YES block:^(NSTimer *t) { Enforce(); }];
        [NSTimer scheduledTimerWithTimeInterval:0.02 repeats:YES block:^(NSTimer *t) { FastTick(); }];
    });
}
