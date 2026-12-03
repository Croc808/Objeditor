// ObjEditor v19.5 - in-game editor for Unity 5.3 IL2CPP, BCW 4.4.1 ("qwe.qwe.sdd") and TWO 6.5.6 "standard" builds, arm64. Offline single-player only.
// Open/close the menu by tapping the screen with THREE fingers at once.
// v19.5: The game's own SendMyInfo()/0 (and AddPlayerInfo/5 on receivers) is the name sender. It is now called automatically 3 s and 8 s after your player object appears (after props.nickname
//   is held on your name), exceptions are caught and their message is shown, and diagnostics show the last broadcast result. Photon's own method names are scrambled in this build (that is why RPC/get_owner never matched).
// v19.4: "Broadcast name" button: after props.nickname is held, calls the game's own 0-argument sync/send methods on your player (names containing sync/send + info/nick/name/player)
//   so the game's own network code can push the name to other players; diagnostics list the player's sync/send/rpc methods, the PhotonView class's methods and the _photonPlayer fields.
// v19.3: (1) props.nickname is HELD on your player every 20 ms (the game rewrote it ~2 s after a one-time overwrite); (2) NSUserDefaults/PlayerPrefs entries holding an old name are rewritten and listed;
//   (3) BCWServer.playerNameToSync is set and updatePlayerDataRequested raised so the game's own server sync sends the name; (4) Photon / RPC failures now say WHY; diagnostics list old-name copies without
//   UI labels and the prefs keys that hold names.
// v19.2: Set name now also deep-walks EVERY live object (lobby included) to overwrite the profile/data copies of your old name (the game copies props.nickname from somewhere at spawn); the Log shows what changed; diagnostics list where old-name copies live.
// v19.1: CRASH FIX. The deep name walk followed raw pointers (value-type fields, generic structs, array slots) and ran automatically when a match started. Every object it follows is now
//   validated through a safe class-name read, depth is 2, and the deep walk / Nick read run ONLY when you tap Set name (never automatically at spawn). New button: "Learn the name the lobby shows".
// v19.0: NAME. Reads the game's own Nick before/after, remembers old names across launches, deep-walks everything reachable from your player (fields, arrays, Dictionary/Hashtable) and overwrites every copy of the old name; UI pass also covers uGUI Text/InputField; diagnostics show where Nick lives.
// v18.9: NAME. (1) IL2Image tries "Name" and "Name.dll" and derives images from your player's class chain; (2) live-object search no longer gives up forever after one failed try;
//   (3) the PhotonView/owner is found from a field on your PlayerBehavior (no PhotonNetwork lookup needed) and its name is set; (4) the setName RPC no longer depends on the
//   static-field API (not exported in this binary); (5) diagnostics print the class chain, assembly names and the game's own Nick value.
// v18.8: NAME, deeper methods: UI label/input pass that learns what the lobby shows, static-field pass, PhotonView RPC setName, Name diagnostics button.
// v18.7: NAME. The Set name box now acts like the game's own name box: it finds the live NGUI UIInput showing your old name, sets the new text and
//   calls its own Submit(). It also sets PhotonNetwork.player.name so other players in the room get it. Colour codes use NGUI markup
//   [RRGGBB]text[-]; new buttons add rainbow / fire / ice colours per letter, or remove them. ReadMStr now reads up to 2047 characters.
// v18.6: Three changes.
//   1) STEAL CARS / ENTER NEAREST CAR: no longer depends on the game having already filled PlayerBehavior.nearestCar. FindNearestCar() scans
//      every live CarBehavior (subclasses included, via KindOf) within 12 m, writes it into nearestCar AND carIWantGet, then (for the button)
//      calls the game's own GetInCar(). Steal cars rescans 4x per second.
//   2) NAME: set once, stays put, local only. The 3-second SetNick re-apply loop is gone. The name is applied when you tap Set name, once
//      whenever a new player object appears (new mission / respawn), and once a few seconds after login (lobby). keyName is saved for next launch.
//   3) SINGLE-PLAYER ONLY: Silent aim and Telekill now only affect mission enemies. They no longer look for or touch other players.
// v18.5: KindOf hierarchy walk, FindObjectsOfTypeAll fallback, forced own-name fields always overwritten.
// v18.4: Auto shoot rewrite, infinite ammo on every live weapon, name scan remembers old names first.
// v18.3: Free camera offsets, invisibility hides every renderer, set name pushes through PlayerPrefs.
// v18.2: Overlap() cap raised to 20000. Fly rewritten.
// v18.1: Fly toggle, Auto shoot toggle.
// v18.0: Infinite jetpack rewrite. Silent aim + radius slider.
// v17.9: Player size slider fix. v17.8: Enemy size slider fix. v17.7: real skybox pictures via oe_sky.h.
// v17.6: Light theme + custom hex theme. v17.5: 6-theme system. v17.4: redesigned login screen (OEGate).
// v17.3: on-screen NITRO / JUMP / DRIFT buttons. v17.2: vehicle speed rewrite. v17.1: addresses for the new "standard" build (gSub==1).
// v17.0: second 6.5.6 build support (gSub). v16.0: vehicle/Titan offsets. v15.x: login, Anti-water, FOV, Invisibility, Car jump, Steal cars, etc.
#import <UIKit/UIKit.h>
#import <mach-o/dyld.h>
#import <mach-o/loader.h>
#import <mach/mach.h>
#import <string.h>
#import <strings.h>
#import <dlfcn.h>
#import <stdlib.h>
#import "oe_btn.h"

typedef struct { float x, y, z; } V3;
typedef struct { float x, y, z, w; } Q4;
typedef struct { float r, g, b, a; } Col;
typedef struct { V3 origin, dir; } Ray;
typedef struct { V3 point, normal; int faceID; float distance; float uv[2]; void *collider; } RaycastHit;

static intptr_t gSlide; static int gVer; // 656 = BCW 6.5.6 ("standard"), 441 = BCW 4.4.1 ("qwe.qwe.sdd")
static int gSub; // for gVer==656 only: 0 = original build (croc v13), 1 = the newer "standard" build with a different binary hash
static const struct mach_header_64 *gHdr;
static UIWindow *gWin;
#define NKI 32
#define NKT (NKI + 6)
static const char *kN[NKT] = {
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
    "UnityEngine.Camera::get_fieldOfView", "UnityEngine.Camera::set_fieldOfView", "UnityEngine.Renderer::set_enabled",
    "UnityEngine.Rigidbody::INTERNAL_get_velocity", "UnityEngine.Rigidbody::INTERNAL_set_velocity", "UnityEngine.Rigidbody::INTERNAL_CALL_AddForce",
};
// gSub == 0 (the original "croc v13" binary). The last 3 (Rigidbody) are not extracted for this build.
static const uintptr_t kA656_old[NKT] = {
    0x101828ccc, 0x101828c74, 0x101828750, 0x101828794, 0x101828a2c, 0x101828a54, 0x101663e2c, 0x101663b10,
    0x10182c0e4, 0x10182c12c, 0x10182c33c, 0x10182c37c, 0x10182c258, 0x10182c294, 0x10182abc0, 0x10182ac1c,
    0x10181f02c, 0x10181f048, 0x1016651c8, 0x101665208, 0x101665154, 0x101665194, 0x101664e68, 0x10182a768,
    0x10182a7d8, 0x10182a728, 0x10182b798, 0x10182ce50, 0x10181c374, 0x10181c304, 0x10181c338, 0x10181c440,
    0x1018283bc, 0x1018283e0, 0x10181e2a0,
    0, 0, 0,
};
// gSub == 1 (the new "standard" binary), extracted directly from that binary
static const uintptr_t kA656_new[NKT] = {
    0x101be898c, 0x101be8934, 0x101be8410, 0x101be8454, 0x101be86ec, 0x101be8714, 0x101a25d20, 0x101a25a04,
    0x101bebda4, 0x101bebdec, 0x101bebffc, 0x101bec03c, 0x101bebf18, 0x101bebf54, 0x101bea880, 0x101bea8dc,
    0x101bdf330, 0x101bdf34c, 0x101a270bc, 0x101a270fc, 0x101a27048, 0x101a27088, 0x101a26d5c, 0x101bea428,
    0x101bea498, 0x101bea3e8, 0x101beb458, 0x101becb10, 0x101bdc708, 0x101bdc698, 0x101bdc6cc, 0x101bdc7d4,
    0x101be807c, 0x101be80a0, 0x101bde5a4,
    0x101a25fac, 0x101a25ff4, 0x101a262b0,
};
static const uintptr_t kA441[NKT] = {
    0x1010d7604, 0x1010d75ac, 0x1010d7110, 0x1010d7154, 0x1010d7364, 0x1010d738c, 0x100f4e654, 0x100f4e508,
    0x1010daa28, 0x1010daa70, 0x1010dac80, 0x1010dacc0, 0x1010dab9c, 0x1010dabd8, 0x1010d9770, 0x1010d97cc,
    0x1010cd938, 0x1010cd954, 0x100f4f6a4, 0x100f4f6e4, 0x100f4f630, 0x100f4f670, 0x100f4f378, 0x1010d9318,
    0x1010d9388, 0x1010d92d8, 0x1010da0c0, 0x1010db718, 0x1010cade4, 0x1010cad74, 0x1010cada8, 0x1010caeb0,
    0 /*TODO*/, 0 /*TODO*/, 0 /*TODO*/,
    0, 0, 0,
};
static void *IcallAddr(const char *n) {
    for (int i = 0; i < NKT; i++) {
        if (strcmp(kN[i], n)) continue;
        uintptr_t a = gVer == 441 ? kA441[i] : (gSub == 1 ? kA656_new[i] : kA656_old[i]);
        return a ? (void *)(a + gSlide) : NULL; // 0 = not filled in yet
    }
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
static BOOL KIs(void *k, const char *n) {
    const char *np = NULL; char b[40] = {0};
    if (!k || (uintptr_t)k < 0x100000000ULL || !SafeRead((char *)k + 0x10, &np, 8) || !np) return NO;
    if (!SafeRead(np, b, 39)) {   // the 39-byte read can run past the end of a mapped page: fall back to byte-by-byte
        memset(b, 0, sizeof b);
        size_t want = strlen(n) + 1; if (want > 39) want = 39;
        for (size_t i = 0; i < want; i++) { if (!SafeRead(np + i, &b[i], 1)) return NO; if (!b[i]) break; }
    }
    b[39] = 0; return !strcmp(b, n);
}
static BOOL ObjIs(void *o, const char *n) { void *k = NULL; return o && SafeRead(o, &k, 8) && KIs(k, n); }
static BOOL IsBox(void *c) { char n[16]; ClassName(c, n); return !strcmp(n, "BoxCollider"); }
static V3 BoxGet(void *c, const char *nm) { void *f = IcallAddr(nm); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(c, &v); return v; }
static void BoxSet(void *c, const char *nm, V3 v) { void *f = IcallAddr(nm); if (f) ((void (*)(void *, V3 *))f)(c, &v); }
static void *NameStrOf(void *go) {
    ICALL(f, "UnityEngine.Object::get_name"); if (!f || !go) return NULL;
    return ((void *(*)(void *))f)(go);
}
static NSString *NameOf(void *go) {
    void *s = NameStrOf(go); int len = 0; unichar b[41];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len <= 0 || len > 40 || !SafeRead((char *)s + 0x14, b, len * 2)) return @"?";
    return [NSString stringWithCharacters:b length:len];
}
// v18.7: buffer raised from 256 to 2048 so long colour-coded names can be read back.
static NSString *ReadMStr(void *s) {
    int len = 0; unichar b[2048];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len < 0 || len > 2047) return nil;
    if (len == 0) return @"";
    if (!SafeRead((char *)s + 0x14, b, len * 2)) return nil;
    return [NSString stringWithCharacters:b length:len];
}

static long long Overlap(V3 c, void **arr) {
    ICALL(f, "UnityEngine.Physics::INTERNAL_CALL_OverlapSphere"); *arr = NULL; if (!f) return 0;
    *arr = ((void *(*)(V3 *, float, int, int))f)(&c, 100000.f, -1, 2);
    long long len = 0;
    if (!*arr || !SafeRead((char *)*arr + 0x18, &len, 8) || len <= 0 || len > 20000) return 0;   // v18.2: cap raised from 4000
    return len;
}
static void *ArrAt(void *arr, long long i) { void *p = NULL; return SafeRead((char *)arr + 0x20 + i * 8, &p, 8) ? p : NULL; }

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

static struct { int pTC, pWM, pNick, walk, trot, run, jump, jetAcc, jetpack, hp, maxhp, armor, maxarmor, immortal, wmSlots, ch, am, mch, mam, wDmg, wTbs, wSpread, wMin, wMax, wGrowth, wBul, wCBul, fallMin, carDmg,
    respawnPos, carJumpBase, carJumpOff, rendererField, carSpeedOff, waterWalk, waterRun; } L;
static uintptr_t gSetNameAddr, gGetInCarAddr, gMyPlayerAddr;
typedef struct { int base, n, off[3]; BOOL on; float val, orig[3]; } FMod;
static FMod gMod[3];   // 0 = speed, 1 = jump height, 2 = jetpack speed
static BOOL gGod, gAmmo, gJet, gCash, gUnlock, gRapid, gNoSpread, gSuperSpread, gOneShot;
static BOOL gAntiFreeze, gAntiSnow, gNoFall, gAntiBulldoze;
static BOOL gInvis, gAntiWater, gLockRespawn, gTitanAmmo, gTitanRapid;
static __attribute__((unused)) BOOL gAntiInvis;
static float gFOV = -1.f;
static V3 gLockedRespawn; static BOOL gHaveLockedRespawn;
static NSString *gName;
static NSMutableSet *gOldNames;   // v18.4: every name we've ever read or force-set, so the scan knows what text to replace
static void InitLayout(void) {
    if (gVer == 441) {
        L.pTC = 320; L.pWM = 336; L.pNick = 416; L.walk = 168; L.trot = 172; L.run = 176; L.jump = 192; L.jetAcc = 96; L.jetpack = 112;
        L.hp = 100; L.maxhp = 112; L.armor = 116; L.maxarmor = 128; L.immortal = 140; L.wmSlots = 72; L.ch = 104; L.am = 108; L.mch = 112; L.mam = 116;
        L.wDmg = 148; L.wTbs = 196; L.wSpread = 172; L.wMin = 176; L.wMax = 180; L.wGrowth = 188;
        L.wBul = -1; L.wCBul = -1; L.fallMin = -1; L.carDmg = -1; gSetNameAddr = 0; gGetInCarAddr = 0; gMyPlayerAddr = 0;
        L.respawnPos = -1; L.carJumpBase = -1; L.carJumpOff = -1; L.rendererField = -1; L.carSpeedOff = -1; L.waterWalk = -1; L.waterRun = -1;
    } else {
        L.pTC = 544;       // PlayerBehavior.tController
        L.pWM = 560;       // PlayerBehavior.weaponManager
        L.pNick = -1; L.walk = 172; L.trot = 176; L.run = 180; L.jump = 196; L.jetAcc = 104; L.jetpack = -1;
        L.hp = 124; L.maxhp = 136; L.armor = 140; L.maxarmor = 152; L.immortal = 168; L.wmSlots = 104; L.ch = 136; L.am = 140; L.mch = 144; L.mam = 148;
        L.wDmg = 188; L.wTbs = 248; L.wSpread = 212; L.wMin = 216; L.wMax = 224; L.wGrowth = 232;
        L.wBul = 260;      // BaseWeapon.bulletInOneShoot
        L.wCBul = 400;     // BaseWeapon.cBulletInOneShoot
        L.fallMin = 320;   // ThirdPersonController.minHighForDamage
        L.carDmg = 667;    // PlayerBehavior.damageFromCar - DamageCar() returns immediately when this byte is nonzero
        gSetNameAddr  = (gSub == 1) ? 0x1005f91bc : 0x1004e25f8; // PlayerBehavior::setName
        gGetInCarAddr = (gSub == 1) ? 0x10060279c : 0x1004eb824; // PlayerBehavior::GetInCar
        gMyPlayerAddr = (gSub == 1) ? 0x1005df074 : 0x1004cc1cc; // PlayerBehavior::get_MyPlayer
        L.respawnPos = -1; L.carJumpBase = 696; L.carJumpOff = 1064; L.rendererField = 496; L.carSpeedOff = 824; L.waterWalk = 184; L.waterRun = 188;
    }
    FMod s = { L.pTC, 3, { L.walk, L.trot, L.run }, NO, 1, { 0, 0, 0 } };
    FMod j = { L.pTC, 1, { L.jump, 0, 0 }, NO, 1, { 0, 0, 0 } };
    FMod a = { L.pTC, 1, { L.jetAcc, 0, 0 }, NO, 1, { 0, 0, 0 } };
    gMod[0] = s; gMod[1] = j; gMod[2] = a;
}
static void *G(uintptr_t a) { return (void *)(a + gSlide); }

static const int kIdx[2][5] = { { 1, 27, 2171, 4722, 4740 }, { 1, 64, 3602, 21821, 4682 } };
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
static void *KlassAt(int which) {
    FindTT(); void *k = NULL;
    if (!gTT || !SafeRead((void *)((uintptr_t)gTT + 8 * kIdx[gTTmode][which]), &k, 8)) return NULL;
    return k;
}
static void *GameCtl(void) {
    void *k = KlassAt(3); if (!k) return NULL;
    for (int off = 0x60; off <= 0xD0; off += 8) {
        void *sf = NULL, *obj = NULL, *ok = NULL;
        if (!SafeRead((char *)k + off, &sf, 8) || !sf || (uintptr_t)sf < 0x100000000ULL) continue;
        if (!SafeRead(sf, &obj, 8) || !obj) continue;
        if (!SafeRead(obj, &ok, 8) || ok != k) continue;
        return obj;
    }
    return NULL;
}
static void *MyPlayer(void) {
    if (!gSlide) return NULL;
    if (gVer == 656) {
        if (!gMyPlayerAddr) return NULL;
        void *(*f)(void *) = (void *(*)(void *))G(gMyPlayerAddr); return f(NULL);
    }
    if (gVer == 441) {
        void *gc = GameCtl(); if (!gc) return NULL;
        void *p = NULL; if (!SafeRead((char *)gc + 104, &p, 8) || !p || !ObjIs(p, "PlayerBehavior")) return NULL;
        return p;
    }
    return NULL;
}
static void *StrKlass(void) {
    static void *k656;
    if (gVer == 441) return KlassAt(1);
    if (k656) return k656;
    void *p = MyPlayer(); if (!p) return NULL;
    void *s = NameStrOf(GOOf(p)), *k = NULL;
    if (!s || !SafeRead(s, &k, 8) || !k || !KIs(k, "String")) return NULL;
    k656 = k; return k;
}
static void *FakeStr(NSString *s) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSValue *v = cache[s]; if (v) return v.pointerValue;
    void *sk = StrKlass(); NSUInteger n = s.length; if (!sk || n > 20000) return NULL;
    unsigned char *m = (unsigned char *)calloc(1, 0x14 + (n + 1) * 2);
    *(void **)m = sk; *(int *)(m + 0x10) = (int)n; [s getCharacters:(unichar *)(m + 0x14) range:NSMakeRange(0, n)];
    cache[s] = [NSValue valueWithPointer:m]; return m;
}
static void StorageSetInt(const char *key, int v) {
    if (gVer != 441) return; void *s = FakeStr([NSString stringWithUTF8String:key]); if (!s) return;
    ((void (*)(void *, int, void *))G(0x10005bc48))(s, v, NULL);
}
static void FullHealthAndArmor(void *p) { ((void (*)(void *, void *))G(0x100314174))(p, NULL); }
static void SaveFloatSet(void *o, float v) { ((void (*)(void *, float, void *))G(0x1000e96cc))(o, v, NULL); }

#define OFF_JBFUEL 48
#define K_CASH_VALUE 999999999
#define AMMO_LOCK 999
#define RAPID_BULLETS 300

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
    if (gVer == 441) { if (hp < mh || ar < ma) FullHealthAndArmor(p); return; }
    if (mh > 0 && mh < 1000000) *(int *)((char *)p + L.hp) = mh;
    if (ma > 0 && ma < 1000000) *(int *)((char *)p + L.armor) = ma;
}
// Infinite jetpack: the real implementation (JetTick) lives further down, after the il2cpp reflection helpers it uses.
static BOOL gJetOK;
static void JetTick(void);
static void CashTick(void) {
    if (gVer != 441 || !KlassAt(1)) return;
    StorageSetInt("keyKolCoins", K_CASH_VALUE); StorageSetInt("keyKeychainKolCoins", K_CASH_VALUE); StorageSetInt("keyMonetBCount", K_CASH_VALUE);
}
static const char *kUnlock[] = {
    "keyKeychainGun1", "keyKeychainGun2", "keyKeychainGun3", "keyKeychainGunBat", "keyKeychainGunSniper", "keyKeychainGunMinigun", "keyKeychainJetpack",
    "keyKeychainSpas12", "keyKeychainBrass", "keyKeychainRevolver", "keyKeychainKnife", "keyKeychainChainsaw", "keyKeychainGlock", "keyKeychainArmor",
    "SMG", "shotgun", "ak47", "SniperRifle", "molotov", "molotovPatrick", "Revolver", "Knife", "easterGrenade", "easterGrenade_v2", "Chainsaw", "glock18", "SPAS12", "Brass_knuckles", "Electroshock", "flamethrower", "thompson", "rpg", "ICS_190_GLM", "molotovStolichnaya", "Gun_grenade_Matroshka", "Snowball", "Petard", "FrostGrenade", "PatricksDrink", "Cloverball", "Brass_knuckles_up1", "Brass_knuckles_up2", "Club", "Police_Baton_up1", "GunKnife_up1", "GunElectroshock_up1", "GunChainSaw_up1", "Golf_Club", "Golf_Club_up1", "Golf_Club_up2", "AxeFire", "GunBat_up1", "GunBat_up2", "AxeGolden", "katana", "katana_up1", "AxeFire_up1", "Candy", "Lightsaber", "CloverBat", "eaglGold", "eaglGold_up1", "eagl_Glushak", "eaglGlushak_up1", "Revolver_Pritcel", "Revolver_Pritcel_up1", "Beretta", "Beretta_Dual", "KelTec_Dual", "KelTec_Dual_up1", "EagleGolg_Dual", "EagleGolg_Dual_up1", "Eagle_Dual", "KelTec", "Revolvers_Dual", "Revolvers_Dual_up1", "Glock_Dual", "Glock_Dual_up1", "Beretta_Dual_up1", "KelTec_up1", "Unica", "Unica_UP1", "Flaregun", "RailRevolver", "RailRevolver_up1", "RailRevolver_up2", "Blaster", "Blaster_up1", "GunAk47_up1", "GunAk47_up2", "SPAS12_up1", "m16", "GunM16_up1", "Thompson_up1", "obrez", "mp5", "Beretta_ARX_160", "GunARX160_up1", "M2_tactikal", "KelTec_KSG15", "KelTec_KSG15_up1", "SMG_Dual", "ak74_Gold", "ak74_Gold_UP1", "ak74_Gold_UP2", "P90", "Famas_UP0", "Famas_UP1", "Famas_UP2", "obrez_up1", "obrez_up2", "SMG_Dual_up1", "SMG_up1", "SMG_up2", "Vector", "Vector_UP1", "Vector_UP2", "GunRemington_up0", "GunRemington_up1", "GunRemington_up2", "GunMinigun_up1", "SniperRifle_up1", "SniperBarrett", "SniperBarrett_up1", "ICS_190_GLM_up1", "GunRpg_up1", "m249", "M249_up1", "M249_up2", "M202", "ICS_190_easter", "ICS_190_easter_up1", "ICS_190_easter_up2", "M_14", "M_14_up1", "M_14_up2", "ToxicFlame", "LMG_249", "SVD", "SniperBarrett_Up2", "M202_up1", "Railgun", "SniperRifle_up2", "GunMinigun_up2", "Railgun_up2", "Railgun_up1", "Christmaszooka", "GunCrossbow", "GunBowLove"
};
static void UnlockTick(void) {
    if (gVer != 441 || !KlassAt(1)) return;
    for (size_t i = 0; i < sizeof kUnlock / sizeof kUnlock[0]; i++) StorageSetInt(kUnlock[i], 1);
}

// ---- Anti-freeze / anti-snow: WeaponEffectWatcher immunity flags; No fall damage: ThirdPersonController.minHighForDamage ----
static BOOL gImmunBad;
static int gWFreeze = -1, gWStun = -1;
static void *FindWatcher(void *p) {
    for (int off = 96; off <= 400; off += 8) {
        void *w = NULL;
        if (!SafeRead((char *)p + off, &w, 8) || !w || !ObjIs(w, "WeaponEffectWatcher")) continue;
        int last = -1;
        for (int o = 0x20; o <= 0x90; o += 8) { void *b = NULL; if (SafeRead((char *)w + o, &b, 8) && b == p) last = o; }
        if (last < 0) { gImmunBad = YES; return NULL; }
        unsigned char f = 9, s = 9;
        int fo = (gVer == 656) ? 0x62 : last + 0x12, so = (gVer == 656) ? 0x63 : last + 0x13;
        if (!SafeRead((char *)w + fo, &f, 1) || !SafeRead((char *)w + so, &s, 1) || f > 1 || s > 1) { gImmunBad = YES; return NULL; }
        gWFreeze = fo; gWStun = so; gImmunBad = NO; return w;
    }
    return NULL;
}
static void ImmunTick(void) {
    static void *wo; static unsigned char of, os; static BOOL af, as;
    if (!gAntiFreeze && !gAntiSnow && !af && !as) return;
    void *p = MyPlayer(); if (!p) return;
    void *w = FindWatcher(p); if (!w) return;
    if (w != wo) { wo = w; af = as = NO; of = os = 0; SafeRead((char *)w + gWFreeze, &of, 1); SafeRead((char *)w + gWStun, &os, 1); }
    unsigned char *pf = (unsigned char *)w + gWFreeze, *ps = (unsigned char *)w + gWStun;
    if (gAntiFreeze) { *pf = 1; af = YES; } else if (af) { *pf = of; af = NO; }
    if (gAntiSnow) { *ps = 1; as = YES; } else if (as) { *ps = os; as = NO; }
}
static void NoFallTick(void) {
    static void *obj; static float orig = 3.f; static BOOL applied;
    if (L.fallMin < 0) return;
    if (!gNoFall && !applied) return;
    void *tc = ModObj(L.pTC); if (!tc) return;
    float cur = 0; if (!SafeRead((char *)tc + L.fallMin, &cur, 4)) return;
    if (tc != obj) { obj = tc; applied = NO; if (cur == cur && cur >= 0 && cur < 1e8f) orig = cur; }
    float *pv = (float *)((char *)tc + L.fallMin);
    if (gNoFall) { if (cur != 1e9f) *pv = 1e9f; applied = YES; }
    else if (applied) { *pv = orig; applied = NO; }
}
// Anti-bulldoze: PlayerBehavior.damageFromCar (+667). DamageCar() returns immediately when this byte is nonzero.
static void BulldozeTick(void) {
    static BOOL applied;
    if (L.carDmg < 0) return;
    if (!gAntiBulldoze && !applied) return;
    void *p = MyPlayer(); if (!p) return;
    unsigned char *pv = (unsigned char *)p + L.carDmg;
    unsigned char cur = 0; if (!SafeRead(pv, &cur, 1)) return;
    if (gAntiBulldoze) { if (cur != 1) *pv = 1; applied = YES; }
    else if (applied) { *pv = 0; applied = NO; }
}

// ---- Anti-Water: ThirdPersonController.waterWalkSpeed/waterRunSpeed (6.5.6: +184/+188) are set equal to the normal walk/run speeds ----
static void WaterTick(void) {
    static void *obj; static float ow = 0, orr = 0; static BOOL applied;
    if (L.waterWalk <= 0) return;
    if (!gAntiWater && !applied) return;
    void *tc = ModObj(L.pTC); if (!tc) return;
    float ww = 0, wr = 0, w = 0, r = 0;
    if (!SafeRead((char *)tc + L.waterWalk, &ww, 4) || !SafeRead((char *)tc + L.waterRun, &wr, 4) ||
        !SafeRead((char *)tc + L.walk, &w, 4) || !SafeRead((char *)tc + L.run, &r, 4)) return;
    if (tc != obj) { obj = tc; applied = NO; }
    if (gAntiWater) {
        if (!applied) { ow = ww; orr = wr; applied = YES; }
        *(float *)((char *)tc + L.waterWalk) = w; *(float *)((char *)tc + L.waterRun) = r;
    } else if (applied) {
        *(float *)((char *)tc + L.waterWalk) = ow; *(float *)((char *)tc + L.waterRun) = orr; applied = NO;
    }
}
static void IceWaterTick(void) { WaterTick(); }

// ---- Invisibility (v18.3): PlayerBehavior.playerMesh (+496) -> Renderer::set_enabled, PLUS every Renderer under your player
//   (SetAllRenderers, defined after the il2cpp helpers). Local only: it only changes what YOUR screen draws. ----
static BOOL gInvisBad;
static void SetAllRenderers(void *p, BOOL vis);   // defined further down, after the il2cpp reflection helpers
static void InvisTick(void) {
    static BOOL applied;
    if (!gInvis && !applied) return;
    if (L.rendererField < 0) return;
    ICALL(f, "UnityEngine.Renderer::set_enabled"); if (!f) return;
    void *p = MyPlayer(); if (!p) return;
    void *rend = NULL; if (!SafeRead((char *)p + L.rendererField, &rend, 8) || !rend) return;
    if (!ObjIs(rend, "SkinnedMeshRenderer") && !ObjIs(rend, "MeshRenderer")) {
        gInvisBad = YES;
        SetAllRenderers(p, !gInvis);
        applied = gInvis;
        return;
    }
    gInvisBad = NO;
    ((void (*)(void *, BOOL))f)(rend, !gInvis);
    SetAllRenderers(p, !gInvis);   // v18.3: also every other renderer on the model (weapons, hair, clothes, etc.)
    applied = gInvis;
}

// ---- FOV: Camera get/set_fieldOfView icalls. gFOV < 0 = leave the game's own FOV alone (original is restored when you go back to -1). ----
static void FOVTick(void) {
    static BOOL applied; static float orig;
    if (gFOV < 0 && !applied) return;
    ICALL(sf, "UnityEngine.Camera::set_fieldOfView"); ICALL(gf, "UnityEngine.Camera::get_fieldOfView"); void *cam = MainCam();
    if (!sf || !gf || !cam) return;
    if (gFOV >= 0) { if (!applied) { orig = ((float (*)(void *))gf)(cam); applied = YES; } ((void (*)(void *, float))sf)(cam, gFOV); }
    else { ((void (*)(void *, float))sf)(cam, orig); applied = NO; }
}

// ---- Lock Respawn Position: remembers where you are; the moment your health goes from dead (<=0) to alive you are put back there. ----
static void LockRespawnCapture(void) {
    void *p = MyPlayer(); if (!p) return;
    gLockedRespawn = GetPos(GetTransform(p)); gHaveLockedRespawn = YES;
}
static void LockRespawnTick(void) {
    static int prevHp = 1, hold;
    if (!gLockRespawn || !gHaveLockedRespawn) { prevHp = 1; hold = 0; return; }
    void *p = MyPlayer(); if (!p) return;
    int hp = 1; if (!SafeRead((char *)p + L.hp, &hp, 4)) return;
    if (prevHp <= 0 && hp > 0) hold = 20;   // just respawned: keep putting you back for ~0.4 s so the game's own spawn can't win
    prevHp = hp;
    if (hold > 0) { hold--; void *t = GetTransform(p); if (t) SetPos(t, gLockedRespawn); }
}

// ---- Cars (6.5.6). Offsets verified from the field-offset table + your CHECK ALL / float dumps (identical on both builds):
//   PlayerBehavior: currentCar +696, nearestCar +512, carIWantGet +704, damageFromCar +667
//   CarBehavior   : BasicInput +760, RCCcar +824, initialMaxSpeed +832, initialEngineTorque +836, jumpForce +1064
//   RCC_CarControllerV3: gearSpeed[] +216, engineTorque +224, defMaxSpeed +280, maxspeed +284,
//                        gasInput +488, brakeInput +492, handbrakeInput +504, turboBoost +732, NoS +736, NoSConsumption +740, NoSRegenerateTime +744 ----
#define OFF_RCC_GEAR 216
#define OFF_RCC_TORQUE 224
#define OFF_RCC_DEFMAX 280
#define OFF_RCC_MAXSPD 284
#define OFF_RCC_GAS 488
#define OFF_RCC_BRAKE 492
#define OFF_RCC_NOS 736
#define OFF_RCC_NOSUSE 740
#define OFF_RCC_NOSREGEN 744
#define OFF_CAR_INITSPD 832
#define OFF_CAR_INITTQ 836
#define OFF_NEARCAR 512   // PlayerBehavior.nearestCar
#define OFF_WANTCAR 704   // PlayerBehavior.carIWantGet
#define SPEED_PUSH 8.0f   // extra forward acceleration (m/s^2) per +1.0 of the speed multiplier, while gas is held
#define SPEED_CAP 1000.f  // never push beyond this many m/s
#define JUMP_BASE 7.0f    // m/s of upward speed per 1.0 of the car jump multiplier (JUMP button)
static BOOL gCarJumpOn, gCarSpeedOn, gSteal; static float gCarJumpMult = 1.f, gCarSpeedMult = 1.f;
static BOOL gNitroOn, gNitroHeld; static float gNitroAccel = 40.f;
static BOOL SaneF(float v) { return v == v && fabsf(v) > 0.001f && fabsf(v) < 1e6f; }
static BOOL RdF(void *b, int off, float *o) { return b && SafeRead((char *)b + off, o, 4) && SaneF(*o); }
static void WrF(void *b, int off, float v) { float t; if (b && SafeRead((char *)b + off, &t, 4)) *(float *)((char *)b + off) = v; }
static void *CurCar(void) {
    void *p = MyPlayer(); if (!p || L.carJumpBase < 0) return NULL;
    void *c = NULL;
    if (!SafeRead((char *)p + L.carJumpBase, &c, 8) || !c || !ObjIs(c, "CarBehavior")) return NULL;
    return c;
}
static void *RccOf(void *car) {
    void *r = NULL;
    if (!car || L.carSpeedOff < 0 || !SafeRead((char *)car + L.carSpeedOff, &r, 8) || !r) return NULL;
    char n[16]; ClassName(r, n);
    if (strncmp(n, "RCC_CarControll", 15)) return NULL;   // name check matches any version suffix
    return r;
}
// The car's Rigidbody (RCC.rigid): found by class name so no hard-coded offset is needed.
static void *RigOf(void *r) {
    static int off = -1;
    if (!r) return NULL;
    void *p = NULL;
    if (off >= 0) { if (SafeRead((char *)r + off, &p, 8) && p && ObjIs(p, "Rigidbody")) return p; off = -1; }
    for (int o = 24; o < 200; o += 8) {
        p = NULL; if (!SafeRead((char *)r + o, &p, 8) || (uintptr_t)p < 0x100000000ULL) continue;
        char n[16]; ClassName(p, n);
        if (!strcmp(n, "Rigidbody")) { off = o; return p; }
    }
    return NULL;
}
static BOOL PhysOK(void) {
    return IcallAddr("UnityEngine.Rigidbody::INTERNAL_get_velocity") && IcallAddr("UnityEngine.Rigidbody::INTERNAL_set_velocity") && IcallAddr("UnityEngine.Rigidbody::INTERNAL_CALL_AddForce");
}
static BOOL RigVel(void *rb, V3 *v) { ICALL(g, "UnityEngine.Rigidbody::INTERNAL_get_velocity"); if (!g || !rb) return NO; ((void (*)(void *, V3 *))g)(rb, v); return YES; }
static BOOL RigSetVel(void *rb, V3 v) { ICALL(s, "UnityEngine.Rigidbody::INTERNAL_set_velocity"); if (!s || !rb) return NO; ((void (*)(void *, V3 *))s)(rb, &v); return YES; }
static void RigAccel(void *rb, V3 dir, float a) {   // ForceMode.Acceleration (5): mass-independent push
    ICALL(af, "UnityEngine.Rigidbody::INTERNAL_CALL_AddForce"); if (!af || !rb) return;
    V3 f = { dir.x * a, dir.y * a, dir.z * a }; ((void (*)(void *, V3 *, int))af)(rb, &f, 5);
}
static BOOL CarFwd(void *car, V3 *f) {
    void *t = GetTransform(car); if (!t) return NO;
    Q4 q = GetRot(t);
    f->x = 2 * (q.x * q.z + q.w * q.y); f->y = 2 * (q.y * q.z - q.w * q.x); f->z = 1 - 2 * (q.x * q.x + q.y * q.y);
    return YES;
}
// RCC gearSpeed is a float[] (IL2CPP array: length at +0x18, elements from +0x20). Used for display in CHECK ALL only.
static float *GearArr(void *r, int *n) {
    void *arr = NULL; long long len = 0;
    if (!r || !SafeRead((char *)r + OFF_RCC_GEAR, &arr, 8) || !arr || (uintptr_t)arr < 0x100000000ULL) return NULL;
    if (!SafeRead((char *)arr + 0x18, &len, 8) || len < 1 || len > 16) return NULL;
    for (long long i = 0; i < len; i++) { float t; if (!SafeRead((char *)arr + 0x20 + i * 4, &t, 4) || t != t || fabsf(t) > 1e5f) return NULL; }
    *n = (int)len; return (float *)((char *)arr + 0x20);
}
typedef struct { void *car; BOOL aj, as, hd, hi; float oj, om, od, oi; } CarSave;
static CarSave gCS;
static void CarRestoreSpeed(CarSave *z, void *c) {
    void *r = RccOf(c);
    if (r) { WrF(r, OFF_RCC_MAXSPD, z->om); if (z->hd) WrF(r, OFF_RCC_DEFMAX, z->od); }
    if (z->hi) WrF(c, OFF_CAR_INITSPD, z->oi);
    z->as = NO;
}
static void CarRestore(CarSave *z) {
    void *c = z->car;
    if (c && ObjIs(c, "CarBehavior")) {
        if (z->aj) WrF(c, L.carJumpOff, z->oj);
        if (z->as) CarRestoreSpeed(z, c);
    }
    memset(z, 0, sizeof *z);
}
// Vehicle speed: lifts the game's own top-speed limits (RCC maxspeed/defMaxSpeed and CarBehavior.initialMaxSpeed) by the multiplier and,
// while gas is held, adds forward acceleration so the car really gets there. Gears and torque are left alone (scaling them starved the RPM).
static void CarModsTick(void) {
    CarSave *z = &gCS;
    BOOL wj = gCarJumpOn && L.carJumpOff >= 0, ws = gCarSpeedOn && L.carSpeedOff >= 0;
    if (!wj && !ws && !z->aj && !z->as) return;
    void *c = CurCar();
    if (c != z->car) { CarRestore(z); z->car = c; }   // left the car or changed car: put the old one back first
    if (!c) return;
    float v = 0;
    if (wj) {   // jumpForce is only used by the game's own jump button (e.g. Rocket Ball); our JUMP button uses the multiplier directly
        if (RdF(c, L.carJumpOff, &v) || z->aj) {
            if (!z->aj) { z->oj = v; z->aj = YES; }
            WrF(c, L.carJumpOff, z->oj * gCarJumpMult);
        }
    } else if (z->aj) { WrF(c, L.carJumpOff, z->oj); z->aj = NO; }
    void *r = RccOf(c);
    if (ws && r) {
        float ms = 0;
        if (z->as || RdF(r, OFF_RCC_MAXSPD, &ms)) {
            if (!z->as) {
                z->om = ms; z->hd = RdF(r, OFF_RCC_DEFMAX, &z->od); z->hi = RdF(c, OFF_CAR_INITSPD, &z->oi); z->as = YES;
            }
            float m = gCarSpeedMult;
            WrF(r, OFF_RCC_MAXSPD, z->om * m);
            if (z->hd) WrF(r, OFF_RCC_DEFMAX, z->od * m);
            if (z->hi) WrF(c, OFF_CAR_INITSPD, z->oi * m);
            if (m > 1.001f && PhysOK()) {
                float gas = 0, brk = 0; V3 vel = {0}, fw;
                BOOL g = SafeRead((char *)r + OFF_RCC_GAS, &gas, 4) && gas == gas && gas > 0.1f && gas <= 1.5f;
                BOOL b = SafeRead((char *)r + OFF_RCC_BRAKE, &brk, 4) && brk == brk && brk > 0.1f && brk <= 1.5f;
                void *rb = RigOf(r);
                if (g && !b && rb && RigVel(rb, &vel) && CarFwd(c, &fw) && sqrtf(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z) < SPEED_CAP)
                    RigAccel(rb, fw, (m - 1.f) * SPEED_PUSH);
            }
        }
    } else if (z->as && !ws) CarRestoreSpeed(z, c);
}
// Nitro: while the on-screen NITRO button is held, push the car forward with the nitro power (m/s^2).
static void NitroTick(void) {
    if (!gNitroOn || !gNitroHeld || !PhysOK()) return;
    void *c = CurCar(); if (!c) return;
    void *r = RccOf(c); void *rb = RigOf(r); V3 vel = {0}, fw;
    if (!rb || !RigVel(rb, &vel) || !CarFwd(c, &fw)) return;
    if (sqrtf(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z) >= SPEED_CAP) return;
    RigAccel(rb, fw, gNitroAccel);
}
// Drift: while the on-screen DRIFT button is held, the car's handbrake input is forced to 1 (works on every car).
#define OFF_RCC_HAND 504   // RCC_CarControllerV3.handbrakeInput
static BOOL gDriftOn, gDriftHeld;
static void DriftTick(void) {
    if (!gDriftOn || !gDriftHeld) return;
    void *c = CurCar(); void *r = c ? RccOf(c) : NULL; if (!r) return;
    float t = 0; if (SafeRead((char *)r + OFF_RCC_HAND, &t, 4) && t == t && fabsf(t) < 10.f) *(float *)((char *)r + OFF_RCC_HAND) = 1.f;
}
// Car jump (JUMP button): adds upward speed = JUMP_BASE x the car jump multiplier.
static NSString *DoCarJump(void) {
    if (!PhysOK()) return @"Car jump button needs the newer 6.5.6 build";
    void *c = CurCar(); if (!c) return @"Sit in a car first";
    void *rb = RigOf(RccOf(c)); V3 v = {0};
    if (!rb || !RigVel(rb, &v)) return @"Car rigidbody not found";
    v.y += JUMP_BASE * gCarJumpMult; RigSetVel(rb, v);
    return @"Jump!";
}
// ---- Steal cars (v18.6). The game only fills nearestCar when its own trigger fires, so we find the nearest car ourselves: every live
//   CarBehavior (subclasses included, via KindOf) within 12 m. forward declarations: these are defined further down with the il2cpp helpers. ----
static BOOL KindOf(void *o, const char *nm);
static long long IL2LiveBehavioursEx(void **arr, BOOL activeOnly);
static BOOL IL2Ready(void);
static void *FindNearestCar(void) {
    void *p = MyPlayer(); if (!p || !IL2Ready()) return NULL;
    void *pt = GetTransform(p); if (!pt) return NULL;
    V3 pp = GetPos(pt);
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
    void *best = NULL; float bd = 12.f * 12.f;   // max grab distance: 12 m
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i);
        if (!o || !KindOf(o, "CarBehavior")) continue;
        void *t = GetTransform(o); if (!t) continue;
        V3 q = GetPos(t); float dx = q.x - pp.x, dy = q.y - pp.y, dz = q.z - pp.z, d = dx*dx + dy*dy + dz*dz;
        if (d < bd) { bd = d; best = o; }
    }
    return best;
}
// Steal cars: every 0.25 s points the game's own "nearest car" and "car I want to get into" at the nearest car, so the door button targets it.
static void StealTick(void) {
    static CFAbsoluteTime last;
    if (!gSteal || gVer != 656) return;
    void *p = MyPlayer(); if (!p) return;
    void *cur = NULL; if (!SafeRead((char *)p + L.carJumpBase, &cur, 8) || cur) return;   // already driving
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - last < 0.25) return; last = now;   // scan 4x/second, not every tick
    void *nc = FindNearestCar(); if (!nc) return;
    *(void **)((char *)p + OFF_NEARCAR) = nc;
    *(void **)((char *)p + OFF_WANTCAR) = nc;
}
// "Enter nearest car now": finds the nearest car, sets nearestCar + carIWantGet, then calls the game's own PlayerBehavior::GetInCar() (no arguments).
static NSString *EnterNearestCar(void) {
    if (gVer != 656) return @"Steal cars is 6.5.6 only";
    if (!gGetInCarAddr) return @"GetInCar address isn't verified for this build yet";
    void *p = MyPlayer(); if (!p) return @"No player yet - start a mission first";
    void *cur = NULL; SafeRead((char *)p + L.carJumpBase, &cur, 8);
    if (cur) return @"You are already in a car";
    void *nc = FindNearestCar(); if (!nc) return @"No car within 12 m";
    *(void **)((char *)p + OFF_NEARCAR) = nc;
    *(void **)((char *)p + OFF_WANTCAR) = nc;
    ((void (*)(void *, void *))G(gGetInCarAddr))(p, NULL); // PlayerBehavior::GetInCar()
    return @"Tried to enter the nearest car";
}
// Car offset scanner: lists player/car fields that point at Car* or RCC* objects, with their byte offsets.
static NSString *CarScan(void) {
    void *p = MyPlayer(); if (!p) return @"No player yet - start a mission first";
    NSMutableString *o = [NSMutableString string]; void *first = NULL;
    for (int off = 0; off < 1400; off += 8) {
        void *c = NULL; if (!SafeRead((char *)p + off, &c, 8) || (uintptr_t)c < 0x100000000ULL) continue;
        char n[16]; ClassName(c, n);
        if (strncmp(n, "Car", 3) && strncmp(n, "RCC", 3) && strncmp(n, "Titan", 5)) continue;
        [o appendFormat:@"player+%d=%s | ", off, n];
        if (!first && !strncmp(n, "CarBehavior", 11)) first = c;
    }
    if (first) for (int off = 0; off < 1400; off += 8) {
        void *c = NULL; if (!SafeRead((char *)first + off, &c, 8) || (uintptr_t)c < 0x100000000ULL) continue;
        char n[16]; ClassName(c, n);
        if (strncmp(n, "RCC", 3) && strncmp(n, "Basic", 5)) continue;
        [o appendFormat:@"car+%d=%s | ", off, n];
    }
    return o.length ? o : @"Nothing found - sit in a car first";
}
// Dumps plausible float fields of the RCC controller (which=0) or the CarBehavior (which=1). '*' marks values 30-500 (likely speed/torque).
static NSString *CarFloatDump(int which) {
    void *c = CurCar(); if (!c) return @"Sit in a car first";
    void *o = which == 0 ? RccOf(c) : c; if (!o) return @"RCC object not found - run Scan car offsets";
    NSMutableString *s = [NSMutableString string];
    for (int off = 0; off < (which == 0 ? 780 : 1400); off += 4) {
        float v = 0; if (!SafeRead((char *)o + off, &v, 4) || !SaneF(v)) continue;
        [s appendFormat:@"%d=%.4g%s ", off, v, (fabsf(v) >= 30 && fabsf(v) <= 500) ? "*" : ""];
    }
    return s.length ? s : @"No float fields found";
}
// Checks every mod on the Vehicles tab and reports what it can read.
static NSString *CarVerify(void) {
    void *p = MyPlayer(); if (!p) return @"No player yet - start a mission first";
    NSMutableString *s = [NSMutableString string]; char n[16];
    void *c = CurCar(); void *r = c ? RccOf(c) : NULL; float v = 0;
    [s appendFormat:@"Car (player+%d): %s | ", L.carJumpBase, c ? "OK" : "NOT IN CAR"];
    if (c && SafeRead((char *)c + L.carJumpOff, &v, 4)) [s appendFormat:@"jumpForce @%d = %.4g%s | ", L.carJumpOff, v, SaneF(v) ? "" : " (odd value)"];
    else [s appendFormat:@"jumpForce @%d: unreadable | ", L.carJumpOff];
    if (c && SafeRead((char *)c + OFF_CAR_INITSPD, &v, 4)) [s appendFormat:@"initialMaxSpeed @%d = %.4g | ", OFF_CAR_INITSPD, v];
    if (c && SafeRead((char *)c + OFF_CAR_INITTQ, &v, 4)) [s appendFormat:@"initialEngineTorque @%d = %.4g | ", OFF_CAR_INITTQ, v];
    [s appendFormat:@"RCC (car+%d): %s | ", L.carSpeedOff, r ? "OK" : "NOT FOUND"];
    if (r && SafeRead((char *)r + OFF_RCC_MAXSPD, &v, 4)) [s appendFormat:@"maxspeed @%d = %.4g%s | ", OFF_RCC_MAXSPD, v, SaneF(v) ? "" : " (odd value)"];
    if (r && SafeRead((char *)r + OFF_RCC_DEFMAX, &v, 4)) [s appendFormat:@"defMaxSpeed @%d = %.4g | ", OFF_RCC_DEFMAX, v];
    if (r && SafeRead((char *)r + OFF_RCC_TORQUE, &v, 4)) [s appendFormat:@"engineTorque @%d = %.4g | ", OFF_RCC_TORQUE, v];
    if (r && SafeRead((char *)r + OFF_RCC_GAS, &v, 4)) [s appendFormat:@"gasInput @%d = %.3g (hold gas and re-check: should be ~1) | ", OFF_RCC_GAS, v];
    if (r && SafeRead((char *)r + OFF_RCC_BRAKE, &v, 4)) [s appendFormat:@"brakeInput @%d = %.3g | ", OFF_RCC_BRAKE, v];
    if (r && SafeRead((char *)r + OFF_RCC_HAND, &v, 4)) [s appendFormat:@"handbrake @%d = %.3g (hold DRIFT and re-check: should be 1) | ", OFF_RCC_HAND, v];
    if (r && SafeRead((char *)r + OFF_RCC_NOS, &v, 4)) [s appendFormat:@"NoS @%d = %.4g | ", OFF_RCC_NOS, v];
    if (r && SafeRead((char *)r + OFF_RCC_NOSUSE, &v, 4)) [s appendFormat:@"NoSConsumption @%d = %.4g | ", OFF_RCC_NOSUSE, v];
    if (r && SafeRead((char *)r + OFF_RCC_NOSREGEN, &v, 4)) [s appendFormat:@"NoSRegen @%d = %.4g | ", OFF_RCC_NOSREGEN, v];
    int gn = 0; float *g = r ? GearArr(r, &gn) : NULL;
    if (g) { [s appendString:@"gearSpeed[] = "]; for (int i = 0; i < gn; i++) [s appendFormat:@"%.4g ", g[i]]; [s appendString:@"| "]; }
    else if (r) [s appendString:@"gearSpeed[]: not readable | "];
    [s appendFormat:@"Physics icalls (nitro/jump/speed push): %s | ", PhysOK() ? "OK" : "MISSING - older build, those features are off"];
    void *rb = r ? RigOf(r) : NULL; V3 vel = {0};
    [s appendFormat:@"Rigidbody: %s", rb ? "OK" : "NOT FOUND"];
    if (rb && RigVel(rb, &vel)) [s appendFormat:@" (speed %.1f m/s)", sqrtf(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z)];
    [s appendString:@" | "];
    unsigned char b = 9; BOOL okb = L.carDmg >= 0 && SafeRead((char *)p + L.carDmg, &b, 1);
    [s appendFormat:@"Anti-bulldoze byte @%d = %d %s | ", L.carDmg, b, (okb && b <= 1) ? "(ok)" : "(not a 0/1 flag)"];
    void *nc = NULL; SafeRead((char *)p + OFF_NEARCAR, &nc, 8); ClassName(nc, n);
    [s appendFormat:@"nearestCar @%d = %s | ", OFF_NEARCAR, nc ? n : "null (walk next to a car)"];
    void *wc = NULL; SafeRead((char *)p + OFF_WANTCAR, &wc, 8); ClassName(wc, n);
    [s appendFormat:@"carIWantGet @%d = %s | ", OFF_WANTCAR, wc ? n : "null"];
    void *cc = NULL; SafeRead((char *)p + L.carJumpBase, &cc, 8); ClassName(cc, n);
    [s appendFormat:@"currentCar = %s%s | ", cc ? n : "null", (cc && !strncmp(n, "TitanBehavior", 13)) ? " (Titan)" : ""];
    return s;
}

// ---- Titan (6.5.6). When you drive a Titan, PlayerBehavior.currentCar (+696) is a TitanBehavior. Offsets from the field-offset table:
//   TitanBehavior: titanController +712, initialMaxSpeed +900, mainWeaponsMaxTimeToReload +932, mainWeaponsCurrentTimeToReload +936,
//                  reloadMainWeaponsTime +940, reloadingMainWeapons +944 (bool), additionalWeaponsShootingTime +948,
//                  reloadAdditionalWeaponsTime +952, additionalWeaponsCurrentTimeToReload +956
//   TitanController: moveSpeed +32 ----
#define OFF_TB_CTRL 712
#define OFF_TB_INITSPD 900
#define OFF_TB_MAXRELOAD 932
#define OFF_TB_CURRELOAD 936
#define OFF_TB_RELOAD 940
#define OFF_TB_RELOADING 944
#define OFF_TB_ADDSHOOT 948
#define OFF_TB_ADDRELOAD 952
#define OFF_TB_ADDCUR 956
#define OFF_TC_MOVE 32
#define TITAN_RAPID 0.1f
static FMod gTitanSpeedMod;
static void *CurTitan(void) {
    void *p = MyPlayer(); if (!p || gVer != 656 || L.carJumpBase < 0) return NULL;
    void *c = NULL;
    if (!SafeRead((char *)p + L.carJumpBase, &c, 8) || !c || !ObjIs(c, "TitanBehavior")) return NULL;
    return c;
}
static const int kTRapid[4] = { OFF_TB_MAXRELOAD, OFF_TB_RELOAD, OFF_TB_ADDSHOOT, OFF_TB_ADDRELOAD };
typedef struct { void *t; BOOL as, ar; float spd, init, rp[4]; BOOL hs, hi, hr[4]; } TitanSave;
static TitanSave gTS;
static void TitanRestore(TitanSave *z) {
    void *t = z->t;
    if (t && ObjIs(t, "TitanBehavior")) {
        void *tc = NULL; SafeRead((char *)t + OFF_TB_CTRL, &tc, 8);
        if (z->as) { if (z->hs && tc && ObjIs(tc, "TitanController")) WrF(tc, OFF_TC_MOVE, z->spd); if (z->hi) WrF(t, OFF_TB_INITSPD, z->init); }
        if (z->ar) for (int i = 0; i < 4; i++) if (z->hr[i]) WrF(t, kTRapid[i], z->rp[i]);
    }
    memset(z, 0, sizeof *z);
}
static void TitanTick(void) {
    TitanSave *z = &gTS;
    BOOL ws = gTitanSpeedMod.on && gVer == 656, wr = gTitanRapid && gVer == 656, wa = gTitanAmmo && gVer == 656;
    if (!ws && !wr && !wa && !z->as && !z->ar) return;
    void *t = CurTitan();
    if (t != z->t) { TitanRestore(z); z->t = t; }   // left the Titan or changed Titan: put the old one back
    if (!t) return;
    void *tc = NULL; SafeRead((char *)t + OFF_TB_CTRL, &tc, 8);
    BOOL tcOk = tc && ObjIs(tc, "TitanController");
    if (ws && tcOk) {
        if (!z->as) { z->hs = RdF(tc, OFF_TC_MOVE, &z->spd); z->hi = RdF(t, OFF_TB_INITSPD, &z->init); z->as = (z->hs || z->hi); }
        float m = gTitanSpeedMod.val > 0 ? gTitanSpeedMod.val : 1.f;
        if (z->hs) WrF(tc, OFF_TC_MOVE, z->spd * m);
        if (z->hi) WrF(t, OFF_TB_INITSPD, z->init * m);
    } else if (z->as && !ws) {
        if (z->hs && tcOk) WrF(tc, OFF_TC_MOVE, z->spd);
        if (z->hi) WrF(t, OFF_TB_INITSPD, z->init);
        z->as = NO; z->hs = z->hi = NO;
    }
    if (wr) {
        if (!z->ar) { for (int i = 0; i < 4; i++) z->hr[i] = RdF(t, kTRapid[i], &z->rp[i]); z->ar = YES; }
        for (int i = 0; i < 4; i++) if (z->hr[i]) WrF(t, kTRapid[i], z->rp[i] * TITAN_RAPID);
    } else if (z->ar) {
        for (int i = 0; i < 4; i++) if (z->hr[i]) WrF(t, kTRapid[i], z->rp[i]);
        z->ar = NO; memset(z->hr, 0, sizeof z->hr);
    }
    if (wa) {
        unsigned char b = 0; float zero = 0.f, tmp;
        if (SafeRead((char *)t + OFF_TB_RELOADING, &b, 1) && b <= 1) *(unsigned char *)((char *)t + OFF_TB_RELOADING) = 0;
        if (SafeRead((char *)t + OFF_TB_CURRELOAD, &tmp, 4)) *(float *)((char *)t + OFF_TB_CURRELOAD) = zero;
        if (SafeRead((char *)t + OFF_TB_ADDCUR, &tmp, 4)) *(float *)((char *)t + OFF_TB_ADDCUR) = zero;
    }
}

static int WeaponSlots(void **vals) {
    void *p = MyPlayer(), *wm = NULL, *dict = NULL, *v = NULL; int n = 0;
    if (!p || !SafeRead((char *)p + L.pWM, &wm, 8) || !wm || !SafeRead((char *)wm + L.wmSlots, &dict, 8) || !dict ||
        !SafeRead((char *)dict + 40, &v, 8) || !v || !SafeRead((char *)dict + 56, &n, 4) || n <= 0 || n > 16) return 0;
    *vals = v; return n;
}

// applied bits: 1 = one shot, 2 = rapid rate, 4 = spread, 8 = rapid bullets, 16 = ammo lock
typedef struct { float o[6]; int applied; int bo[2]; int ao[2]; } WSave;
static NSMutableDictionary *gWSave;
static void WRead(void *w, WSave *z) {
    int offs[6] = { L.wDmg, L.wTbs, L.wSpread, L.wMin, L.wMax, L.wGrowth };
    for (int i = 0; i < 6; i++) { z->o[i] = 0; SafeRead((char *)w + offs[i], &z->o[i], 4); }
    z->bo[0] = z->bo[1] = 0;
    if (L.wBul > 0) { SafeRead((char *)w + L.wBul, &z->bo[0], 4); SafeRead((char *)w + L.wCBul, &z->bo[1], 4); }
    z->ao[0] = z->ao[1] = 0;
    SafeRead((char *)w + L.mch, &z->ao[0], 4); SafeRead((char *)w + L.mam, &z->ao[1], 4);
}
static void WPut(void *w, int idx, float v) {
    int offs[6] = { L.wDmg, L.wTbs, L.wSpread, L.wMin, L.wMax, L.wGrowth }; float t;
    if (SafeRead((char *)w + offs[idx], &t, 4)) *(float *)((char *)w + offs[idx]) = v;
}
static void WPutI(void *w, int off, int v) {
    int t; if (off > 0 && SafeRead((char *)w + off, &t, 4)) *(int *)((char *)w + off) = v;
}
static void WeaponModsTick(void) {
    BOOL any = gRapid || gNoSpread || gSuperSpread || gOneShot || gAmmo;
    if (!gWSave) gWSave = [NSMutableDictionary dictionary];
    if (!any && !gWSave.count) return;
    void *vals = NULL; int n = WeaponSlots(&vals);
    for (int i = 0; i < n; i++) {
        void *slot = ArrAt(vals, i), *w = NULL;
        if (!slot || !SafeRead((char *)slot + 40, &w, 8) || !w) continue;
        NSValue *key = [NSValue valueWithPointer:w];
        NSMutableData *d = gWSave[key]; WSave *sv = d ? (WSave *)d.mutableBytes : NULL;
        if (!sv && any) { WSave z; memset(&z, 0, sizeof z); WRead(w, &z); d = [NSMutableData dataWithBytes:&z length:sizeof z]; gWSave[key] = d; sv = (WSave *)d.mutableBytes; }
        if (!sv) continue;
        if (gOneShot) { WPut(w, 0, 99999999.f); sv->applied |= 1; }
        else if (sv->applied & 1) { WPut(w, 0, sv->o[0]); sv->applied &= ~1; }
        if (gRapid) { WPut(w, 1, MAX(sv->o[1] * 0.2f, 0.02f)); sv->applied |= 2; }
        else if (sv->applied & 2) { WPut(w, 1, sv->o[1]); sv->applied &= ~2; }
        if (gNoSpread || gSuperSpread) {
            float v = gNoSpread ? 0.f : 30.f;
            WPut(w, 2, v); WPut(w, 3, v); WPut(w, 4, v); WPut(w, 5, 0.f); sv->applied |= 4;
        } else if (sv->applied & 4) { for (int k = 2; k < 6; k++) WPut(w, k, sv->o[k]); sv->applied &= ~4; }
        if (gRapid && L.wBul > 0 && sv->bo[0] > 0 && sv->bo[0] < 1000) { WPutI(w, L.wBul, RAPID_BULLETS); WPutI(w, L.wCBul, RAPID_BULLETS); sv->applied |= 8; }
        else if (sv->applied & 8) { WPutI(w, L.wBul, sv->bo[0]); WPutI(w, L.wCBul, sv->bo[1]); sv->applied &= ~8; }
        if (gAmmo) {   // EVERY weapon in your slots, clip AND reserve, current AND max, always 999/999
            WPutI(w, L.mch, AMMO_LOCK); WPutI(w, L.ch, AMMO_LOCK);   // clip 999/999
            WPutI(w, L.mam, AMMO_LOCK); WPutI(w, L.am, AMMO_LOCK);   // reserve 999/999
            sv->applied |= 16;
        } else if (sv->applied & 16) {
            int c = 0;
            WPutI(w, L.mch, sv->ao[0]); if (SafeRead((char *)w + L.ch, &c, 4) && c > sv->ao[0]) WPutI(w, L.ch, sv->ao[0]);
            WPutI(w, L.mam, sv->ao[1]); if (SafeRead((char *)w + L.am, &c, 4) && c > sv->ao[1]) WPutI(w, L.am, sv->ao[1]);
            sv->applied &= ~16;
        }
        if (!any && !sv->applied) [gWSave removeObjectForKey:key];
    }
}

// ---- Free camera X/Y/Z (v18.3): the General-tab "Free camera X/Y/Z - / +" buttons add to gCamOff, and CamTick keeps the main camera at
//   (the game's own camera position + that offset) every 20 ms. If the game moves the camera itself, the new position becomes the base.
//   When all three offsets are back at 0 the camera is simply left on the game's position. ----
static float gCamOff[3]; static BOOL gCamActive; static V3 gCamBase, gCamLast; static void *gCamT;
static void CamTick(void) {
    BOOL nz = gCamOff[0] != 0 || gCamOff[1] != 0 || gCamOff[2] != 0;
    if (!nz && !gCamActive) return;
    void *cam = MainCam(); void *t = cam ? GetTransform(cam) : NULL; if (!t) return;
    V3 cur = GetPos(t);
    float dx = cur.x - gCamLast.x, dy = cur.y - gCamLast.y, dz = cur.z - gCamLast.z;
    if (t != gCamT || !gCamActive || dx*dx + dy*dy + dz*dz > 1e-6f) { gCamT = t; gCamBase = cur; }  // game moved it: new base
    gCamActive = YES;
    V3 n = { gCamBase.x + gCamOff[0], gCamBase.y + gCamOff[1], gCamBase.z + gCamOff[2] };
    SetPos(t, n); gCamLast = n;
    if (!nz) gCamActive = NO;   // offsets back to 0: camera was just put back on the game's position
}

// runs every 20 ms: weapons + ammo + the vehicle/Titan/respawn/nitro/drift/player-scale/jetpack/fly/auto-shoot/telekill hooks so the game
// can't overwrite them between the slower 0.1 s ticks
static void PlayerScaleTick(void);   // defined further down with the size sliders
static void TelekillMove(void);      // Telekill (defined further down)
static void FlyTick(void);           // Fly (defined further down)
static void AutoShootTick(void);     // Auto shoot (defined further down)
static void AmmoAllTick(void);       // Infinite ammo on every live weapon (defined further down)
static void NameHoldTick(void);      // v19.3: keeps props.nickname on your name (defined further down)
static void FastTick(void) { WeaponModsTick(); AmmoAllTick(); CarModsTick(); NitroTick(); DriftTick(); TitanTick(); LockRespawnTick(); PlayerScaleTick(); FlyTick(); AutoShootTick(); TelekillMove(); CamTick(); NameHoldTick(); if (gJet) JetTick(); }

// ===================== REAL IL2CPP REFLECTION (6.5.6 only - both builds export the full embedding API) =====================
// Confirmed present in the standard binary's dyld export trie: domain_get, domain_assembly_open, assembly_get_image, class_from_name,
// class_get_type, type_get_object, class_get_methods, method_get_name, method_get_param_count, runtime_invoke, string_new,
// class_get_parent, class_get_fields, field_get_name, field_get_type, field_get_offset, field_get_flags, type_get_type,
// object_get_class, class_get_name. This lets the lobby-name scan work the same way the old 4.4.1 LobbyRename did, but through the
// real embedding API instead of hand-walking Il2CppClass, so it needs no struct-layout offsets at all.
typedef struct { void *(*domain_get)(void); void *(*domain_assembly_open)(void *, const char *); void *(*assembly_get_image)(void *);
    void *(*class_from_name)(void *, const char *, const char *); void *(*class_get_type)(void *); void *(*type_get_object)(void *);
    void *(*class_get_methods)(void *, void **); const char *(*method_get_name)(void *); unsigned (*method_get_param_count)(void *);
    void *(*runtime_invoke)(void *, void *, void **, void **); void *(*string_new)(const char *); void *(*class_get_parent)(void *);
    void *(*class_get_fields)(void *, void **); const char *(*field_get_name)(void *); void *(*field_get_type)(void *);
    size_t (*field_get_offset)(void *); int (*field_get_flags)(void *); int (*type_get_type)(void *);
    void *(*object_get_class)(void *); const char *(*class_get_name)(void *); BOOL ok, tried; } IL2Api;
static IL2Api gIL2;
static BOOL IL2Ready(void) {
    if (gVer != 656) return NO;
    if (gIL2.tried) return gIL2.ok;
    gIL2.tried = YES;
#define DL(f) (*(void **)&gIL2.f = dlsym(RTLD_DEFAULT, "il2cpp_" #f))
    BOOL ok = DL(domain_get) && DL(domain_assembly_open) && DL(assembly_get_image) && DL(class_from_name) && DL(class_get_type) &&
        DL(type_get_object) && DL(class_get_methods) && DL(method_get_name) && DL(method_get_param_count) && DL(runtime_invoke) &&
        DL(string_new) && DL(class_get_parent) && DL(class_get_fields) && DL(field_get_name) && DL(field_get_type) &&
        DL(field_get_offset) && DL(field_get_flags) && DL(type_get_type) && DL(object_get_class) && DL(class_get_name);
#undef DL
    gIL2.ok = ok; return ok;
}
static void *IL2Image(const char *asmName) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithUTF8String:asmName];
    NSValue *cv = cache[key]; if (cv) return cv.pointerValue;
    void *dom = gIL2.domain_get(); if (!dom) return NULL;
    void *img = NULL; char dll[160]; snprintf(dll, sizeof dll, "%s.dll", asmName);
    const char *tries[2] = { asmName, dll };
    for (int i = 0; i < 2 && !img; i++) { void *a = gIL2.domain_assembly_open(dom, tries[i]); if (a) img = gIL2.assembly_get_image(a); }
    if (!img) {   // fall back to the image of a class in your player's inheritance chain whose assembly name matches
        static const char *(*cgan)(void *); static void *(*cgi)(void *); static BOOL ld;
        if (!ld) { ld = YES; *(void **)&cgan = dlsym(RTLD_DEFAULT, "il2cpp_class_get_assemblyname"); *(void **)&cgi = dlsym(RTLD_DEFAULT, "il2cpp_class_get_image"); }
        void *pl = MyPlayer();
        if (pl && cgan && cgi) for (void *k = gIL2.object_get_class(pl); k && !img; k = gIL2.class_get_parent(k)) { const char *an = cgan(k); if (an && strstr(an, asmName)) img = cgi(k); }
    }
    if (img) cache[key] = [NSValue valueWithPointer:img];
    return img;
}
static void *IL2FindMethod(void *klass, const char *name, int paramCount) {
    void *it = NULL, *m;
    while ((m = gIL2.class_get_methods(klass, &it))) {
        const char *n = gIL2.method_get_name(m);
        if (n && !strcmp(n, name) && (paramCount < 0 || (int)gIL2.method_get_param_count(m) == paramCount)) return m;
    }
    return NULL;
}
// v18.3: Invisibility helper (declared near InvisTick). Calls Component.GetComponentsInChildren(Type, bool includeInactive) with
// typeof(Renderer) on your player and sets every returned Renderer enabled/disabled. Local only - changes what YOUR screen draws.
static void SetAllRenderers(void *p, BOOL vis) {
    static void *m, *rt; static BOOL tried;
    ICALL(sf, "UnityEngine.Renderer::set_enabled"); if (!sf || !p || !IL2Ready()) return;
    if (!tried) {
        tried = YES;
        void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
        void *rk = img ? gIL2.class_from_name(img, "UnityEngine", "Renderer") : NULL;
        if (rk) { void *ty = gIL2.class_get_type(rk); if (ty) rt = gIL2.type_get_object(ty); }
        void *ck = img ? gIL2.class_from_name(img, "UnityEngine", "Component") : NULL;
        if (ck) m = IL2FindMethod(ck, "GetComponentsInChildren", 2);
    }
    if (!m || !rt) return;
    BOOL inc = YES; void *args[2] = { rt, &inc }, *exc = NULL;
    void *arr = gIL2.runtime_invoke(m, p, args, &exc);
    long long n = 0;
    if (exc || !arr || !SafeRead((char *)arr + 0x18, &n, 8) || n <= 0 || n > 500) return;
    for (long long i = 0; i < n; i++) { void *r = ArrAt(arr, i); if (r) ((void (*)(void *, BOOL))sf)(r, vis); }
}
// Every live MonoBehaviour-derived object in the game right now (lobby UI included), via the real UnityEngine.Object.FindObjectsOfType(Type)
// (falling back to Resources.FindObjectsOfTypeAll, which also catches inactive objects). Returns the count; *arr is the managed array.
// activeOnly = YES prefers FindObjectsOfType (active scene objects, never prefabs/assets) - used to find live weapons and cars - but
// v18.5: if that active-only scan finds nothing, it falls back to FindObjectsOfTypeAll anyway.
static long long IL2LiveBehavioursEx(void **arr, BOOL activeOnly) {
    *arr = NULL; if (!IL2Ready()) return 0;
    static void *mbType, *objKlass, *resKlass, *findM, *findAllM; static CFAbsoluteTime lastTry;
    if (!mbType && CFAbsoluteTimeGetCurrent() - lastTry > 2.0) {   // v18.9: retry every 2 s until it works (used to give up forever after one failure)
        lastTry = CFAbsoluteTimeGetCurrent();
        void *imgUE = IL2Image("UnityEngine"); if (!imgUE) imgUE = IL2Image("UnityEngine.CoreModule");
        void *mbKlass = imgUE ? gIL2.class_from_name(imgUE, "UnityEngine", "MonoBehaviour") : NULL;
        if (mbKlass) { void *ty = gIL2.class_get_type(mbKlass); if (ty) mbType = gIL2.type_get_object(ty); }
        objKlass = imgUE ? gIL2.class_from_name(imgUE, "UnityEngine", "Object") : NULL;
        resKlass = imgUE ? gIL2.class_from_name(imgUE, "UnityEngine", "Resources") : NULL;
        if (objKlass) findM = IL2FindMethod(objKlass, "FindObjectsOfType", 1);
        if (resKlass) findAllM = IL2FindMethod(resKlass, "FindObjectsOfTypeAll", 1);
    }
    if (!mbType) return 0;
    void *exc = NULL; void *ret = NULL; void *args[1] = { mbType };
    if (!activeOnly && findAllM) { exc = NULL; ret = gIL2.runtime_invoke(findAllM, NULL, args, &exc); if (exc) ret = NULL; }
    if (!ret && findM) { exc = NULL; ret = gIL2.runtime_invoke(findM, NULL, args, &exc); if (exc) ret = NULL; }
    if (!ret && activeOnly && findAllM) { exc = NULL; ret = gIL2.runtime_invoke(findAllM, NULL, args, &exc); if (exc) ret = NULL; }   // v18.5 fallback
    if (!ret) return 0;
    long long len = 0;
    if (!SafeRead((char *)ret + 0x18, &len, 8) || len <= 0 || len > 20000) return 0;
    *arr = ret; return len;
}
static long long IL2LiveBehaviours(void **arr) { return IL2LiveBehavioursEx(arr, NO); }
typedef void (^StrFieldCB)(void *obj, void *klass, const char *fname, size_t off, void *strPtr);
static void IL2EachStringField(void *obj, StrFieldCB cb) {
    void *k = gIL2.object_get_class(obj); if (!k) return;
    for (int depth = 0; k && depth < 12; depth++, k = gIL2.class_get_parent(k)) {
        void *iter = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &iter))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;               // static - skip
            void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 14) continue;   // 14 = System.String
            size_t off = gIL2.field_get_offset(fi); if (off == 0 || off > 8192) continue;
            void *sp = NULL; if (!SafeRead((char *)obj + off, &sp, 8) || !sp) continue;
            cb(obj, k, gIL2.field_get_name(fi), off, sp);
        }
    }
}
// name helpers: call a static (1- or 2-string-arg) method by name, read a static string getter, push the name into PlayerPrefs "keyName" and
// Photon, and search a class and its parents for a method (used to find get_text/set_text on UI Text labels).
static void IL2StaticStr(void *img, const char *ns, const char *cls, const char *meth, NSString *a, NSString *b) {
    if (!img) return;
    void *k = gIL2.class_from_name(img, ns, cls); if (!k) return;
    void *m = IL2FindMethod(k, meth, b ? 2 : 1); if (!m) return;
    void *sa = gIL2.string_new(a.UTF8String), *sb = b ? gIL2.string_new(b.UTF8String) : NULL;
    void *args[2] = { sa, sb }, *exc = NULL; gIL2.runtime_invoke(m, NULL, args, &exc);
}
static NSString *IL2StaticGetStr(void *img, const char *ns, const char *cls, const char *meth) {
    if (!img) return nil;
    void *k = gIL2.class_from_name(img, ns, cls); if (!k) return nil;
    void *m = IL2FindMethod(k, meth, 0); if (!m) return nil;
    void *exc = NULL; void *r = gIL2.runtime_invoke(m, NULL, NULL, &exc);
    return exc ? nil : ReadMStr(r);
}
static void IL2PushName(NSString *n) {
    static NSString *lastPushed;
    if (!IL2Ready() || !n.length) return;
    if ([lastPushed isEqualToString:n]) return;   // only touch PlayerPrefs/Photon when the name changes
    if (!gOldNames) gOldNames = [NSMutableSet set];
    void *ue = IL2Image("UnityEngine"); if (!ue) ue = IL2Image("UnityEngine.CoreModule");
    const char *asms[2] = { "Assembly-CSharp-firstpass", "Assembly-CSharp" };
    for (int i = 0; i < 2; i++) {   // remember the name Photon currently has BEFORE replacing it, so the lobby text can be found
        void *img = IL2Image(asms[i]);
        NSString *c1 = IL2StaticGetStr(img, "", "PhotonNetwork", "get_playerName");
        NSString *c2 = IL2StaticGetStr(img, "", "PhotonNetwork", "get_NickName");
        if (c1.length && ![c1 isEqualToString:n]) [gOldNames addObject:c1];
        if (c2.length && ![c2 isEqualToString:n]) [gOldNames addObject:c2];
    }
    lastPushed = [n copy];
    IL2StaticStr(ue, "UnityEngine", "PlayerPrefs", "SetString", @"keyName", n);
    void *k = ue ? gIL2.class_from_name(ue, "UnityEngine", "PlayerPrefs") : NULL;
    void *sv = k ? IL2FindMethod(k, "Save", 0) : NULL; if (sv) { void *e = NULL; gIL2.runtime_invoke(sv, NULL, NULL, &e); }
    for (int i = 0; i < 2; i++) {   // Photon nickname (best effort)
        void *img = IL2Image(asms[i]);
        IL2StaticStr(img, "", "PhotonNetwork", "set_playerName", n, nil);
        IL2StaticStr(img, "", "PhotonNetwork", "set_NickName", n, nil);
    }
}
static void *IL2MethodUp(void *k, const char *nm, int pc) {
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) { void *m = IL2FindMethod(k, nm, pc); if (m) return m; }
    return NULL;
}
// KindOf: walks the whole il2cpp class hierarchy by name (v18.5). Used for cars, weapons and to skip other PlayerBehavior objects.
static BOOL KindOf(void *o, const char *nm) {
    void *k = gIL2.object_get_class(o);
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) { const char *n = gIL2.class_get_name(k); if (n && !strcmp(n, nm)) return YES; }
    return NO;
}
// Name fields the game uses for the player's own name (names from the metadata). These are overwritten whatever they currently hold.
static BOOL IsForcedNameField(const char *fn) {
    static const char *ok[] = { "lobbyname", "curnickname", "playernick", "floatingplayername", "mynickname", "myname", "playername", "nickname", "nick" };
    for (size_t i = 0; i < sizeof ok / sizeof ok[0]; i++) if (!strcasecmp(fn, ok[i])) return YES;
    return NO;
}
// Replaces every string field on every live MonoBehaviour that currently equals one of `olds` with `newName` (and forces the known
// own-name fields above, regardless of what they currently hold - even an empty string), then calls the object's own
// set_text/set_value/SetName setter so the UI actually redraws. Also reads get_text on every object that has one (UI Text / NGUI UILabel)
// and rewrites it through set_text if it shows an old name. Other PlayerBehavior objects (not yours) are skipped by the forced pass.
static int IL2LobbyRename(NSSet *olds, NSString *newName, int *objs) {
    *objs = 0; if (!IL2Ready()) return -1;
    void *arr = NULL; long long n = IL2LiveBehaviours(&arr); if (!arr) return -1;
    void *ns = gIL2.string_new(newName.UTF8String); if (!ns) return -1;
    void *myp = MyPlayer();
    __block int hits = 0;
    for (long long i = 0; i < n; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        __block BOOL any = NO;
        BOOL remotePlayer = (o != myp) && KindOf(o, "PlayerBehavior");
        IL2EachStringField(o, ^(void *obj, void *k, const char *fn, size_t off, void *sp) {
            NSString *cur = ReadMStr(sp);
            BOOL forced = fn && !remotePlayer && IsForcedNameField(fn);
            BOOL matched = cur.length && [olds containsObject:cur];
            if (!forced && !matched) return;                         // not a known old name and not a forced own-name field - leave it
            if (cur.length && [cur isEqualToString:newName]) return;  // already set to the new name
            *(void **)((char *)obj + off) = ns; hits++; any = YES;
            NSString *f = fn ? [NSString stringWithUTF8String:fn] : @"";
            const char *setter = NULL;
            if ([f rangeOfString:@"alue" options:NSCaseInsensitiveSearch].location != NSNotFound) setter = "set_value";
            else if ([f rangeOfString:@"ext" options:NSCaseInsensitiveSearch].location != NSNotFound) setter = "set_text";
            else if ([f rangeOfString:@"ame" options:NSCaseInsensitiveSearch].location != NSNotFound) setter = "SetName";
            if (setter) {
                void *mi = IL2FindMethod(k, setter, 1);
                if (mi) { void *exc = NULL; void *args[1] = { ns }; gIL2.runtime_invoke(mi, obj, args, &exc); }
            }
        });
        if (any) (*objs)++;
        if (olds.count) {   // UI Text / NGUI labels: read get_text, replace via set_text if it shows an old name
            void *kc = gIL2.object_get_class(o);
            void *gt = IL2MethodUp(kc, "get_text", 0), *st = gt ? IL2MethodUp(kc, "set_text", 1) : NULL;
            if (gt && st) {
                void *exc = NULL; void *cur = gIL2.runtime_invoke(gt, o, NULL, &exc);
                NSString *cs = exc ? nil : ReadMStr(cur);
                if (cs.length && [olds containsObject:cs]) {
                    void *args[1] = { ns }; exc = NULL; gIL2.runtime_invoke(st, o, args, &exc);
                    if (!exc) { hits++; (*objs)++; }
                }
            }
        }
    }
    return hits;
}

// ===================== v18.7 NAME: colours, real name box, Photon player =====================
// The game uses NGUI labels, so colour codes are [RRGGBB]text[-] (e.g. [FF0000]Red[-][00FF00]Green[-]).
static NSString *NameStripTags(NSString *s) {
    static NSRegularExpression *re;
    if (!re) re = [NSRegularExpression regularExpressionWithPattern:@"\\[([0-9A-Fa-f]{6}|-|/?[bBiIuUsS])\\]" options:0 error:nil];
    return [re stringByReplacingMatchesInString:s options:0 range:NSMakeRange(0, s.length) withTemplate:@""];
}
static unsigned NameLerp(const unsigned *p, int n, float t) {
    t = MIN(MAX(t, 0.f), 1.f); float x = t * (n - 1); int i = (int)x; if (i >= n - 1) return p[n - 1];
    float f = x - i; unsigned a = p[i], b = p[i + 1]; unsigned r = 0;
    for (int sh = 16; sh >= 0; sh -= 8) r |= (unsigned)(((a >> sh) & 255) * (1 - f) + ((b >> sh) & 255) * f) << sh;
    return r;
}
// style 0 = rainbow, 1 = fire, 2 = ice. One [RRGGBB] tag per visible character, closed with [-].
static NSString *NameColorize(NSString *text, int style) {
    NSString *plain = NameStripTags(text);
    static const unsigned fire[] = { 0xFF1E00, 0xFF6A00, 0xFFC400 }, ice[] = { 0x00E5FF, 0x2979FF, 0xB052FF };
    NSMutableArray *chars = [NSMutableArray array];
    [plain enumerateSubstringsInRange:NSMakeRange(0, plain.length) options:NSStringEnumerationByComposedCharacterSequences
                           usingBlock:^(NSString *sub, NSRange r, NSRange er, BOOL *stop) { [chars addObject:sub]; }];
    NSMutableString *out = [NSMutableString string]; int n = (int)chars.count;
    for (int k = 0; k < n; k++) {
        NSString *ch = chars[k];
        if ([ch isEqualToString:@" "]) { [out appendString:ch]; continue; }
        float t = n > 1 ? (float)k / (n - 1) : 0.f; unsigned c;
        if (style == 0) {
            CGFloat r = 0, g = 0, b = 0, a = 0; [[UIColor colorWithHue:t * 0.85 saturation:1 brightness:1 alpha:1] getRed:&r green:&g blue:&b alpha:&a];
            c = ((unsigned)(r * 255) << 16) | ((unsigned)(g * 255) << 8) | (unsigned)(b * 255);
        } else c = style == 1 ? NameLerp(fire, 3, t) : NameLerp(ice, 3, t);
        [out appendFormat:@"[%06X]%@", c & 0xFFFFFF, ch];
    }
    [out appendString:@"[-]"];
    return out;
}
static NSString *gPhWhy, *gRpcWhy;   // v19.3: why the Photon owner / RPC step failed
// v18.9: finds an object stored in a field of o whose class (or a parent) is named cls, e.g. the PhotonView cached on your PlayerBehavior.
static void *IL2FieldObjOfKind(void *o, const char *cls) {
    void *k = gIL2.object_get_class(o);
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 18) continue;   // 18 = class
            size_t off = gIL2.field_get_offset(fi); void *v = NULL;
            if (!off || off > 4096 || !SafeRead((char *)o + off, &v, 8) || !v || (uintptr_t)v < 0x100000000ULL) continue;
            { char cb[16]; ClassName(v, cb); if (!(cb[0] >= 'A' && cb[0] <= 'z')) continue; }   // v19.1: safe check before KindOf dereferences it
            if (KindOf(v, cls)) return v;
        }
    }
    return NULL;
}
static void *IL2PhotonViewOfPlayer(void *p) { return (p && IL2Ready()) ? IL2FieldObjOfKind(p, "PhotonView") : NULL; }
static BOOL IL2SetNameOnPlayerObj(void *pl, NSString *n) {
    static const char *setters[3] = { "set_name", "set_NickName", "set_nickName" };
    void *pk = gIL2.object_get_class(pl); void *ns = gIL2.string_new(n.UTF8String); if (!pk || !ns) return NO;
    for (int s = 0; s < 3; s++) {
        void *m = IL2MethodUp(pk, setters[s], 1); if (!m) continue;
        void *args[1] = { ns }, *exc = NULL; gIL2.runtime_invoke(m, pl, args, &exc);
        if (!exc) return YES;
    }
    return NO;
}
// Sets the LOCAL PhotonPlayer's name. Photon sends it to everyone in the room. Two routes:
//  A) your PlayerBehavior's PhotonView (found from a field) -> get_owner -> PhotonPlayer.set_name (needs a running match)
//  B) the PhotonNetwork class (assembly looked up by name, and through the PhotonView's own image) -> get_player -> set_name, plus set_playerName
static BOOL IL2SetPhotonPlayerName(NSString *n) {
    if (!IL2Ready() || !n.length) return NO;
    static const char *(*cgns)(void *); static void *(*cgi)(void *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&cgns = dlsym(RTLD_DEFAULT, "il2cpp_class_get_namespace"); *(void **)&cgi = dlsym(RTLD_DEFAULT, "il2cpp_class_get_image"); }
    BOOL ok = NO; void *pv = NULL; void *p = MyPlayer();
    if (p) pv = IL2PhotonViewOfPlayer(p);
    gPhWhy = nil;
    if (!pv) gPhWhy = p ? @"no PhotonView field on player" : @"no player yet";
    else {
        void *go = IL2MethodUp(gIL2.object_get_class(pv), "get_owner", 0);
        if (!go) gPhWhy = @"PhotonView has no get_owner";
        else {
            void *exc = NULL; void *pl = gIL2.runtime_invoke(go, pv, NULL, &exc);
            if (exc) gPhWhy = @"get_owner threw";
            else if (!pl) gPhWhy = @"owner is null";
            else if (IL2SetNameOnPlayerObj(pl, n)) ok = YES;
            else gPhWhy = [NSString stringWithFormat:@"owner class %s has no set_name/NickName", gIL2.class_get_name(gIL2.object_get_class(pl))];
        }
    }
    void *imgs[3] = { NULL, NULL, NULL }; const char *nss[2] = { "", NULL };
    if (pv && cgi) { void *pk = gIL2.object_get_class(pv); imgs[0] = cgi(pk); if (cgns) nss[1] = cgns(pk); }
    imgs[1] = IL2Image("Assembly-CSharp-firstpass"); imgs[2] = IL2Image("Assembly-CSharp");
    for (int i = 0; i < 3 && !ok; i++) {
        if (!imgs[i]) continue;
        for (int j = 0; j < 2; j++) {
            if (!nss[j]) continue;
            void *k = gIL2.class_from_name(imgs[i], nss[j], "PhotonNetwork"); if (!k) continue;
            void *gp = IL2FindMethod(k, "get_player", 0);
            if (gp) { void *exc = NULL; void *pl = gIL2.runtime_invoke(gp, NULL, NULL, &exc); if (!exc && pl && IL2SetNameOnPlayerObj(pl, n)) ok = YES; }
            void *sp = IL2FindMethod(k, "set_playerName", 1);
            if (sp) { void *args[1] = { gIL2.string_new(n.UTF8String) }, *exc = NULL; gIL2.runtime_invoke(sp, NULL, args, &exc); if (!exc) ok = YES; }
            if (ok) break;
        }
    }
    return ok;
}
// Does what typing in the game's own name box and pressing Enter does: finds the live NGUI UIInput whose text is one of your old names,
// sets its value to the new name and calls its own Submit(), so the game's own handler (save + send to server/Photon) runs.
// MUST run BEFORE IL2LobbyRename (that function would already change the box text, and then nothing would match).
static __attribute__((unused)) int IL2SubmitNameInputs(NSSet *olds, NSString *newName) {
    if (!IL2Ready() || !olds.count) return 0;
    void *arr = NULL; long long n = IL2LiveBehaviours(&arr); if (!arr) return 0;
    void *ns = gIL2.string_new(newName.UTF8String); if (!ns) return 0;
    int done = 0;
    for (long long i = 0; i < n; i++) {
        void *o = ArrAt(arr, i); if (!o || !KindOf(o, "UIInput")) continue;
        void *kc = gIL2.object_get_class(o);
        void *gv = IL2MethodUp(kc, "get_value", 0); if (!gv) gv = IL2MethodUp(kc, "get_text", 0);
        void *sv = IL2MethodUp(kc, "set_value", 1); if (!sv) sv = IL2MethodUp(kc, "set_text", 1);
        if (!gv || !sv) continue;
        void *exc = NULL; void *cur = gIL2.runtime_invoke(gv, o, NULL, &exc);
        NSString *cs = exc ? nil : ReadMStr(cur);
        if (!cs.length || ![olds containsObject:cs]) continue;      // only the name box, never other text boxes
        void *args[1] = { ns }; exc = NULL; gIL2.runtime_invoke(sv, o, args, &exc);
        if (exc) continue;
        void *sub = IL2MethodUp(kc, "Submit", 0);
        if (sub) { exc = NULL; gIL2.runtime_invoke(sub, o, NULL, &exc); }
        done++;
    }
    return done;
}

// ===================== v18.8 NAME: deeper methods =====================
// Why v18.7 could do nothing: it only touched INSTANCE string fields of live scripts and labels whose text matched a name it already knew.
// If the game keeps your name in a STATIC field, or the lobby label shows a name the mod never learned, nothing matched. v18.8 adds:
//  1) UI pass: every live NGUI UILabel/UIInput whose object name contains "nick" (or whose text is a known old name) is read (the name it shows is
//     learned as an old name) and rewritten; name inputs get characterLimit/validation zeroed, then the game's own Submit() runs.
//  2) Static pass: static string fields of name/profile/player-data classes that hold an old name (or are called *nick*) are overwritten.
//  3) RPC: PhotonView.RPC("setName", Others, name) on your player, so other players' copies of you run the game's own setName.
//  4) Name diagnostics button: writes what it can see to the Log tab so the next fix can be exact.
static NSString *gNameStatus, *gNameRep;
typedef struct { unsigned long (*image_get_class_count)(void *); void *(*image_get_class)(void *, unsigned long);
    void (*field_static_get_value)(void *, void *); void (*field_static_set_value)(void *, void *);
    void *(*array_new)(void *, unsigned long); void *(*get_corlib)(void); void *(*method_get_param)(void *, unsigned);
    const char *(*class_get_namespace)(void *); void *(*class_get_image)(void *);
    BOOL tried, ok; } IL2X;
static IL2X gX;
static BOOL IL2XReady(void) {
    if (!IL2Ready()) return NO;
    if (gX.tried) return gX.ok;
    gX.tried = YES;
    *(void **)&gX.image_get_class_count = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count");
    *(void **)&gX.image_get_class = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class");
    *(void **)&gX.field_static_get_value = dlsym(RTLD_DEFAULT, "il2cpp_field_static_get_value");
    *(void **)&gX.field_static_set_value = dlsym(RTLD_DEFAULT, "il2cpp_field_static_set_value");
    *(void **)&gX.array_new = dlsym(RTLD_DEFAULT, "il2cpp_array_new");
    *(void **)&gX.get_corlib = dlsym(RTLD_DEFAULT, "il2cpp_get_corlib");
    *(void **)&gX.method_get_param = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param");
    *(void **)&gX.class_get_namespace = dlsym(RTLD_DEFAULT, "il2cpp_class_get_namespace");
    *(void **)&gX.class_get_image = dlsym(RTLD_DEFAULT, "il2cpp_class_get_image");
    gX.ok = gX.array_new && gX.get_corlib && gX.method_get_param;   // v18.9: the static-field functions are NOT exported by this binary, so they are optional
    return gX.ok;
}
static BOOL NickishName(const char *s) {
    if (!s) return NO;
    static const char *no[] = { "key", "label", "prefab", "path", "button", "window", "random", "text", "default", "title" };
    for (size_t i = 0; i < sizeof no / sizeof no[0]; i++) if (strcasestr(s, no[i])) return NO;
    return strcasestr(s, "nick") || !strcasecmp(s, "playername") || !strcasecmp(s, "username") || !strcasecmp(s, "myname") || !strcasecmp(s, "lobbyname");
}
static BOOL NameClassOfInterest(const char *cn) {
    if (!cn) return NO;
    static const char *w[] = { "nick", "profile", "playerinfo", "userinfo", "userdata", "playerdata", "account", "lobbyplayer", "gamedata", "playercommon" };
    for (size_t i = 0; i < sizeof w / sizeof w[0]; i++) if (strcasestr(cn, w[i])) return YES;
    return NO;
}
static void IL2ZeroField(void *o, const char *name) {   // sets a 4-byte field (int / enum) to 0, e.g. UIInput.characterLimit
    void *k = gIL2.object_get_class(o);
    for (int d = 0; k && d < 8; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            const char *fn = gIL2.field_get_name(fi); if (!fn || strcmp(fn, name)) continue;
            size_t off = gIL2.field_get_offset(fi); int t;
            if (off && off < 4096 && SafeRead((char *)o + off, &t, 4)) *(int *)((char *)o + off) = 0;
            return;
        }
    }
}
// UI pass. aggressive = YES (you tapped Set name): also rewrites any label/input whose object name contains "nick", learns the text it showed,
// zeroes input limits and calls Submit(). aggressive = NO (background, every ~2.5 s): only rewrites text that equals a known old name.
static int IL2NameUIPass(NSMutableSet *olds, NSString *newName, NSMutableString *rep, BOOL aggressive) {
    if (!IL2Ready()) return -1;
    void *arr = NULL; long long n = IL2LiveBehaviours(&arr); if (!arr) return -1;
    void *ns = gIL2.string_new(newName.UTF8String); if (!ns) return -1;
    if (!gOldNames) gOldNames = [NSMutableSet set];
    int hits = 0;
    for (long long i = 0; i < n; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        BOOL isIn = KindOf(o, "UIInput") || KindOf(o, "InputField"), isLab = !isIn && (KindOf(o, "UILabel") || KindOf(o, "Text") || KindOf(o, "TextMeshProUGUI") || KindOf(o, "TextMeshPro"));
        if (!isIn && !isLab) continue;
        void *kc = gIL2.object_get_class(o);
        void *gv = IL2MethodUp(kc, "get_value", 0); if (!gv || !isIn) { void *g2 = IL2MethodUp(kc, "get_text", 0); if (g2) gv = g2; }
        void *sv = IL2MethodUp(kc, "set_value", 1); if (!sv || !isIn) { void *s2 = IL2MethodUp(kc, "set_text", 1); if (s2) sv = s2; }
        if (!gv || !sv) continue;
        void *exc = NULL; void *cur = gIL2.runtime_invoke(gv, o, NULL, &exc);
        NSString *cs = exc ? nil : ReadMStr(cur);
        NSString *go = NameOf(GOOf(o)).lowercaseString;
        BOOL nickGO = [go rangeOfString:@"nick"].location != NSNotFound;
        BOOL match = cs.length && [olds containsObject:cs];
        if (!match && !(aggressive && nickGO && cs.length)) continue;
        if ([cs isEqualToString:newName]) continue;
        if (aggressive && cs.length && cs.length <= 60 && ![cs hasSuffix:@":"] && !match) { [olds addObject:cs]; [gOldNames addObject:cs]; }   // learn what the lobby shows
        if (isIn && aggressive) { IL2ZeroField(o, "characterLimit"); IL2ZeroField(o, "validation"); }
        void *args[1] = { ns }; exc = NULL; gIL2.runtime_invoke(sv, o, args, &exc);
        if (exc) continue;
        if (isIn && aggressive) { void *sub = IL2MethodUp(kc, "Submit", 0); if (sub) { exc = NULL; gIL2.runtime_invoke(sub, o, NULL, &exc); } }
        hits++;
        [rep appendFormat:@"%@ '%@' was '%@' | ", isIn ? @"input" : @"label", go.length > 24 ? [go substringToIndex:24] : go, cs.length > 20 ? [cs substringToIndex:20] : cs];
    }
    return hits;
}
// Static pass. dry = YES only lists what it would change.
static int IL2StaticNameScan(NSSet *olds, NSString *newName, NSMutableString *rep, BOOL dry) {
    if (!IL2XReady() || !gX.image_get_class_count || !gX.image_get_class || !gX.field_static_get_value || !gX.field_static_set_value) return -1;   // not exported in this binary
    void *ns = gIL2.string_new(newName.UTF8String); if (!ns) return -1;
    const char *asms[2] = { "Assembly-CSharp", "Assembly-CSharp-firstpass" };
    int hits = 0;
    for (int a = 0; a < 2; a++) {
        void *img = IL2Image(asms[a]); if (!img) continue;
        unsigned long cnt = gX.image_get_class_count(img);
        for (unsigned long i = 0; i < cnt; i++) {
            void *k = gX.image_get_class(img, i); if (!k) continue;
            const char *cn = gIL2.class_get_name(k); if (!NameClassOfInterest(cn)) continue;   // only name/profile style classes (static init is triggered by the read)
            void *it = NULL, *fi;
            while ((fi = gIL2.class_get_fields(k, &it))) {
                int fl = gIL2.field_get_flags(fi); if (!(fl & 0x10) || (fl & 0x40)) continue;   // static, not const
                void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 14) continue;
                void *sp = NULL; gX.field_static_get_value(fi, &sp);
                NSString *cur = sp ? ReadMStr(sp) : nil; const char *fn = gIL2.field_get_name(fi);
                BOOL match = cur.length && [olds containsObject:cur];
                BOOL nick = NickishName(fn) && cur.length && ![cur hasPrefix:@"key"] && [cur rangeOfString:@"/"].location == NSNotFound;
                if (!match && !nick) continue;
                if ([cur isEqualToString:newName]) continue;
                [rep appendFormat:@"static %s.%s='%@' | ", cn, fn, cur.length > 16 ? [cur substringToIndex:16] : cur];
                if (dry) continue;
                gX.field_static_set_value(fi, ns);
                void *chk = NULL; gX.field_static_get_value(fi, &chk);
                if (chk != ns) { gX.field_static_set_value(fi, &ns); chk = NULL; gX.field_static_get_value(fi, &chk); }   // API takes the object or a pointer to it, depending on build
                if (chk == ns) hits++;
            }
        }
    }
    return hits;
}
// ===================== v19.0 NAME: find where the game really keeps your name =====================
// The game's own PlayerBehavior.get_Nick() returned the OLD name even after Set name, so the name lives somewhere the earlier passes never looked.
// IL2DeepWalk walks every object reachable from your player (fields, arrays, Dictionary/Hashtable entries; depth <= 3) and finds/overwrites
// every string equal to a known old name (including the game's current Nick). dry = YES only lists the paths (used by Name diagnostics).
static BOOL gNameManual;   // v19.1: YES only while you are tapping Set name; the deep walk and the Nick read never run automatically
static NSString *IL2GameNick(void *p) {
    if (!p || !IL2Ready()) return nil;
    void *k = gIL2.object_get_class(p);
    void *gn = IL2MethodUp(k, "get_Nick", 0); if (!gn) gn = IL2MethodUp(k, "get_nick", 0); if (!gn) return nil;
    void *exc = NULL; void *r = gIL2.runtime_invoke(gn, p, NULL, &exc);
    return exc ? nil : ReadMStr(r);
}
static void OldNamesSave(void) {
    NSMutableArray *a = [NSMutableArray array];
    for (NSString *x in gOldNames) if (x.length && x.length <= 300 && a.count < 30) [a addObject:x];
    [NSUserDefaults.standardUserDefaults setObject:a forKey:@"oe_oldnames"];
}
static BOOL DWStr(void *v) { return v && (uintptr_t)v > 0x100000000ULL && ObjIs(v, "String"); }
// v19.1: a pointer is only followed if its class name can be read safely (rejects raw struct data, freed memory, odd alignment)
static BOOL DWObj(void *v) {
    if (!v || (uintptr_t)v < 0x100000000ULL || ((uintptr_t)v & 7)) return NO;
    char b[16]; ClassName(v, b); return b[0] >= 'A' && b[0] <= 'z';
}
static int IL2DeepWalk(void *root, NSSet *targets, void *ns, NSMutableString *rep, BOOL dry, int maxDepth) {
    if (!root || !IL2Ready() || !targets.count) return 0;
    NSMutableArray *queue = [NSMutableArray array]; NSMutableSet *seen = [NSMutableSet set];
    [queue addObject:@[[NSValue valueWithPointer:root], @0, @"player"]];
    int hits = 0, visited = 0; __block int reported = 0;
    // hit(): compares the string at *slot (a pointer slot inside obj) with the targets and overwrites it
    BOOL (^hit)(void *, NSString *) = ^BOOL(void *slot, NSString *path) {
        void *sp = NULL; if (!SafeRead(slot, &sp, 8) || !DWStr(sp)) return NO;
        NSString *cur = ReadMStr(sp); if (!cur.length || ![targets containsObject:cur]) return NO;
        if (reported++ < 6) [rep appendFormat:@"%@='%@' | ", path.length > 40 ? [path substringFromIndex:path.length - 40] : path, cur.length > 14 ? [cur substringToIndex:14] : cur];
        if (!dry && ns) { *(void **)slot = ns; }
        return YES;
    };
    for (NSUInteger qi = 0; qi < queue.count && visited < 300; qi++) {
        NSArray *e = queue[qi]; void *o = [e[0] pointerValue]; int depth = [e[1] intValue]; NSString *path = e[2];
        if (!DWObj(o)) continue;
        if ([seen containsObject:e[0]]) continue; [seen addObject:e[0]]; visited++;
        void *k0 = gIL2.object_get_class(o); if (!k0) continue;
        const char *cn = gIL2.class_get_name(k0); if (!cn) continue;
        if (o != root && KindOf(o, "PlayerBehavior")) continue;   // never touch other players' objects
        BOOL dict = strcasestr(cn, "Dictionary") || strcasestr(cn, "Hashtable");
        for (void *k = k0; k && !dict; k = gIL2.class_get_parent(k)) { const char *pn = gIL2.class_get_name(k); if (pn && (strcasestr(pn, "Dictionary") || strcasestr(pn, "Hashtable"))) dict = YES; }
        for (void *k = k0; k; k = gIL2.class_get_parent(k)) {
            void *it = NULL, *fi;
            while ((fi = gIL2.class_get_fields(k, &it))) {
                if (gIL2.field_get_flags(fi) & 0x10) continue;
                void *ty = gIL2.field_get_type(fi); if (!ty) continue;
                int tt = gIL2.type_get_type(ty); size_t off = gIL2.field_get_offset(fi);
                if (!off || off > 8192) continue;
                const char *fn = gIL2.field_get_name(fi) ?: "?";
                NSString *np = [NSString stringWithFormat:@"%@.%s", path, fn];
                void *v = NULL; if (!SafeRead((char *)o + off, &v, 8) || !v || (uintptr_t)v < 0x100000000ULL) continue;
                if (tt == 14) { if (hit((char *)o + off, np)) hits++; continue; }
                if (tt == 29) {   // array: strings are compared, objects are queued
                    if (!DWObj(v)) continue;
                    long long len = 0; if (!SafeRead((char *)v + 0x18, &len, 8) || len <= 0 || len > 4096) continue;
                    if (dict && !strcmp(fn, "entries")) {   // Dictionary<K,V>.entries: Entry { int hash; int next; K key; V value } = 24 bytes
                        for (long long i = 0; i < len && i < 512; i++) {
                            char *ent = (char *)v + 0x20 + i * 24; void *key = NULL;
                            if (!SafeRead(ent + 8, &key, 8)) break;
                            NSString *ks = DWStr(key) ? ReadMStr(key) : nil;
                            if (hit(ent + 16, [NSString stringWithFormat:@"%@[%@]", np, ks ?: @"?"])) hits++;
                            else { void *val = NULL; if (SafeRead(ent + 16, &val, 8) && val && (uintptr_t)val > 0x100000000ULL && !DWStr(val) && depth < maxDepth && DWObj(val))
                                [queue addObject:@[[NSValue valueWithPointer:val], @(depth + 1), [NSString stringWithFormat:@"%@[%@]", np, ks ?: @"?"]]]; }
                        }
                        continue;
                    }
                    for (long long i = 0; i < len && i < 64; i++) {
                        void *ev = NULL; if (!SafeRead((char *)v + 0x20 + i * 8, &ev, 8) || !ev || (uintptr_t)ev < 0x100000000ULL) continue;
                        if (DWStr(ev)) { if (hit((char *)v + 0x20 + i * 8, [NSString stringWithFormat:@"%@[%lld]", np, i])) hits++; }
                        else if (depth < maxDepth && DWObj(ev)) [queue addObject:@[[NSValue valueWithPointer:ev], @(depth + 1), [NSString stringWithFormat:@"%@[%lld]", np, i]]];
                    }
                    continue;
                }
                if ((tt == 18 || tt == 21 || tt == 28) && depth < maxDepth && !DWStr(v) && DWObj(v)) [queue addObject:@[[NSValue valueWithPointer:v], @(depth + 1), np]];
            }
        }
    }
    return hits;
}

// v19.2: same walk, but started from EVERY live MonoBehaviour (lobby included) so it can find the profile/data object the game copies your name from.
static int IL2DeepWalkAll(NSSet *targets, void *ns, NSMutableString *rep, BOOL dry, int maxDepth, int cap) {
    if (!IL2Ready() || !targets.count) return 0;
    void *root = MyPlayer();
    NSMutableArray *queue = [NSMutableArray array]; NSMutableSet *seen = [NSMutableSet set];
    { void *ra = NULL; long long nr = IL2LiveBehaviours(&ra);
      for (long long i = 0; i < nr && ra && i < 3000; i++) {
          void *ro = ArrAt(ra, i); if (!DWObj(ro)) continue;
          const char *rn = gIL2.class_get_name(gIL2.object_get_class(ro));
          [queue addObject:@[[NSValue valueWithPointer:ro], @0, [NSString stringWithUTF8String:rn ?: "?"]]];
      } }
    int hits = 0, visited = 0; __block int reported = 0;
    // hit(): compares the string at *slot (a pointer slot inside obj) with the targets and overwrites it
    BOOL (^hit)(void *, NSString *) = ^BOOL(void *slot, NSString *path) {
        void *sp = NULL; if (!SafeRead(slot, &sp, 8) || !DWStr(sp)) return NO;
        NSString *cur = ReadMStr(sp); if (!cur.length || ![targets containsObject:cur]) return NO;
        if (![path hasPrefix:@"UILabel"] && ![path hasPrefix:@"UIInput"] && reported++ < 14) [rep appendFormat:@"%@='%@' | ", path.length > 40 ? [path substringFromIndex:path.length - 40] : path, cur.length > 14 ? [cur substringToIndex:14] : cur];
        if (!dry && ns) { *(void **)slot = ns; }
        return YES;
    };
    for (NSUInteger qi = 0; qi < queue.count && visited < cap; qi++) {
        NSArray *e = queue[qi]; void *o = [e[0] pointerValue]; int depth = [e[1] intValue]; NSString *path = e[2];
        if (!DWObj(o)) continue;
        if ([seen containsObject:e[0]]) continue; [seen addObject:e[0]]; visited++;
        void *k0 = gIL2.object_get_class(o); if (!k0) continue;
        const char *cn = gIL2.class_get_name(k0); if (!cn) continue;
        if (o != root && KindOf(o, "PlayerBehavior")) continue;   // never touch other players' objects
        BOOL dict = strcasestr(cn, "Dictionary") || strcasestr(cn, "Hashtable");
        for (void *k = k0; k && !dict; k = gIL2.class_get_parent(k)) { const char *pn = gIL2.class_get_name(k); if (pn && (strcasestr(pn, "Dictionary") || strcasestr(pn, "Hashtable"))) dict = YES; }
        for (void *k = k0; k; k = gIL2.class_get_parent(k)) {
            void *it = NULL, *fi;
            while ((fi = gIL2.class_get_fields(k, &it))) {
                if (gIL2.field_get_flags(fi) & 0x10) continue;
                void *ty = gIL2.field_get_type(fi); if (!ty) continue;
                int tt = gIL2.type_get_type(ty); size_t off = gIL2.field_get_offset(fi);
                if (!off || off > 8192) continue;
                const char *fn = gIL2.field_get_name(fi) ?: "?";
                NSString *np = [NSString stringWithFormat:@"%@.%s", path, fn];
                void *v = NULL; if (!SafeRead((char *)o + off, &v, 8) || !v || (uintptr_t)v < 0x100000000ULL) continue;
                if (tt == 14) { if (hit((char *)o + off, np)) hits++; continue; }
                if (tt == 29) {   // array: strings are compared, objects are queued
                    if (!DWObj(v)) continue;
                    long long len = 0; if (!SafeRead((char *)v + 0x18, &len, 8) || len <= 0 || len > 4096) continue;
                    if (dict && !strcmp(fn, "entries")) {   // Dictionary<K,V>.entries: Entry { int hash; int next; K key; V value } = 24 bytes
                        for (long long i = 0; i < len && i < 512; i++) {
                            char *ent = (char *)v + 0x20 + i * 24; void *key = NULL;
                            if (!SafeRead(ent + 8, &key, 8)) break;
                            NSString *ks = DWStr(key) ? ReadMStr(key) : nil;
                            if (hit(ent + 16, [NSString stringWithFormat:@"%@[%@]", np, ks ?: @"?"])) hits++;
                            else { void *val = NULL; if (SafeRead(ent + 16, &val, 8) && val && (uintptr_t)val > 0x100000000ULL && !DWStr(val) && depth < maxDepth && DWObj(val))
                                [queue addObject:@[[NSValue valueWithPointer:val], @(depth + 1), [NSString stringWithFormat:@"%@[%@]", np, ks ?: @"?"]]]; }
                        }
                        continue;
                    }
                    for (long long i = 0; i < len && i < 64; i++) {
                        void *ev = NULL; if (!SafeRead((char *)v + 0x20 + i * 8, &ev, 8) || !ev || (uintptr_t)ev < 0x100000000ULL) continue;
                        if (DWStr(ev)) { if (hit((char *)v + 0x20 + i * 8, [NSString stringWithFormat:@"%@[%lld]", np, i])) hits++; }
                        else if (depth < maxDepth && DWObj(ev)) [queue addObject:@[[NSValue valueWithPointer:ev], @(depth + 1), [NSString stringWithFormat:@"%@[%lld]", np, i]]];
                    }
                    continue;
                }
                if ((tt == 18 || tt == 21 || tt == 28) && depth < maxDepth && !DWStr(v) && DWObj(v)) [queue addObject:@[[NSValue valueWithPointer:v], @(depth + 1), np]];
            }
        }
    }
    return hits;
}

// Sends PhotonView.RPC("setName", PhotonTargets.Others, name) from your player, so other players run the game's own setName on their copy of you.
static BOOL IL2SendNameRPC(NSString *n) {
    gRpcWhy = nil;
    if (!IL2XReady() || !gX.array_new || !gX.get_corlib || !gX.method_get_param) { gRpcWhy = @"il2cpp array API missing"; return NO; }
    void *p = MyPlayer(); if (!p) { gRpcWhy = @"no player"; return NO; }
    void *pv = IL2PhotonViewOfPlayer(p); if (!pv) { gRpcWhy = @"no PhotonView"; return NO; }
    void *exc = NULL;
    void *rpc = NULL; int seen = 0;
    for (void *k = gIL2.object_get_class(pv); k && !rpc; k = gIL2.class_get_parent(k)) {
        void *it = NULL, *m;
        while ((m = gIL2.class_get_methods(k, &it))) {
            const char *mn = gIL2.method_get_name(m);
            if (!mn || strcmp(mn, "RPC")) continue;
            seen++;
            if (gIL2.method_get_param_count(m) != 3) continue;
            void *t1 = gX.method_get_param(m, 1);
            if (t1 && gIL2.type_get_type(t1) == 17) { rpc = m; break; }   // 17 = value type (the PhotonTargets enum), not the PhotonPlayer overload
        }
    }
    if (!rpc) { gRpcWhy = [NSString stringWithFormat:@"no RPC(string,enum,object[]) on PhotonView (%d RPC methods seen)", seen]; return NO; }
    void *corlib = gX.get_corlib(); void *ok = corlib ? gIL2.class_from_name(corlib, "System", "Object") : NULL; if (!ok) { gRpcWhy = @"System.Object not found"; return NO; }
    void *arr = gX.array_new(ok, 1); if (!arr) { gRpcWhy = @"array_new failed"; return NO; }
    void *sn = gIL2.string_new(n.UTF8String); if (!sn) { gRpcWhy = @"string_new failed"; return NO; }
    *(void **)((char *)arr + 0x20) = sn;
    int target = 1;   // PhotonTargets.Others
    void *args[3] = { gIL2.string_new("setName"), &target, arr };
    exc = NULL; gIL2.runtime_invoke(rpc, pv, args, &exc);
    if (exc) { gRpcWhy = @"RPC call threw"; return NO; }
    return YES;
}
static void DiagMethods(void *k, NSMutableString *s, int depth) {
    for (int d = 0; k && d < depth; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *m;
        while ((m = gIL2.class_get_methods(k, &it))) {
            const char *nm = gIL2.method_get_name(m); if (!nm) continue;
            if (strcasestr(nm, "nick") || strcasestr(nm, "name")) [s appendFormat:@"%s/%u ", nm, gIL2.method_get_param_count(m)];
        }
    }
}
// ===================== v19.3 NAME: prefs, server sync, hold =====================
static int IL2FieldOff(void *o, const char *name, int *ttOut) {
    void *k = gIL2.object_get_class(o);
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            const char *fn = gIL2.field_get_name(fi); if (!fn || strcmp(fn, name)) continue;
            void *ty = gIL2.field_get_type(fi); if (ttOut) *ttOut = ty ? gIL2.type_get_type(ty) : 0;
            return (int)gIL2.field_get_offset(fi);
        }
    }
    return -1;
}
// Rewrites every NSUserDefaults/PlayerPrefs STRING whose value is a known old name (whatever its key) and tells Unity's PlayerPrefs too.
static int PrefsRewrite(NSSet *olds, NSString *n, NSMutableString *rep, BOOL dry) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults; int hits = 0;
    NSDictionary *all = d.dictionaryRepresentation;
    void *ue = (!dry && IL2Ready()) ? IL2Image("UnityEngine") : NULL;
    for (NSString *k in all) {
        id v = all[k]; if (![v isKindOfClass:NSString.class]) continue;
        NSString *sv = v; if (![olds containsObject:sv] || [sv isEqualToString:n]) continue;
        [rep appendFormat:@"pref %@ | ", k.length > 24 ? [k substringToIndex:24] : k];
        if (dry) continue;
        [d setObject:n forKey:k]; hits++;
        if (ue) IL2StaticStr(ue, "UnityEngine", "PlayerPrefs", "SetString", k, n);
    }
    if (!dry) [d synchronize];
    return hits;
}
static NSString *PrefsNickKeys(void) {
    NSMutableString *r = [NSMutableString string]; int c = 0;
    NSDictionary *all = NSUserDefaults.standardUserDefaults.dictionaryRepresentation;
    for (NSString *k in all) {
        id v = all[k]; if (![v isKindOfClass:NSString.class]) continue; NSString *sv = v;
        BOOL kk = [k rangeOfString:@"nick" options:NSCaseInsensitiveSearch].location != NSNotFound || [k rangeOfString:@"name" options:NSCaseInsensitiveSearch].location != NSNotFound;
        if (!kk && ![gOldNames containsObject:sv]) continue;
        if (c++ >= 8) break;
        [r appendFormat:@"%@='%@' ", k.length > 22 ? [k substringToIndex:22] : k, sv.length > 14 ? [sv substringToIndex:14] : sv];
    }
    return r.length ? r : @"none ";
}
// The game's own server sync: BCWServer.playerNameToSync + updatePlayerDataRequested (fields from the IPA metadata).
static int IL2SyncServerName(NSString *n) {
    if (!IL2Ready()) return 0;
    void *arr = NULL; long long cnt = IL2LiveBehaviours(&arr); if (!arr) return 0;
    void *ns = gIL2.string_new(n.UTF8String); if (!ns) return 0;
    int done = 0;
    for (long long i = 0; i < cnt; i++) {
        void *o = ArrAt(arr, i); if (!DWObj(o) || !KindOf(o, "BCWServer")) continue;
        int tt = 0, off = IL2FieldOff(o, "playerNameToSync", &tt);
        if (off > 0 && tt == 14) { *(void **)((char *)o + off) = ns; done++; }
        int to = 0, ro = IL2FieldOff(o, "updatePlayerDataRequested", &to);
        if (ro > 0 && to == 2) *(unsigned char *)((char *)o + ro) = 1;
    }
    return done;
}
// Holds player.props.nickname on your name every 20 ms (offsets cached per object; the string is a never-freed fake string).
static void NameHoldTick(void) {
    if (!gName.length || gVer != 656 || !IL2Ready()) return;
    void *p = MyPlayer(); if (!p) return;
    static void *cp, *cprops; static int offProps = -1, offNick = -1;
    if (p != cp) { cp = p; cprops = NULL; offProps = IL2FieldOff(p, "props", NULL); offNick = -1; }
    if (offProps <= 0) return;
    void *props = NULL; if (!SafeRead((char *)p + offProps, &props, 8) || !DWObj(props)) return;
    if (props != cprops) { cprops = props; int tt = 0; offNick = IL2FieldOff(props, "nickname", &tt); if (tt != 14) offNick = -1; }
    if (offNick <= 0) return;
    void *cur = NULL; if (!SafeRead((char *)props + offNick, &cur, 8)) return;
    void *want = FakeStr(gName); if (want && cur != want) *(void **)((char *)props + offNick) = want;
}
static NSString *gBroadcastLast;   // v19.5
static BOOL SyncCandidate(const char *nm) {
    if (!nm) return NO;
    static const char *no[] = { "pos", "rot", "anim", "car", "health", "weapon", "shoot", "damage", "ammo", "team", "score", "skin", "money", "cash", "kill" };
    for (size_t i = 0; i < sizeof no / sizeof no[0]; i++) if (strcasestr(nm, no[i])) return NO;
    BOOL what = strcasestr(nm, "info") || strcasestr(nm, "nick") || strcasestr(nm, "name") || strcasestr(nm, "player");
    return (strcasestr(nm, "sync") && what) || (strcasestr(nm, "send") && (strcasestr(nm, "info") || strcasestr(nm, "nick") || strcasestr(nm, "name")));
}
// Calls the game's own 0-argument sync/send methods on your player (after props.nickname has been set), so ITS network code sends the name.
static NSString *IL2BroadcastName(void) {
    if (gVer != 656 || !IL2Ready()) return @"6.5.6 only";
    void *p = MyPlayer(); if (!p) return @"Join a match first";
    NameHoldTick();
    NSMutableString *r = [NSMutableString string]; int called = 0;
    void *k = gIL2.object_get_class(p);
    for (int d = 0; k && d < 7; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *m;
        while ((m = gIL2.class_get_methods(k, &it))) {
            const char *nm = gIL2.method_get_name(m);
            if (!SyncCandidate(nm) || gIL2.method_get_param_count(m) != 0) continue;
            void *exc = NULL; gIL2.runtime_invoke(m, p, NULL, &exc);
            NSString *why = @"";
            if (exc) {
                void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0);
                if (gm) { void *e2 = NULL; NSString *ms = ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)); why = [NSString stringWithFormat:@"(threw: %@)", ms.length > 70 ? [ms substringToIndex:70] : ms]; }
                else why = @"(threw)";
            }
            [r appendFormat:@"%s%@ ", nm, why]; called++;
        }
    }
    NSString *res = called ? [NSString stringWithFormat:@"called: %@", r] : @"no 0-argument sync/send method on your player - run Name diagnostics and send me the 'net methods' line";
    gBroadcastLast = res; return res;
}
static NSString *DiagPlayerNet(void *p) {
    NSMutableString *s = [NSMutableString string];
    [s appendString:@"net methods on player: "];
    int c = 0; void *k = gIL2.object_get_class(p);
    for (int d = 0; k && d < 7 && c < 40; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *m;
        while (c < 40 && (m = gIL2.class_get_methods(k, &it))) {
            const char *nm = gIL2.method_get_name(m); if (!nm) continue;
            if (strcasestr(nm, "sync") || strcasestr(nm, "send") || strcasestr(nm, "rpc") || strcasestr(nm, "photon") || strcasestr(nm, "info")) { [s appendFormat:@"%s/%u ", nm, gIL2.method_get_param_count(m)]; c++; }
        }
    }
    void *pv = IL2PhotonViewOfPlayer(p);
    if (pv) {
        void *pk = gIL2.object_get_class(pv); [s appendFormat:@"| PhotonView class %s methods: ", gIL2.class_get_name(pk)];
        int n2 = 0; void *it = NULL, *m;
        while (n2 < 30 && (m = gIL2.class_get_methods(pk, &it))) { const char *nm = gIL2.method_get_name(m); if (nm) { [s appendFormat:@"%s ", nm]; n2++; } }
    }
    int off = IL2FieldOff(p, "_photonPlayer", NULL); void *pp = NULL;
    if (off > 0) SafeRead((char *)p + off, &pp, 8);
    if (DWObj(pp)) {
        [s appendFormat:@"| _photonPlayer %s: ", gIL2.class_get_name(gIL2.object_get_class(pp))];
        IL2EachStringField(pp, ^(void *obj, void *kk, const char *fn, size_t o2, void *sp) {
            NSString *c2 = ReadMStr(sp); [s appendFormat:@"%s='%@' ", fn, c2.length > 14 ? [c2 substringToIndex:14] : c2];
        });
    }
    [s appendString:@"| "];
    return s;
}
static NSString *LobbyFindText(NSString *t) {
    if (!IL2Ready()) return @"il2cpp not ready";
    void *arr = NULL; long long n = IL2LiveBehaviours(&arr); if (!arr) return @"no live objects found";
    NSMutableString *r = [NSMutableString string]; int found = 0;
    for (long long i = 0; i < n; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        BOOL isI = KindOf(o, "UIInput") || KindOf(o, "InputField"), isL = !isI && (KindOf(o, "UILabel") || KindOf(o, "Text") || KindOf(o, "TextMeshProUGUI"));
        if (!isI && !isL) continue;
        void *kc = gIL2.object_get_class(o); void *gv = IL2MethodUp(kc, "get_text", 0); if (!gv) gv = IL2MethodUp(kc, "get_value", 0); if (!gv) continue;
        void *exc = NULL; NSString *cs = ReadMStr(gIL2.runtime_invoke(gv, o, NULL, &exc));
        if (![cs isEqualToString:t]) continue;
        found++; if (found <= 6) [r appendFormat:@"%@:%@ | ", isI ? @"IN" : @"LB", NameOf(GOOf(o))];
    }
    return [NSString stringWithFormat:@"'%@' is shown by %d object(s): %@", t.length > 14 ? [t substringToIndex:14] : t, found, r.length ? r : @"(none - is that screen open? check spelling/case)"];
}
static NSString *NameDiagnose(void) {
    NSMutableString *s = [NSMutableString string];
    if (gVer != 656) return @"Name diagnostics: 6.5.6 only";
    [s appendFormat:@"il2cpp=%d rpcApi=%d UEimg=%d CSimg=%d FPimg=%d | ", IL2Ready(), IL2XReady(), IL2Image("UnityEngine") != NULL, IL2Image("Assembly-CSharp") != NULL, IL2Image("Assembly-CSharp-firstpass") != NULL];
    if (!IL2Ready()) return [s stringByAppendingString:@"il2cpp API not found: nothing else can work"];
    const char *asms[2] = { "Assembly-CSharp-firstpass", "Assembly-CSharp" };
    for (int i = 0; i < 2; i++) {
        void *img = IL2Image(asms[i]); if (!img) continue;
        void *k = gIL2.class_from_name(img, "", "PhotonNetwork"); if (!k) continue;
        [s appendFormat:@"PhotonNetwork in %s: ", asms[i]]; DiagMethods(k, s, 1);
        void *gp = IL2FindMethod(k, "get_player", 0);
        if (gp) {
            void *exc = NULL; void *pl = gIL2.runtime_invoke(gp, NULL, NULL, &exc);
            if (!exc && pl) {
                void *pk = gIL2.object_get_class(pl); void *gn = IL2MethodUp(pk, "get_name", 0);
                NSString *nm = nil; if (gn) { exc = NULL; nm = ReadMStr(gIL2.runtime_invoke(gn, pl, NULL, &exc)); }
                [s appendFormat:@"| photon player name = '%@' (class %s) methods: ", nm ?: @"?", gIL2.class_get_name(pk)]; DiagMethods(pk, s, 1);
            }
        }
        [s appendString:@"| "]; break;
    }
    void *p = MyPlayer();
    if (p) {
        {
            static const char *(*cgan)(void *); if (!cgan) *(void **)&cgan = dlsym(RTLD_DEFAULT, "il2cpp_class_get_assemblyname");
            [s appendString:@"chain: "];
            void *ck = gIL2.object_get_class(p);
            for (int d = 0; ck && d < 6; d++, ck = gIL2.class_get_parent(ck)) [s appendFormat:@"%s@%s ", gIL2.class_get_name(ck), cgan ? cgan(ck) : "?"];
            void *gn = IL2MethodUp(gIL2.object_get_class(p), "get_Nick", 0); if (!gn) gn = IL2MethodUp(gIL2.object_get_class(p), "get_nick", 0);
            if (gn) { void *exc = NULL; void *r = gIL2.runtime_invoke(gn, p, NULL, &exc); NSString *nk = exc ? nil : ReadMStr(r); [s appendFormat:@"| game Nick='%@' ", nk ?: @"(not a string)"]; }
            void *pv = IL2PhotonViewOfPlayer(p); [s appendFormat:@"| PhotonView %@ | ", pv ? @"found" : @"NOT found"];
            if (pv) {
                void *go2 = IL2MethodUp(gIL2.object_get_class(pv), "get_owner", 0);
                if (go2) { void *exc = NULL; void *pl = gIL2.runtime_invoke(go2, pv, NULL, &exc);
                    if (!exc && pl) { void *gn2 = IL2MethodUp(gIL2.object_get_class(pl), "get_name", 0); NSString *on = nil;
                        if (gn2) { exc = NULL; void *r = gIL2.runtime_invoke(gn2, pl, NULL, &exc); on = exc ? nil : ReadMStr(r); }
                        [s appendFormat:@"owner %s.name='%@' | ", gIL2.class_get_name(gIL2.object_get_class(pl)), on.length > 18 ? [on substringToIndex:18] : on]; } }
            }
            [s appendFormat:@"last broadcast: %@ | ", gBroadcastLast ?: @"(none yet)"];
            [s appendString:DiagPlayerNet(p)];
            NSString *gnk = IL2GameNick(p);
            if (gnk.length) { NSMutableString *r2 = [NSMutableString string]; IL2DeepWalk(p, [NSSet setWithObject:gnk], NULL, r2, YES, 2);
                [s appendFormat:@"Nick lives in: %@| ", r2.length ? r2 : @"nothing reachable (computed/elsewhere) "]; }
        }
        [s appendString:@"PlayerBehavior: "]; DiagMethods(gIL2.object_get_class(p), s, 3);
        IL2EachStringField(p, ^(void *obj, void *k, const char *fn, size_t off, void *sp) {
            if (!fn || !(strcasestr(fn, "nick") || strcasestr(fn, "name"))) return;
            NSString *c = ReadMStr(sp); [s appendFormat:@"field %s='%@' ", fn, c.length > 16 ? [c substringToIndex:16] : c];
        });
        [s appendString:@"| "];
    } else [s appendString:@"no player object (start a match to see in-match info) | "];
    NSMutableString *ui = [NSMutableString string]; int shown = 0;
    void *arr = NULL; long long n = IL2LiveBehaviours(&arr);
    for (long long i = 0; i < n && arr && shown < 8; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        BOOL isIn = KindOf(o, "UIInput"), isLab = !isIn && KindOf(o, "UILabel"); if (!isIn && !isLab) continue;
        NSString *go = NameOf(GOOf(o)).lowercaseString; if ([go rangeOfString:@"nick"].location == NSNotFound) continue;
        void *kc = gIL2.object_get_class(o); void *gv = IL2MethodUp(kc, "get_text", 0); if (!gv) gv = IL2MethodUp(kc, "get_value", 0); if (!gv) continue;
        void *exc = NULL; NSString *t = ReadMStr(gIL2.runtime_invoke(gv, o, NULL, &exc));
        [ui appendFormat:@"%@:%@='%@' ", isIn ? @"IN" : @"LB", go, t.length > 16 ? [t substringToIndex:16] : t]; shown++;
    }
    [s appendFormat:@"nick UI: %@| ", ui.length ? ui : @"none visible "];
    { int nl = 0, ni = 0; NSMutableString *mt = [NSMutableString string]; void *a2 = NULL; long long n2 = IL2LiveBehaviours(&a2);
      for (long long i = 0; i < n2 && a2; i++) {
        void *o = ArrAt(a2, i); if (!o) continue;
        BOOL isI = KindOf(o, "UIInput") || KindOf(o, "InputField"), isL = !isI && (KindOf(o, "UILabel") || KindOf(o, "Text") || KindOf(o, "TextMeshProUGUI"));
        if (!isI && !isL) continue; if (isI) ni++; else nl++;
        void *kc = gIL2.object_get_class(o); void *gv = IL2MethodUp(kc, "get_text", 0); if (!gv) gv = IL2MethodUp(kc, "get_value", 0); if (!gv) continue;
        void *exc = NULL; NSString *t = ReadMStr(gIL2.runtime_invoke(gv, o, NULL, &exc));
        if (t.length && [gOldNames containsObject:t] && mt.length < 120) [mt appendFormat:@"%@:'%@' ", NameOf(GOOf(o)), t.length > 14 ? [t substringToIndex:14] : t];
      }
      [s appendFormat:@"live labels %d inputs %d, showing an old name: %@| ", nl, ni, mt.length ? mt : @"none "]; }
    { NSMutableSet *tg = [gOldNames mutableCopy] ?: [NSMutableSet set]; if (gName.length) [tg removeObject:gName]; NSMutableString *r3 = [NSMutableString string]; IL2DeepWalkAll(tg, NULL, r3, YES, 2, 5000);
      [s appendFormat:@"old-name copies (non-UI first): %@| prefs: %@| photon why: %@ | rpc why: %@ | ", r3.length ? r3 : @"none found ", PrefsNickKeys(), gPhWhy ?: @"-", gRpcWhy ?: @"-"]; }
    NSMutableString *st = [NSMutableString string];
    IL2StaticNameScan(gOldNames ?: [NSSet set], @"x", st, YES);
    [s appendFormat:@"static nick fields: %@| known old names: %lu", st.length ? st : @"none ", (unsigned long)gOldNames.count];
    return s;
}

// ===================== INFINITE JETPACK (v18.0 rewrite) =====================
// 1) Find the JetpackBehavior: on the ThirdPersonController, then anywhere in the PlayerBehavior, then (6.5.6) among every live
//    MonoBehaviour through il2cpp reflection (rate-limited to once a second while nothing is found).
// 2) Find the fuel field(s) by NAME through il2cpp reflection: any non-static field whose name contains "fuel", except max/capacity
//    (used only as the fill target) and consumption/rate/regen/speed/time-style fields (never written). Float fields and one-float
//    value types are written in place; a class-typed field (a SaveFloat object) has its first float field written. If reflection
//    finds nothing, falls back to the old +36 float (SaveFloat struct from the 6.5.6 metadata).
// 3) Runs from FastTick (every 20 ms), so the game can't drain the tank between checks.
#define OFF_JB_FUEL_656 36
typedef struct { int off, sub, kind, role; } JFld;   // kind 0 = float at off, 2 = object pointer at off with the float at sub; role 0 = fuel, 1 = max
static void *gJB, *gJPlayer; static JFld gJF[8]; static int gJFn; static CFAbsoluteTime gJLive;
static BOOL JetFieldSkipName(const char *fn) {
    static const char *bad[] = { "consum", "rate", "regen", "speed", "time", "usage", "spend", "cost", "price", "burn", "drain", "per", "delay", "reduc", "recover" };
    for (size_t i = 0; i < sizeof bad / sizeof bad[0]; i++) if (strcasestr(fn, bad[i])) return YES;
    return NO;
}
static void JetScanFields(void *jb) {
    gJFn = 0;
    if (IL2Ready()) {
        void *k = gIL2.object_get_class(jb);
        for (int d = 0; k && d < 8 && gJFn < 8; d++, k = gIL2.class_get_parent(k)) {
            void *it = NULL, *fi;
            while (gJFn < 8 && (fi = gIL2.class_get_fields(k, &it))) {
                if (gIL2.field_get_flags(fi) & 0x10) continue;
                const char *fn = gIL2.field_get_name(fi); if (!fn || !strcasestr(fn, "fuel")) continue;
                void *ty = gIL2.field_get_type(fi); int tt = ty ? gIL2.type_get_type(ty) : 0;
                size_t off = gIL2.field_get_offset(fi); if (off == 0 || off > 4096) continue;
                int role = (strcasestr(fn, "max") || strcasestr(fn, "capac")) ? 1 : (JetFieldSkipName(fn) ? 2 : 0);
                if (role == 2) continue;
                if (tt == 12 || tt == 17) { gJF[gJFn].off = (int)off; gJF[gJFn].sub = 0; gJF[gJFn].kind = 0; gJF[gJFn].role = role; gJFn++; }
                else if (tt == 18) {   // SaveFloat-style object: write its first non-static float field
                    void *o = NULL; if (!SafeRead((char *)jb + off, &o, 8) || !o || (uintptr_t)o < 0x100000000ULL) continue;
                    void *ok = gIL2.object_get_class(o); int sub = -1;
                    for (int dd = 0; ok && dd < 4 && sub < 0; dd++, ok = gIL2.class_get_parent(ok)) {
                        void *it2 = NULL, *f2;
                        while ((f2 = gIL2.class_get_fields(ok, &it2))) {
                            if (gIL2.field_get_flags(f2) & 0x10) continue;
                            void *t2 = gIL2.field_get_type(f2);
                            if (t2 && gIL2.type_get_type(t2) == 12) { sub = (int)gIL2.field_get_offset(f2); break; }
                        }
                    }
                    if (sub > 0) { gJF[gJFn].off = (int)off; gJF[gJFn].sub = sub; gJF[gJFn].kind = 2; gJF[gJFn].role = role; gJFn++; }
                }
            }
        }
    }
    BOOL haveFuel = NO; for (int i = 0; i < gJFn; i++) if (gJF[i].role == 0) haveFuel = YES;
    if (!haveFuel) {   // reflection found no usable fuel field: old hard-coded guess
        gJF[gJFn].off = OFF_JB_FUEL_656; gJF[gJFn].sub = 0; gJF[gJFn].kind = 0; gJF[gJFn].role = 0; gJFn++;
    }
}
static void *JetFieldAddr(void *jb, JFld *f) {
    if (f->kind == 0) return (char *)jb + f->off;
    void *o = NULL; if (!SafeRead((char *)jb + f->off, &o, 8) || !o || (uintptr_t)o < 0x100000000ULL) return NULL;
    return (char *)o + f->sub;
}
static void *JetFind(void *p, void *tc) {
    void *c = NULL;
    if (tc) for (int o = 32; o <= 512; o += 8) {
        c = NULL; if (!SafeRead((char *)tc + o, &c, 8) || (uintptr_t)c < 0x100000000ULL || !ObjIs(c, "JetpackBehavior")) continue;
        return c;
    }
    for (int o = 32; o <= 1400; o += 8) {
        c = NULL; if (!SafeRead((char *)p + o, &c, 8) || (uintptr_t)c < 0x100000000ULL || !ObjIs(c, "JetpackBehavior")) continue;
        return c;
    }
    if (IL2Ready()) {
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        if (now - gJLive < 1.0) return NULL;
        gJLive = now;
        void *arr = NULL; long long n = IL2LiveBehaviours(&arr);
        for (long long i = 0; i < n && arr; i++) { void *o = ArrAt(arr, i); if (o && ObjIs(o, "JetpackBehavior")) return o; }
    }
    return NULL;
}
static void JetTick(void) {
    void *p = MyPlayer(); if (!p) return;
    void *tc = NULL, *jb = NULL, *fuel = NULL;
    SafeRead((char *)p + L.pTC, &tc, 8);
    if (gVer == 441) {
        if (!tc || !SafeRead((char *)tc + L.jetpack, &jb, 8) || !jb || !ObjIs(jb, "JetpackBehavior")) return;
        if (!SafeRead((char *)jb + OFF_JBFUEL, &fuel, 8) || !fuel || !ObjIs(fuel, "SaveFloat")) return;
        SaveFloatSet(fuel, 1000.f);
        return;
    }
    if (p != gJPlayer) { gJPlayer = p; gJB = NULL; gJFn = 0; }   // new player object (new mission): search again
    if (gJB && !ObjIs(gJB, "JetpackBehavior")) { gJB = NULL; gJFn = 0; }
    if (!gJB) {
        gJB = JetFind(p, tc);
        if (gJB) JetScanFields(gJB);
    }
    gJetOK = NO;
    if (!gJB || !gJFn) return;
    float maxv = 0;
    for (int i = 0; i < gJFn; i++) {
        if (gJF[i].role != 1) continue;
        float *a = (float *)JetFieldAddr(gJB, &gJF[i]), v = 0;
        if (a && SafeRead(a, &v, 4) && v == v && v > maxv && v < 1e7f) maxv = v;
    }
    float target = maxv > 1.f ? maxv : 1000.f;
    for (int i = 0; i < gJFn; i++) {
        if (gJF[i].role != 0) continue;
        float *a = (float *)JetFieldAddr(gJB, &gJF[i]), f = 0;
        if (!a || !SafeRead(a, &f, 4) || f != f || f < -1.f || f > 1e7f) continue;
        gJetOK = YES;
        if (f < target - 0.01f) *a = target;
    }
}

// ===================== SILENT AIM + TELEKILL (v18.6: mission enemies ONLY) =====================
// Targets are mission enemies: colliders whose name starts with "enemy" or "collidepoint" (the same objects Tp to enemy uses).
// A target's "object" is its root Transform (Transform.get_root). Your own root is never touched.
static BOOL gSilent; static float gSilentR = 50.f; static int gSilentKills;
static void *TransformRoot(void *t) {
    static void *m; static BOOL tried;
    if (!t || !IL2Ready()) return NULL;
    if (!tried) {
        tried = YES;
        void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
        void *k = img ? gIL2.class_from_name(img, "UnityEngine", "Transform") : NULL;
        if (k) m = IL2FindMethod(k, "get_root", 0);
    }
    if (!m) return NULL;
    void *exc = NULL; void *r = gIL2.runtime_invoke(m, t, NULL, &exc);
    return exc ? NULL : r;
}
// Kills every mission enemy closer than R metres to you (the object is destroyed). The `players` flag is kept for compatibility but callers pass NO.
static int KillInRadiusEx(float R, BOOL players) {
    (void)players;
    void *p = MyPlayer(); if (!p) return 0;
    void *pt = GetTransform(p); if (!pt) return 0;
    ICALL(df, "UnityEngine.Object::Destroy"); if (!df) return 0;
    V3 pp = GetPos(pt); void *proot = TransformRoot(pt);
    float r2 = R * R;
    void *arr = NULL; long long len = Overlap(pp, &arr);
    NSMutableSet *done = [NSMutableSet set]; int n = 0;
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        void *go = GOOf(col); if (!go) continue;
        NSString *nm = NameOf(go).lowercaseString;
        if (![nm hasPrefix:@"enemy"] && ![nm hasPrefix:@"collidepoint"]) continue;
        void *ct = GetTransform(col); if (!ct) continue;
        V3 ep = GetPos(ct); float dx = ep.x - pp.x, dy = ep.y - pp.y, dz = ep.z - pp.z;
        if (dx*dx + dy*dy + dz*dz > r2) continue;
        void *root = TransformRoot(ct);
        if (root && (root == pt || (proot && root == proot))) continue;   // never kill yourself
        void *victim = root ? GOOf(root) : go; if (!victim) continue;
        NSValue *k = [NSValue valueWithPointer:victim]; if ([done containsObject:k]) continue;
        [done addObject:k];
        ((void (*)(void *, float))df)(victim, 0.f); n++;
    }
    return n;
}
static void SilentAimTick(void) { if (gSilent) gSilentKills += KillInRadiusEx(gSilentR, NO); }   // mission enemies only, no shooting needed

// ---- Telekill: every mission enemy inside gTkDist metres is teleported (whole object = root transform, so the model and all
//   meshes come along) into a row gTkFront metres in front of the camera. TelekillScan() (0.1 s, from Enforce) builds the list;
//   TelekillMove() (20 ms, from FastTick) keeps them there so the AI can't pull them back. ----
static BOOL gTelekill; static float gTkDist = 50.f, gTkFront = 6.f; static int gTkN;
static NSMutableArray *gTkT;
static void TelekillScan(void) {
    if (!gTkT) gTkT = [NSMutableArray array];
    if (!gTelekill) { if (gTkT.count) [gTkT removeAllObjects]; return; }
    void *p = MyPlayer(); if (!p) { [gTkT removeAllObjects]; return; }
    void *pt = GetTransform(p); if (!pt) return;
    V3 pp = GetPos(pt); void *proot = TransformRoot(pt);
    float r2 = gTkDist * gTkDist;
    NSMutableArray *list = [NSMutableArray array]; NSMutableSet *seen = [NSMutableSet set];
    enum { MAXC = 256 };
    void *cts[MAXC], *roots[MAXC]; BOOL sh[MAXC]; int nc = 0;
    void *arr = NULL; long long len = Overlap(pp, &arr);
    for (long long i = 0; i < len && nc < MAXC; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        void *go = GOOf(col); if (!go) continue;
        NSString *nm = NameOf(go).lowercaseString;
        if (![nm hasPrefix:@"enemy"] && ![nm hasPrefix:@"collidepoint"]) continue;
        void *ct = GetTransform(col); if (!ct) continue;
        V3 ep = GetPos(ct); float dx = ep.x - pp.x, dy = ep.y - pp.y, dz = ep.z - pp.z;
        if (dx*dx + dy*dy + dz*dz > r2) continue;
        void *root = TransformRoot(ct);
        if (root && (root == pt || (proot && root == proot))) continue;
        cts[nc] = ct; roots[nc] = root; sh[nc] = NO; nc++;
    }
    // if several colliders share one root but sit far apart, that root is a shared container (not one enemy): move the colliders themselves
    for (int i = 0; i < nc; i++) for (int j = 0; j < i; j++) if (roots[i] && roots[i] == roots[j]) {
        V3 a = GetPos(cts[i]), b = GetPos(cts[j]); float dx = a.x - b.x, dy = a.y - b.y, dz = a.z - b.z;
        if (dx*dx + dy*dy + dz*dz > 16.f) sh[i] = sh[j] = YES;
    }
    for (int i = 0; i < nc; i++) {
        void *t = (roots[i] && !sh[i]) ? roots[i] : cts[i];
        NSValue *k = [NSValue valueWithPointer:t]; if ([seen containsObject:k]) continue;
        [seen addObject:k]; [list addObject:k];
    }
    gTkT = list; gTkN = (int)list.count;
}
static void TelekillMove(void) {
    if (!gTelekill || !gTkT.count) return;
    void *p = MyPlayer(); if (!p) return;
    void *pt = GetTransform(p), *cam = MainCam(); if (!pt || !cam) return;
    void *ct = GetTransform(cam); if (!ct) return;
    V3 cp = GetPos(ct), pp = GetPos(pt); Q4 q = GetRot(ct);
    V3 f = { 2 * (q.x * q.z + q.w * q.y), 0, 1 - 2 * (q.x * q.x + q.y * q.y) };
    float fl = sqrtf(f.x * f.x + f.z * f.z); if (fl < 0.001f) return;
    f.x /= fl; f.z /= fl;
    V3 r = { f.z, 0, -f.x };
    int n = (int)gTkT.count;
    for (int i = 0; i < n; i++) {
        float lat = (i - (n - 1) * 0.5f) * 1.4f;
        V3 pos = { cp.x + f.x * gTkFront + r.x * lat, pp.y, cp.z + f.z * gTkFront + r.z * lat };
        SetPos([gTkT[i] pointerValue], pos);
    }
}

static void WriteKeyName(NSString *n) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:n forKey:@"keyName"]; [d setObject:n forKey:@"oe_name"]; [d synchronize];
}
// 4.4.1: direct field write (unchanged). 6.5.6 (v18.7): pushes the name through PlayerPrefs (IL2PushName), sets PhotonNetwork.player.name so other
// players get it, calls the game's own setName() for the in-mission label (when a player exists), acts like typing in the game's NGUI name box
// (IL2SubmitNameInputs, BEFORE the rename scan), then runs IL2LobbyRename (real il2cpp reflection) to overwrite every live script's matching
// string field, the known own-name fields and the UI labels. gOldNames (declared near the top) holds every old name it must look for.
// This is NOT called on a timer. It runs when you tap Set name, once when a new player object appears, and once after login.
static NSString *SetNick(NSString *n) {
    if (gVer == 441) {
        void *p = MyPlayer(); if (!p) return @"no player yet";
        void *s = FakeStr(n); if (!s) return @"string class not found yet";
        *(void **)((char *)p + L.pNick) = s; return nil;
    }
    // gVer == 656
    if (!gOldNames) gOldNames = [NSMutableSet set];
    { void *p0 = MyPlayer(); NSString *nick0 = (p0 && gNameManual) ? IL2GameNick(p0) : nil; if (nick0.length && ![nick0 isEqualToString:n]) [gOldNames addObject:nick0]; }   // v19.0: learn the name the game itself uses
    IL2PushName(n);                                   // PlayerPrefs keyName (+ Photon if the property setters exist)
    BOOL net = IL2SetPhotonPlayerName(n);              // PhotonNetwork.player.name
    void *p = MyPlayer();
    if (p && gSetNameAddr) {
        void *s = FakeStr(n);
        if (s) ((void (*)(void *, void *, void *))G(gSetNameAddr))(p, s, NULL);   // the game's own PlayerBehavior.setName
    }
    NSMutableSet *olds = [gOldNames mutableCopy]; [olds removeObject:n];
    NSMutableString *rep = [NSMutableString string];
    int ui = IL2NameUIPass(olds, n, rep, YES);         // v18.8: learns what the lobby labels show, rewrites them, submits name inputs
    int pr = 0, sv = 0;
    if (gNameManual) { pr = PrefsRewrite(olds, n, rep, NO); sv = IL2SyncServerName(n); }   // v19.3: saved copies + the game's own server sync
    BOOL rpc = IL2SendNameRPC(n);                      // v18.8: other players run setName on their copy of you
    int deep = 0;
    if (p && gNameManual) { void *nsd = gIL2.string_new(n.UTF8String); deep = IL2DeepWalk(p, olds, nsd, rep, NO, 2); }
    if (gNameManual) { void *nsd2 = gIL2.string_new(n.UTF8String); deep += IL2DeepWalkAll(olds, nsd2, rep, NO, 2, 5000); }   // v19.2: also the profile/data objects behind the UI   // v19.0: every copy reachable from your player
    int objs = 0; int hits = IL2LobbyRename(olds, n, &objs);
    [gOldNames addObject:n]; OldNamesSave();
    NSString *nick1 = (p && gNameManual) ? IL2GameNick(p) : nil;
    gNameStatus = [NSString stringWithFormat:@"UI %d | deep %d | prefs %d | server %d | fields %d | Photon %@ | RPC %@%@", MAX(ui, 0), deep, pr, sv, MAX(hits, 0), net ? @"ok" : [NSString stringWithFormat:@"no(%@)", gPhWhy ?: @"?"], rpc ? @"sent" : [NSString stringWithFormat:@"no(%@)", gRpcWhy ?: @"?"],
                   (p && gNameManual) ? [NSString stringWithFormat:@" | game Nick now '%@'", nick1.length > 18 ? [nick1 substringToIndex:18] : nick1] : @""];
    gNameRep = [rep copy];
    if (ui > 0 || deep > 0 || hits > 0 || pr > 0 || sv > 0) return nil;
    return @"nothing showing an old name was found - open the lobby/profile screen, tap Set name again, then run Name diagnostics";
}

// ---- Enemy size slider (General tab). Scale = x the object's real size; 1.0 puts everything back.
//   Matches the SAME way "Tp to enemy" already does (collider name starts with "enemy" OR "collidepoint"), plus a
//   looser "name contains enemy anywhere" fallback, in case the matched enemy objects don't literally start with "enemy". ----
static float gEScale = 1.f;
static NSMutableDictionary *gEOrig; static BOOL gEApplied; static int gEN;
static BOOL LooksLikeEnemy(NSString *nmLower) {
    if (!nmLower.length) return NO;
    if ([nmLower hasPrefix:@"enemy"] || [nmLower hasPrefix:@"collidepoint"]) return YES;
    if ([nmLower rangeOfString:@"enemy"].location != NSNotFound) return YES;
    return NO;
}
static void EnemyScaleTick(void) {
    if (gEScale == 1.f && !gEApplied) return;
    void *cam = MainCam(); if (!cam) return;
    void *arr = NULL; long long len = Overlap(GetPos(GetTransform(cam)), &arr);
    NSMutableDictionary *seen = [NSMutableDictionary dictionary]; int n = 0;
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        void *go = GOOf(col); if (!go) continue;
        if (!LooksLikeEnemy(NameOf(go).lowercaseString)) continue;
        void *t = GetTransform(col); if (!t) continue;
        NSValue *k = [NSValue valueWithPointer:t]; if (seen[k]) continue;
        NSData *od = gEOrig[k]; V3 o;
        if (od) [od getBytes:&o length:sizeof o]; else { o = GetScale(t); od = [NSData dataWithBytes:&o length:sizeof o]; }
        seen[k] = od;
        if (gEScale == 1.f) SetScale(t, o);
        else { V3 s = { o.x * gEScale, o.y * gEScale, o.z * gEScale }; SetScale(t, s); }
        n++;
    }
    gEOrig = (gEScale == 1.f) ? nil : seen;
    gEN = n; gEApplied = (gEScale != 1.f);
}

// ---- Fly v18.2: instead of teleporting you back to a fixed height every tick (which fought the character controller and made walking
//   choppy), this zeroes the ThirdPersonController's gravity / vertical-speed float fields (found by NAME through il2cpp reflection)
//   so you simply float and walk normally. Falls back to the old height-lock only if no such field is found (or on 4.4.1).
//   gFlyY can be nudged with the Fly height +/- stepper (applied once per nudge). ----
static BOOL gFly, gFlyWas; static float gFlyY, gFlyApplied;
typedef struct { void *tc; int n, off[6], zero[6]; float orig[6]; BOOL grav; } FlyFld;
static FlyFld gFF;
static void FlyRestore(void) {
    if (gFF.tc && gFF.n && ObjIs(gFF.tc, "ThirdPersonController"))
        for (int i = 0; i < gFF.n; i++) if (!gFF.zero[i]) WrF(gFF.tc, gFF.off[i], gFF.orig[i]);   // put the gravity field(s) back
    memset(&gFF, 0, sizeof gFF);
}
static void FlyScan(void *tc) {
    memset(&gFF, 0, sizeof gFF); gFF.tc = tc;
    if (!IL2Ready()) return;
    void *k = gIL2.object_get_class(tc);
    for (int d = 0; k && d < 8 && gFF.n < 6; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while (gFF.n < 6 && (fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 12) continue;   // 12 = float
            const char *fn = gIL2.field_get_name(fi); if (!fn) continue;
            BOOL g = strcasestr(fn, "gravity") != NULL;
            BOOL v = strcasestr(fn, "verticalspeed") || strcasestr(fn, "vertspeed") || strcasestr(fn, "verticalvelocity") || strcasestr(fn, "yvelocity") || strcasestr(fn, "yspeed");
            if (!g && !v) continue;
            if (strcasestr(fn, "input") || strcasestr(fn, "axis") || strcasestr(fn, "jump") || strcasestr(fn, "max") || strcasestr(fn, "min")) continue;
            size_t off = gIL2.field_get_offset(fi); if (!off || off > 4096) continue;
            float o = 0; SafeRead((char *)tc + off, &o, 4);
            gFF.off[gFF.n] = (int)off; gFF.zero[gFF.n] = v ? 1 : 0; gFF.orig[gFF.n] = o; gFF.n++;
            if (g) gFF.grav = YES;
        }
    }
}
static void FlyCapture(void) { void *p = MyPlayer(); if (!p) return; gFlyY = gFlyApplied = GetPos(GetTransform(p)).y; }
static void FlyTick(void) {
    if (!gFly) { if (gFlyWas) { FlyRestore(); gFlyWas = NO; } return; }
    void *p = MyPlayer(); if (!p) return;
    void *tc = ModObj(L.pTC);
    if (tc && tc != gFF.tc) { FlyRestore(); FlyScan(tc); }
    gFlyWas = YES;
    for (int i = 0; i < gFF.n; i++) WrF(gFF.tc, gFF.off[i], 0.f);   // no gravity, no falling speed
    void *t = GetTransform(p); if (!t) return;
    V3 v = GetPos(t);
    if (fabsf(gFlyY - gFlyApplied) > 0.0001f) { v.y = gFlyY; SetPos(t, v); gFlyApplied = gFlyY; return; }   // Fly height +/- stepper
    if (gFF.grav) { if (fabsf(v.y - gFlyY) > 0.75f) { v.y = gFlyY; SetPos(t, v); } }   // only fix big drift, never fight normal movement
    else if (fabsf(v.y - gFlyY) > 0.001f) { v.y = gFlyY; SetPos(t, v); }               // fallback: old height-lock behaviour
}

// ---- Auto shoot (v18.4). The game keeps "the shoot button is down" in bool fields called isShooting / _isShooting / isShootHold (names from
//   the IPA metadata). Every 20 ms those flags are held true on your weapon, weapon manager, player and controller (found by name through
//   il2cpp reflection, offsets cached per class), AND the weapon's own Shoot/Fire method (0-argument) is called at the weapon's fire
//   interval. Turning it off sets the flags back to false. 6.5.6 only. ----
static BOOL gAutoShoot;
static NSMutableDictionary *gShootFlagCache;
static BOOL IsShootFlagName(const char *fn) {
    static const char *ok[] = { "isShooting", "_isShooting", "isShootHold", "shootHold", "isShoot", "isFiring", "isFire", "shootPressed", "firePressed", "isAttacking" };
    for (size_t i = 0; i < sizeof ok / sizeof ok[0]; i++) if (!strcasecmp(fn, ok[i])) return YES;
    return NO;
}
// Writes val (1/0) to every shoot flag found on o; returns how many flags it found.
static int ShootFlags(void *o, int val) {
    if (!o || !IL2Ready()) return 0;
    void *k0 = gIL2.object_get_class(o); if (!k0) return 0;
    if (!gShootFlagCache) gShootFlagCache = [NSMutableDictionary dictionary];
    NSValue *key = [NSValue valueWithPointer:k0];
    NSArray *offs = gShootFlagCache[key];
    if (!offs) {
        NSMutableArray *a = [NSMutableArray array];
        void *k = k0;
        for (int d = 0; k && d < 8; d++, k = gIL2.class_get_parent(k)) {
            void *it = NULL, *fi;
            while ((fi = gIL2.class_get_fields(k, &it))) {
                if (gIL2.field_get_flags(fi) & 0x10) continue;
                void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 2) continue;   // 2 = bool
                const char *fn = gIL2.field_get_name(fi); if (!fn || !IsShootFlagName(fn)) continue;
                size_t off = gIL2.field_get_offset(fi); if (!off || off > 4096) continue;
                [a addObject:@(off)];
            }
        }
        gShootFlagCache[key] = a; offs = a;
    }
    int n = 0;
    for (NSNumber *x in offs) {
        unsigned char *pb = (unsigned char *)o + x.intValue, cur = 0;
        if (SafeRead(pb, &cur, 1)) { *pb = (unsigned char)val; n++; }
    }
    return n;
}
static void *IL2FindDeep(void *k, const char *nm) {
    for (int d = 0; k && d < 8; d++, k = gIL2.class_get_parent(k)) { void *m = IL2FindMethod(k, nm, 0); if (m) return m; }
    return NULL;
}
static void *CurWeapon(void **all, int *nAll) {
    void *p = MyPlayer(), *wm = NULL; *nAll = 0;
    if (!p || !SafeRead((char *)p + L.pWM, &wm, 8) || !wm) return NULL;
    void *vals = NULL; int n = WeaponSlots(&vals); void *ws[16]; int c = 0;
    for (int i = 0; i < n && c < 16; i++) { void *slot = ArrAt(vals, i), *w = NULL; if (slot && SafeRead((char *)slot + 40, &w, 8) && w) ws[c++] = w; }
    for (int i = 0; i < c; i++) all[i] = ws[i];
    *nAll = c;
    if (!IL2Ready()) return NULL;
    void *k = gIL2.object_get_class(wm);
    for (int d = 0; k && d < 6; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            const char *fn = gIL2.field_get_name(fi); if (!fn) continue;
            if (!strcasestr(fn, "cur") && !strcasestr(fn, "act") && !strcasestr(fn, "sel") && !strcasestr(fn, "hold") && !strcasestr(fn, "equip")) continue;
            size_t off = gIL2.field_get_offset(fi); void *o = NULL;
            if (!off || off > 2048 || !SafeRead((char *)wm + off, &o, 8) || !o) continue;
            for (int i = 0; i < c; i++) if (ws[i] == o) return o;
        }
    }
    return NULL;
}
static const char *kFireNames[] = { "Shoot", "StartShoot", "Fire", "ShootAndAltShoot", "Attack", "OnShoot", "TryShoot", "DoShoot", "ShootBullet", "MakeShoot", "Shot", "FireAlways" };
static void AutoShootObjs(int val) {
    void *p = MyPlayer(); if (!p) return;
    void *all[16]; int n; void *w = CurWeapon(all, &n);
    ShootFlags(p, val); ShootFlags(ModObj(L.pTC), val); ShootFlags(ModObj(L.pWM), val); if (w) ShootFlags(w, val);
}
static NSString *AutoShootProbe(void) {
    if (gVer != 656 || !IL2Ready()) return @"Auto shoot needs the 6.5.6 build (il2cpp reflection)";
    void *p = MyPlayer(); if (!p) return @"Auto shoot ON - starts once a mission is running";
    void *all[16]; int n; void *w = CurWeapon(all, &n);
    int flags = ShootFlags(p, 0) + ShootFlags(ModObj(L.pTC), 0) + ShootFlags(ModObj(L.pWM), 0) + (w ? ShootFlags(w, 0) : 0);   // count only (set to 0, the tick sets them to 1)
    const char *meth = NULL;
    if (w) for (size_t i = 0; i < sizeof kFireNames / sizeof kFireNames[0] && !meth; i++) if (IL2FindDeep(gIL2.object_get_class(w), kFireNames[i])) meth = kFireNames[i];
    return [NSString stringWithFormat:@"Auto shoot ON (%d shoot flag(s) held, fire method: %s%s)", flags, meth ?: "none found", w ? "" : ", current weapon not found"];
}
static void AutoShootTick(void) {
    static CFAbsoluteTime lastShot;
    if (!gAutoShoot || gVer != 656 || !IL2Ready()) return;
    void *p = MyPlayer(); if (!p) return;
    void *all[16]; int n; void *w = CurWeapon(all, &n);
    ShootFlags(p, 1); ShootFlags(ModObj(L.pTC), 1); ShootFlags(ModObj(L.pWM), 1); if (w) ShootFlags(w, 1);   // "shoot button is down"
    if (!w) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    float tbs = 0.1f; SafeRead((char *)w + L.wTbs, &tbs, 4);
    if (!(tbs > 0.02f && tbs < 5.f)) tbs = 0.1f;
    if (now - lastShot < tbs) return;
    static void *kCls, *kM;
    void *cls = gIL2.object_get_class(w);
    if (cls != kCls) {
        kCls = cls; kM = NULL;
        for (size_t i = 0; i < sizeof kFireNames / sizeof kFireNames[0] && !kM; i++) kM = IL2FindDeep(cls, kFireNames[i]);
    }
    if (!kM) return;
    lastShot = now;
    void *exc = NULL; gIL2.runtime_invoke(kM, w, NULL, &exc);
}

// ---- Infinite ammo on EVERY live weapon (v18.4): besides the weapons in your slots (WeaponModsTick), every active BaseWeapon in the scene is
//   found (rate-limited scan, class chain checked by name) and its clip + reserve, current AND max, is written to 999 every 20 ms, so the
//   number never changes when you shoot. A cached weapon is only written while its class pointer still matches (guards freed objects). ----
static NSMutableArray *gAW; static CFAbsoluteTime gAWT;
static void AmmoAllTick(void) {
    if (!gAmmo || gVer != 656 || !IL2Ready() || !MyPlayer()) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (!gAW || now - gAWT > 0.5) {
        gAWT = now; NSMutableArray *a = [NSMutableArray array];
        void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
        for (long long i = 0; i < n && arr; i++) {
            void *o = ArrAt(arr, i); if (!o || !KindOf(o, "BaseWeapon")) continue;
            void *k = NULL; if (!SafeRead(o, &k, 8)) continue;
            [a addObject:@[[NSValue valueWithPointer:o], [NSValue valueWithPointer:k]]];
        }
        gAW = a;
    }
    for (NSArray *e in gAW) {
        void *o = [e[0] pointerValue], *k = [e[1] pointerValue], *k2 = NULL;
        if (!SafeRead(o, &k2, 8) || k2 != k) continue;
        WPutI(o, L.mch, AMMO_LOCK); WPutI(o, L.ch, AMMO_LOCK);
        WPutI(o, L.mam, AMMO_LOCK); WPutI(o, L.am, AMMO_LOCK);
    }
}

// ---- Player / enemy size sliders (General tab). Scale = x the object's real size; 1.0 puts everything back.
//   Player size now scales the actual mesh's own transform (via PlayerBehavior.playerMesh, the same field Invisibility uses),
//   not the root PlayerBehavior transform. On a rigged character the mesh's local scale is usually reset to (1,1,1) by the
//   animation/controller every frame, which was silently cancelling out any scale put on the root - this runs every tick
//   (like the other "fight the engine" mods here) so it keeps re-applying after that reset. Falls back to the root transform
//   on 4.4.1, where there's no mapped mesh field. ----
static float gPScale = 1.f;
static void *gPObj; static V3 gPOrig; static BOOL gPApplied;
static void *PlayerScaleTarget(void *p) {
    if (L.rendererField >= 0) {
        void *rend = NULL;
        if (SafeRead((char *)p + L.rendererField, &rend, 8) && rend) {
            void *t = GetTransform(rend);
            if (t) return t;
        }
    }
    return GetTransform(p);
}
static void PlayerScaleTick(void) {
    if (gPScale == 1.f && !gPApplied) return;
    void *p = MyPlayer(); if (!p) return;
    void *t = PlayerScaleTarget(p); if (!t) return;
    if (t != gPObj) { gPObj = t; gPOrig = GetScale(t); gPApplied = NO; }   // new player/mesh object: remember its real size
    if (gPScale == 1.f) { SetScale(t, gPOrig); gPApplied = NO; return; }
    V3 s = { gPOrig.x * gPScale, gPOrig.y * gPScale, gPOrig.z * gPScale };
    SetScale(t, s); gPApplied = YES;
}

// ---- Real sky pictures (oe_sky.h): the sky dome material's picture is swapped. SkyTick() is called from Enforce() below. ----
#import "oe_sky.h"
#import "oe_skydiag.h"

static void Enforce(void) {
    static int tick;
    for (int m = 0; m < 3; m++) if (gMod[m].on) FApply(&gMod[m], gMod[m].val);
    if (gGod) GodTick();
    NoFallTick();
    ImmunTick();
    BulldozeTick();
    IceWaterTick();
    InvisTick();
    FOVTick();
    StealTick();
    SkyTick();
    tick++;
    if (tick % 3 == 0) EnemyScaleTick();
    if (tick % 2 == 0) SilentAimTick();
    TelekillScan();
    if (gCash && tick % 10 == 0) CashTick();
    if (gUnlock && tick % 200 == 0) UnlockTick();
    if (gName.length && tick % 5 == 0) {
        NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
        if (![[d stringForKey:@"keyName"] isEqualToString:gName]) { [d setObject:gName forKey:@"keyName"]; }
    }
    // v18.6: the name is no longer re-applied every 3 seconds. It is applied once whenever a NEW player object appears (new mission / respawn).
    if (gName.length && gVer == 656) {
        static void *lastP; static CFAbsoluteTime tNew; static BOOL pend; static int bstage; void *cp = MyPlayer();
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        if (cp && cp != lastP) { lastP = cp; SetNick(gName); tNew = now; pend = YES; bstage = 0; }
        if (cp && bstage == 0 && now - tNew > 3.0) { bstage = 1; IL2BroadcastName(); }   // v19.5: the game's own SendMyInfo, after props.nickname is held
        if (cp && bstage == 1 && now - tNew > 8.0) { bstage = 2; IL2BroadcastName(); }
        if (pend && now - tNew > 4.0) { pend = NO; IL2SendNameRPC(gName); }   // v18.8: re-send once the player's PhotonView is surely ready
        if (tick % 25 == 0 && gOldNames.count) {   // v18.8: keeps lobby labels on your name when the game rebuilds them (only text equal to a known old name)
            NSMutableSet *o = [gOldNames mutableCopy]; [o removeObject:gName];
            if (o.count) IL2NameUIPass(o, gName, nil, NO);
        }
    } else if (gName.length) {
        static void *lastP; void *cp = MyPlayer();
        if (cp && cp != lastP) { lastP = cp; SetNick(gName); }
    }
}
static NSString *NewMsg(NSString *n, BOOL on) {
    if (!on) return [n stringByAppendingString:@" OFF"];
    if ([n hasPrefix:@"No fall"] && L.fallMin < 0) return @"No fall damage: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Anti-water"] && L.waterWalk <= 0) return @"Anti-water: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Invisibility"] && gInvisBad) return @"Invisibility: playerMesh isn't a renderer on this build";
    if ([n hasPrefix:@"Invisibility"] && L.rendererField < 0) return @"Invisibility: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Car jump"] && (L.carJumpBase < 0 || L.carJumpOff < 0)) return @"Car jump height: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Vehicle speed"] && (L.carJumpBase < 0 || L.carSpeedOff < 0)) return @"Vehicle speed: not mapped for 4.4.1 yet";
    if (([n hasPrefix:@"Titan"] || [n hasPrefix:@"Lock respawn"]) && gVer != 656 && ![n hasPrefix:@"Lock"]) return [n stringByAppendingString:@": 6.5.6 only"];
    if ([n hasPrefix:@"Titan"] && !CurTitan()) return [n stringByAppendingString:@" ON - applies while you are driving a Titan"];
    if ([n hasPrefix:@"Vehicle speed"] && !CurCar()) return @"Vehicle speed ON - applies while you are driving a car";
    if ([n hasPrefix:@"Vehicle speed"] && !PhysOK()) return @"Vehicle speed ON - limits lifted, but the gas push needs the newer build";
    if ([n hasPrefix:@"FOV"] && gFOV >= 0 && !IcallAddr("UnityEngine.Camera::set_fieldOfView")) return @"FOV: not mapped for 4.4.1 yet";
    if (!MyPlayer()) return [n stringByAppendingString:@" ON - no player yet, start a mission"];
    if (gImmunBad && ([n hasPrefix:@"Anti-freeze"] || [n hasPrefix:@"Anti-snow"])) return [n stringByAppendingString:@" ON - but the watcher layout check failed"];
    return [n stringByAppendingString:@" ON"];
}

// Sky options. Day / Morning / Route 66 / Night swap the real sky picture on 6.5.6 (see oe_sky.h) and also set the matching flat color + fog.
static const struct { const char *n; Col c; } kSky[5] = {
    { "Day  (your sky image)",      { 0.129f, 0.624f, 0.988f, 1 } },
    { "Morning  (croc morning sky)",  { 0.498f, 0.580f, 0.631f, 1 } },
    { "Route 66  (croc route 66 sky)", { 0.616f, 0.475f, 0.471f, 1 } },
    { "Night  (croc v13 skybox)",   { 0.098f, 0.176f, 0.345f, 1 } },
    { "Night horizon  (flat color)", { 0.145f, 0.235f, 0.439f, 1 } },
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
static BOOL Pick(CGPoint p, void **outT) {
    void *cam = MainCam(); if (!cam) return NO;
    ICALL(s2r, "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay");
    ICALL(rc, "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast");
    if (!s2r || !rc) return NO;
    float sx = (float)ScreenW() / UIScreen.mainScreen.bounds.size.width;
    float sy = (float)ScreenH() / UIScreen.mainScreen.bounds.size.height;
    V3 sp = { (float)(p.x * sx), (float)(ScreenH() - p.y * sy), 0 };
    Ray ray; RaycastHit hit; memset(&hit, 0, sizeof hit);
    ((void (*)(void *, V3 *, Ray *))s2r)(cam, &sp, &ray);
    BOOL ok = ((BOOL (*)(V3 *, V3 *, RaycastHit *, float, int, int))rc)(&ray.origin, &ray.dir, &hit, 1000.f, -1, 2);
    if (!ok || !hit.collider) return NO;
    gCollider = hit.collider; gColOn = YES;
    *outT = GetTransform(hit.collider);
    return *outT != NULL;
}

static UIColor *RGB(int h) { return [UIColor colorWithRed:((h >> 16) & 255) / 255.0 green:((h >> 8) & 255) / 255.0 blue:(h & 255) / 255.0 alpha:1]; }

// ===================== THEME SYSTEM (6 named themes + custom hex) =====================
// 0 = Dark (default), 1 = Light, 2 = Navy, 3 = Red, 4 = Purple, 5 = Green, 6 = Custom (typed hex code)
#define TH_DARK 0
#define TH_LIGHT 1
#define TH_NAVY 2
#define TH_RED 3
#define TH_PURPLE 4
#define TH_GREEN 5
#define TH_CUSTOM 6
static int gTheme = 0;
static unsigned int gCustomHex = 0x2B4A8B;   // last-applied custom hex color, persisted
#define TH_RGBOUT 7
#define TH_CAMO 8
#define TH_RAINSHIFT 9
#define TH_AURORA 10
#define TH_INFERNO 11
#define TH_MATRIX 12
#define TH_CYBER 13
#define NTHEMES 14
static NSString *const kThemeNames[NTHEMES] = { @"Dark", @"Light", @"Navy", @"Red", @"Purple", @"Green", @"Custom (hex)",
    @"RGB Outline", @"Woodland Camo", @"Rainbow Shift", @"Aurora", @"Inferno", @"Matrix", @"Cyber Neon" };
static UIColor *HexColor(unsigned int h) { return RGB((int)h); }
// Blends a custom hex color toward near-black by `amt` (0..1) so menu surfaces stay dark and readable regardless of the hex chosen.
static UIColor *BlendDark(unsigned int hex, CGFloat amt) {
    int r = (hex >> 16) & 255, g = (hex >> 8) & 255, b = hex & 255;
    CGFloat base = 10.0; // near-black floor so text stays readable even with amt small
    CGFloat rr = MIN(255.0, base + r * amt * 0.30);
    CGFloat gg = MIN(255.0, base + g * amt * 0.30);
    CGFloat bb = MIN(255.0, base + b * amt * 0.30);
    return [UIColor colorWithRed:rr / 255.0 green:gg / 255.0 blue:bb / 255.0 alpha:1];
}
static CGFloat Luma(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0; [c getRed:&r green:&g blue:&b alpha:&a];
    return 0.299 * r + 0.587 * g + 0.114 * b;
}
// Always-readable text/icon color for whatever sits on top of `bg` (used for the top bar, which is always the theme's accent color).
static UIColor *ContrastOn(UIColor *bg) { return Luma(bg) > 0.6 ? RGB(0x14151A) : UIColor.whiteColor; }
static CGFloat gPhase;
static UIColor *Hue(CGFloat h) { return [UIColor colorWithHue:h - floor(h) saturation:1 brightness:1 alpha:1]; }
static const unsigned kPalAurora[]  = {0x00E5FF,0x2979FF,0xB052FF,0x00FFA3};
static const unsigned kPalInferno[] = {0xFF1E00,0xFF6A00,0xFFC400,0xFF3B00};
static const unsigned kPalMatrix[]  = {0x0B6B2C,0x2BFF7A,0x0B6B2C,0x19D45F};
static const unsigned kPalCyber[]   = {0xFF00D4,0x7A2CFF,0x00E5FF,0x7A2CFF};
static const unsigned *ThemePal(int th, int *n) {
    *n = 4;
    switch (th) { case TH_AURORA: return kPalAurora; case TH_INFERNO: return kPalInferno;
                  case TH_MATRIX: return kPalMatrix; case TH_CYBER: return kPalCyber; }
    *n = 0; return NULL;
}
static UIColor *PalAt(const unsigned *p, int n, CGFloat t) {
    t -= floor(t); CGFloat x = t * n; int i = (int)x; CGFloat f = x - i; unsigned a = p[i % n], b = p[(i + 1) % n];
    return [UIColor colorWithRed:(((a>>16)&255)*(1-f) + ((b>>16)&255)*f)/255 green:(((a>>8)&255)*(1-f) + ((b>>8)&255)*f)/255
                            blue:((a&255)*(1-f) + (b&255)*f)/255 alpha:1];
}
static UIColor *PhaseColor(int th, CGFloat off) { int n; const unsigned *p = ThemePal(th, &n); return p ? PalAt(p, n, gPhase + off) : Hue(gPhase + off); }
static BOOL ThemeHasBorder(int th) { return th == TH_RGBOUT || th == TH_AURORA || th == TH_INFERNO || th == TH_MATRIX || th == TH_CYBER; }
static BOOL ThemeIsAnimated(int th) { return th >= TH_RGBOUT && th != TH_CAMO; }
static NSArray *BorderColors(int th, CGFloat ph) {
    NSMutableArray *a = [NSMutableArray array];
    for (int k = 0; k <= 24; k++) { UIColor *c = PhaseColor(th, k / 24.0 - gPhase + ph); [a addObject:(__bridge id)c.CGColor]; }
    return a;   // last stop == first stop, so the loop is seamless
}
// Seamless procedural woodland camo tile (same pattern, different darkness per surface)
static float Rnd(unsigned *s) { *s = *s * 1664525u + 1013904223u; return (float)(*s >> 8) / 16777216.f; }
static UIImage *CamoTile(int v) {
    static UIImage *c[5]; if (c[v]) return c[v];
    static const CGFloat dk[5] = { 0.42, 0.55, 0.66, 0.22, 0.78 };
    static const unsigned col[4] = { 0x7C7048, 0x4A3A22, 0x2B3A1B, 0x14170D };
    static const int cnt[4] = { 9, 9, 8, 6 };
    const CGFloat S = 240;
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(S, S), YES, 0);
    CGContextRef g = UIGraphicsGetCurrentContext();
    [RGB(0x4B5B2B) setFill]; CGContextFillRect(g, CGRectMake(0, 0, S, S));
    unsigned seed = 4242;
    for (int ly = 0; ly < 4; ly++) {
        [RGB((int)col[ly]) setFill];
        for (int k = 0; k < cnt[ly]; k++) {
            CGFloat cx = Rnd(&seed) * S, cy = Rnd(&seed) * S; float rw[3], rh[3], ox[3], oy[3], an[3];
            for (int e = 0; e < 3; e++) { rw[e] = 14 + Rnd(&seed) * 30; rh[e] = 8 + Rnd(&seed) * 18; ox[e] = (Rnd(&seed) - .5f) * 40; oy[e] = (Rnd(&seed) - .5f) * 26; an[e] = Rnd(&seed) * M_PI; }
            for (int dx = -1; dx <= 1; dx++) for (int dy = -1; dy <= 1; dy++) for (int e = 0; e < 3; e++) {
                CGContextSaveGState(g);
                CGContextTranslateCTM(g, cx + ox[e] + dx * S, cy + oy[e] + dy * S); CGContextRotateCTM(g, an[e]);
                CGContextFillEllipseInRect(g, CGRectMake(-rw[e], -rh[e], rw[e] * 2, rh[e] * 2));
                CGContextRestoreGState(g);
            }
        }
    }
    [[UIColor colorWithWhite:0 alpha:dk[v]] setFill]; CGContextFillRect(g, CGRectMake(0, 0, S, S));
    c[v] = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext(); return c[v];
}
// fields: 0 bg, 1 side, 2 box, 3 text, 4 selected tab, 5 scroll thumb, 6 accent, 7 title bar (nil = use accent)
static UIColor *ThemeExt(int f) {
    if (gTheme < TH_RGBOUT) return nil;
    if (gTheme == TH_CAMO) {
        switch (f) { case 0: return [UIColor colorWithPatternImage:CamoTile(0)]; case 1: return [UIColor colorWithPatternImage:CamoTile(1)];
            case 2: return [UIColor colorWithPatternImage:CamoTile(2)]; case 4: return [UIColor colorWithPatternImage:CamoTile(3)];
            case 5: return [UIColor colorWithPatternImage:CamoTile(4)]; case 3: return RGB(0xE8E2BC); case 6: return RGB(0x6A8A34); }
        return nil;
    }
    static const unsigned T[7][7] = {   // bg, side, box, text, sel, thumb, title(0 = accent)
        {0x000000,0x060606,0x101010,0xC8C8C8,0x1E1E1E,0x2C2C2C,0x0A0A0A},   // RGB Outline: pure black
        {0,0,0,0,0,0,0},                                                    // camo (handled above)
        {0x0B0B12,0x10101A,0x181824,0x9A9AB5,0x24243A,0x34344E,0},          // Rainbow Shift
        {0x06121A,0x0A1B26,0x112634,0x8EC9D6,0x163446,0x1F4A62,0},          // Aurora
        {0x150805,0x1E0B06,0x2B100A,0xD9A18A,0x3A150C,0x5A2412,0},          // Inferno
        {0x010A03,0x04140A,0x072010,0x3CFF7A,0x0B3318,0x14502A,0},          // Matrix
        {0x080510,0x0F0A1C,0x1A1230,0xC9A9FF,0x2A1A4A,0x40286E,0} };        // Cyber Neon
    const unsigned *r = T[gTheme - TH_RGBOUT];
    if (f <= 5) return RGB((int)r[f]);
    if (f == 6) return PhaseColor(gTheme, 0);
    return r[6] ? RGB((int)r[6]) : nil;
}
static UIColor *cBg(void) {
    { UIColor *e = ThemeExt(0); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xF2F3F7);
        case TH_NAVY: return RGB(0x0A1220);
        case TH_RED: return RGB(0x1A0E0E);
        case TH_PURPLE: return RGB(0x160E1F);
        case TH_GREEN: return RGB(0x0E1A12);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.22);
        default: return RGB(0x101312);
    }
}
static UIColor *cSide(void) {
    { UIColor *e = ThemeExt(1); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xE7E9F0);
        case TH_NAVY: return RGB(0x0F1A2E);
        case TH_RED: return RGB(0x241212);
        case TH_PURPLE: return RGB(0x1F1429);
        case TH_GREEN: return RGB(0x14241A);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.32);
        default: return RGB(0x181B1A);
    }
}
static UIColor *cBox(void) {
    { UIColor *e = ThemeExt(2); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xFFFFFF);
        case TH_NAVY: return RGB(0x16233C);
        case TH_RED: return RGB(0x331818);
        case TH_PURPLE: return RGB(0x2A1B3A);
        case TH_GREEN: return RGB(0x1C3224);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.42);
        default: return RGB(0x1F2024);
    }
}
static UIColor *cTxt(void) {
    { UIColor *e = ThemeExt(3); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0x53586A);
        case TH_NAVY: return RGB(0x7C8FAE);
        case TH_RED: return RGB(0xB58A8A);
        case TH_PURPLE: return RGB(0xAE9AC2);
        case TH_GREEN: return RGB(0x9AC2A8);
        case TH_CUSTOM: return RGB(0x9AA3B5);
        default: return RGB(0x8A8F9C);
    }
}
static UIColor *cSel(void) {
    { UIColor *e = ThemeExt(4); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xDDE1EE);
        case TH_NAVY: return RGB(0x1C2C4A);
        case TH_RED: return RGB(0x3A1A1A);
        case TH_PURPLE: return RGB(0x33224A);
        case TH_GREEN: return RGB(0x223A2C);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.55);
        default: return RGB(0x25262B);
    }
}
static UIColor *cThumb(void) {
    { UIColor *e = ThemeExt(5); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xC3C8D6);
        case TH_NAVY: return RGB(0x2E4468);
        case TH_RED: return RGB(0x5C2424);
        case TH_PURPLE: return RGB(0x4A3268);
        case TH_GREEN: return RGB(0x32573E);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.75);
        default: return RGB(0x3A3C45);
    }
}
static UIColor *cAccent(void) {
    { UIColor *e = ThemeExt(6); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0x2F6BFF);
        case TH_NAVY: return RGB(0x2F6BFF);
        case TH_RED: return RGB(0xC0392B);
        case TH_PURPLE: return RGB(0x8E44AD);
        case TH_GREEN: return RGB(0x27AE60);
        case TH_CUSTOM: return HexColor(gCustomHex);
        default: return RGB(0x2B4A8B);
    }
}
static UIColor *cTitle(void) { UIColor *e = ThemeExt(7); return e ?: cAccent(); }
static UIImage *ThumbImg(void) {
    static UIImage *im;
    if (!im) {
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(12, 24), NO, 0); [RGB(0x3A3C45) setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 12, 24) cornerRadius:6] fill];
        im = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
    }
    return im;
}

@interface OEBorder : UIView
@property (nonatomic) CGFloat radius, width, seg;   // seg > 0 = corner brackets only
@property (nonatomic) int th;
- (void)updatePhase:(CGFloat)ph;
@end
@implementation OEBorder
+ (Class)layerClass { return CAGradientLayer.class; }
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    self.userInteractionEnabled = NO; self.backgroundColor = UIColor.clearColor;
    CAGradientLayer *g = (CAGradientLayer *)self.layer; g.type = kCAGradientLayerConic;
    g.startPoint = CGPointMake(.5, .5); g.endPoint = CGPointMake(.5, 0);
    CAShapeLayer *m = [CAShapeLayer layer]; m.fillColor = nil; m.strokeColor = UIColor.whiteColor.CGColor; m.lineCap = kCALineCapRound; g.mask = m;
    _radius = 12; _width = 3; _th = TH_RGBOUT; return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    CAShapeLayer *m = (CAShapeLayer *)self.layer.mask; m.frame = self.bounds; m.lineWidth = _width;
    CGRect r = CGRectInset(self.bounds, _width / 2, _width / 2); CGFloat rad = MAX(0, _radius - _width / 2); UIBezierPath *p;
    if (_seg <= 0) p = [UIBezierPath bezierPathWithRoundedRect:r cornerRadius:rad];
    else {
        p = [UIBezierPath bezierPath]; CGFloat L = _seg, x0 = CGRectGetMinX(r), y0 = CGRectGetMinY(r), x1 = CGRectGetMaxX(r), y1 = CGRectGetMaxY(r);
        [p moveToPoint:CGPointMake(x0, y0 + rad + L)]; [p addLineToPoint:CGPointMake(x0, y0 + rad)];
        [p addArcWithCenter:CGPointMake(x0 + rad, y0 + rad) radius:rad startAngle:M_PI endAngle:1.5 * M_PI clockwise:YES]; [p addLineToPoint:CGPointMake(x0 + rad + L, y0)];
        [p moveToPoint:CGPointMake(x1 - rad - L, y0)]; [p addLineToPoint:CGPointMake(x1 - rad, y0)];
        [p addArcWithCenter:CGPointMake(x1 - rad, y0 + rad) radius:rad startAngle:1.5 * M_PI endAngle:2 * M_PI clockwise:YES]; [p addLineToPoint:CGPointMake(x1, y0 + rad + L)];
        [p moveToPoint:CGPointMake(x1, y1 - rad - L)]; [p addLineToPoint:CGPointMake(x1, y1 - rad)];
        [p addArcWithCenter:CGPointMake(x1 - rad, y1 - rad) radius:rad startAngle:0 endAngle:.5 * M_PI clockwise:YES]; [p addLineToPoint:CGPointMake(x1 - rad - L, y1)];
        [p moveToPoint:CGPointMake(x0 + rad + L, y1)]; [p addLineToPoint:CGPointMake(x0 + rad, y1)];
        [p addArcWithCenter:CGPointMake(x0 + rad, y1 - rad) radius:rad startAngle:.5 * M_PI endAngle:M_PI clockwise:YES]; [p addLineToPoint:CGPointMake(x0, y1 - rad - L)];
    }
    m.path = p.CGPath;
}
- (void)updatePhase:(CGFloat)ph {
    [CATransaction begin]; [CATransaction setDisableActions:YES];
    ((CAGradientLayer *)self.layer).colors = BorderColors(_th, ph); [CATransaction commit];
}
@end
static OEBorder *gBd; static CADisplayLink *gAnim;

@interface OEBtn : UIButton
@property (nonatomic, copy) void (^act)(void);
@property (nonatomic, strong) UIView *box;
@property (nonatomic, strong) UILabel *mark;
@end
@implementation OEBtn - (void)fire { if (self.act) self.act(); } @end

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

// ---- On-screen NITRO / JUMP / DRIFT buttons. Images + positions come from oe_btn.h (cut from the Rocket Ball screenshot). ----
@interface OEFl : NSObject
+ (void)nitroDown; + (void)nitroUp; + (void)jumpDown; + (void)driftDown; + (void)driftUp;
+ (void)vDown:(UIButton *)b; + (void)vUp:(UIButton *)b;
@end
@implementation OEFl
+ (void)nitroDown { gNitroHeld = YES; }
+ (void)nitroUp { gNitroHeld = NO; }
+ (void)jumpDown { DoCarJump(); }
+ (void)driftDown { gDriftHeld = YES; }
+ (void)driftUp { gDriftHeld = NO; }
+ (void)vDown:(UIButton *)b { b.alpha = 0.6; b.layer.shadowColor = [UIColor yellowColor].CGColor; b.layer.shadowOpacity = 1; b.layer.shadowRadius = 10; b.layer.shadowOffset = CGSizeZero; }
+ (void)vUp:(UIButton *)b { b.alpha = 1; b.layer.shadowOpacity = 0; }
@end
static UIButton *gNitroBtn, *gJumpBtn, *gDriftBtn;
static UIButton *MakeFloat(const char *b64, CGFloat fx, CGFloat fy, CGFloat fr, SEL dn, SEL up) {
    CGRect b = gWin.bounds; CGFloat W = MAX(b.size.width, b.size.height), H = MIN(b.size.width, b.size.height), r = fr * H;
    UIButton *bt = [UIButton buttonWithType:UIButtonTypeCustom]; bt.frame = CGRectMake(fx * W - r, fy * H - r, 2 * r, 2 * r);
    NSData *d = [[NSData alloc] initWithBase64EncodedString:[NSString stringWithUTF8String:b64] options:0];
    UIImage *im = d ? [UIImage imageWithData:d] : nil;
    if (im) [bt setBackgroundImage:im forState:UIControlStateNormal];
    else { bt.backgroundColor = [RGB(0x2B4A8B) colorWithAlphaComponent:0.8]; bt.layer.cornerRadius = r; }
    [bt addTarget:OEFl.class action:@selector(vDown:) forControlEvents:UIControlEventTouchDown];
    [bt addTarget:OEFl.class action:dn forControlEvents:UIControlEventTouchDown];
    UIControlEvents ue = UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel;
    [bt addTarget:OEFl.class action:@selector(vUp:) forControlEvents:ue];
    if (up) [bt addTarget:OEFl.class action:up forControlEvents:ue];
    [gWin addSubview:bt]; return bt;
}
// which: 0 = NITRO, 1 = JUMP, 2 = DRIFT
static void FloatBtn(int which, BOOL on) {
    if (!on) {
        if (which == 0) { [gNitroBtn removeFromSuperview]; gNitroBtn = nil; gNitroHeld = NO; }
        else if (which == 1) { [gJumpBtn removeFromSuperview]; gJumpBtn = nil; }
        else { [gDriftBtn removeFromSuperview]; gDriftBtn = nil; gDriftHeld = NO; }
        return;
    }
    if (!gWin) return;
    if (which == 0 && !gNitroBtn) gNitroBtn = MakeFloat(kImgNitro, BTN_NITRO_FX, BTN_NITRO_FY, BTN_NITRO_FR, @selector(nitroDown), @selector(nitroUp));
    if (which == 1 && !gJumpBtn) gJumpBtn = MakeFloat(kImgJump, BTN_JUMP_FX, BTN_JUMP_FY, BTN_JUMP_FR, @selector(jumpDown), nil);
    if (which == 2 && !gDriftBtn) gDriftBtn = MakeFloat(kImgDrift, BTN_DRIFT_FX, BTN_DRIFT_FY, BTN_DRIFT_FR, @selector(driftDown), @selector(driftUp));
}

#define NPAGES 7
@interface OEPickLayer : UIView @end
@interface OEPanel : UIView <UIScrollViewDelegate, UITextFieldDelegate> {
    void *_sel; float _step; int _page; CGFloat _cy[NPAGES], _cw, _logStart;
    NSMutableArray *_scrolls, *_tracks, *_thumbs, *_tabs, *_boxes, *_texts, *_checks, *_sliders, *_stepBtns, *_colRows, *_hRows, *_hTf, *_typed, *_mRows, *_skyChecks, *_logLabels, *_themeChecks;
    UIView *_side, *_title; UILabel *_ttl, *_hud, *_editInfo; UIButton *_closeBtn; UITextField *_nameTf, *_hexTf; OEBtn *_noSpreadB, *_superB; CADisplayLink *_dl; int _frames; CFTimeInterval _last;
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
    _typed = [NSMutableArray array]; _mRows = [NSMutableArray array]; _skyChecks = [NSMutableArray array]; _logLabels = [NSMutableArray array];
    _themeChecks = [NSMutableArray array];
    self.layer.cornerRadius = 12; self.clipsToBounds = YES;
    CGFloat W = f.size.width, H = f.size.height, th = 26, sw = MIN(54, MAX(42, W * 0.1));
    _title = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, th)]; _title.backgroundColor = cAccent(); [self addSubview:_title];
    _ttl = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, W - 50, th)]; _ttl.text = @"ObjEditor  -  three-finger tap closes this menu";
    _ttl.textColor = ContrastOn(cAccent()); _ttl.font = [UIFont boldSystemFontOfSize:10]; [_title addSubview:_ttl];
    _closeBtn = [UIButton buttonWithType:UIButtonTypeSystem]; _closeBtn.frame = CGRectMake(W - 34, 0, 34, th);
    [_closeBtn setTitle:@"\u00D7" forState:UIControlStateNormal]; [_closeBtn setTitleColor:ContrastOn(cAccent()) forState:UIControlStateNormal];
    [_closeBtn addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside]; [_title addSubview:_closeBtn];
    [_title addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    _side = [[UIView alloc] initWithFrame:CGRectMake(8, th + 8, sw, H - th - 16)]; _side.layer.cornerRadius = 12; [self addSubview:_side];
    NSArray *sym = @[@"person.fill", @"car.fill", @"lock.fill", @"cube.fill", @"tray.full.fill", @"gear", @"list.bullet.rectangle"]; NSArray *fb = @[@"G", @"V", @"E", @"H", @"W", @"*", @"L"];
    __unsafe_unretained OEPanel *me = self;
    CGFloat tb = MIN(sw - 10, (H - th - 16 - 16) / NPAGES - 8);
    for (int i = 0; i < NPAGES; i++) {
        OEBtn *t = [OEBtn buttonWithType:UIButtonTypeSystem]; t.frame = CGRectMake(5, 8 + i * (tb + 8), tb, tb); t.layer.cornerRadius = 10;
        UIImage *im = [[UIImage systemImageNamed:sym[i]] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        if (im) [t setImage:im forState:UIControlStateNormal]; else [t setTitle:fb[i] forState:UIControlStateNormal];
        t.act = ^{ [me showPage:i]; }; [t addTarget:t action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [_side addSubview:t]; [_tabs addObject:t];
    }
    CGFloat x0 = 8 + sw + 10, y0 = th + 8, cw = W - x0 - 8, ch = H - th - 16;
    _cw = cw - 24;
    for (int i = 0; i < NPAGES; i++) {
        UIScrollView *sv = [[UIScrollView alloc] initWithFrame:CGRectMake(x0, y0, cw - 20, ch)];
        sv.showsVerticalScrollIndicator = NO; sv.delegate = self; sv.alwaysBounceVertical = YES; [self addSubview:sv]; [_scrolls addObject:sv];
        UIView *tr = [[UIView alloc] initWithFrame:CGRectMake(x0 + cw - 16, y0, 16, ch)]; tr.layer.cornerRadius = 8; [self addSubview:tr]; [_tracks addObject:tr];
        UIView *tm = [[UIView alloc] initWithFrame:CGRectMake(2, 2, 12, 40)]; tm.layer.cornerRadius = 6; [tr addSubview:tm]; [_thumbs addObject:tm];
        _cy[i] = 4;
    }
    NSArray *ax = @[@"X", @"Y", @"Z"];
    // ==== General tab (pg:0) ====
    [self nameRowPg:0];
    // v18.7: colour helpers for the name box (fill the box, then tap Set name)
    [self action:@"Name colours: rainbow (fills the box, then tap Set name)" pg:0 act:^{ [me nameColor:0]; }];
    [self action:@"Name colours: fire" pg:0 act:^{ [me nameColor:1]; }];
    [self action:@"Name colours: ice" pg:0 act:^{ [me nameColor:2]; }];
    [self action:@"Name colours: remove" pg:0 act:^{ [me nameColor:3]; }];
    [self action:@"Learn the name the lobby shows (type it in the box above first)" pg:0 act:^{ [me learnLobbyName]; }];
    [self action:@"Broadcast name to others (calls the game's own sync/send methods - in a match)" pg:0 act:^{
        NSString *r = IL2BroadcastName();
        for (NSUInteger i = 0; i < r.length; i += 60) [me addLog:[r substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, r.length - i))] on:YES];
        [me setInfo:r]; }];
    [self action:@"Name diagnostics (writes what it sees to the Log tab)" pg:0 act:^{
        NSString *d = NameDiagnose();
        for (NSUInteger i = 0; i < d.length; i += 60) [me addLog:[d substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, d.length - i))] on:YES];
        [me setInfo:@"Name diagnostics done - see Log tab"]; }];
    [_mRows addObject:[self slider:@"Player speed (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:0 value:v]; }]];
    [self action:@"Reset speed" pg:0 act:^{ [me resetMod:0]; }];
    [_mRows addObject:[self slider:@"Player jump height (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:1 value:v]; }]];
    [self action:@"Reset jump" pg:0 act:^{ [me resetMod:1]; }];
    [self slider:@"Player size (x scale, 0.1 - 100)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) {
        gPScale = v; PlayerScaleTick();
        [me setInfo:MyPlayer() ? [NSString stringWithFormat:@"Player size x%.3g", v] : @"Player size set - applies once a mission is running"]; }];
    [self slider:@"Enemy size (x scale, 0.1 - 100)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) {
        gEScale = v; EnemyScaleTick();
        [me setInfo:[NSString stringWithFormat:@"Enemy size x%.3g (%d enemy object(s) found)", v, gEN]]; }];
    [self check:@"Telekill (pulls mission enemies inside the radius in front of you)" pg:0 on:NO act:^(BOOL on) {
        gTelekill = on; gTkN = 0; if (on) TelekillScan();
        [me setInfo:on ? (MyPlayer() ? [NSString stringWithFormat:@"Telekill ON - radius %.3g m, pulled %.3g m in front of you", gTkDist, gTkFront] : @"Telekill ON - starts once a mission is running") : @"Telekill OFF (they go back to their own positions)"]; }];
    [self slider:@"Telekill radius (metres - who gets pulled; slide or type up to 2000)" pg:0 min:1.f max:500.f def:50.f tmax:2000.f log:YES act:^(float v) {
        gTkDist = v; [me setInfo:[NSString stringWithFormat:@"Telekill radius = %.3g m (%d pulled right now)", v, gTkN]]; }];
    [self slider:@"Telekill distance in front of you (metres)" pg:0 min:1.f max:40.f def:6.f tmax:100.f act:^(float v) {
        gTkFront = v; [me setInfo:[NSString stringWithFormat:@"Telekill distance = %.3g m in front of you", v]]; }];
    [self check:@"Fly (floats you in the air where you are now - walk around smoothly)" pg:0 on:NO act:^(BOOL on) {
        gFly = on; if (on) FlyCapture();
        [me setInfo:on ? (MyPlayer() ? @"Fly ON - gravity off, height kept (use Fly height +/- to move up/down)" : @"Fly ON - no player yet, turn it off and on in a mission") : @"Fly OFF"]; }];
    [self stepper:@"Fly height - / +" pg:0 minus:^{ gFlyY -= 1.f; } plus:^{ gFlyY += 1.f; }];
    [self check:@"Auto shoot (holds the shoot button down + fires your current weapon)" pg:0 on:NO act:^(BOOL on) {
        gAutoShoot = on;
        if (on) [me setInfo:AutoShootProbe()];
        else { AutoShootObjs(0); [me setInfo:@"Auto shoot OFF"]; } }];
    [self check:@"Silent aim (auto-kills every mission enemy inside the radius below)" pg:0 on:NO act:^(BOOL on) {
        gSilent = on; gSilentKills = 0; if (on) SilentAimTick();
        if (!on) { [me setInfo:@"Silent aim OFF"]; return; }
        [me setInfo:!MyPlayer() ? @"Silent aim ON - starts once a mission is running"
                    : (gVer == 656 && !IL2Ready()) ? @"Silent aim ON - reflection isn't available, killing the hit enemy object only"
                    : [NSString stringWithFormat:@"Silent aim ON - radius %.3g m (enemies)", gSilentR]]; }];
    [self slider:@"Silent aim radius (metres, from you - slide or type up to 2000)" pg:0 min:1.f max:500.f def:50.f tmax:2000.f log:YES act:^(float v) {
        gSilentR = v; [me setInfo:[NSString stringWithFormat:@"Silent aim radius = %.3g m%@", v, gSilent ? [NSString stringWithFormat:@"  (%d killed so far)", gSilentKills] : @""]]; }];
    [self check:@"God mode (immortal + full health/armor)" pg:0 on:NO act:^(BOOL on) { [me setGod:on]; }];
    [self check:@"Infinite ammo (EVERY gun locked at 999/999, even while shooting)" pg:0 on:NO act:^(BOOL on) { [me setAmmo:on]; }];
    [self check:@"Rapid fire (fast fire + 300 bullets per shot)" pg:0 on:NO act:^(BOOL on) { [me setRapid:on]; }];
    _noSpreadB = [self check:@"No spread (bullets straight, reticle still)" pg:0 on:NO act:^(BOOL on) { [me setNoSpread:on]; }];
    _superB = [self check:@"Super spread (bullets go every direction)" pg:0 on:NO act:^(BOOL on) { [me setSuperSpread:on]; }];
    [self check:@"One shot (99999999 damage on every weapon)" pg:0 on:NO act:^(BOOL on) { [me setOneShot:on]; }];
    [self check:@"Anti-freeze (freeze weapons can't stop you)" pg:0 on:NO act:^(BOOL on) { [me setAntiFreeze:on]; }];
    [self check:@"Anti-snow (snow weapons can't trip you)" pg:0 on:NO act:^(BOOL on) { [me setAntiSnow:on]; }];
    [self check:@"No fall damage (off = fall damage is back)" pg:0 on:NO act:^(BOOL on) { [me setNoFall:on]; }];
    [self check:@"Anti-water (water effects can't slow you)" pg:0 on:NO act:^(BOOL on) { gAntiWater = on; IceWaterTick(); [me setInfo:NewMsg(@"Anti-water", on)]; }];
    [self check:@"Invisibility (hide your own model - local only)" pg:0 on:NO act:^(BOOL on) { gInvis = on; InvisTick(); [me setInfo:NewMsg(@"Invisibility", on)]; }];
    [self slider:@"FOV (-1 = game default)" pg:0 min:-1.f max:120.f def:-1.f tmax:170.f act:^(float v) { gFOV = v; FOVTick(); [me setInfo:NewMsg(@"FOV", v >= 0)]; }];
    [self check:@"Lock respawn position (saves where you stand now)" pg:0 on:NO act:^(BOOL on) {
        gLockRespawn = on; if (on) LockRespawnCapture();
        [me setInfo:on ? (gHaveLockedRespawn ? @"Lock respawn ON - after you die you are put back at this spot" : @"Lock respawn ON - but no player yet, turn it off and on again in a mission") : @"Lock respawn OFF"]; }];
    [self check:@"Infinite jetpack (fuel never runs out)" pg:0 on:NO act:^(BOOL on) { [me setJet:on]; }];
    [_mRows addObject:[self slider:@"Jetpack speed (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:2 value:v]; }]];
    [self action:@"Reset jetpack speed" pg:0 act:^{ [me resetMod:2]; }];
    [self check:@"Infinite currency (cash + gold)" pg:0 on:NO act:^(BOOL on) { [me setCash:on]; }];
    [self check:@"Unlock all weapons (experimental)" pg:0 on:NO act:^(BOOL on) { [me setUnlock:on]; }];
    [self slider:@"Time Scale (0.1x - 10x)" pg:0 min:0.1f max:10.f def:1.f tmax:10.f log:YES act:^(float v) { ICALL(f, "UnityEngine.Time::set_timeScale"); if (f) ((void (*)(float))f)(v); }];
    [self slider:@"Fog Density" pg:0 min:0.f max:0.1f def:0.f tmax:1.f act:^(float v) { ICALL(f, "UnityEngine.RenderSettings::set_fogDensity"); if (f) ((void (*)(float))f)(v); }];
    [self slider:@"Ambient Light" pg:0 min:0.f max:2.f def:1.f tmax:4.f act:^(float v) {
        ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); Col c = {v, v, v, 1}; if (f) ((void (*)(Col *))f)(&c); }];
    [self check:@"FPS / position overlay" pg:0 on:NO act:^(BOOL on) { [me setHud:on]; }];
    [self check:@"Auto-sync hitboxes" pg:0 on:YES act:^(BOOL on) { gAuto = on; }];
    for (int i = 0; i < 3; i++)
        [self stepper:[@"Free camera " stringByAppendingString:ax[i]] pg:0 minus:^{ [me cam:i d:-1]; } plus:^{ [me cam:i d:1]; }];
    [self action:@"Reset free camera (X/Y/Z back to 0)" pg:0 act:^{ gCamOff[0] = gCamOff[1] = gCamOff[2] = 0; [me setInfo:@"Free camera reset to the game's own position"]; }];
    // ==== Vehicles tab (pg:1) ====
    [self note:@"Car and Titan mods (6.5.6). NITRO/JUMP/DRIFT buttons, the speed push and the nitro slider need the NEWER 6.5.6 build. If something does nothing, tap CHECK ALL while driving and read the Log tab." pg:1];
    [self check:@"Anti-bulldoze (immune to being run over by cars)" pg:1 on:NO act:^(BOOL on) { [me setAntiBulldoze:on]; }];
    [self check:@"Steal cars (door button targets the nearest car within 12 m, even enemy ones)" pg:1 on:NO act:^(BOOL on) { gSteal = on; [me setInfo:on ? (gVer == 656 ? @"Steal cars ON - walk up to a car and press the door button. If it refuses, use 'Enter nearest car now'" : @"Steal cars is 6.5.6 only") : @"Steal cars OFF"]; }];
    [self action:@"Enter nearest car now" pg:1 act:^{ [me setInfo:EnterNearestCar()]; }];
    void (^dumpLog)(NSString *) = ^(NSString *s) { for (NSUInteger i = 0; i < s.length; i += 60) [me addLog:[s substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, s.length - i))] on:YES]; };
    [self action:@"Scan car offsets (sit in a car first)" pg:1 act:^{ dumpLog(CarScan()); [me setInfo:@"Car scan done - see Log tab"]; }];
    [self action:@"CHECK ALL car-tab mods (sit in a car first)" pg:1 act:^{ dumpLog(CarVerify()); [me setInfo:@"Check done - see Log tab"]; }];
    [self action:@"Dump RCC float fields" pg:1 act:^{ dumpLog(CarFloatDump(0)); [me setInfo:@"RCC dump done - see Log tab"]; }];
    [self action:@"Dump car float fields" pg:1 act:^{ dumpLog(CarFloatDump(1)); [me setInfo:@"Car dump done - see Log tab"]; }];
    [self check:@"Car jump button (on-screen JUMP, uses the multiplier below)" pg:1 on:NO act:^(BOOL on) {
        FloatBtn(1, on);
        [me setInfo:on ? (PhysOK() ? @"JUMP button shown - tap it while driving" : @"JUMP button needs the newer 6.5.6 build") : @"JUMP button hidden"]; }];
    [self check:@"Car jump height boost (also raises the game's own jumpForce)" pg:1 on:NO act:^(BOOL on) { gCarJumpOn = on; [me setInfo:NewMsg(@"Car jump", on)]; }];
    [self slider:@"Car jump height (x multiplier - slide or type up to 1000)" pg:1 min:0.1f max:50.f def:1.f tmax:1000.f log:YES act:^(float v) { gCarJumpMult = v; [me setInfo:NewMsg(@"Car jump", gCarJumpOn)]; }];
    [self check:@"Nitro boost button (on-screen NITRO - hold to boost)" pg:1 on:NO act:^(BOOL on) {
        gNitroOn = on; FloatBtn(0, on);
        [me setInfo:on ? (PhysOK() ? @"NITRO button shown - hold it while driving" : @"NITRO needs the newer 6.5.6 build") : @"NITRO button hidden"]; }];
    [self slider:@"Nitro boost power (m/s^2 forward push - slide or type up to 1000)" pg:1 min:1.f max:1000.f def:40.f tmax:1000.f log:YES act:^(float v) { gNitroAccel = v; [me setInfo:[NSString stringWithFormat:@"Nitro power = %.3g", v]]; }];
    [self check:@"Drift button (on-screen DRIFT - hold to drift, every vehicle)" pg:1 on:NO act:^(BOOL on) {
        gDriftOn = on; FloatBtn(2, on);
        [me setInfo:on ? @"DRIFT button shown - hold it while driving" : @"DRIFT button hidden"]; }];
    [self check:@"Vehicle speed boost (while driving)" pg:1 on:NO act:^(BOOL on) { gCarSpeedOn = on; [me setInfo:NewMsg(@"Vehicle speed", on)]; }];
    [self slider:@"Vehicle speed (x multiplier - top speed + gas push)" pg:1 min:0.1f max:20.f def:1.f tmax:100.f log:YES act:^(float v) { gCarSpeedMult = v; [me setInfo:NewMsg(@"Vehicle speed", gCarSpeedOn)]; }];
    [self check:@"Titan: unlimited ammo (no reload wait)" pg:1 on:NO act:^(BOOL on) { gTitanAmmo = on; [me setInfo:NewMsg(@"Titan ammo", on)]; }];
    [self check:@"Titan: rapid fire (reload + repeat-shot times x0.1)" pg:1 on:NO act:^(BOOL on) { gTitanRapid = on; [me setInfo:NewMsg(@"Titan rapid fire", on)]; }];
    [self slider:@"Titan speed (x multiplier, while driving a Titan)" pg:1 min:0.1f max:20.f def:1.f tmax:20.f log:YES act:^(float v) {
        gTitanSpeedMod.on = (v != 1.f); gTitanSpeedMod.val = v; [me setInfo:NewMsg(@"Titan speed", gTitanSpeedMod.on)]; }];
    // ==== Edit tab (pg:2) ====
    {
        UIScrollView *sv = _scrolls[2];
        _editInfo = [[UILabel alloc] initWithFrame:CGRectMake(4, _cy[2], _cw - 4, 32)]; _editInfo.numberOfLines = 2;
        _editInfo.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium]; _editInfo.text = @"Nothing selected. Tap Select, then tap an object (invisible barriers too).";
        [sv addSubview:_editInfo]; [_texts addObject:_editInfo]; _cy[2] += 38; sv.contentSize = CGSizeMake(_cw, _cy[2] + 8);
    }
    [self gbtn:@"Select" pg:2 col:0 span:2 act:^{ [me startPick]; }];
    [self gbtn:@"Undo" pg:2 col:2 span:1 act:^{ [me undo]; }];
    [self gbtn:@"Duplicate" pg:2 col:3 span:1 act:^{ [me dup]; }]; [self endRow:2];
    [self gbtn:@"X-" pg:2 col:0 span:1 act:^{ [me move:0 d:-1]; }]; [self gbtn:@"X+" pg:2 col:1 span:1 act:^{ [me move:0 d:1]; }];
    [self gbtn:@"Y-" pg:2 col:2 span:1 act:^{ [me move:1 d:-1]; }]; [self gbtn:@"Y+" pg:2 col:3 span:1 act:^{ [me move:1 d:1]; }]; [self endRow:2];
    [self gbtn:@"Z-" pg:2 col:0 span:1 act:^{ [me move:2 d:-1]; }]; [self gbtn:@"Z+" pg:2 col:1 span:1 act:^{ [me move:2 d:1]; }];
    [self gbtn:@"Size -" pg:2 col:2 span:1 act:^{ [me scale:0.9f]; }]; [self gbtn:@"Size +" pg:2 col:3 span:1 act:^{ [me scale:1.1f]; }]; [self endRow:2];
    [self gbtn:@"Rot X-" pg:2 col:0 span:1 act:^{ [me rot:0 d:-1]; }]; [self gbtn:@"Rot X+" pg:2 col:1 span:1 act:^{ [me rot:0 d:1]; }];
    [self gbtn:@"Rot Y-" pg:2 col:2 span:1 act:^{ [me rot:1 d:-1]; }]; [self gbtn:@"Rot Y+" pg:2 col:3 span:1 act:^{ [me rot:1 d:1]; }]; [self endRow:2];
    [self gbtn:@"Rot Z-" pg:2 col:0 span:1 act:^{ [me rot:2 d:-1]; }]; [self gbtn:@"Rot Z+" pg:2 col:1 span:1 act:^{ [me rot:2 d:1]; }];
    [self gbtn:@"Step x2" pg:2 col:2 span:1 act:^{ [me setStep:me->_step * 2]; }]; [self gbtn:@"Step /2" pg:2 col:3 span:1 act:^{ [me setStep:me->_step / 2]; }]; [self endRow:2];
    [self gbtn:@"Hide" pg:2 col:0 span:1 act:^{ [me hide]; }]; [self gbtn:@"Unhide" pg:2 col:1 span:1 act:^{ [me unhide]; }];
    [self gbtn:@"Delete" pg:2 col:2 span:1 act:^{ [me del]; }];
    [self gbtn:@"Col on/off" pg:2 col:3 span:1 act:^{
        ICALL(f, "UnityEngine.Collider::set_enabled");
        if (f && gCollider) { gColOn = !gColOn; ((void (*)(void *, BOOL))f)(gCollider, gColOn);
            [me setInfo:(gColOn ? @"Collider ON (collides again)" : @"Collider OFF (you can walk through it)")]; }
        else [me setInfo:@"Select an object first"];
    }]; [self endRow:2];
    [self gbtn:@"Tp to enemy" pg:2 col:0 span:2 act:^{ [me tpEnemy]; }];
    [self gbtn:@"Tp to selected" pg:2 col:2 span:2 act:^{ [me tpSel]; }]; [self endRow:2];
    // ==== Hitbox tab (pg:3) ====
    for (int g = 0; g < 2; g++) {
        NSMutableArray *rows = [NSMutableArray array];
        for (int i = 0; i < 3; i++) {
            NSString *nm = [NSString stringWithFormat:@"%@ hitbox %@", g ? @"Body" : @"Head", ax[i]];
            OESldRow *r = [self slider:nm pg:3 min:0.1f max:55.f def:gDef[g][i] tmax:200.f act:^(float v) { gSz[g][i] = v; [me applyGroup:g]; }];
            [rows addObject:r];
        }
        [_hRows addObject:rows];
        [self typedRow:g pg:3];
        [self action:[NSString stringWithFormat:@"Apply typed %@ values", g ? @"body" : @"head"] pg:3 act:^{ [me commitTyped:g]; }];
        [self action:(g ? @"Reset body hitbox" : @"Reset head hitbox") pg:3 act:^{ [me resetGroup:g]; }];
    }
    [self action:@"Load picked box collider values (pick one on the Edit tab)" pg:3 act:^{ [me loadCol]; }];
    NSArray *cn = @[@"Box Size X", @"Box Size Y", @"Box Size Z", @"Box Center X", @"Box Center Y", @"Box Center Z"];
    for (int i = 0; i < 6; i++) {
        OESldRow *r = [self slider:cn[i] pg:3 min:(i < 3 ? 0.05f : -10.f) max:(i < 3 ? 20.f : 10.f) def:(i < 3 ? 1.f : 0.f) tmax:100.f act:^(float v) { [me colChanged]; }];
        [_colRows addObject:r];
    }
    // ==== World tab (pg:4) ====
    {
        OEBtn *b0 = [self check:@"Default sky + fog (the game's own)" pg:4 on:YES act:^(BOOL on) {
            for (int j = 1; j < 6; j++) { OEBtn *o = me->_skyChecks[j]; o.selected = NO; [me styleCheck:o]; }
            OEBtn *d = me->_skyChecks[0]; d.selected = YES; [me styleCheck:d]; [me skyReset]; }];
        [_skyChecks addObject:b0];
    }
    for (int i = 0; i < 5; i++) {
        OEBtn *b = [self check:[NSString stringWithFormat:@"%s + matching fog", kSky[i].n] pg:4 on:NO act:^(BOOL on) {
            for (int j = 0; j < 6; j++) if (j != i + 1) { OEBtn *o = me->_skyChecks[j]; o.selected = NO; [me styleCheck:o]; }
            if (on) [me sky:i]; else { OEBtn *d = me->_skyChecks[0]; d.selected = YES; [me styleCheck:d]; [me skyReset]; } }];
        [_skyChecks addObject:b];
    }
    [self action:@"Sky diagnostics (writes every step to the Log tab)" pg:4 act:^{ SkyDiagnose(); [me flushSkyLog]; [me setInfo:@"Sky diagnostics done - see Log tab"]; }];
    for (int i = 0; i < 4; i++) [self action:[NSString stringWithFormat:@"Save slot %d (selected object)", i + 1] pg:4 act:^{ [me saveSlot:i]; }];
    for (int i = 0; i < 4; i++) [self action:[NSString stringWithFormat:@"Load slot %d (onto selected)", i + 1] pg:4 act:^{ [me loadSlot:i]; }];
    // ==== Settings (pg:5): theme picker + custom hex + close ====
    [self note:@"Menu theme" pg:5];
    for (int i = 0; i < NTHEMES; i++) {
        int idx = i;
        OEBtn *b = [self check:kThemeNames[i] pg:5 on:(i == gTheme) act:^(BOOL on) {
            if (on) [me setThemeIndex:idx]; else { [(OEBtn *)me->_themeChecks[idx] setSelected:YES]; [me styleCheck:me->_themeChecks[idx]]; }
        }];
        [_themeChecks addObject:b];
    }
    {
        UIScrollView *sv5 = _scrolls[5]; CGFloat y = _cy[5];
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = @"Or type a hex color and tap Apply (e.g. FF8800)";
        l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv5 addSubview:l]; [_texts addObject:l]; y += 18;
        _hexTf = [[UITextField alloc] initWithFrame:CGRectMake(0, y, _cw - 90, 34)];
        _hexTf.layer.cornerRadius = 8; _hexTf.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium]; _hexTf.textAlignment = NSTextAlignmentCenter;
        _hexTf.placeholder = @"Hex, e.g. FF8800"; _hexTf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        _hexTf.autocorrectionType = UITextAutocorrectionTypeNo; _hexTf.returnKeyType = UIReturnKeyDone; _hexTf.delegate = self; _hexTf.tag = 300;
        [sv5 addSubview:_hexTf]; [_typed addObject:_hexTf];
        OEBtn *applyHexBtn = [OEBtn buttonWithType:UIButtonTypeCustom]; applyHexBtn.frame = CGRectMake(_cw - 84, y, 84, 34); applyHexBtn.layer.cornerRadius = 8;
        [applyHexBtn setTitle:@"Apply" forState:UIControlStateNormal]; applyHexBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
        applyHexBtn.act = ^{ [me applyHex]; };
        [applyHexBtn addTarget:applyHexBtn action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [sv5 addSubview:applyHexBtn]; [_boxes addObject:applyHexBtn]; [_stepBtns addObject:applyHexBtn];
        _cy[5] = y + 40; sv5.contentSize = CGSizeMake(_cw, _cy[5] + 8);
    }
    [self action:@"Close menu" pg:5 act:^{ [me closeMenu]; }];
    // ==== Log (pg:6) ====
    [self action:@"Clear log" pg:6 act:^{ [me clearLog]; }];
    _logStart = _cy[6];
    if (gName.length) _nameTf.text = gName;
    [self applyTheme]; [self showPage:0];
    return self;
}
- (void)setThemeIndex:(int)idx {
    gTheme = idx;
    for (int j = 0; j < NTHEMES; j++) { OEBtn *o = _themeChecks[j]; o.selected = (j == idx); [self styleCheck:o]; }
    [NSUserDefaults.standardUserDefaults setInteger:idx forKey:@"oe_theme"];
    [self applyTheme];
    [self setInfo:[NSString stringWithFormat:@"Theme: %@", kThemeNames[idx]]];
}
- (void)applyHex {
    NSString *s = [_hexTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    s = [s stringByReplacingOccurrencesOfString:@"#" withString:@""];
    if (s.length != 6) { [self setInfo:@"Type a 6-digit hex code, like FF8800"]; return; }
    NSScanner *sc = [NSScanner scannerWithString:s]; unsigned int v = 0;
    if (![sc scanHexInt:&v] || !sc.isAtEnd) { [self setInfo:@"That's not a valid hex code"]; return; }
    gCustomHex = v; gTheme = TH_CUSTOM;
    [NSUserDefaults.standardUserDefaults setInteger:TH_CUSTOM forKey:@"oe_theme"];
    [NSUserDefaults.standardUserDefaults setInteger:v forKey:@"oe_customhex"];
    for (int j = 0; j < NTHEMES; j++) { OEBtn *o = _themeChecks[j]; o.selected = NO; [self styleCheck:o]; }
    [self endEditing:YES];
    [self applyTheme];
    [self setInfo:[NSString stringWithFormat:@"Custom theme #%06X applied", v]];
}
- (void)addLog:(NSString *)t on:(BOOL)on {
    static NSDateFormatter *df; if (!df) { df = [NSDateFormatter new]; df.dateFormat = @"HH:mm:ss"; }
    UIScrollView *sv = _scrolls[6];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, _cy[6], _cw - 4, 18)];
    l.text = [NSString stringWithFormat:@"[%@]  %@  %@", [df stringFromDate:[NSDate date]], on ? @"ENABLED" : @"DISABLED", t];
    l.textColor = on ? RGB(0x2F6BFF) : RGB(0xE03434);
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.6;
    [sv addSubview:l]; [_logLabels addObject:l];
    _cy[6] += 20; sv.contentSize = CGSizeMake(_cw, _cy[6] + 8);
    CGFloat over = sv.contentSize.height - sv.bounds.size.height;
    if (over > 0) [sv setContentOffset:CGPointMake(0, over) animated:NO];
    [self updBar:6];
}
// Moves the sky code's step-by-step diagnostics (SkyD in oe_sky.h) into the Log tab.
- (void)flushSkyLog {
    NSArray *lines = [gSkyLog copy]; [gSkyLog removeAllObjects]; gSkyVerbose = NO;
    for (NSString *s in lines) for (NSUInteger i = 0; i < s.length; i += 60)
        [self addLog:[s substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, s.length - i))] on:YES];
}
- (void)clearLog {
    for (UILabel *l in _logLabels) [l removeFromSuperview];
    [_logLabels removeAllObjects];
    UIScrollView *sv = _scrolls[6]; _cy[6] = _logStart; sv.contentSize = CGSizeMake(_cw, _cy[6] + 8); [self updBar:6];
}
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
    NSString *title = [t copy];
    b.act = ^{ wb.selected = !wb.selected; [me styleCheck:wb]; if (a) a(wb.selected); [me addLog:title on:wb.selected]; };
    return b;
}
- (OEBtn *)action:(NSString *)t pg:(int)pg act:(void (^)(void))a {
    OEBtn *b = [self rowWithTitle:t pg:pg on:NO];
    __unsafe_unretained OEBtn *wb = b; __unsafe_unretained OEPanel *me = self;
    b.act = ^{ wb.selected = YES; [me styleCheck:wb]; if (a) a();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.18 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ wb.selected = NO; [me styleCheck:wb]; }); };
    return b;
}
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
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 68)]; l.text = t; l.numberOfLines = 6;
    l.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium]; [sv addSubview:l]; [_texts addObject:l];
    _cy[pg] = y + 72; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (OESldRow *)slider:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm act:(void (^)(float))a {
    return [self slider:t pg:pg min:mn max:mx def:d tmax:tm log:NO act:a];
}
- (OESldRow *)slider:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm log:(BOOL)lg act:(void (^)(float))a {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = t;
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.7; [sv addSubview:l]; [_texts addObject:l];
    OESldRow *r = [[OESldRow alloc] initWithFrame:CGRectMake(0, y + 18, _cw, 30) min:mn max:mx def:d tmax:tm log:lg act:a];
    [sv addSubview:r]; [_sliders addObject:r];
    _cy[pg] = y + 54; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return r;
}
- (void)nameRowPg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = @"Set name - colours like [FF0000]Red[-] work, same as the in-game box";
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.6; [sv addSubview:l]; [_texts addObject:l];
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
- (void)styleCheck:(OEBtn *)b { b.box.backgroundColor = b.selected ? cAccent() : cBox(); b.mark.hidden = !b.selected; }
- (void)applyTheme {
    self.backgroundColor = cBg(); _side.backgroundColor = cSide();
    UIColor *tc = cTitle(); _title.backgroundColor = tc; _ttl.textColor = ContrastOn(tc); [_closeBtn setTitleColor:ContrastOn(tc) forState:UIControlStateNormal];
    for (UIView *v in _boxes) v.backgroundColor = cBox();
    for (UILabel *l in _texts) l.textColor = cTxt();
    for (OEBtn *b in _stepBtns) [b setTitleColor:cTxt() forState:UIControlStateNormal];
    for (OEBtn *b in _checks) [self styleCheck:b];
    for (OESldRow *r in _sliders) { r.backgroundColor = cBox(); r.tf.textColor = cTxt(); r.rs.backgroundColor = cSide(); [r.rs setTitleColor:cTxt() forState:UIControlStateNormal]; }
    for (UITextField *t in _typed) { t.backgroundColor = cBox(); t.textColor = cTxt(); }
    for (UIView *t in _tracks) t.backgroundColor = cBox();
    for (UIView *t in _thumbs) t.backgroundColor = cThumb();
    [self styleTabs]; [self setupAnim];
}
- (void)setupAnim {
    BOOL border = ThemeHasBorder(gTheme), anim = ThemeIsAnimated(gTheme);
    if (border) {
        if (!gBd) { gBd = [[OEBorder alloc] initWithFrame:self.bounds]; gBd.radius = 12; gBd.width = 3; }
        gBd.th = gTheme; gBd.frame = self.bounds; if (gBd.superview != self) [self addSubview:gBd];
        [self bringSubviewToFront:gBd]; [gBd updatePhase:gPhase];
    } else [gBd removeFromSuperview];
    if (anim && !gAnim) {
        gAnim = [CADisplayLink displayLinkWithTarget:self selector:@selector(animTick:)];
        gAnim.preferredFramesPerSecond = 30; [gAnim addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }
    gAnim.paused = !anim || !self.superview;
}
- (void)didMoveToSuperview { gAnim.paused = !self.superview || !ThemeIsAnimated(gTheme); }
- (void)animTick:(CADisplayLink *)dl {
    gPhase = fmod(gPhase + dl.duration * 0.2, 1.0);
    if (gBd.superview) [gBd updatePhase:gPhase];
    UIColor *tc = cTitle(); _title.backgroundColor = tc; _ttl.textColor = ContrastOn(tc); [_closeBtn setTitleColor:ContrastOn(tc) forState:UIControlStateNormal];
    for (OEBtn *b in _checks) if (b.selected && !b.superview.hidden) [self styleCheck:b];
}
- (void)styleTabs {
    for (int i = 0; i < NPAGES; i++) {
        OEBtn *t = _tabs[i]; BOOL on = (i == _page);
        t.backgroundColor = on ? cSel() : UIColor.clearColor;
        UIColor *c = on ? ContrastOn(cSel()) : cTxt();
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
    for (int i = 0; i < NPAGES; i++) { ((UIView *)_scrolls[i]).hidden = (i != pg); ((UIView *)_tracks[i]).hidden = (i != pg); }
    [self updBar:pg];
}
- (void)setInfo:(NSString *)s { _ttl.text = s; _editInfo.text = s; }
- (void)closeMenu { [self endEditing:YES]; [self removeFromSuperview]; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + p.x, self.center.y + p.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
// v18.7: fills the name box with per-letter NGUI colour tags (style 0 rainbow, 1 fire, 2 ice) or removes them (3). Then tap Set name.
// v19.1: you type the name the lobby/game currently shows (e.g. your real name); it is remembered as an old name so Set name can find and replace it.
- (void)learnLobbyName {
    NSString *t = [_nameTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]; [self endEditing:YES];
    if (!t.length) { [self setInfo:@"Type the name the lobby currently shows into the name box first"]; return; }
    if (!gOldNames) gOldNames = [NSMutableSet set];
    [gOldNames addObject:t]; OldNamesSave();
    NSString *res = gVer == 656 ? LobbyFindText(t) : @"6.5.6 only";
    for (NSUInteger i = 0; i < res.length; i += 60) [self addLog:[res substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, res.length - i))] on:YES];
    [self setInfo:[@"Learned. " stringByAppendingString:res]];
}
- (void)nameColor:(int)style {
    NSString *t = _nameTf.text ?: @"";
    if (!NameStripTags(t).length) { [self setInfo:@"Type a name first"]; return; }
    _nameTf.text = style == 3 ? NameStripTags(t) : NameColorize(t, style);
    [self setInfo:style == 3 ? @"Colours removed" : @"Colours added - tap Set name to apply"];
}
- (void)nameApply {
    NSString *n = [_nameTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]; [self endEditing:YES];
    if (!n.length) { [self setInfo:@"Type a name first"]; return; }
    if (!gOldNames) gOldNames = [NSMutableSet set];
    // remember the CURRENT name(s) BEFORE overwriting them, otherwise the scan can never find the old lobby text
    NSString *oldPref = [NSUserDefaults.standardUserDefaults stringForKey:@"keyName"];
    if (oldPref.length) [gOldNames addObject:oldPref];
    if (gName.length) [gOldNames addObject:gName];
    WriteKeyName(n);
    gName = n;
    gNameStatus = nil; gNameManual = YES;
    NSString *err = SetNick(n); gNameManual = NO;
    [self setInfo:[NSString stringWithFormat:@"Name '%@' - %@%@", n, gNameStatus ?: @"saved", err ? [@" | " stringByAppendingString:err] : @""]];
    [self addLog:[NSString stringWithFormat:@"Name set to '%@'", n] on:YES];
    NSString *stt = [(gNameStatus ?: @"") stringByAppendingString:gNameRep.length ? [@" | changed: " stringByAppendingString:gNameRep] : @""];
    for (NSUInteger i = 0; i < stt.length; i += 60) [self addLog:[stt substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, stt.length - i))] on:YES];
}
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
    gAmmo = on; gAW = nil; WeaponModsTick(); AmmoAllTick();
    [self setInfo:on ? (MyPlayer() ? @"Infinite ammo ON (every gun locked at 999/999, even while shooting)" : @"Infinite ammo ON - starts once a mission is running") : @"Infinite ammo OFF (original capacity restored)"];
}
- (void)setRapid:(BOOL)on {
    gRapid = on; WeaponModsTick();
    [self setInfo:on ? (MyPlayer() ? (gVer == 656 ? @"Rapid fire ON (300 bullets per shot)" : @"Rapid fire ON (300-bullet shots are 6.5.6 only)") : @"Rapid fire ON - starts once a mission is running") : @"Rapid fire OFF (original fire rate and bullets restored)"];
}
- (void)setNoSpread:(BOOL)on {
    gNoSpread = on; if (on) { gSuperSpread = NO; _superB.selected = NO; [self styleCheck:_superB]; }
    WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"No spread ON" : @"No spread ON - starts once a mission is running") : @"No spread OFF (original spread restored)"];
}
- (void)setSuperSpread:(BOOL)on {
    gSuperSpread = on; if (on) { gNoSpread = NO; _noSpreadB.selected = NO; [self styleCheck:_noSpreadB]; }
    WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"Super spread ON" : @"Super spread ON - starts once a mission is running") : @"Super spread OFF (original spread restored)"];
}
- (void)setOneShot:(BOOL)on { gOneShot = on; WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"One shot ON (99999999 damage)" : @"One shot ON - starts once a mission is running") : @"One shot OFF (original damage restored)"]; }
- (void)setAntiFreeze:(BOOL)on { gAntiFreeze = on; ImmunTick(); [self setInfo:NewMsg(@"Anti-freeze", on)]; }
- (void)setAntiSnow:(BOOL)on { gAntiSnow = on; ImmunTick(); [self setInfo:NewMsg(@"Anti-snow", on)]; }
- (void)setNoFall:(BOOL)on { gNoFall = on; NoFallTick(); [self setInfo:NewMsg(@"No fall damage", on)]; }
- (void)setAntiBulldoze:(BOOL)on {
    gAntiBulldoze = on; BulldozeTick();
    if (L.carDmg < 0) { [self setInfo:@"Anti-bulldoze: not mapped for 4.4.1 yet"]; return; }
    [self setInfo:NewMsg(@"Anti-bulldoze", on)];
}
- (void)setJet:(BOOL)on {
    gJet = on; if (on) { gJB = NULL; gJFn = 0; JetTick(); }   // re-search from scratch every time it is switched on
    if (!on) { [self setInfo:@"Infinite jetpack OFF"]; return; }
    if (gVer == 441) { [self setInfo:@"Infinite jetpack ON (needs a jetpack equipped)"]; return; }
    [self setInfo:MyPlayer() ? (gJetOK ? @"Infinite jetpack ON (fuel kept full)" : @"Infinite jetpack ON - waiting for your jetpack object (equip/use it once)")
                             : @"Infinite jetpack ON - starts once a mission is running"];
}
- (void)setCash:(BOOL)on {
    gCash = on; if (on) CashTick();
    [self setInfo:on ? (gVer == 441 ? @"Infinite currency ON (cash + gold set to 999,999,999)" : @"Infinite currency is 4.4.1 only") : @"Infinite currency OFF"];
}
- (void)setUnlock:(BOOL)on {
    gUnlock = on; if (on) UnlockTick();
    [self setInfo:on ? (gVer == 441 ? @"Unlock all ON (experimental) - reopen the shop/arsenal to check" : @"Unlock all is 4.4.1 only") : @"Unlock all OFF"];
}
// i: 0 Day, 1 Morning, 2 Route 66, 3 Night (these four swap the real sky picture), 4 Night horizon (flat color + fog only).
- (void)sky:(int)i {
    SkySave(); if (!gSkySaved) { [self setInfo:@"No camera yet - load into a map first"]; return; }
    SkySet(2, kSky[i].c, kSky[i].c);
    static const int kKind[5] = { 0, 0, 0, 1, -1 };   // sky option -> picture kind used by SkyApply
    gSkyVerbose = YES;
    if (kKind[i] >= 0) {
        NSString *why = nil; gSkyKind = kKind[i];
        BOOL ok = SkyApply(gSkyKind, &why);
        [self flushSkyLog];
        [self setInfo:ok ? [NSString stringWithFormat:@"Sky: %s - real sky picture swapped in (fog color matched)", kSky[i].n]
                         : [NSString stringWithFormat:@"Sky: %s - fog set, picture not swapped yet: %@", kSky[i].n, why ?: @"unknown"]];
        return;
    }
    SkyRestore(); [self flushSkyLog];
    [self setInfo:[NSString stringWithFormat:@"Sky: %s (flat color + matching fog)", kSky[i].n]];
}
- (void)skyReset {
    gSkyVerbose = YES; SkyRestore(); [self flushSkyLog];
    if (!gSkySaved) { [self setInfo:@"Sky restored to the game's own picture"]; return; }
    SkySet(gOrigClear, gOrigBg, gOrigFog); [self setInfo:@"Sky and fog restored to the game's originals"];
}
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
    else if (tf.tag == 300) [self applyHex];
    else if (tf.tag >= 100) [self commitTyped:(int)tf.tag - 100];
    else [tf resignFirstResponder];
    return YES;
}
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
// v18.3: Free camera X/Y/Z buttons add to a persistent offset (gCamOff) that CamTick keeps applied to the real camera.
// The "Step x2" / "Step /2" buttons on the Edit tab change how far each press moves it.
- (void)cam:(int)i d:(float)d {
    gCamOff[i] += d * _step;
    [self setInfo:[NSString stringWithFormat:@"Camera offset  X %.2f  Y %.2f  Z %.2f", gCamOff[0], gCamOff[1], gCamOff[2]]];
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

@interface OEOpener : NSObject <UIGestureRecognizerDelegate> @property (nonatomic, weak) UIWindow *w; @end
@implementation OEOpener
- (void)tap {
    OEPanel *p = [OEPanel shared];
    if (p.superview) [p removeFromSuperview]; else [self.w addSubview:p];
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)o { return YES; }
@end
static OEOpener *gOpener;

// ===================== CROC LOGIN SYSTEM =====================
#define API @"https://croc-mod2.bcwcroc.workers.dev"   // your Worker URL, no slash at the end
#define HB_FAILS_MAX 2   // heartbeat every 30s; 2 failed checks in a row (e.g. wifi off) = crash
static NSString *gUser, *gToken; static int gHbFails;

static void CrashNow(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *w = gWin ?: UIApplication.sharedApplication.windows.firstObject;
        UIView *v = [[UIView alloc] initWithFrame:w.bounds]; v.backgroundColor = UIColor.blackColor;
        UILabel *l = [[UILabel alloc] initWithFrame:v.bounds]; l.text = @"Error 404"; l.textColor = UIColor.whiteColor;
        l.textAlignment = NSTextAlignmentCenter; l.font = [UIFont boldSystemFontOfSize:36];
        [v addSubview:l]; [w addSubview:v];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ abort(); });
    });
}
static NSString *DevID(void) { return UIDevice.currentDevice.identifierForVendor.UUIDString ?: @"x"; }
static void Api(NSString *path, NSDictionary *body, void (^cb)(int, NSDictionary *)) {
    NSURL *url = [NSURL URLWithString:[API stringByAppendingString:path]];
    if (!url) { cb(-1, @{@"_err": @"bad API url"}); return; }
    NSMutableURLRequest *r = [NSMutableURLRequest requestWithURL:url];
    r.HTTPMethod = @"POST"; r.timeoutInterval = 15; [r setValue:@"application/json" forHTTPHeaderField:@"content-type"];
    r.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
    [[NSURLSession.sharedSession dataTaskWithRequest:r completionHandler:^(NSData *d, NSURLResponse *resp, NSError *e) {
        int code = e ? -1 : (int)((NSHTTPURLResponse *)resp).statusCode;
        id j = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
        if (![j isKindOfClass:NSDictionary.class]) j = @{};
        if (e) j = @{@"_err": e.localizedDescription ?: @"network"};
        dispatch_async(dispatch_get_main_queue(), ^{ cb(code, j); });
    }] resume];
}
static void StartHeartbeat(void) {
    [NSTimer scheduledTimerWithTimeInterval:30 repeats:YES block:^(NSTimer *t) {
        Api(@"/hb", @{@"user": gUser ?: @"", @"token": gToken ?: @"", @"device": DevID()}, ^(int c, NSDictionary *j) {
            if (c == 200) { gHbFails = 0; return; }
            if (c == -1) { if (++gHbFails >= HB_FAILS_MAX) CrashNow(); return; }
            CrashNow(); // kicked, banned, or token invalid
        });
    }];
}
static void StartMod(void) {
    gOpener = [OEOpener new]; gOpener.w = gWin;
    UITapGestureRecognizer *g = [[UITapGestureRecognizer alloc] initWithTarget:gOpener action:@selector(tap)];
    g.numberOfTouchesRequired = 3; g.cancelsTouchesInView = NO; g.delaysTouchesEnded = NO; g.delegate = gOpener;
    [gWin addGestureRecognizer:g];
    [NSTimer scheduledTimerWithTimeInterval:1.5 repeats:YES block:^(NSTimer *t) { if (gAuto) { int c[2]; ApplyBoxes(c); } }];
    [NSTimer scheduledTimerWithTimeInterval:0.1 repeats:YES block:^(NSTimer *t) { Enforce(); }];
    [NSTimer scheduledTimerWithTimeInterval:0.02 repeats:YES block:^(NSTimer *t) { FastTick(); }];
    // v18.6: if a name was saved from an earlier launch, apply it ONCE a few seconds after login (lobby), not on a repeating timer.
    if (gName.length) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ if (gName.length) SetNick(gName); });
}

// ---- Small reusable "toast" popup shown after a successful login ----
static void ShowToast(UIWindow *w, NSString *text) {
    if (!w) return;
    UILabel *l = [[UILabel alloc] init];
    l.text = text; l.textColor = UIColor.whiteColor; l.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    l.textAlignment = NSTextAlignmentCenter; l.numberOfLines = 1;
    [l sizeToFit];
    CGFloat pad = 20, w2 = l.bounds.size.width + pad * 2, h2 = 44;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake((w.bounds.size.width - w2) / 2, 60, w2, h2)];
    card.backgroundColor = [RGB(0x101216) colorWithAlphaComponent:0.96]; card.layer.cornerRadius = h2 / 2;
    card.layer.borderWidth = 1; card.layer.borderColor = RGB(0x2F6BFF).CGColor;
    card.layer.shadowColor = UIColor.blackColor.CGColor; card.layer.shadowOpacity = 0.4; card.layer.shadowRadius = 14; card.layer.shadowOffset = CGSizeMake(0, 6);
    l.frame = CGRectMake(pad, 0, l.bounds.size.width, h2);
    [card addSubview:l]; [w addSubview:card];
    card.alpha = 0; card.transform = CGAffineTransformMakeTranslation(0, -16);
    [UIView animateWithDuration:0.3 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0.4 options:0 animations:^{
        card.alpha = 1; card.transform = CGAffineTransformIdentity;
    } completion:^(BOOL done) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [UIView animateWithDuration:0.25 animations:^{ card.alpha = 0; card.transform = CGAffineTransformMakeTranslation(0, -16); }
                              completion:^(BOOL d2) { [card removeFromSuperview]; }];
        });
    }];
}

// ===================== WELCOME / LOGIN SCREEN (OEGate) - frame-based layout ====================
@interface OEGate : UIView <UITextFieldDelegate> @end
@implementation OEGate {
    UIVisualEffectView *_blur; UIView *_card, *_badge, *_seg, *_segInd, *_uWrap, *_pWrap, *_dot;
    OEBorder *_edge; CAGradientLayer *_badgeG, *_mainG;
    UILabel *_title, *_sub, *_msg, *_foot, *_badgeL; UIImageView *_uIc, *_pIc;
    UITextField *_u, *_p; UIButton *_main, *_segA, *_segB, *_eye; UIActivityIndicatorView *_spin;
    BOOL _req, _busy; NSTimer *_poll; NSString *_name; CADisplayLink *_dl; CGFloat _ph, _kb, _cw, _ch;
}
- (UIView *)fieldWrap {
    UIView *w = [[UIView alloc] init]; w.backgroundColor = RGB(0x13161B); w.layer.cornerRadius = 12;
    w.layer.borderWidth = 1; w.layer.borderColor = RGB(0x242932).CGColor; return w;
}
- (UITextField *)field:(NSString *)ph {
    UITextField *t = [[UITextField alloc] init]; t.textColor = UIColor.whiteColor; t.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    t.attributedPlaceholder = [[NSAttributedString alloc] initWithString:ph attributes:@{NSForegroundColorAttributeName: RGB(0x5B6270)}];
    t.autocorrectionType = UITextAutocorrectionTypeNo; t.autocapitalizationType = UITextAutocapitalizationTypeNone;
    t.spellCheckingType = UITextSpellCheckingTypeNo; t.returnKeyType = UIReturnKeyDone; t.delegate = self; return t;
}
- (UIImageView *)icon:(NSString *)n {
    UIImageView *v = [[UIImageView alloc] initWithImage:[[UIImage systemImageNamed:n] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate]];
    v.tintColor = RGB(0x5B6270); v.contentMode = UIViewContentModeScaleAspectFit; return v;
}
- (UILabel *)label:(CGFloat)sz w:(UIFontWeight)wt c:(UIColor *)c {
    UILabel *l = [[UILabel alloc] init]; l.font = [UIFont systemFontOfSize:sz weight:wt]; l.textColor = c; return l;
}
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;   // follows the window when the aspect ratio changes
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.55];
    _blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
    _blur.frame = self.bounds; _blur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight; [self addSubview:_blur];

    _card = [[UIView alloc] init]; _card.backgroundColor = [RGB(0x0D0F14) colorWithAlphaComponent:0.96]; _card.layer.cornerRadius = 24;
    _card.layer.borderWidth = 1; _card.layer.borderColor = RGB(0x1C2027).CGColor;
    _card.layer.shadowOpacity = 0.55; _card.layer.shadowRadius = 28; _card.layer.shadowOffset = CGSizeZero; _card.layer.shadowColor = Hue(0).CGColor;
    [self addSubview:_card];
    _edge = [[OEBorder alloc] init]; _edge.th = TH_RGBOUT; _edge.radius = 24; _edge.width = 3; _edge.seg = 38; [_card addSubview:_edge];   // animated rainbow corners

    _badge = [[UIView alloc] init]; _badge.layer.cornerRadius = 16; _badge.clipsToBounds = YES;
    _badgeG = [CAGradientLayer layer]; _badgeG.colors = @[(id)RGB(0x3B6FE0).CGColor, (id)RGB(0x9B4BFF).CGColor];
    _badgeG.startPoint = CGPointMake(0, 0); _badgeG.endPoint = CGPointMake(1, 1); [_badge.layer addSublayer:_badgeG];
    _badgeL = [self label:22 w:UIFontWeightHeavy c:UIColor.whiteColor]; _badgeL.text = @"SX"; _badgeL.textAlignment = NSTextAlignmentCenter; [_badge addSubview:_badgeL];
    [_card addSubview:_badge];

    _title = [self label:22 w:UIFontWeightBold c:UIColor.whiteColor]; _title.text = @"Welcome to SoftwareX"; _title.textAlignment = NSTextAlignmentCenter;
    _title.adjustsFontSizeToFitWidth = YES; _title.minimumScaleFactor = 0.7; [_card addSubview:_title];
    _sub = [self label:13 w:UIFontWeightMedium c:RGB(0x7A8290)]; _sub.textAlignment = NSTextAlignmentCenter; [_card addSubview:_sub];

    _seg = [[UIView alloc] init]; _seg.backgroundColor = RGB(0x13161B); _seg.layer.cornerRadius = 12; [_card addSubview:_seg];
    _segInd = [[UIView alloc] init]; _segInd.backgroundColor = RGB(0x232A38); _segInd.layer.cornerRadius = 9; [_seg addSubview:_segInd];
    _segA = [UIButton buttonWithType:UIButtonTypeCustom]; [_segA setTitle:@"Sign in" forState:UIControlStateNormal];
    _segB = [UIButton buttonWithType:UIButtonTypeCustom]; [_segB setTitle:@"Request access" forState:UIControlStateNormal];
    for (UIButton *b in @[_segA, _segB]) { b.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]; [_seg addSubview:b]; }
    [_segA addTarget:self action:@selector(goLogin) forControlEvents:UIControlEventTouchUpInside];
    [_segB addTarget:self action:@selector(goRequest) forControlEvents:UIControlEventTouchUpInside];

    _u = [self field:@"Username"]; _uWrap = [self fieldWrap]; _uIc = [self icon:@"person.fill"]; [_uWrap addSubview:_uIc]; [_uWrap addSubview:_u]; [_card addSubview:_uWrap];
    _p = [self field:@"Request password"]; _p.secureTextEntry = YES; _pWrap = [self fieldWrap]; _pIc = [self icon:@"lock.fill"];
    _eye = [UIButton buttonWithType:UIButtonTypeCustom]; _eye.tintColor = RGB(0x5B6270);
    [_eye setImage:[[UIImage systemImageNamed:@"eye.slash.fill"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
    [_eye addTarget:self action:@selector(toggleEye) forControlEvents:UIControlEventTouchUpInside];
    [_pWrap addSubview:_pIc]; [_pWrap addSubview:_p]; [_pWrap addSubview:_eye]; [_card addSubview:_pWrap];

    _dot = [[UIView alloc] init]; _dot.layer.cornerRadius = 4; [_card addSubview:_dot];
    _msg = [self label:12 w:UIFontWeightMedium c:RGB(0x8A8F9C)]; _msg.numberOfLines = 2; [_card addSubview:_msg];

    _main = [UIButton buttonWithType:UIButtonTypeCustom]; _main.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _main.layer.cornerRadius = 14; _main.layer.shadowColor = RGB(0x5B5BFF).CGColor; _main.layer.shadowOpacity = 0.4; _main.layer.shadowRadius = 12; _main.layer.shadowOffset = CGSizeMake(0, 5);
    _mainG = [CAGradientLayer layer]; _mainG.colors = @[(id)RGB(0x3B6FE0).CGColor, (id)RGB(0x7B4BFF).CGColor];
    _mainG.startPoint = CGPointMake(0, .5); _mainG.endPoint = CGPointMake(1, .5); _mainG.cornerRadius = 14; [_main.layer insertSublayer:_mainG atIndex:0];
    _spin = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium]; _spin.color = UIColor.whiteColor; _spin.hidesWhenStopped = YES; [_main addSubview:_spin];
    [_main addTarget:self action:@selector(mainTap) forControlEvents:UIControlEventTouchUpInside];
    [_main addTarget:self action:@selector(press:) forControlEvents:UIControlEventTouchDown];
    [_main addTarget:self action:@selector(unpress:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    [_card addSubview:_main];

    _foot = [self label:11 w:UIFontWeightSemibold c:RGB(0x4A505C)]; _foot.text = @"MOD MADE BY CROC  \u2022  v18.9"; _foot.textAlignment = NSTextAlignmentCenter; [_card addSubview:_foot];

    NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:@"croc_user"]; if (saved) _u.text = saved;
    [self setStatus:0 text:@"Ready"];
    [self layoutFor:NO];
    _card.alpha = 0; [UIView animateWithDuration:0.3 animations:^{ self->_card.alpha = 1; }];
    _dl = [CADisplayLink displayLinkWithTarget:self selector:@selector(spinTick:)]; [_dl addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(kbChange:) name:UIKeyboardWillChangeFrameNotification object:nil];
    return self;
}
- (void)dealloc { [NSNotificationCenter.defaultCenter removeObserver:self]; [_dl invalidate]; }
- (void)didMoveToWindow { if (!self.window) { [_dl invalidate]; _dl = nil; } }
// Runs every frame: animates the rainbow corners/glow AND forces this view to match the window, so the card is ALWAYS centered
- (void)spinTick:(CADisplayLink *)d {
    CGRect sb = self.superview.bounds; if (self.superview && !CGRectEqualToRect(self.frame, sb)) self.frame = sb;
    _ph = fmod(_ph + d.duration * 0.25, 1.0); [_edge updatePhase:_ph]; _card.layer.shadowColor = Hue(_ph).CGColor;
}
- (void)layoutSubviews { [super layoutSubviews]; [self layoutFor:_req]; }
- (void)placeCard {
    CGFloat W = self.bounds.size.width, H = self.bounds.size.height;
    CGFloat s = MAX(0.5, MIN(1.0, (H - 24) / _ch));          // shrinks to fit short (landscape) screens
    _card.transform = CGAffineTransformIdentity; _card.bounds = CGRectMake(0, 0, _cw, _ch);
    CGFloat cy = MAX(H / 2 - _kb, _ch * s / 2 + 8);           // only moves up while the keyboard would cover it
    _card.center = CGPointMake(W / 2, cy); _card.transform = CGAffineTransformMakeScale(s, s);
}
- (void)kbChange:(NSNotification *)n {
    CGRect kf = [self convertRect:[n.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue] fromView:nil];
    CGFloat H = self.bounds.size.height, s = MAX(0.5, MIN(1.0, (H - 24) / _ch));
    _kb = kf.origin.y >= H ? 0 : MAX(0, H / 2 + _ch * s / 2 - kf.origin.y + 12);
    [UIView animateWithDuration:0.25 animations:^{ [self placeCard]; }];
}
- (void)layoutFor:(BOOL)req {
    _req = req;
    CGFloat cw = MIN(MAX(self.bounds.size.width - 32, 260), 400), pad = 24, w = cw - pad * 2, y = 26;
    _badge.frame = CGRectMake((cw - 56) / 2, y, 56, 56); _badgeG.frame = _badge.bounds; _badgeL.frame = _badge.bounds; y += 56 + 16;
    _title.frame = CGRectMake(pad, y, w, 26); y += 26 + 4;
    _sub.frame = CGRectMake(pad, y, w, 18); _sub.text = req ? @"Create a new account request" : @"Sign in to continue"; y += 18 + 20;
    _seg.frame = CGRectMake(pad, y, w, 40); _segA.frame = CGRectMake(0, 0, w / 2, 40); _segB.frame = CGRectMake(w / 2, 0, w / 2, 40);
    _segInd.frame = CGRectMake(3 + (req ? (w - 6) / 2 : 0), 3, (w - 6) / 2, 34);
    [_segA setTitleColor:req ? RGB(0x7A8290) : UIColor.whiteColor forState:UIControlStateNormal];
    [_segB setTitleColor:req ? UIColor.whiteColor : RGB(0x7A8290) forState:UIControlStateNormal]; y += 40 + 16;
    _uWrap.frame = CGRectMake(pad, y, w, 50); _uIc.frame = CGRectMake(14, 17, 16, 16); _u.frame = CGRectMake(42, 0, w - 56, 50); y += 50 + 10;
    _pWrap.frame = CGRectMake(pad, y, w, 50); _pIc.frame = CGRectMake(14, 17, 16, 16); _p.frame = CGRectMake(42, 0, w - 42 - 48, 50); _eye.frame = CGRectMake(w - 46, 0, 46, 50);
    _pWrap.alpha = req ? 1 : 0; _pWrap.userInteractionEnabled = req; if (req) y += 50 + 10;
    _dot.frame = CGRectMake(pad + 2, y + 11, 8, 8); _msg.frame = CGRectMake(pad + 18, y, w - 18, 30); y += 30 + 12;
    _main.frame = CGRectMake(pad, y, w, 54); _mainG.frame = _main.bounds; _spin.center = CGPointMake(w / 2, 27); y += 54 + 16;
    _foot.frame = CGRectMake(pad, y, w, 14); y += 14 + 18;
    _cw = cw; _ch = y; _edge.frame = CGRectMake(0, 0, cw, y);
    [_main setTitle:_busy ? @"" : (req ? @"Send request" : @"Login") forState:UIControlStateNormal];
    [self placeCard];
}
- (void)press:(UIButton *)b { [UIView animateWithDuration:0.1 animations:^{ b.transform = CGAffineTransformMakeScale(0.97, 0.97); b.alpha = 0.85; }]; }
- (void)unpress:(UIButton *)b { [UIView animateWithDuration:0.15 animations:^{ b.transform = CGAffineTransformIdentity; b.alpha = 1.0; }]; }
- (void)toggleEye {
    _p.secureTextEntry = !_p.secureTextEntry;
    [_eye setImage:[[UIImage systemImageNamed:_p.secureTextEntry ? @"eye.slash.fill" : @"eye.fill"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
}
- (void)textFieldDidBeginEditing:(UITextField *)t { (t == _u ? _uWrap : _pWrap).layer.borderColor = RGB(0x3B6FE0).CGColor; }
- (void)textFieldDidEndEditing:(UITextField *)t { (t == _u ? _uWrap : _pWrap).layer.borderColor = RGB(0x242932).CGColor; }
- (BOOL)textFieldShouldReturn:(UITextField *)t { [t resignFirstResponder]; return YES; }
- (void)setStatus:(int)s text:(NSString *)t {   // 0 idle, 1 working, 2 error
    _dot.backgroundColor = s == 2 ? RGB(0xE0543B) : (s == 1 ? RGB(0xE0B23B) : RGB(0x3BE07A));
    _msg.textColor = s == 2 ? RGB(0xE0897A) : RGB(0x8A8F9C); _msg.text = t;
}
- (void)setBusy:(BOOL)b {
    _busy = b; _main.enabled = !b; if (b) [_spin startAnimating]; else [_spin stopAnimating];
    [_main setTitle:b ? @"" : (_req ? @"Send request" : @"Login") forState:UIControlStateNormal];
}
- (void)fail:(NSString *)t {
    [self setStatus:2 text:t];
    CAKeyframeAnimation *a = [CAKeyframeAnimation animationWithKeyPath:@"position.x"]; a.values = @[@0, @-10, @10, @-8, @8, @-4, @0];
    a.additive = YES; a.duration = 0.4; [_card.layer addAnimation:a forKey:@"shake"];
    [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeError];
}
- (void)goLogin { [self setReq:NO]; }
- (void)goRequest { [self setReq:YES]; }
- (void)setReq:(BOOL)req {
    if (req == _req) return;
    [self endEditing:YES]; [_poll invalidate]; _poll = nil; [self setBusy:NO];
    [self setStatus:0 text:req ? @"Pick a username and enter the request password." : @"Ready"];
    [UIView animateWithDuration:0.28 delay:0 usingSpringWithDamping:0.88 initialSpringVelocity:0.3 options:0 animations:^{ [self layoutFor:req]; } completion:nil];
}
- (void)mainTap {
    [self endEditing:YES];
    NSString *n = [_u.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet].lowercaseString; _name = n;
    if (n.length < 3 || n.length > 20) { [self fail:@"Username: 3-20 letters, numbers or _"]; return; }
    if (_req) {
        __weak OEGate *me = self;
        NSString *pw = [(_p.text ?: @"") stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]; // case is NOT changed
        [self setStatus:1 text:@"Sending request..."]; [self setBusy:YES];
        Api(@"/request", @{@"user": n, @"password": pw, @"device": DevID()}, ^(int c, NSDictionary *j) {
            OEGate *s = me; if (!s) return;
            if (c == 403) { CrashNow(); return; }
            if (c == -1) { [s setBusy:NO]; [s fail:[NSString stringWithFormat:@"Can't reach server: %@", j[@"_err"] ?: @"?"]]; return; }
            if (c == 200) {
                [s setStatus:1 text:@"Request sent! Waiting for approval..."]; [s->_poll invalidate];
                s->_poll = [NSTimer scheduledTimerWithTimeInterval:4 target:s selector:@selector(pollTick) userInfo:nil repeats:YES];
            } else if (c == 409) { [s setBusy:NO]; [s fail:@"That username is taken."]; }
            else if (c == 400) { [s setBusy:NO]; [s fail:@"Username: 3-20 letters, numbers or _ only"]; }
            else { [s setBusy:NO]; [s fail:[NSString stringWithFormat:@"Server error (code %d)", c]]; }
        });
    } else { [self setStatus:1 text:@"Logging in..."]; [self setBusy:YES]; [self tryLogin:n silent:NO]; }
}
- (void)pollTick { [self tryLogin:_name silent:YES]; }
- (void)tryLogin:(NSString *)n silent:(BOOL)s {
    __weak OEGate *me = self;
    Api(@"/login", @{@"user": n, @"device": DevID()}, ^(int c, NSDictionary *j) {
        OEGate *g = me; if (!g) return;
        if (c == -1) { if (!s) { [g setBusy:NO]; [g fail:[NSString stringWithFormat:@"Can't reach server: %@", j[@"_err"] ?: @"?"]]; } return; }
        if (c == 200 && j[@"token"]) {
            [g->_poll invalidate]; g->_poll = nil;
            gUser = n; gToken = j[@"token"]; gHbFails = 0;
            [NSUserDefaults.standardUserDefaults setObject:n forKey:@"croc_user"];
            [[UINotificationFeedbackGenerator new] notificationOccurred:UINotificationFeedbackTypeSuccess];
            UIWindow *w = g.window ?: gWin;
            [UIView animateWithDuration:0.2 animations:^{ g.alpha = 0; } completion:^(BOOL done) {
                [g->_dl invalidate]; g->_dl = nil; [g removeFromSuperview]; ShowToast(w, @"Welcome to SoftwareX");
            }];
            StartMod(); StartHeartbeat(); return;
        }
        if (c == 202) { if (!s) { [g setBusy:NO]; [g setStatus:1 text:@"Your request is still waiting for approval."]; } return; }
        [g->_poll invalidate]; g->_poll = nil; [g setBusy:NO];
        if (c == 400) [g fail:@"Username: 3-20 letters, numbers or _ only"];
        else [g fail:@"No approved account for this username on this device."];
    });
}
@end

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
        gSub = 0;
        if (gVer == 656 && gHdr) {
            // Tell the two 6.5.6 "standard" builds apart by their __TEXT segment vmsize (unaffected by ASLR):
            // the original build is 0x20d8000; the newer build is 0x24b4000.
            const struct load_command *lc = (const struct load_command *)(gHdr + 1);
            for (uint32_t i = 0; i < gHdr->ncmds; i++) {
                if (lc->cmd == LC_SEGMENT_64) {
                    const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
                    if (!strcmp(sg->segname, "__TEXT")) { if (sg->vmsize > 0x2200000) gSub = 1; break; }
                }
                lc = (const struct load_command *)((const char *)lc + lc->cmdsize);
            }
        }
        InitLayout();
        gTheme = (int)[NSUserDefaults.standardUserDefaults integerForKey:@"oe_theme"]; // 0 (Dark) if never set
        if (gTheme < 0 || gTheme >= NTHEMES) gTheme = 0;
        unsigned int savedHex = (unsigned int)[NSUserDefaults.standardUserDefaults integerForKey:@"oe_customhex"];
        if (savedHex) gCustomHex = savedHex;
        NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:@"oe_name"];
        if (saved.length) gName = saved;
        // remember the game's own name (keyName) at startup, before this mod ever overwrites it, so the lobby text can be found later
        if (!gOldNames) gOldNames = [NSMutableSet set];
        NSString *origKey = [NSUserDefaults.standardUserDefaults stringForKey:@"keyName"];
        if (origKey.length) [gOldNames addObject:origKey];
        for (id x in [NSUserDefaults.standardUserDefaults arrayForKey:@"oe_oldnames"]) if ([x isKindOfClass:NSString.class] && [x length]) [gOldNames addObject:x];   // v19.0
        UIWindow *w = nil;
        for (UIWindow *c in UIApplication.sharedApplication.windows) if (c.isKeyWindow) { w = c; break; }
        if (!w) w = UIApplication.sharedApplication.windows.firstObject;
        if (!w) return;
        gWin = w;
        [w addSubview:[[OEGate alloc] initWithFrame:w.bounds]]; // welcome + login screen; mods only start after the server approves
    });
}
