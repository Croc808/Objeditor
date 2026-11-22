// ObjEditor v15 - in-game editor for Unity 5.3 IL2CPP (BCW 4.4.1 + 6.5.x, arm64). Offline single-player only.
// v15: loads on ANY executable name (4.4.1's binary is "qwe.qwe.sdd", not "standard"); 3-finger tap opens the menu.
//      No il2cpp_* exports are needed (4.4.1 doesn't export them): Unity icalls use real per-version address tables,
//      the player/classes are found by scanning memory for the class name, fields are read from the runtime class tables.
// v15.1: fixed the build error (both icall tables now share one named struct type, IcEnt).
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <ctype.h>
#import <string.h>
#import <strings.h>
#import <mach-o/dyld.h>
#import <mach/mach.h>

typedef struct { float x, y, z; } V3;
typedef struct { float x, y, z, w; } Q4;
typedef struct { float r, g, b, a; } Col;
typedef struct { V3 origin, dir; } Ray;
typedef struct { V3 point, normal; int faceID; float distance; float uv[2]; void *collider; } RaycastHit;

static BOOL gV65;             // YES on 6.x builds (6.5.6 tables / get_MyPlayer address), NO = 4.4.1 tables
static intptr_t gSlide;
static UIWindow *gWin;

static BOOL SafeRead(const void *addr, void *buf, size_t n) {
    vm_size_t out = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)addr, n, (vm_address_t)buf, &out) == KERN_SUCCESS && out == n;
}
static void *ArrAt(void *arr, long long i) { void *p = NULL; return SafeRead((char *)arr + 0x20 + i * 8, &p, 8) ? p : NULL; }
static void *KlassOf(void *obj) { void *k = NULL; return (obj && SafeRead(obj, &k, 8) && k) ? k : NULL; }
static void *PtrAt(void *obj, int off) { void *p = NULL; return (obj && off >= 0 && SafeRead((char *)obj + off, &p, 8) && p) ? p : NULL; }
static NSString *ReadMStr(void *s) {
    int len = 0; unichar b[64];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len < 0 || len > 63) return nil;
    if (len == 0) return @"";
    if (!SafeRead((char *)s + 0x14, b, len * 2)) return nil;
    return [NSString stringWithCharacters:b length:len];
}
static void *gStrKlass;
// A managed string built by hand (never freed, lives outside the GC heap) - used to pass names to Unity icalls.
static void *FakeStr(const char *utf8) {
    if (!gStrKlass) return NULL;
    NSString *s = [NSString stringWithUTF8String:utf8]; NSUInteger n = s.length; if (n > 200) n = 200;
    char *m = calloc(1, 0x14 + 2 * (n + 1));
    *(void **)m = gStrKlass; *(int *)(m + 0x10) = (int)n;
    [s getCharacters:(unichar *)(m + 0x14) range:NSMakeRange(0, n)];
    return m;
}

// ======================= icall address tables (unslid vmaddr + slide) =======================
typedef struct { const char *n; uintptr_t a; } IcEnt;
static void *IcallAddr(const char *n) {
    static const IcEnt T65[] = {
        {"UnityEngine.Camera::get_main", 0x101828ccc}, {"UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay", 0x101828c74},
        {"UnityEngine.Camera::INTERNAL_get_backgroundColor", 0x101828750}, {"UnityEngine.Camera::INTERNAL_set_backgroundColor", 0x101828794},
        {"UnityEngine.Camera::get_clearFlags", 0x101828a2c}, {"UnityEngine.Camera::set_clearFlags", 0x101828a54},
        {"UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast", 0x101663e2c}, {"UnityEngine.Physics::INTERNAL_CALL_OverlapSphere", 0x101663b10},
        {"UnityEngine.Transform::INTERNAL_get_position", 0x10182c0e4}, {"UnityEngine.Transform::INTERNAL_set_position", 0x10182c12c},
        {"UnityEngine.Transform::INTERNAL_get_localScale", 0x10182c33c}, {"UnityEngine.Transform::INTERNAL_set_localScale", 0x10182c37c},
        {"UnityEngine.Transform::INTERNAL_get_rotation", 0x10182c258}, {"UnityEngine.Transform::INTERNAL_set_rotation", 0x10182c294},
        {"UnityEngine.Component::get_transform", 0x10182abc0}, {"UnityEngine.Component::get_gameObject", 0x10182ac1c},
        {"UnityEngine.Screen::get_width", 0x10181f02c}, {"UnityEngine.Screen::get_height", 0x10181f048},
        {"UnityEngine.BoxCollider::INTERNAL_get_size", 0x1016651c8}, {"UnityEngine.BoxCollider::INTERNAL_set_size", 0x101665208},
        {"UnityEngine.BoxCollider::INTERNAL_get_center", 0x101665154}, {"UnityEngine.BoxCollider::INTERNAL_set_center", 0x101665194},
        {"UnityEngine.Collider::set_enabled", 0x101664e68}, {"UnityEngine.Object::Destroy", 0x10182a768},
        {"UnityEngine.Object::get_name", 0x10182a7d8}, {"UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle", 0x10182a728},
        {"UnityEngine.GameObject::SetActive", 0x10182b798}, {"UnityEngine.Time::set_timeScale", 0x10182ce50},
        {"UnityEngine.RenderSettings::set_fogDensity", 0x10181c374}, {"UnityEngine.RenderSettings::INTERNAL_get_fogColor", 0x10181c304},
        {"UnityEngine.RenderSettings::INTERNAL_set_fogColor", 0x10181c338}, {"UnityEngine.RenderSettings::INTERNAL_set_ambientLight", 0x10181c440},
    };
    // 4.4.1 (extracted from the IPA's icall registration code)
    static const IcEnt T44[] = {
        {"UnityEngine.Camera::get_main",0x1010d7604}, {"UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay",0x1010d75ac}, {"UnityEngine.Camera::INTERNAL_get_backgroundColor",0x1010d7110},
        {"UnityEngine.Camera::INTERNAL_set_backgroundColor",0x1010d7154}, {"UnityEngine.Camera::get_clearFlags",0x1010d7364}, {"UnityEngine.Camera::set_clearFlags",0x1010d738c},
        {"UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast",0x100f4e654}, {"UnityEngine.Physics::INTERNAL_CALL_OverlapSphere",0x100f4e508},
        {"UnityEngine.Transform::INTERNAL_get_position",0x1010daa28}, {"UnityEngine.Transform::INTERNAL_set_position",0x1010daa70}, {"UnityEngine.Transform::INTERNAL_get_localScale",0x1010dac80},
        {"UnityEngine.Transform::INTERNAL_set_localScale",0x1010dacc0}, {"UnityEngine.Transform::INTERNAL_get_rotation",0x1010dab9c}, {"UnityEngine.Transform::INTERNAL_set_rotation",0x1010dabd8},
        {"UnityEngine.Component::get_transform",0x1010d9770}, {"UnityEngine.Component::get_gameObject",0x1010d97cc}, {"UnityEngine.Screen::get_width",0x1010cd938}, {"UnityEngine.Screen::get_height",0x1010cd954},
        {"UnityEngine.BoxCollider::INTERNAL_get_size",0x100f4f6a4}, {"UnityEngine.BoxCollider::INTERNAL_set_size",0x100f4f6e4}, {"UnityEngine.BoxCollider::INTERNAL_get_center",0x100f4f630},
        {"UnityEngine.BoxCollider::INTERNAL_set_center",0x100f4f670}, {"UnityEngine.Collider::set_enabled",0x100f4f378}, {"UnityEngine.Object::Destroy",0x1010d9318}, {"UnityEngine.Object::get_name",0x1010d9388},
        {"UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle",0x1010d92d8}, {"UnityEngine.GameObject::SetActive",0x1010da0c0}, {"UnityEngine.Time::set_timeScale",0x1010db718},
        {"UnityEngine.RenderSettings::set_fogDensity",0x1010cade4}, {"UnityEngine.RenderSettings::INTERNAL_get_fogColor",0x1010cad74}, {"UnityEngine.RenderSettings::INTERNAL_set_fogColor",0x1010cada8},
        {"UnityEngine.RenderSettings::INTERNAL_set_ambientLight",0x1010caeb0}, {"UnityEngine.Material::GetTexture",0x1010d4b5c}, {"UnityEngine.Material::SetTexture",0x1010d4afc},
        {"UnityEngine.Material::HasProperty",0x1010d4d70}, {"UnityEngine.Material::get_shader",0x1010d4a04}, {"UnityEngine.Material::INTERNAL_CALL_GetColor",0x1010d4ab8},
    };
    const IcEnt *T = gV65 ? T65 : T44;
    size_t cnt = gV65 ? sizeof T65 / sizeof T65[0] : sizeof T44 / sizeof T44[0];
    for (size_t i = 0; i < cnt; i++) if (!strcmp(T[i].n, n)) return (void *)(T[i].a + gSlide);
    return NULL;
}
#define ICALL(var, name) static void *var; static int var##_v = -1; if (var##_v != (int)gV65) { var##_v = (int)gV65; var = IcallAddr(name); }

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
// UnityEngine.Object name (also remembers the String class for FakeStr)
static NSString *ObjName(void *o) {
    ICALL(f, "UnityEngine.Object::get_name"); if (!f || !o || !PtrAt(o, 0x10)) return @"?";
    void *s = ((void *(*)(void *))f)(o);
    if (s && !gStrKlass) gStrKlass = KlassOf(s);
    NSString *n = ReadMStr(s); return n.length ? n : @"?";
}
static void ClassName(void *obj, char *out) {
    out[0] = 0; void *k = NULL; const char *np = NULL; char b[16] = {0};
    if (!obj || !SafeRead(obj, &k, 8) || !k) return;
    if (!SafeRead((char *)k + 0x10, &np, 8) || !np) return;
    if (!SafeRead(np, b, 15)) return;
    strncpy(out, b, 15); out[15] = 0;
}
static BOOL IsBox(void *c) { char n[16]; ClassName(c, n); return !strcmp(n, "BoxCollider"); }
static V3 BoxGet(void *c, int center) { void *f = IcallAddr(center ? "UnityEngine.BoxCollider::INTERNAL_get_center" : "UnityEngine.BoxCollider::INTERNAL_get_size"); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(c, &v); return v; }
static void BoxSet(void *c, int center, V3 v) { void *f = IcallAddr(center ? "UnityEngine.BoxCollider::INTERNAL_set_center" : "UnityEngine.BoxCollider::INTERNAL_set_size"); if (f) ((void (*)(void *, V3 *))f)(c, &v); }
static void ColEnable(void *c, BOOL on) { ICALL(f, "UnityEngine.Collider::set_enabled"); if (f) ((void (*)(void *, BOOL))f)(c, on); }
static void DestroyObj(void *o) { ICALL(f, "UnityEngine.Object::Destroy"); if (f) ((void (*)(void *, float))f)(o, 0.f); }
static void InstantiateObj(void *o, V3 p, Q4 q) { ICALL(f, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (f) ((void *(*)(void *, V3 *, Q4 *))f)(o, &p, &q); }
static void SetActiveGO(void *go, BOOL on) { ICALL(f, "UnityEngine.GameObject::SetActive"); if (f) ((void (*)(void *, BOOL))f)(go, on); }
static void SetTimeScale(float v) { ICALL(f, "UnityEngine.Time::set_timeScale"); if (f) ((void (*)(float))f)(v); }
static void SetFogDensity(float v) { ICALL(f, "UnityEngine.RenderSettings::set_fogDensity"); if (f) ((void (*)(float))f)(v); }
static void SetAmbient(Col c) { ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); if (f) ((void (*)(Col *))f)(&c); }
static Col FogGet(void) { ICALL(f, "UnityEngine.RenderSettings::INTERNAL_get_fogColor"); Col c = {0.5f, 0.5f, 0.5f, 1}; if (f) ((void (*)(Col *))f)(&c); return c; }
static void FogSet(Col c) { ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_fogColor"); if (f) ((void (*)(Col *))f)(&c); }
static int ClearGet(void *cam) { ICALL(f, "UnityEngine.Camera::get_clearFlags"); return f ? ((int (*)(void *))f)(cam) : 1; }
static void ClearSet(void *cam, int v) { ICALL(f, "UnityEngine.Camera::set_clearFlags"); if (f) ((void (*)(void *, int))f)(cam, v); }
static Col BgGet(void *cam) { ICALL(f, "UnityEngine.Camera::INTERNAL_get_backgroundColor"); Col c = {0, 0, 0, 1}; if (f) ((void (*)(void *, Col *))f)(cam, &c); return c; }
static void BgSet(void *cam, Col c) { ICALL(f, "UnityEngine.Camera::INTERNAL_set_backgroundColor"); if (f) ((void (*)(void *, Col *))f)(cam, &c); }
static BOOL ScreenRay(void *cam, V3 sp, Ray *out) { ICALL(f, "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay"); if (!f) return NO; ((void (*)(void *, V3 *, Ray *))f)(cam, &sp, out); return YES; }
static BOOL RayHit(Ray *r, RaycastHit *hit) {
    ICALL(f, "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast"); memset(hit, 0, sizeof *hit); if (!f) return NO;
    return ((BOOL (*)(V3 *, V3 *, RaycastHit *, float, int, int))f)(&r->origin, &r->dir, hit, 1000.f, -1, 2);
}
static long long Overlap(V3 c, void **arr) {
    ICALL(f, "UnityEngine.Physics::INTERNAL_CALL_OverlapSphere"); *arr = NULL; if (!f) return 0;
    void *a = ((void *(*)(V3 *, float, int, int))f)(&c, 100000.f, -1, 2); long long len = 0;
    if (!a || !SafeRead((char *)a + 0x18, &len, 8) || len <= 0 || len > 4000) return 0;
    *arr = a; return len;
}
// materials (4.4.1 table only)
static BOOL MatAvail(void) { return IcallAddr("UnityEngine.Material::GetTexture") != NULL; }
static BOOL MatHas(void *m, const char *p) { ICALL(f, "UnityEngine.Material::HasProperty"); void *s = FakeStr(p); return f && s && ((BOOL (*)(void *, void *))f)(m, s); }
static void *MatTex(void *m, const char *p) { ICALL(f, "UnityEngine.Material::GetTexture"); void *s = FakeStr(p); return (f && s) ? ((void *(*)(void *, void *))f)(m, s) : NULL; }
static void MatSetTex(void *m, const char *p, void *t) { ICALL(f, "UnityEngine.Material::SetTexture"); void *s = FakeStr(p); if (f && s) ((void (*)(void *, void *, void *))f)(m, s, t); }
static void *MatShader(void *m) { ICALL(f, "UnityEngine.Material::get_shader"); return f ? ((void *(*)(void *))f)(m) : NULL; }
static BOOL MatColor(void *m, const char *p, Col *out) {
    ICALL(f, "UnityEngine.Material::INTERNAL_CALL_GetColor"); void *s = FakeStr(p);
    if (!f || !s || !MatHas(m, p)) return NO; ((void (*)(void *, void *, Col *))f)(m, s, out); return YES;
}

// Hitbox groups: 0 = collidePointHead (7 boxes), 1 = collidePoint (6 boxes). Sizes are X,Y,Z.
static const float gDef[2][3] = { {0.55f, 0.5f, 0.55f}, {1.0f, 1.4f, 0.5f} };
static float gSz[2][3] = { {0.55f, 0.5f, 0.55f}, {1.0f, 1.4f, 0.5f} };
static BOOL gAuto = YES;
static void ApplyBoxes(int counts[2]) {
    counts[0] = counts[1] = 0; void *cam = MainCam(); if (!cam) return;
    void *arr; long long len = Overlap(GetPos(GetTransform(cam)), &arr);
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col || !IsBox(col)) continue;
        NSString *nm = ObjName(GOOf(col)).lowercaseString; int g = -1;
        if ([nm isEqualToString:@"collidepointhead"] || [nm isEqualToString:@"collidepointhead(clone)"]) g = 0;
        else if ([nm isEqualToString:@"collidepoint"] || [nm isEqualToString:@"collidepoint(clone)"]) g = 1;
        if (g < 0) continue;
        V3 sz = { gSz[g][0], gSz[g][1], gSz[g][2] };
        BoxSet(col, 0, sz); counts[g]++;
    }
}

// ======================= runtime class tables (no il2cpp exports needed) =======================
static BOOL GoodName(const char *nb) {
    if (!nb[0]) return NO;
    for (int j = 0; nb[j]; j++) { unsigned char c = nb[j]; if (!(isalnum(c) || c == '_' || c == '<' || c == '>' || c == '$' || c == '.' || c == '[' || c == ']' || c == '`')) return NO; }
    return YES;
}
static NSString *KlassName(void *k) {
    const char *np = NULL; char b[48] = {0};
    if (!k || !SafeRead((char *)k + 0x10, &np, 8) || !np || !SafeRead(np, b, 40)) return @"?";
    b[39] = 0; return GoodName(b) ? [NSString stringWithUTF8String:b] : @"?";
}
static BOOL KlassOK(void *k) { return k && ![KlassName(k) isEqualToString:@"?"]; }
// field table of a class: FieldInfo = { name, type, parent(=class), offset, ... } with stride 32 or 40
static void *KFields(void *k, int *stride) {
    for (int off = 0x40; off <= 0xC0; off += 8) {
        void *fl = NULL; if (!SafeRead((char *)k + off, &fl, 8) || !fl) continue;
        for (int si = 0; si < 2; si++) {
            int st = si ? 40 : 32, good = 0;
            for (int i = 0; i < 3; i++) {
                void *np = NULL, *par = NULL; char nb[24] = {0}; int fo = 0;
                if (!SafeRead((char *)fl + i * st, &np, 8) || !np || !SafeRead(np, nb, 20)) break; nb[19] = 0;
                if (!GoodName(nb) || !SafeRead((char *)fl + i * st + 0x10, &par, 8) || par != k) break;
                if (!SafeRead((char *)fl + i * st + 0x18, &fo, 4) || fo < -1 || fo > 8192) break;
                good++;
            }
            if (good == 3) { *stride = st; return fl; }
        }
    }
    return NULL;
}
typedef void (^FieldCB)(void *kls, const char *name, int off, int tb, unsigned attrs, void *tptr, BOOL *stop);
// every field of the class and its parents (parent class pointer at klass+0x48)
static void EachField(void *k, FieldCB cb) {
    BOOL stop = NO;
    for (int depth = 0; k && depth < 8 && !stop; depth++) {
        NSString *kn = KlassName(k); if ([kn isEqualToString:@"?"]) break;
        int stride = 0; void *fl = KFields(k, &stride);
        for (int i = 0; fl && i < 250 && !stop; i++) {
            void *np = NULL, *par = NULL, *tp = NULL; char nb[48] = {0}; int fo = 0;
            if (!SafeRead((char *)fl + i * stride, &np, 8) || !np || !SafeRead(np, nb, 40)) break; nb[39] = 0;
            if (!GoodName(nb) || !SafeRead((char *)fl + i * stride + 0x10, &par, 8) || par != k) break;
            if (!SafeRead((char *)fl + i * stride + 0x18, &fo, 4)) break;
            SafeRead((char *)fl + i * stride + 8, &tp, 8);
            unsigned short at = 0; unsigned char tb = 0;
            if (tp) { SafeRead((char *)tp + 8, &at, 2); SafeRead((char *)tp + 10, &tb, 1); }
            cb(k, nb, fo, tb, at, tp, &stop);
        }
        if ([kn isEqualToString:@"MonoBehaviour"] || [kn isEqualToString:@"Object"]) break;
        void *par = PtrAt(k, 0x48); if (!par || !KlassOK(par)) break; k = par;
    }
}
static NSMutableDictionary *gFOC;
static int FOff(void *k, const char *name) {
    if (!k) return -1;
    if (!gFOC) gFOC = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%p|%s", k, name]; NSNumber *c = gFOC[key]; if (c) return c.intValue;
    __block int r = -1;
    EachField(k, ^(void *kls, const char *nm, int off, int tb, unsigned at, void *tp, BOOL *stop) { if (!(at & 0x10) && !strcmp(nm, name)) { r = off; *stop = YES; } });
    gFOC[key] = @(r); return r;
}
static int FOffType(void *k, const char *tname) {      // instance field whose type is class `tname`
    if (!k) return -1;
    if (!gFOC) gFOC = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%p|T:%s", k, tname]; NSNumber *c = gFOC[key]; if (c) return c.intValue;
    __block int r = -1; NSString *want = [NSString stringWithUTF8String:tname];
    EachField(k, ^(void *kls, const char *nm, int off, int tb, unsigned at, void *tp, BOOL *stop) {
        if ((at & 0x10) || tb != 0x12 || !tp) return;
        void *tk = NULL; if (SafeRead(tp, &tk, 8) && [KlassName(tk) isEqualToString:want]) { r = off; *stop = YES; } });
    gFOC[key] = @(r); return r;
}
static int ObjOff(void *obj, const char *name) { return FOff(KlassOf(obj), name); }
static int ObjOffAny(void *obj, const char **names) { for (; *names; names++) { int o = ObjOff(obj, *names); if (o >= 0) return o; } return -1; }

// ---- memory scanning: find a class by name, then instances of it ----
typedef struct { uint64_t lo, hi; int rw; } Rg;
static int Regs(Rg *out, int max) {
    int n = 0; vm_address_t a = 0;
    while (n < max) {
        vm_size_t sz = 0; vm_region_basic_info_data_64_t info; mach_msg_type_number_t cnt = VM_REGION_BASIC_INFO_COUNT_64; mach_port_t obj;
        if (vm_region_64(mach_task_self(), &a, &sz, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info, &cnt, &obj) != KERN_SUCCESS) break;
        if (a >= 0x180000000ULL) break;                           // dyld shared cache starts here
        if ((info.protection & VM_PROT_READ) && sz <= (1ULL << 30)) { out[n].lo = a; out[n].hi = a + sz; out[n].rw = (info.protection & VM_PROT_WRITE) != 0; n++; }
        a += sz;
    }
    return n;
}
static int ScanQ(uint64_t val, BOOL rwOnly, uint64_t *out, int max) {
    Rg *r = malloc(sizeof(Rg) * 1024); int nr = Regs(r, 1024), n = 0; const size_t CH = 4u << 20; uint8_t *buf = malloc(CH);
    for (int i = 0; i < nr && n < max; i++) {
        if (rwOnly && !r[i].rw) continue;
        for (uint64_t a = r[i].lo; a < r[i].hi && n < max; a += CH) {
            size_t len = (size_t)MIN((uint64_t)CH, r[i].hi - a) & ~7ul;
            if (!len || !SafeRead((void *)a, buf, len)) continue;
            const uint64_t *q = (const uint64_t *)buf;
            for (size_t j = 0; j < len / 8 && n < max; j++) if (q[j] == val) out[n++] = a + j * 8;
        }
    }
    free(buf); free(r); return n;
}
static int ScanStr(const char *s, uint64_t *out, int max) {      // "\0s\0" anywhere readable
    size_t l = strlen(s); char pat[96]; pat[0] = 0; memcpy(pat + 1, s, l); pat[l + 1] = 0; size_t pl = l + 2;
    Rg *r = malloc(sizeof(Rg) * 1024); int nr = Regs(r, 1024), n = 0; const size_t CH = 4u << 20; uint8_t *buf = malloc(CH + 96);
    for (int i = 0; i < nr && n < max; i++)
        for (uint64_t a = r[i].lo; a < r[i].hi && n < max; a += CH) {
            size_t len = (size_t)MIN((uint64_t)CH + pl, r[i].hi - a);
            if (!SafeRead((void *)a, buf, len)) continue;
            for (uint8_t *p = buf; (p = memmem(p, len - (size_t)(p - buf), pat, pl)) && n < max; p++) out[n++] = a + (uint64_t)(p - buf) + 1;
        }
    free(buf); free(r); return n;
}
static BOOL CStrEq(void *p, const char *s) { char b[64] = {0}; if (!p) return !s[0]; if (!SafeRead(p, b, 63)) return NO; return !strcmp(b, s); }
static NSMutableDictionary *gClsCache;
static void *FindClassScan(const char *ns, const char *name) {
    if (!gClsCache) gClsCache = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%s.%s", ns, name]; NSValue *cv = gClsCache[key]; if (cv) return cv.pointerValue;
    uint64_t names[16], cands[128]; int nn = ScanStr(name, names, 16); NSString *want = [NSString stringWithUTF8String:name];
    for (int i = 0; i < nn; i++) {
        int nc = ScanQ(names[i], YES, cands, 128);
        for (int j = 0; j < nc; j++) {
            void *k = (void *)(cands[j] - 0x10);
            if (![KlassName(k) isEqualToString:want]) continue;
            void *nsp = NULL; SafeRead((char *)k + 0x18, &nsp, 8);
            if (!CStrEq(nsp, ns)) continue;
            int st; if (!KFields(k, &st)) continue;
            gClsCache[key] = [NSValue valueWithPointer:k]; return k;
        }
    }
    return NULL;
}

// ======================= the player =======================
static void *gPlayer, *gPK; static BOOL gScanning; static double gNextScan;
static BOOL PlayerValid(void *p) {
    if (!p || !gPK || KlassOf(p) != gPK) return NO;
    int wo = FOff(gPK, "weaponManager"); if (wo < 0) return NO;
    void *wm = PtrAt(p, wo); return wm && [KlassName(KlassOf(wm)) isEqualToString:@"WeaponManager"];
}
static void ScanPlayer(void) {
    void *pk = FindClassScan("", "PlayerBehavior"); if (!pk) return;
    uint64_t *c = malloc(sizeof(uint64_t) * 2000); int n = ScanQ((uint64_t)pk, YES, c, 2000);
    gPK = pk;
    for (int i = 0; i < n; i++) {
        void *o = (void *)c[i]; void *mon = NULL; SafeRead((char *)o + 8, &mon, 8);
        if (mon) continue;
        if (PlayerValid(o)) { gPlayer = o; break; }
    }
    free(c);
}
static void *MyPlayer(void) {
    if (gV65) {
        if (!gSlide) return NULL;
        void *(*f)(void *) = (void *(*)(void *))(0x1004cc1cc + gSlide);
        void *p = f(NULL); if (p && !gPK) gPK = KlassOf(p); return p;
    }
    if (gPlayer && PlayerValid(gPlayer)) return gPlayer;
    gPlayer = NULL;
    double now = CACurrentMediaTime();
    if (!gScanning && now >= gNextScan) {
        gScanning = YES; gNextScan = now + 4;
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ ScanPlayer(); gScanning = NO; });
    }
    return NULL;
}
static struct { void *pk; BOOL ok; int tc, wm, imm, hp, mhp, ar, mar; } GF;
static BOOL GFResolve(void *p) {
    void *k = KlassOf(p); if (!k) return NO;
    if (GF.pk == k && GF.ok) return YES;
    memset(&GF, 0, sizeof GF); GF.pk = k;
    static const char *nImm[] = { "isImmortal", "immortal", "_isImmortal", NULL };
    static const char *nHp[] = { "_health", "health", NULL };
    static const char *nMhp[] = { "_maxHealth", "maxHealth", NULL };
    static const char *nAr[] = { "_armor", "armor", NULL };
    static const char *nMar[] = { "_maxArmor", "maxArmor", NULL };
    GF.tc = FOff(k, "tController"); if (GF.tc < 0) GF.tc = FOffType(k, "ThirdPersonController");
    GF.wm = FOff(k, "weaponManager"); if (GF.wm < 0) GF.wm = FOffType(k, "WeaponManager");
    GF.imm = ObjOffAny(p, nImm); GF.hp = ObjOffAny(p, nHp); GF.mhp = ObjOffAny(p, nMhp); GF.ar = ObjOffAny(p, nAr); GF.mar = ObjOffAny(p, nMar);
    GF.ok = YES; return YES;
}
static void *Player(void) { void *p = MyPlayer(); return (p && GFResolve(p)) ? p : NULL; }
static void *TC(void) { void *p = Player(); return (p && GF.tc >= 0) ? PtrAt(p, GF.tc) : NULL; }
static void *JetObj(void) { void *tc = TC(); if (!tc) return NULL; int o = FOff(KlassOf(tc), "jetpack"); if (o < 0) o = FOffType(KlassOf(tc), "Jetpack"); return PtrAt(tc, o); }

// ---- speed / jump / jetpack speed: MULTIPLIERS of the original values (0.1x - 100x) ----
typedef struct { int n; const char *nm[3]; BOOL on; float val, orig[3]; } FMod;
static FMod gMod[3] = {
    { 3, { "walkSpeed", "trotSpeed", "runSpeed" }, NO, 1, { 0, 0, 0 } },
    { 1, { "jumpHeight" },          NO, 1, { 0, 0, 0 } },
    { 1, { "jetpackAcceleration" }, NO, 1, { 0, 0, 0 } },
};
static BOOL gGod, gAmmo, gJet, gCash, gUnlock;
static NSString *gName; static NSSet *gOldNames;
// the object (controller or jetpack) that actually holds the field
static void *ModObj(const char *nm, int *off) {
    void *objs[2] = { TC(), JetObj() };
    for (int i = 0; i < 2; i++) if (objs[i]) { int o = ObjOff(objs[i], nm); if (o >= 0) { *off = o; return objs[i]; } }
    return NULL;
}
static BOOL FRead(FMod *f, float *out) {
    for (int i = 0; i < f->n; i++) { int off; void *o = ModObj(f->nm[i], &off); if (!o || !SafeRead((char *)o + off, &out[i], 4)) return NO; }
    return YES;
}
static BOOL FApply(FMod *f, float mult) {
    for (int i = 0; i < f->n; i++) {
        int off; void *o = ModObj(f->nm[i], &off); float t; if (!o || !SafeRead((char *)o + off, &t, 4)) return NO;
        *(float *)((char *)o + off) = f->orig[i] * mult;
    }
    return YES;
}
static float S2M(float s) { return 0.1f * powf(1000.f, s); }
static float M2S(float m) { m = MIN(MAX(m, 0.1f), 100.f); return log10f(m / 0.1f) / 3.f; }

// ---- god mode (Mortal: isImmortal, _health, _maxHealth, _armor, _maxArmor) ----
static void SetImmortal(BOOL on) {
    void *p = Player(); char t; if (!p || GF.imm < 0 || !SafeRead((char *)p + GF.imm, &t, 1)) return;
    *(unsigned char *)((char *)p + GF.imm) = on ? 1 : 0;
}
static void GodTick(void) {
    void *p = Player(); char b; if (!p) return;
    if (GF.imm >= 0 && SafeRead((char *)p + GF.imm, &b, 1)) *(unsigned char *)((char *)p + GF.imm) = 1;
    int mh = 0, ma = 0, t = 0;
    if (GF.mhp >= 0 && GF.hp >= 0 && SafeRead((char *)p + GF.mhp, &mh, 4) && mh > 0 && mh < 1000000 && SafeRead((char *)p + GF.hp, &t, 4)) *(int *)((char *)p + GF.hp) = mh;
    if (GF.mar >= 0 && GF.ar >= 0 && SafeRead((char *)p + GF.mar, &ma, 4) && ma > 0 && ma < 1000000 && SafeRead((char *)p + GF.ar, &t, 4)) *(int *)((char *)p + GF.ar) = ma;
}

// ---- weapons / infinite ammo (every weapon in every slot) ----
static int WeaponSlots(void **vals, void **dictOut) {
    void *p = Player(); if (!p || GF.wm < 0) return 0;
    void *wm = PtrAt(p, GF.wm); if (!wm) return 0;
    int so = ObjOff(wm, "slots"); void *dict = PtrAt(wm, so); if (!dict) return 0;
    int vo = ObjOff(dict, "valueSlots"), co = ObjOff(dict, "count");
    void *v = PtrAt(dict, vo); int n = 0;
    if (!v || co < 0 || !SafeRead((char *)dict + co, &n, 4) || n <= 0 || n > 16) return 0;
    *vals = v; if (dictOut) *dictOut = dict; return n;
}
static void *SlotWeapon(void *slot, BOOL *selected) {
    int wo = ObjOff(slot, "weapon"), so = ObjOff(slot, "selected"); unsigned char sel = 0;
    if (so >= 0) SafeRead((char *)slot + so, &sel, 1);
    if (selected) *selected = sel == 1;
    return PtrAt(slot, wo);
}
static void *SelectedWeapon(void) {
    void *vals = NULL; int n = WeaponSlots(&vals, NULL);
    for (int i = 0; i < n; i++) { void *slot = ArrAt(vals, i); if (!slot) continue; BOOL sel = NO; void *w = SlotWeapon(slot, &sel); if (sel && w) return w; }
    return NULL;
}
static void AmmoFill(void *w) {
    static const char *N[4] = { "_chargerAmmo", "maxChargerAmmo", "_ammo", "maxAmmo" };
    int o[4], t = 0; for (int i = 0; i < 4; i++) o[i] = ObjOff(w, N[i]);
    for (int pair = 0; pair < 2; pair++) {
        int cur = o[pair * 2], mx = o[pair * 2 + 1], m = 0;
        if (cur < 0 || !SafeRead((char *)w + cur, &t, 4)) continue;
        if (mx >= 0 && SafeRead((char *)w + mx, &m, 4) && m > 0 && m < 100000) *(int *)((char *)w + cur) = m;
        else if (t >= 0 && t < 100000) *(int *)((char *)w + cur) = pair ? 999 : 99;
    }
}
static void AmmoTick(void) {
    void *vals = NULL; int n = WeaponSlots(&vals, NULL);
    for (int i = 0; i < n; i++) { void *slot = ArrAt(vals, i); if (!slot) continue; void *w = SlotWeapon(slot, NULL); if (w) AmmoFill(w); }
}

// ---- infinite jetpack: stamina + fuel-like fields of the Jetpack object ----
static BOOL LowHas(const char *name, const char *w) {
    char l[64]; size_t n = strlen(name); if (n > 63) n = 63;
    for (size_t i = 0; i < n; i++) l[i] = (char)tolower((unsigned char)name[i]); l[n] = 0;
    return strstr(l, w) != NULL;
}
static void JetTick(void) {
    void *tc = TC(); if (!tc) return;
    int so = ObjOff(tc, "stamina"); if (so >= 0) { float t; if (SafeRead((char *)tc + so, &t, 4)) *(float *)((char *)tc + so) = 1.f; }
    void *jet = JetObj(); if (!jet) return;
    static const char *W[] = { "fuel", "energy", "charge", "battery", "power", "boost", "gas", "oil", "stamina", NULL };
    static const char *X[] = { "max", "speed", "consum", "rate", "drain", "use", "regen", "delay", "accel", "force", "sound", "effect", "particle", "time", NULL };
    EachField(KlassOf(jet), ^(void *kls, const char *fn, int off, int tb, unsigned at, void *tp, BOOL *stop) {
        if ((at & 0x10) || (tb != 12 && tb != 8) || off > 4096) return;
        BOOL hit = NO; for (int i = 0; W[i]; i++) if (LowHas(fn, W[i])) hit = YES;
        for (int i = 0; X[i]; i++) if (LowHas(fn, X[i])) hit = NO;
        if (!hit) return;
        const char *base = fn; while (*base == '_') base++;
        char cap[64]; snprintf(cap, sizeof cap, "%s", base); cap[0] = (char)toupper((unsigned char)cap[0]);
        char cand[4][80]; snprintf(cand[0], 80, "max%s", cap); snprintf(cand[1], 80, "_max%s", cap); snprintf(cand[2], 80, "%sMax", base); snprintf(cand[3], 80, "_%sMax", base);
        int mo = -1; for (int i = 0; i < 4 && mo < 0; i++) mo = ObjOff(jet, cand[i]);
        if (mo >= 0) { char tmp[4]; if (SafeRead((char *)jet + mo, tmp, 4)) memcpy((char *)jet + off, tmp, 4); }
        else if (tb == 12) { float v; if (SafeRead((char *)jet + off, &v, 4) && v >= 0 && v <= 1.0001f) *(float *)((char *)jet + off) = 1.f; }
    });
}

// ---- objects reachable from the player (depth-limited): used by the name and cheat scans ----
static NSArray *Reach(int depth, int maxn) {
    void *root = Player(); if (!root) return @[];
    NSMutableArray *out = [NSMutableArray arrayWithObject:[NSValue valueWithPointer:root]]; NSMutableSet *seen = [NSMutableSet setWithObject:@((uint64_t)root)];
    NSUInteger from = 0;
    for (int d = 0; d < depth; d++) {
        NSUInteger to = out.count;
        for (NSUInteger i = from; i < to && out.count < (NSUInteger)maxn; i++) {
            void *o = [out[i] pointerValue]; void *k = KlassOf(o); if (!k) continue;
            EachField(k, ^(void *kls, const char *nm, int off, int tb, unsigned at, void *tp, BOOL *stop) {
                if ((at & 0x10) || (tb != 0x12 && tb != 0x15) || out.count >= (NSUInteger)maxn) return;
                void *p = PtrAt(o, off); if (!p || [seen containsObject:@((uint64_t)p)]) return;
                void *pk = KlassOf(p); if (!pk || !KlassOK(pk)) return;
                [seen addObject:@((uint64_t)p)]; [out addObject:[NSValue valueWithPointer:p]];
            });
        }
        from = to;
    }
    return out;
}

// ---- name: PlayerPrefs "keyName" (NSUserDefaults on iOS) + every string field of reachable objects holding the old name ----
static void ForceKeyName(void) {
    if (!gName.length) return;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (![[d stringForKey:@"keyName"] isEqualToString:gName]) [d setObject:gName forKey:@"keyName"];
}
static void NameTick(void) {
    if (!gName.length || !gOldNames.count) return;
    for (NSValue *v in Reach(3, 500)) {
        void *o = v.pointerValue; void *k = KlassOf(o); if (!k) continue;
        EachField(k, ^(void *kls, const char *nm, int off, int tb, unsigned at, void *tp, BOOL *stop) {
            if ((at & 0x10) || tb != 14) return;
            NSString *cur = ReadMStr(PtrAt(o, off)); if (!cur || ![gOldNames containsObject:cur]) return;
            void *ns = FakeStr(gName.UTF8String); if (ns) *(void **)((char *)o + off) = ns;
        });
    }
}

// ======================= cheats: infinite currency / unlock all (name based, best effort) =======================
static int KindFor(const char *name, int ty) {
    char l[64]; size_t n = strlen(name); if (n > 63) n = 63;
    for (size_t i = 0; i < n; i++) l[i] = (char)tolower((unsigned char)name[i]); l[n] = 0;
    const char *b = l; while (*b == '_') b++;
    if (ty == 2) {
        static const char *T[] = { "unlocked", "isunlocked", "isopen", "isopened", "opened", "bought", "isbought", "purchased", "ispurchased", "isavailable", "available", "owned", "isowned", "isbuy", "isbuyed", "hasbought", NULL };
        static const char *F[] = { "locked", "islocked", "isclosed", "closed", "needbuy", "isneedbuy", "needunlock", "isneedunlock", "notbought", "isnotbought", NULL };
        for (int i = 0; T[i]; i++) if (!strcmp(b, T[i])) return 2;
        for (int i = 0; F[i]; i++) if (!strcmp(b, F[i])) return 3;
        return -1;
    }
    if (ty == 8 || ty == 10 || ty == 12 || ty == 13) {
        static const char *W[] = { "money", "coin", "gold", "cash", "crystal", "gem", "currency", "diamond", "credit", "bucks", NULL };
        static const char *X[] = { "max", "min", "price", "cost", "reward", "bonus", "add", "need", "spend", "sale", "discount", "text", "label", "name", "type", "index", "icon", "sprite", "time", "limit", "last", "old", "prev", "temp", "rate", "chance", "step", "speed", "delay", "timer", "manage", "percent", "collected", "count", NULL };
        BOOL hit = NO; for (int i = 0; W[i]; i++) if (strstr(l, W[i])) hit = YES;
        for (int i = 0; X[i]; i++) if (strstr(l, X[i])) hit = NO;
        return hit ? ((ty == 12 || ty == 13) ? 1 : 0) : -1;
    }
    return -1;
}
static int CheatWrite(void *base, int off, int kind, int tt) {
    char tmp[8]; size_t sz = (tt == 2) ? 1 : (tt == 10 || tt == 13) ? 8 : 4;
    char *p = (char *)base + off; if (!SafeRead(p, tmp, sz)) return 0;
    if (kind == 0) { if (tt == 10) { long long v = 999999999LL; memcpy(p, &v, 8); } else { int v = 999999999; memcpy(p, &v, 4); } }
    else if (kind == 1) { if (tt == 13) { double v = 999999999.0; memcpy(p, &v, 8); } else { float v = 999999999.f; memcpy(p, &v, 4); } }
    else *(unsigned char *)p = (kind == 2) ? 1 : 0;
    return 1;
}
// Writes the values; dump (optional) lists what matched. Returns the number of fields / saved keys changed.
static int CheatScan(BOOL cash, BOOL unlock, NSMutableString *dump) {
    __block int written = 0;
    for (NSValue *v in Reach(4, 800)) {
        void *o = v.pointerValue; void *k = KlassOf(o); if (!k) continue;
        NSString *kn = KlassName(k);
        EachField(k, ^(void *kls, const char *nm, int off, int tb, unsigned at, void *tp, BOOL *stop) {
            if (at & 0x10) return;
            int kind = KindFor(nm, tb); if (kind < 0) return; BOOL isCash = kind <= 1;
            if (dump) [dump appendFormat:@"%@.%s @%d (%s)\n", kn, nm, off, isCash ? "currency" : "unlock"];
            if ((isCash && cash) || (!isCash && unlock)) written += CheatWrite(o, off, kind, tb);
        });
    }
    // PlayerPrefs on iOS lives in NSUserDefaults: bump existing currency / unlock keys too
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    for (NSString *key in [d dictionaryRepresentation]) {
        id val = [d objectForKey:key]; if (![val isKindOfClass:NSNumber.class]) continue;
        NSString *l = key.lowercaseString; BOOL isCash = NO, isUnl = NO;
        for (NSString *w in @[@"money", @"coin", @"gold", @"cash", @"crystal", @"gem", @"diamond"]) if ([l containsString:w] && ![l containsString:@"price"] && ![l containsString:@"max"] && ![l containsString:@"time"]) isCash = YES;
        for (NSString *w in @[@"unlock", @"bought", @"purchased"]) if ([l containsString:w]) isUnl = YES;
        if (dump && (isCash || isUnl)) [dump appendFormat:@"prefs key %@ = %@ (%s)\n", key, val, isCash ? "currency" : "unlock"];
        if (isCash && cash && [val longLongValue] < 999999999) { [d setObject:@(999999999) forKey:key]; written++; }
        else if (isUnl && unlock && [val intValue] == 0) { [d setObject:@1 forKey:key]; written++; }
    }
    return written;
}

// Runs ~10x per second so the game can't quietly put the values back (ammo + jetpack have a faster timer).
static void Enforce(void) {
    static int tick;
    for (int m = 0; m < 3; m++) if (gMod[m].on) FApply(&gMod[m], gMod[m].val);
    if (gGod) GodTick();
    tick++; ForceKeyName();
    if (tick % 10 == 0) NameTick();
    if (tick % 20 == 0 && (gCash || gUnlock)) CheatScan(gCash, gUnlock, nil);
}

// ======================= dumps / snapshots (to find fields) =======================
static void DumpObj(NSMutableString *s, void *o, NSString *label, int *total) {
    void *k = KlassOf(o); if (!k || !KlassOK(k)) { [s appendFormat:@"[%@] not readable\n", label]; return; }
    [s appendFormat:@"[%@] obj %p class %@\n", label, o, KlassName(k)];
    EachField(k, ^(void *kls, const char *nm, int off, int tb, unsigned at, void *tp, BOOL *stop) {
        if (at & 0x10) return;
        int iv = 0; float fv = 0; SafeRead((char *)o + off, &iv, 4); memcpy(&fv, &iv, 4);
        [s appendFormat:@"%@.%s @%d t%d int=%d float=%.3f\n", KlassName(kls), nm, off, tb, iv, fv]; (*total)++;
    });
}
static NSString *Dump(int *total) {
    void *p = Player(); *total = 0; if (!p) return nil;
    NSMutableString *s = [NSMutableString string];
    DumpObj(s, p, @"player", total); DumpObj(s, TC(), @"tController", total);
    DumpObj(s, JetObj(), @"jetpack", total); DumpObj(s, SelectedWeapon(), @"selected weapon", total);
    return s;
}
static NSMutableArray *gSnapA;
static void SnapAdd(NSMutableArray *a, NSString *name, void *base, int size) {
    if (!base) return; NSMutableData *d = [NSMutableData dataWithLength:size];
    if (!SafeRead(base, d.mutableBytes, size)) return;
    [a addObject:@{ @"n": name, @"p": @((unsigned long long)base), @"d": d }];
}
static NSMutableArray *SnapTake(void) {
    NSMutableArray *a = [NSMutableArray array]; void *p = Player(); if (!p) return a;
    SnapAdd(a, @"player", p, 1100); SnapAdd(a, @"tController", TC(), 420); SnapAdd(a, @"jetpack", JetObj(), 300);
    void *vals = NULL, *dict = NULL; int n = WeaponSlots(&vals, &dict);
    for (int i = 0; i < n; i++) {
        void *slot = ArrAt(vals, i); if (!slot) continue;
        SnapAdd(a, [NSString stringWithFormat:@"slot%d", i], slot, 128);
        void *w = SlotWeapon(slot, NULL); if (w) SnapAdd(a, [NSString stringWithFormat:@"weapon%d", i], w, 512);
    }
    return a;
}
static NSString *SnapDiff(NSArray *a) {
    NSMutableString *s = [NSMutableString string];
    for (NSDictionary *r in a) {
        NSData *old = r[@"d"]; void *base = (void *)[r[@"p"] unsignedLongLongValue];
        NSMutableData *cur = [NSMutableData dataWithLength:old.length];
        if (!SafeRead(base, cur.mutableBytes, old.length)) { [s appendFormat:@"[%@] unreadable now\n", r[@"n"]]; continue; }
        const int *o = (const int *)old.bytes, *c = (const int *)cur.bytes; int lines = 0;
        for (NSUInteger i = 0; i < old.length / 4 && lines < 60; i++) if (o[i] != c[i]) {
            float of, cf; memcpy(&of, &o[i], 4); memcpy(&cf, &c[i], 4);
            [s appendFormat:@"%@+%d: %d -> %d   (float %.3f -> %.3f)\n", r[@"n"], (int)(i * 4), o[i], c[i], of, cf]; lines++;
        }
    }
    return s.length ? s : @"(nothing changed in the watched objects)\n";
}
// ======================= sky: the game's own skybox materials (4.4.1) / color presets (6.5.x) =======================
static const struct { const char *n; Col c; } kSky[8] = {
    {"Day", {0.45f, 0.70f, 1.00f, 1}}, {"Sunset", {1.00f, 0.55f, 0.30f, 1}}, {"Night", {0.03f, 0.04f, 0.12f, 1}}, {"Overcast", {0.60f, 0.65f, 0.70f, 1}},
    {"Dawn", {0.95f, 0.60f, 0.70f, 1}}, {"Toxic", {0.40f, 0.80f, 0.30f, 1}}, {"Void", {0.0f, 0.0f, 0.0f, 1}}, {"Snow", {0.90f, 0.93f, 0.97f, 1}},
};
static BOOL gSkySaved; static int gOrigClear; static Col gOrigBg, gOrigFog;
static NSMutableArray *gSkies;        // game: @{m, n, s, f:[r,g,b]}   preset: @{p:idx, n, f}
static NSMutableDictionary *gSkyOrig; // "mat|prop" -> original texture pointer
static int gSkyIdx = -1;
static const char *kSkyProps[] = { "_FrontTex", "_BackTex", "_LeftTex", "_RightTex", "_UpTex", "_DownTex", "_Tex", NULL };
static void SkySave(void) {
    if (gSkySaved) return; void *cam = MainCam(); if (!cam) return;
    gOrigClear = ClearGet(cam); gOrigBg = BgGet(cam); gOrigFog = FogGet(); gSkySaved = YES;
}
static void NameColor(NSString *name, float rgb[3]) {
    NSString *l = name.lowercaseString;
    static const struct { const char *k; float c[3]; } T[] = {
        {"night", {0.03f, 0.04f, 0.12f}}, {"dark", {0.03f, 0.04f, 0.12f}}, {"star", {0.03f, 0.04f, 0.12f}}, {"moon", {0.03f, 0.04f, 0.12f}},
        {"sunset", {0.95f, 0.50f, 0.30f}}, {"dusk", {0.95f, 0.50f, 0.30f}}, {"evening", {0.95f, 0.50f, 0.30f}}, {"orange", {0.95f, 0.50f, 0.30f}}, {"red", {0.85f, 0.30f, 0.25f}},
        {"dawn", {0.95f, 0.60f, 0.70f}}, {"sunrise", {0.95f, 0.60f, 0.70f}}, {"pink", {0.95f, 0.60f, 0.70f}},
        {"overcast", {0.60f, 0.65f, 0.70f}}, {"cloud", {0.60f, 0.65f, 0.70f}}, {"gray", {0.60f, 0.65f, 0.70f}}, {"storm", {0.45f, 0.50f, 0.55f}},
        {"toxic", {0.40f, 0.80f, 0.30f}}, {"green", {0.40f, 0.75f, 0.35f}}, {"snow", {0.90f, 0.93f, 0.97f}}, {"white", {0.90f, 0.93f, 0.97f}},
        {"space", {0.0f, 0.0f, 0.0f}}, {"black", {0.0f, 0.0f, 0.0f}}, {"day", {0.45f, 0.70f, 1.00f}}, {"blue", {0.40f, 0.62f, 0.95f}}, {"sky", {0.45f, 0.70f, 1.00f}},
    };
    for (size_t i = 0; i < sizeof T / sizeof T[0]; i++) if ([l rangeOfString:[NSString stringWithUTF8String:T[i].k]].location != NSNotFound) { memcpy(rgb, T[i].c, 12); return; }
    rgb[0] = 0.50f; rgb[1] = 0.62f; rgb[2] = 0.80f;
}
// Game skyboxes = live Material objects with a Skybox shader or "sky" in the name (found by a memory scan). Falls back to color presets.
static int ScanSkies(void) {
    NSMutableArray *found = [NSMutableArray array];
    if (MatAvail()) {
        void *cam = MainCam(); if (cam) ObjName(GOOf(cam));          // makes sure the String class is known
        void *mk = FindClassScan("UnityEngine", "Material");
        if (mk && gStrKlass) {
            uint64_t *c = malloc(sizeof(uint64_t) * 4000); int n = ScanQ((uint64_t)mk, YES, c, 4000); NSMutableSet *seen = [NSMutableSet set];
            for (int i = 0; i < n; i++) {
                void *m = (void *)c[i]; void *mon = NULL, *cp = PtrAt(m, 0x10); SafeRead((char *)m + 8, &mon, 8);
                if (mon || !cp || [seen containsObject:@(c[i])]) continue;
                char t[8]; if (SafeRead(cp, t, 8)) { int ascii = 0; for (int j = 0; j < 8; j++) if (t[j] >= 32 && t[j] < 127) ascii++; if (ascii >= 7) continue; }   // field-table false hit
                [seen addObject:@(c[i])];
                NSString *name = ObjName(m); void *sh = MatShader(m); NSString *shn = sh ? ObjName(sh) : @"";
                BOOL isSky = [shn rangeOfString:@"Skybox" options:NSCaseInsensitiveSearch].location != NSNotFound || [name rangeOfString:@"sky" options:NSCaseInsensitiveSearch].location != NSNotFound;
                if (!isSky) continue;
                float fog[3]; Col col = {0}; BOOL got = NO;
                const char *props[] = { "_SkyTint", "_Tint", "_TintColor", "_Color", NULL };
                for (int p = 0; props[p] && !got; p++) got = MatColor(m, props[p], &col);
                BOOL neutral = got && fabsf(col.r - col.g) < 0.06f && fabsf(col.g - col.b) < 0.06f;
                if (got && !neutral) { fog[0] = MIN(col.r * 2.f, 1.f); fog[1] = MIN(col.g * 2.f, 1.f); fog[2] = MIN(col.b * 2.f, 1.f); } else NameColor(name, fog);
                [found addObject:@{ @"m": @(c[i]), @"n": name, @"s": shn, @"f": @[@(fog[0]), @(fog[1]), @(fog[2])] }];
            }
            free(c);
        }
    }
    if (!found.count)
        for (int i = 0; i < 8; i++) [found addObject:@{ @"p": @(i), @"n": [NSString stringWithUTF8String:kSky[i].n], @"f": @[@(kSky[i].c.r), @(kSky[i].c.g), @(kSky[i].c.b)] }];
    [found sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) { return [a[@"n"] compare:b[@"n"]]; }];
    gSkies = found; gSkyOrig = nil; return (int)found.count;
}
static NSString *ApplySky(int i) {
    if (i < 0 || i >= (int)gSkies.count) return @"No such skybox";
    SkySave(); void *cam = MainCam(); if (!cam) return @"No camera yet - load into a map first";
    NSDictionary *e = gSkies[i]; NSArray *f = e[@"f"]; Col fc = { [f[0] floatValue], [f[1] floatValue], [f[2] floatValue], 1 };
    if (e[@"p"]) { ClearSet(cam, 2); BgSet(cam, fc); FogSet(fc); gSkyIdx = i; return [NSString stringWithFormat:@"Sky %d/%d: %@ (color preset, fog matched)", i + 1, (int)gSkies.count, e[@"n"]]; }
    if (!gSkyOrig) gSkyOrig = [NSMutableDictionary dictionary];
    void *src = (void *)[e[@"m"] unsignedLongLongValue]; int changed = 0;
    for (NSDictionary *t in gSkies) {                                  // copy the chosen skybox's textures onto every live skybox material
        if (!t[@"m"]) continue; void *dst = (void *)[t[@"m"] unsignedLongLongValue];
        for (int p = 0; kSkyProps[p]; p++) {
            if (!MatHas(src, kSkyProps[p]) || !MatHas(dst, kSkyProps[p])) continue;
            NSString *key = [NSString stringWithFormat:@"%llu|%s", [t[@"m"] unsignedLongLongValue], kSkyProps[p]];
            if (!gSkyOrig[key]) gSkyOrig[key] = @((unsigned long long)MatTex(dst, kSkyProps[p]));
            MatSetTex(dst, kSkyProps[p], MatTex(src, kSkyProps[p])); changed++;
        }
    }
    ClearSet(cam, 1); FogSet(fc); gSkyIdx = i;
    return [NSString stringWithFormat:@"Sky %d/%d: %@ (%d texture slot(s), fog %.2f %.2f %.2f)", i + 1, (int)gSkies.count, e[@"n"], changed, fc.r, fc.g, fc.b];
}
static NSString *SkyDefault(void) {
    if (!gSkySaved) return @"Nothing to restore yet";
    void *cam = MainCam(); if (cam) { ClearSet(cam, gOrigClear); BgSet(cam, gOrigBg); }
    for (NSString *key in gSkyOrig) {
        NSArray *p = [key componentsSeparatedByString:@"|"]; void *m = (void *)strtoull([p[0] UTF8String], NULL, 10);
        MatSetTex(m, [p[1] UTF8String], (void *)[gSkyOrig[key] unsignedLongLongValue]);
    }
    FogSet(gOrigFog); gSkyIdx = -1;
    return @"Default skybox, background and fog restored";
}
static NSString *SkyList(void) {
    NSMutableString *s = [NSMutableString string];
    for (int i = 0; i < (int)gSkies.count; i++) { NSDictionary *e = gSkies[i]; NSArray *f = e[@"f"];
        [s appendFormat:@"%d. %@ | %@ | fog %.2f %.2f %.2f\n", i + 1, e[@"n"], e[@"s"] ?: @"preset", [f[0] floatValue], [f[1] floatValue], [f[2] floatValue]]; }
    return s.length ? s : @"(no skyboxes scanned)\n";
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
    float sx = (float)ScreenW() / UIScreen.mainScreen.bounds.size.width;
    float sy = (float)ScreenH() / UIScreen.mainScreen.bounds.size.height;
    V3 sp = { p.x * sx, ScreenH() - p.y * sy, 0 };
    Ray ray; RaycastHit hit;
    if (!ScreenRay(cam, sp, &ray) || !RayHit(&ray, &hit) || !hit.collider) return NO;
    gCollider = hit.collider; gColOn = YES;
    *outT = GetTransform(hit.collider);
    return *outT != NULL;
}

// ======================= UI =======================
static UIColor *RGB(int h) { return [UIColor colorWithRed:((h >> 16) & 255) / 255.0 green:((h >> 8) & 255) / 255.0 blue:(h & 255) / 255.0 alpha:1]; }
static BOOL gDark;
#define NPAGES 10
// Page ids: 0 Edit, 1 Collider, 2 World, 3 Slots, 4 Settings, 5 Head, 6 Body, 7 Sky, 8 General, 9 Cheats.
static const int kOrder[NPAGES] = { 8, 9, 0, 1, 2, 3, 4, 5, 6, 7 };

@interface OEBtn : UIButton @property (nonatomic, copy) void (^act)(void); @end
@implementation OEBtn - (void)fire { if (self.act) self.act(); } @end
@interface OESld : UISlider @property (nonatomic, copy) void (^act)(float); @end
@implementation OESld - (void)changed { if (self.act) self.act(self.value); } @end

@interface OEPickLayer : UIView @end
@interface OEPanel : UIView <UITextFieldDelegate> {
    void *_sel; float _step; int _page;
    NSMutableArray *_pages, *_colSliders, *_hSl, *_hFl, *_fields, *_btns, *_labels, *_tabs, *_mSl, *_mTf;
    UITextField *_nameTf, *_oldTf; OEBtn *_godB, *_ammoB, *_jetB, *_cashB, *_unlockB; OESld *_skySl;
    UILabel *_info, *_ttl, *_hud; UIView *_side, *_title; CADisplayLink *_dl; int _frames; CFTimeInterval _last;
}
+ (instancetype)shared;
- (void)selectTransform:(void *)t;
- (void)toggleIn:(UIView *)host;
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
    dispatch_once(&o, ^{ m = [[OEPanel alloc] initWithFrame:CGRectMake(60, 20, 444, 300)]; });
    return m;
}
- (void)toggleIn:(UIView *)host { if (self.superview) [self removeFromSuperview]; else [host addSubview:self]; }
- (UIView *)add:(UIView *)v pg:(int)pg { [self addSubview:v]; [_pages[pg] addObject:v]; return v; }
- (OEBtn *)btn:(NSString *)t pg:(int)pg c:(int)c r:(int)r span:(int)sp act:(void (^)(void))a {
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(60 + c * 94, 62 + r * 32, 90 * sp + 4 * (sp - 1), 28);
    b.layer.cornerRadius = 7; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    [b setTitle:t forState:UIControlStateNormal]; b.act = a;
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [_btns addObject:b]; [self add:b pg:pg]; return b;
}
- (OESld *)slider:(NSString *)name pg:(int)pg r:(int)r min:(float)mn max:(float)mx val:(float)v act:(void (^)(float))a {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(60, 62 + r * 32, 56, 28)];
    l.text = name; l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium]; [_labels addObject:l]; [self add:l pg:pg];
    OESld *s = [[OESld alloc] initWithFrame:CGRectMake(118, 62 + r * 32, 312, 28)];
    s.minimumValue = mn; s.maximumValue = mx; s.value = v; s.act = a; s.minimumTrackTintColor = RGB(0x2B4A8B);
    [s addTarget:s action:@selector(changed) forControlEvents:UIControlEventValueChanged];
    [self add:s pg:pg]; return s;
}
- (UITextField *)field:(NSString *)ph pg:(int)pg c:(int)c r:(int)r span:(int)sp tag:(int)tag {
    UITextField *tf = [[UITextField alloc] initWithFrame:CGRectMake(60 + c * 94, 62 + r * 32, 90 * sp + 4 * (sp - 1), 28)];
    tf.borderStyle = UITextBorderStyleNone; tf.layer.cornerRadius = 7; tf.font = [UIFont systemFontOfSize:12];
    tf.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 8, 1)]; tf.leftViewMode = UITextFieldViewModeAlways;
    tf.placeholder = ph; tf.returnKeyType = UIReturnKeyDone;
    tf.keyboardType = (tag == 12 || tag == 13) ? UIKeyboardTypeDefault : UIKeyboardTypeNumbersAndPunctuation;
    tf.autocorrectionType = UITextAutocorrectionTypeNo; tf.autocapitalizationType = UITextAutocapitalizationTypeNone;
    tf.delegate = self; tf.tag = tag; [self add:tf pg:pg]; [_fields addObject:tf]; return tf;
}
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    _step = 0.5f; _pages = [NSMutableArray array]; _colSliders = [NSMutableArray array];
    _hSl = [NSMutableArray array]; _hFl = [NSMutableArray array]; _fields = [NSMutableArray array];
    _btns = [NSMutableArray array]; _labels = [NSMutableArray array]; _tabs = [NSMutableArray array];
    _mSl = [NSMutableArray array]; _mTf = [NSMutableArray array];
    for (int i = 0; i < NPAGES; i++) { [_pages addObject:[NSMutableArray array]]; [_tabs addObject:[NSNull null]]; }
    self.layer.cornerRadius = 10; self.clipsToBounds = YES;
    _title = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 444, 24)]; _title.backgroundColor = RGB(0x2B4A8B); [self addSubview:_title];
    _ttl = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, 200, 24)]; _ttl.text = @"ObjEditor"; _ttl.textColor = UIColor.whiteColor;
    _ttl.font = [UIFont boldSystemFontOfSize:11]; [_title addSubview:_ttl];
    UIButton *x = [UIButton buttonWithType:UIButtonTypeSystem]; x.frame = CGRectMake(414, 0, 30, 24);
    [x setTitle:@"\u00D7" forState:UIControlStateNormal]; [x setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [x addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside]; [_title addSubview:x];
    _side = [[UIView alloc] initWithFrame:CGRectMake(6, 30, 44, 266)]; _side.layer.cornerRadius = 8; [self addSubview:_side];
    NSArray *sym = @[@"pencil", @"square.on.square", @"sun.max.fill", @"bookmark.fill", @"gear", @"circle.fill", @"square.fill", @"cloud.fill", @"slider.horizontal.3", @"bolt.fill"];
    NSArray *fb = @[@"E", @"C", @"W", @"S", @"*", @"H", @"B", @"K", @"G", @"J"];
    __unsafe_unretained OEPanel *me = self;
    for (int pos = 0; pos < NPAGES; pos++) {
        int pg = kOrder[pos];
        OEBtn *t = [OEBtn buttonWithType:UIButtonTypeSystem]; t.frame = CGRectMake(2, 3 + pos * 26, 40, 24); t.layer.cornerRadius = 8;
        UIImage *im = [[UIImage systemImageNamed:sym[pg]] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        if (im) [t setImage:im forState:UIControlStateNormal]; else [t setTitle:fb[pg] forState:UIControlStateNormal];
        t.act = ^{ [me showPage:pg]; }; [t addTarget:t action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [_side addSubview:t]; _tabs[pg] = t;
    }
    _info = [[UILabel alloc] initWithFrame:CGRectMake(60, 28, 376, 32)]; _info.numberOfLines = 2; _info.font = [UIFont systemFontOfSize:10];
    [self addSubview:_info];
    // ---- Page 0: Edit (original layout) ----
    NSArray *ax = @[@"X", @"Y", @"Z"];
    [self btn:@"Select" pg:0 c:0 r:0 span:2 act:^{ [me startPick]; }];
    [self btn:@"Undo" pg:0 c:2 r:0 span:1 act:^{ [me undo]; }];
    [self btn:@"Duplicate" pg:0 c:3 r:0 span:1 act:^{ [me dup]; }];
    for (int i = 0; i < 3; i++) {
        int c = (i % 2) * 2, r = 1 + i / 2;
        [self btn:[ax[i] stringByAppendingString:@"-"] pg:0 c:c r:r span:1 act:^{ [me move:i d:-1]; }];
        [self btn:[ax[i] stringByAppendingString:@"+"] pg:0 c:c + 1 r:r span:1 act:^{ [me move:i d:1]; }];
    }
    [self btn:@"Size -" pg:0 c:2 r:2 span:1 act:^{ [me scale:0.9f]; }];
    [self btn:@"Size +" pg:0 c:3 r:2 span:1 act:^{ [me scale:1.1f]; }];
    for (int i = 0; i < 3; i++) {
        int c = (i % 2) * 2, r = 3 + i / 2;
        [self btn:[@"Rot " stringByAppendingString:[ax[i] stringByAppendingString:@"-"]] pg:0 c:c r:r span:1 act:^{ [me rot:i d:-1]; }];
        [self btn:[@"Rot " stringByAppendingString:[ax[i] stringByAppendingString:@"+"]] pg:0 c:c + 1 r:r span:1 act:^{ [me rot:i d:1]; }];
    }
    [self btn:@"Step x2" pg:0 c:2 r:4 span:1 act:^{ [me setStep:me->_step * 2]; }];
    [self btn:@"Step /2" pg:0 c:3 r:4 span:1 act:^{ [me setStep:me->_step / 2]; }];
    [self btn:@"Hide" pg:0 c:0 r:5 span:1 act:^{ [me hide]; }];
    [self btn:@"Unhide" pg:0 c:1 r:5 span:1 act:^{ [me unhide]; }];
    [self btn:@"Delete" pg:0 c:2 r:5 span:1 act:^{ [me del]; }];
    [self btn:@"Col on/off" pg:0 c:3 r:5 span:1 act:^{
        if (gCollider) { gColOn = !gColOn; ColEnable(gCollider, gColOn);
            [me setInfo:(gColOn ? @"Collider ON (collides again)" : @"Collider OFF (you can walk through it)")]; }
    }];
    [self btn:@"Tp to enemy" pg:0 c:0 r:6 span:2 act:^{ [me tpEnemy]; }];
    [self btn:@"Tp to selected" pg:0 c:2 r:6 span:2 act:^{ [me tpSel]; }];
    // ---- Page 1: Collider sliders ----
    NSArray *cn = @[@"Size X", @"Size Y", @"Size Z", @"Ctr X", @"Ctr Y", @"Ctr Z"];
    for (int i = 0; i < 6; i++) {
        OESld *s = [self slider:cn[i] pg:1 r:i min:(i < 3 ? 0.05f : -10.f) max:(i < 3 ? 20.f : 10.f) val:(i < 3 ? 1.f : 0.f) act:^(float v) { [me colChanged]; }];
        [_colSliders addObject:s];
    }
    // ---- Page 2: World ----
    [self slider:@"Time" pg:2 r:0 min:0.05f max:3.f val:1.f act:^(float v) { SetTimeScale(v); }];
    [self slider:@"Fog" pg:2 r:1 min:0.f max:0.1f val:0.f act:^(float v) { SetFogDensity(v); }];
    [self slider:@"Light" pg:2 r:2 min:0.f max:2.f val:1.f act:^(float v) { Col c = {v, v, v, 1}; SetAmbient(c); }];
    for (int i = 0; i < 3; i++) {
        int c = (i % 2) * 2, r = 3 + i / 2;
        [self btn:[@"Cam " stringByAppendingString:[ax[i] stringByAppendingString:@"-"]] pg:2 c:c r:r span:1 act:^{ [me cam:i d:-1]; }];
        [self btn:[@"Cam " stringByAppendingString:[ax[i] stringByAppendingString:@"+"]] pg:2 c:c + 1 r:r span:1 act:^{ [me cam:i d:1]; }];
    }
    [self btn:@"FPS/Pos" pg:2 c:2 r:4 span:1 act:^{ [me toggleHud]; }];
    [self btn:@"Step x2" pg:2 c:3 r:4 span:1 act:^{ [me setStep:me->_step * 2]; }];
    [self btn:@"Step /2" pg:2 c:0 r:5 span:1 act:^{ [me setStep:me->_step / 2]; }];
    // ---- Page 3: Slots ----
    for (int i = 0; i < 4; i++) {
        [self btn:[NSString stringWithFormat:@"Save %d", i + 1] pg:3 c:i r:0 span:1 act:^{ [me saveSlot:i]; }];
        [self btn:[NSString stringWithFormat:@"Load %d", i + 1] pg:3 c:i r:1 span:1 act:^{ [me loadSlot:i]; }];
    }
    // ---- Page 4: Settings (+ finders) ----
    [self btn:@"Dark theme" pg:4 c:0 r:0 span:2 act:^{ gDark = !gDark; [me applyTheme]; }];
    [self btn:@"Close menu" pg:4 c:2 r:0 span:2 act:^{ [me closeMenu]; }];
    [self btn:@"Snap A" pg:4 c:0 r:1 span:2 act:^{ [me snapA]; }];
    [self btn:@"Diff A -> now" pg:4 c:2 r:1 span:2 act:^{ [me diffA]; }];
    _oldTf = [self field:@"old name (as shown in game)" pg:4 c:0 r:2 span:2 tag:13];
    [self btn:@"Copy field dump" pg:4 c:2 r:2 span:2 act:^{ [me copyDump]; }];
    // ---- Pages 5 (Head) and 6 (Body) ----
    for (int g = 0; g < 2; g++) {
        int pg = 5 + g; NSMutableArray *sl = [NSMutableArray array], *fl = [NSMutableArray array];
        for (int i = 0; i < 3; i++) {
            UITextField *tf = [[UITextField alloc] initWithFrame:CGRectMake(60 + i * 94, 62, 90, 28)];
            tf.borderStyle = UITextBorderStyleNone; tf.layer.cornerRadius = 7; tf.font = [UIFont systemFontOfSize:12];
            tf.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 8, 1)]; tf.leftViewMode = UITextFieldViewModeAlways;
            tf.placeholder = ax[i]; tf.keyboardType = UIKeyboardTypeNumbersAndPunctuation; tf.returnKeyType = UIReturnKeyDone;
            tf.delegate = self; tf.tag = g; [self add:tf pg:pg]; [fl addObject:tf]; [_fields addObject:tf];
            NSString *nm = [NSString stringWithFormat:@"%@ %@", g ? @"Body" : @"Head", ax[i]];
            OESld *s = [self slider:nm pg:pg r:1 + i min:0.1f max:55.f val:gSz[g][i] act:^(float v) { [me sliderChanged:g]; }];
            [sl addObject:s];
        }
        [_hSl addObject:sl]; [_hFl addObject:fl];
        [self btn:@"Apply" pg:pg c:0 r:4 span:1 act:^{ [me commit:g]; }];
        [self btn:@"Reset" pg:pg c:1 r:4 span:1 act:^{ [me reset:g]; }];
        __block OEBtn *ab = nil;
        ab = [self btn:@"Auto: on" pg:pg c:2 r:4 span:2 act:^{
            gAuto = !gAuto; [ab setTitle:(gAuto ? @"Auto: on" : @"Auto: off") forState:UIControlStateNormal]; }];
        [self syncGroup:g];
    }
    // ---- Page 7: Sky ----
    _skySl = [self slider:@"Sky #" pg:7 r:0 min:1 max:2 val:1 act:^(float v) { [me skyGo:(int)lroundf(v) - 1]; }];
    [self btn:@"< Prev" pg:7 c:0 r:1 span:1 act:^{ [me skyStep:-1]; }];
    [self btn:@"Next >" pg:7 c:1 r:1 span:1 act:^{ [me skyStep:1]; }];
    [self btn:@"Scan" pg:7 c:2 r:1 span:1 act:^{ [me skyScan]; }];
    [self btn:@"Default" pg:7 c:3 r:1 span:1 act:^{ [me setInfo:SkyDefault()]; }];
    [self btn:@"Copy sky list" pg:7 c:0 r:2 span:2 act:^{ [me skyCopy]; }];
    // ---- Page 8: General ----
    _nameTf = [self field:@"keyName: type a name" pg:8 c:0 r:0 span:2 tag:12];
    [self btn:@"Force keyName" pg:8 c:2 r:0 span:2 act:^{ [me nameApply]; }];
    [_mSl addObject:[self slider:@"Speed x" pg:8 r:1 min:0 max:1 val:M2S(1) act:^(float s) { [me setMod:0 value:S2M(s)]; }]];
    [_mTf addObject:[self field:@"speed x" pg:8 c:0 r:2 span:1 tag:10]];
    [self btn:@"Apply" pg:8 c:1 r:2 span:1 act:^{ [me applyMod:0]; }];
    [self btn:@"Reset speed" pg:8 c:2 r:2 span:2 act:^{ [me resetMod:0]; }];
    [_mSl addObject:[self slider:@"Jump x" pg:8 r:3 min:0 max:1 val:M2S(1) act:^(float s) { [me setMod:1 value:S2M(s)]; }]];
    [_mTf addObject:[self field:@"jump x" pg:8 c:0 r:4 span:1 tag:11]];
    [self btn:@"Apply" pg:8 c:1 r:4 span:1 act:^{ [me applyMod:1]; }];
    [self btn:@"Reset jump" pg:8 c:2 r:4 span:2 act:^{ [me resetMod:1]; }];
    _godB = [self btn:@"God mode: off" pg:8 c:0 r:5 span:2 act:^{ [me toggleGod]; }];
    _ammoB = [self btn:@"Infinite ammo: off" pg:8 c:2 r:5 span:2 act:^{ [me toggleAmmo]; }];
    // ---- Page 9: Cheats ----
    [_mSl addObject:[self slider:@"Jet x" pg:9 r:0 min:0 max:1 val:M2S(1) act:^(float s) { [me setMod:2 value:S2M(s)]; }]];
    [_mTf addObject:[self field:@"jet x" pg:9 c:0 r:1 span:1 tag:14]];
    [self btn:@"Apply" pg:9 c:1 r:1 span:1 act:^{ [me applyMod:2]; }];
    [self btn:@"Reset jet" pg:9 c:2 r:1 span:2 act:^{ [me resetMod:2]; }];
    _jetB = [self btn:@"Inf jetpack: off" pg:9 c:0 r:2 span:2 act:^{ [me toggleJet]; }];
    _unlockB = [self btn:@"Unlock all: off" pg:9 c:2 r:2 span:2 act:^{ [me toggleUnlock]; }];
    _cashB = [self btn:@"Inf currency: off" pg:9 c:0 r:3 span:2 act:^{ [me toggleCash]; }];
    [self btn:@"Cheat fields" pg:9 c:2 r:3 span:2 act:^{ [me copyCheats]; }];
    [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    if (gName.length) _nameTf.text = gName;
    [self applyTheme]; [self showPage:8];
    return self;
}
- (void)setInfo:(NSString *)s { _info.text = s; }
- (void)applyTheme {
    self.backgroundColor = gDark ? RGB(0x101312) : RGB(0xDDE1EA);
    _side.backgroundColor = gDark ? RGB(0x181B1A) : RGB(0xEEF0F7);
    UIColor *txt = gDark ? RGB(0x9AA0AD) : RGB(0x6B7080);
    _info.textColor = txt;
    for (UILabel *l in _labels) l.textColor = txt;
    for (OEBtn *b in _btns) { b.backgroundColor = gDark ? RGB(0x25262B) : RGB(0xF6F7FB); [b setTitleColor:txt forState:UIControlStateNormal]; }
    for (UITextField *t in _fields) { t.backgroundColor = gDark ? RGB(0x25262B) : RGB(0xF6F7FB); t.textColor = gDark ? RGB(0xE2E5EE) : RGB(0x333844); }
    [self styleTabs];
}
- (void)styleTabs {
    for (int i = 0; i < NPAGES; i++) {
        OEBtn *t = _tabs[i]; BOOL on = (i == _page);
        t.backgroundColor = on ? (gDark ? RGB(0x2A2B31) : UIColor.whiteColor) : UIColor.clearColor;
        UIColor *c = on ? (gDark ? RGB(0xE2E5EE) : RGB(0x3A3F4E)) : RGB(0x8A90A0);
        t.tintColor = c; [t setTitleColor:c forState:UIControlStateNormal];
    }
}
- (void)closeMenu { [self endEditing:YES]; [self removeFromSuperview]; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + p.x, self.center.y + p.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
- (void)showPage:(int)pg {
    [self endEditing:YES];
    _page = pg; [self styleTabs];
    for (int i = 0; i < NPAGES; i++) for (UIView *v in _pages[i]) v.hidden = (i != pg);
    if (pg == 1) [self loadCol];
    else if (pg == 2) _info.text = @"World: time scale, fog, ambient light, free-cam (moves the main camera; the game may override it), FPS/Pos overlay.";
    else if (pg == 3) _info.text = @"Slots save the selected object's position/scale/rotation (kept after restart). Load applies a slot to the selected object.";
    else if (pg == 4) _info.text = @"Settings. Snap A, fire a few shots, Diff = finds where a value lives. Old name = the name the game shows now (used by Force keyName).";
    else if (pg == 5 || pg == 6) { [self syncGroup:pg - 5]; _info.text = [NSString stringWithFormat:@"%@ hitbox: type X/Y/Z then Done, or use the sliders. Reset = default size. Auto keeps newly spawned mobs in sync.", pg == 5 ? @"Head" : @"Body"]; }
    else if (pg == 7) _info.text = gSkies.count ? [NSString stringWithFormat:@"%d skyboxes scanned. Slider / Prev / Next apply one (fog follows its color). Default restores the game's sky.", (int)gSkies.count] : @"Tap Scan to find the game's own skybox materials (load a map first).";
    else if (pg == 8) _info.text = @"General: Force keyName (top). Speed/jump are multipliers (0.1x-100x): slider, or type a value + Apply. Start a mission first.";
    else if (pg == 9) _info.text = @"Cheats: jetpack speed (x) + infinite fuel, unlock all, infinite currency (name-based, best effort - see Cheat fields).";
    else [self refresh];
}
// ---- general mods ----
- (void)syncMod:(int)m {
    ((UISlider *)_mSl[m]).value = M2S(gMod[m].val);
    ((UITextField *)_mTf[m]).text = [NSString stringWithFormat:@"%.3g", gMod[m].val];
}
- (void)setMod:(int)m value:(float)v {
    FMod *f = &gMod[m]; NSString *nm = m == 0 ? @"Speed" : m == 1 ? @"Jump" : @"Jetpack";
    if (!f->on) {
        float cur[3] = {0, 0, 0};
        if (!FRead(f, cur)) { _info.text = [NSString stringWithFormat:@"%@: no player / field found yet - start a mission (the player is located by a memory scan, give it a few seconds), then Copy field dump if it persists.", nm]; return; }
        memcpy(f->orig, cur, sizeof cur); f->on = YES;
    }
    f->val = v; FApply(f, v); [self syncMod:m];
    _info.text = [NSString stringWithFormat:@"%@ x%.3g (original %.3g)", nm, v, f->orig[0]];
}
- (void)applyMod:(int)m {
    float v = [((UITextField *)_mTf[m]).text floatValue]; [self endEditing:YES];
    if (v <= 0) { _info.text = @"Type a number above 0 (max 100)"; return; }
    [self setMod:m value:MIN(MAX(v, 0.1f), 100.f)];
}
- (void)resetMod:(int)m {
    FMod *f = &gMod[m]; NSString *nm = m == 0 ? @"Speed" : m == 1 ? @"Jump" : @"Jetpack"; [self endEditing:YES];
    if (!f->on) { _info.text = [NSString stringWithFormat:@"%@ is already normal", nm]; return; }
    FApply(f, 1.f); f->on = NO; f->val = 1.f; [self syncMod:m];
    _info.text = [NSString stringWithFormat:@"%@ reset to normal", nm];
}
- (void)toggleGod {
    gGod = !gGod; [_godB setTitle:(gGod ? @"God mode: on" : @"God mode: off") forState:UIControlStateNormal];
    if (gGod) GodTick(); else SetImmortal(NO);
    BOOL have = Player() && GF.imm >= 0;
    _info.text = !gGod ? @"God mode OFF" : have ? @"God mode ON (immortal flag + health/armor kept full)." : @"God mode ON, but the player isn't found yet - start a mission and wait a few seconds.";
}
- (void)toggleAmmo {
    gAmmo = !gAmmo; [_ammoB setTitle:(gAmmo ? @"Infinite ammo: on" : @"Infinite ammo: off") forState:UIControlStateNormal];
    if (gAmmo) AmmoTick();
    _info.text = gAmmo ? @"Infinite ammo ON (every weapon filled 50x/second). If it still drains, use Settings > Snap A / Diff." : @"Infinite ammo OFF";
}
- (void)toggleJet {
    gJet = !gJet; [_jetB setTitle:(gJet ? @"Inf jetpack: on" : @"Inf jetpack: off") forState:UIControlStateNormal];
    _info.text = gJet ? @"Infinite jetpack ON (stamina + fuel-like fields kept full). Start a mission if nothing happens." : @"Infinite jetpack OFF";
}
- (void)toggleCash {
    gCash = !gCash; [_cashB setTitle:(gCash ? @"Inf currency: on" : @"Inf currency: off") forState:UIControlStateNormal];
    if (!gCash) { _info.text = @"Infinite currency OFF"; return; }
    int n = CheatScan(YES, NO, nil);
    _info.text = n ? [NSString stringWithFormat:@"Infinite currency ON - set %d field/key(s) to 999,999,999 (re-applied every 2 s). Wrong/no effect? tap Cheat fields.", n] : @"Infinite currency ON, but no matching field found yet. Tap Cheat fields and send me the list.";
}
- (void)toggleUnlock {
    gUnlock = !gUnlock; [_unlockB setTitle:(gUnlock ? @"Unlock all: on" : @"Unlock all: off") forState:UIControlStateNormal];
    if (!gUnlock) { _info.text = @"Unlock all OFF"; return; }
    int n = CheatScan(NO, YES, nil);
    _info.text = n ? [NSString stringWithFormat:@"Unlock all ON - set %d flag/key(s) (re-applied every 2 s)", n] : @"Unlock all ON, but no matching flag found yet. Tap Cheat fields and send me the list.";
}
- (void)copyCheats {
    NSMutableString *d = [NSMutableString string]; CheatScan(NO, NO, d);
    if (!d.length) { _info.text = @"Nothing matched (start a mission first)."; return; }
    UIPasteboard.generalPasteboard.string = d;
    _info.text = @"Copied the matching currency/unlock fields to the clipboard - paste them into the chat";
}
- (void)nameApply {
    NSString *n = [_nameTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]; [self endEditing:YES];
    if (!n.length) { _info.text = @"Type a name first"; return; }
    if (n.length > 60) n = [n substringToIndex:60];
    NSMutableSet *olds = [NSMutableSet set];
    NSString *od = [_oldTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    if (od.length) [olds addObject:od];
    NSString *k0 = [NSUserDefaults.standardUserDefaults stringForKey:@"keyName"]; if (k0.length) [olds addObject:k0];
    if (gName.length) [olds addObject:gName];
    for (NSString *o in gOldNames) [olds addObject:o];
    [olds removeObject:n];
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:n forKey:@"keyName"]; [d setObject:n forKey:@"oe_name"]; [d synchronize];
    gName = n; gOldNames = olds;
    NameTick();
    _info.text = [NSString stringWithFormat:@"keyName set to '%@' and re-applied every second (old name replaced in live objects too). If the shown name doesn't change, type it in Settings > old name and tap again.", n];
}
- (void)copyDump {
    int total = 0; NSString *d = Dump(&total);
    if (!d) { _info.text = @"No player yet - start a mission first (wait a few seconds for the memory scan)"; return; }
    UIPasteboard.generalPasteboard.string = d;
    _info.text = [NSString stringWithFormat:@"Copied %d fields to the clipboard - paste them into the chat", total];
}
- (void)snapA {
    gSnapA = SnapTake();
    _info.text = gSnapA.count ? [NSString stringWithFormat:@"Snapshot A taken (%d regions). Do the action, then tap Diff.", (int)gSnapA.count] : @"No player yet - start a mission first";
}
- (void)diffA {
    if (!gSnapA.count) { _info.text = @"Take Snap A first"; return; }
    UIPasteboard.generalPasteboard.string = SnapDiff(gSnapA);
    _info.text = @"Diff copied to the clipboard - paste it into the chat";
}
// ---- sky ----
- (void)skyScan {
    int n = ScanSkies();
    _skySl.maximumValue = MAX(n, 2); _skySl.value = 1;
    _info.text = [NSString stringWithFormat:@"Found %d %@. Use the slider / Prev / Next.", n, gSkies.firstObject[@"p"] ? @"color preset(s) (no game skybox materials reachable here)" : @"game skybox material(s)"];
}
- (void)skyGo:(int)i { if (!gSkies.count) { [self skyScan]; if (!gSkies.count) return; } _info.text = ApplySky(MIN(MAX(i, 0), (int)gSkies.count - 1)); }
- (void)skyStep:(int)d {
    if (!gSkies.count) { [self skyScan]; if (!gSkies.count) return; }
    int n = (int)gSkies.count, i = gSkyIdx < 0 ? (d > 0 ? 0 : n - 1) : (gSkyIdx + d + n) % n;
    _info.text = ApplySky(i); _skySl.value = i + 1;
}
- (void)skyCopy {
    if (!gSkies.count) [self skyScan];
    UIPasteboard.generalPasteboard.string = SkyList();
    _info.text = @"Copied the skybox list (name, shader, fog color) to the clipboard";
}
// ---- teleports ----
- (void)tpEnemy {
    void *me = Player(); if (!me) { _info.text = @"No player found (start a mission first)"; return; }
    void *mt = GetTransform(me); if (!mt) return; V3 mp = GetPos(mt);
    void *arr; long long len = Overlap(mp, &arr); float best = 1e30f; V3 bp = {0}; NSString *bn = nil;
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        NSString *nm = ObjName(GOOf(col)).lowercaseString;
        if (![nm hasPrefix:@"enemy"] && ![nm hasPrefix:@"collidepoint"]) continue;
        V3 p = GetPos(GetTransform(col)); float dx = p.x - mp.x, dy = p.y - mp.y, dz = p.z - mp.z, dd = dx*dx + dy*dy + dz*dz;
        if (dd < 4.f) continue;
        if (dd < best) { best = dd; bp = p; bn = nm; }
    }
    if (!bn) { _info.text = @"No enemy found nearby"; return; }
    Push(mt); bp.y += 1.5f; SetPos(mt, bp); _info.text = [NSString stringWithFormat:@"Teleported to %@", bn];
}
- (void)tpSel {
    if (!_sel) { _info.text = @"Select an object first"; return; }
    void *me = Player(); void *mt = me ? GetTransform(me) : NULL; if (!mt) { _info.text = @"No player found"; return; }
    V3 p = GetPos(_sel); p.y += 2.f; Push(mt); SetPos(mt, p); _info.text = @"Teleported to the selected object";
}
// ---- hitbox groups ----
- (void)syncGroup:(int)g {
    for (int i = 0; i < 3; i++) {
        ((UISlider *)_hSl[g][i]).value = gSz[g][i];
        ((UITextField *)_hFl[g][i]).text = [NSString stringWithFormat:@"%.3g", gSz[g][i]];
    }
}
- (void)applyGroup:(int)g {
    int c[2]; ApplyBoxes(c);
    _info.text = [NSString stringWithFormat:@"%@: %.3g x %.3g x %.3g applied to %d box(es)", g ? @"Body" : @"Head", gSz[g][0], gSz[g][1], gSz[g][2], c[g]];
}
- (void)sliderChanged:(int)g {
    for (int i = 0; i < 3; i++) {
        gSz[g][i] = ((UISlider *)_hSl[g][i]).value;
        ((UITextField *)_hFl[g][i]).text = [NSString stringWithFormat:@"%.3g", gSz[g][i]];
    }
    [self applyGroup:g];
}
- (void)commit:(int)g {
    for (int i = 0; i < 3; i++) {
        float v = [((UITextField *)_hFl[g][i]).text floatValue];
        if (v > 0) gSz[g][i] = MIN(MAX(v, 0.01f), 200.f);
    }
    [self endEditing:YES]; [self syncGroup:g]; [self applyGroup:g];
}
- (void)reset:(int)g {
    for (int i = 0; i < 3; i++) gSz[g][i] = gDef[g][i];
    [self endEditing:YES]; [self syncGroup:g]; [self applyGroup:g];
}
- (BOOL)textFieldShouldReturn:(UITextField *)tf {
    if (tf.tag == 10) [self applyMod:0];
    else if (tf.tag == 11) [self applyMod:1];
    else if (tf.tag == 14) [self applyMod:2];
    else if (tf.tag == 12) [self nameApply];
    else if (tf.tag == 13) [self endEditing:YES];
    else [self commit:(int)tf.tag];
    return YES;
}
// ---- editing ----
- (void)selectTransform:(void *)t { _sel = t; [self refresh]; }
- (void)refresh {
    if (_page != 0) return;
    if (!_sel) { _info.text = @"Nothing selected. Tap Select, then tap an object (invisible barriers too)."; return; }
    V3 p = GetPos(_sel), s = GetScale(_sel); char ct[16]; ClassName(gCollider, ct);
    _info.text = [NSString stringWithFormat:@"%@ [%s]  |  pos %.2f %.2f %.2f\nscale %.2f %.2f %.2f   step %.2f", ObjName(GOOf(_sel)), ct, p.x, p.y, p.z, s.x, s.y, s.z, _step];
}
- (void)setStep:(float)s { _step = s; [self refresh]; }
- (void)startPick {
    OEPickLayer *l = [[OEPickLayer alloc] initWithFrame:self.superview.bounds];
    l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.01];
    [self.superview insertSubview:l belowSubview:self];
}
- (void)move:(int)i d:(float)d {
    if (!_sel) return; Push(_sel); V3 p = GetPos(_sel); float v = d * _step;
    if (i == 0) p.x += v; else if (i == 1) p.y += v; else p.z += v;
    SetPos(_sel, p); [self refresh];
}
- (void)scale:(float)k {
    if (!_sel) return; Push(_sel); V3 s = GetScale(_sel); s.x *= k; s.y *= k; s.z *= k; SetScale(_sel, s); [self refresh];
}
- (void)rot:(int)i d:(float)d {
    if (!_sel) return; Push(_sel); SetRot(_sel, QMul(QAxis(i, d * 15.f), GetRot(_sel))); [self refresh];
}
- (void)undo {
    if (!gUndo.count) return; Snap s; [gUndo.lastObject getBytes:&s length:sizeof s]; [gUndo removeLastObject];
    SetPos(s.t, s.p); SetScale(s.t, s.s); SetRot(s.t, s.r); _sel = s.t; [self refresh];
}
- (void)dup {
    if (!_sel) return;
    V3 p = GetPos(_sel); p.x += _step; Q4 q = GetRot(_sel);
    InstantiateObj(GOOf(_sel), p, q);
    _info.text = @"Duplicate placed +X from the original. Tap Select on it to edit it.";
}
- (void)del {
    if (!_sel) return;
    NSString *nm = ObjName(GOOf(_sel));
    DestroyObj(GOOf(_sel)); _sel = NULL; gCollider = NULL;
    _info.text = [NSString stringWithFormat:@"Deleted '%@' (reloads with the map)", nm];
}
- (void)hide {
    if (!_sel) return;
    if (!gHidden) gHidden = [NSMutableArray array];
    void *go = GOOf(_sel); [gHidden addObject:[NSValue valueWithPointer:go]];
    SetActiveGO(go, NO); _sel = NULL; [self refresh];
}
- (void)unhide {
    if (!gHidden.count) return;
    void *go = [gHidden.lastObject pointerValue]; [gHidden removeLastObject];
    SetActiveGO(go, YES);
}
- (void)cam:(int)i d:(float)d {
    void *t = GetTransform(MainCam()); if (!t) return;
    V3 p = GetPos(t); float v = d * _step;
    if (i == 0) p.x += v; else if (i == 1) p.y += v; else p.z += v;
    SetPos(t, p);
}
- (void)toggleHud {
    if (_hud) { [_dl invalidate]; _dl = nil; [_hud removeFromSuperview]; _hud = nil; return; }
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
    if (!_sel) return; V3 p = GetPos(_sel), s = GetScale(_sel); Q4 r = GetRot(_sel);
    [NSUserDefaults.standardUserDefaults setObject:@[@(p.x), @(p.y), @(p.z), @(s.x), @(s.y), @(s.z), @(r.x), @(r.y), @(r.z), @(r.w)] forKey:[self key:i]];
    _info.text = [NSString stringWithFormat:@"Saved slot %d", i + 1];
}
- (void)loadSlot:(int)i {
    NSArray *a = [NSUserDefaults.standardUserDefaults objectForKey:[self key:i]];
    if (!_sel || a.count != 10) { _info.text = @"Select an object (Edit tab) and pick a saved slot"; return; }
    Push(_sel);
    V3 p = { [a[0] floatValue], [a[1] floatValue], [a[2] floatValue] }, s = { [a[3] floatValue], [a[4] floatValue], [a[5] floatValue] };
    Q4 r = { [a[6] floatValue], [a[7] floatValue], [a[8] floatValue], [a[9] floatValue] };
    SetPos(_sel, p); SetScale(_sel, s); SetRot(_sel, r);
    _info.text = [NSString stringWithFormat:@"Loaded slot %d", i + 1];
}
- (void)loadCol {
    char n[16]; ClassName(gCollider, n);
    if (!gCollider) { _info.text = @"Select an object first (Edit tab)"; return; }
    if (!IsBox(gCollider)) { _info.text = [NSString stringWithFormat:@"Collider type '%s' - need BoxCollider", n]; return; }
    _info.text = @"BoxCollider selected: drag sliders to change size/center";
    V3 sz = BoxGet(gCollider, 0), c = BoxGet(gCollider, 1);
    float v[6] = { sz.x, sz.y, sz.z, c.x, c.y, c.z };
    for (int i = 0; i < 6; i++) ((UISlider *)_colSliders[i]).value = v[i];
}
- (void)colChanged {
    if (!gCollider || !IsBox(gCollider)) return;
    float v[6]; for (int i = 0; i < 6; i++) v[i] = ((UISlider *)_colSliders[i]).value;
    V3 sz = { v[0], v[1], v[2] }, c = { v[3], v[4], v[5] };
    BoxSet(gCollider, 0, sz); BoxSet(gCollider, 1, c);
}
@end

// skull button + 3-finger tap both toggle the panel
@interface OEToggle : UIView @end
@implementation OEToggle
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        UILabel *l = [[UILabel alloc] initWithFrame:self.bounds];
        l.text = @"\U0001F480"; l.textAlignment = NSTextAlignmentCenter; l.font = [UIFont systemFontOfSize:26];
        [self addSubview:l];
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap)]];
        [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    }
    return self;
}
- (void)tap { [[OEPanel shared] toggleIn:self.superview]; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + t.x, self.center.y + t.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
@end
@interface OEGesture : NSObject <UIGestureRecognizerDelegate> @end
@implementation OEGesture
- (void)three { if (gWin) [[OEPanel shared] toggleIn:gWin]; }
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b { return YES; }
@end

static void OEBoot(void) {
    static BOOL done; if (done) return;
    UIWindow *w = nil;
    for (UIWindow *x in UIApplication.sharedApplication.windows) if (x.isKeyWindow) { w = x; break; }
    if (!w) w = UIApplication.sharedApplication.windows.firstObject;
    if (!w) { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ OEBoot(); }); return; }
    done = YES; gWin = w;
    // the main executable is image 0, whatever its file name is (4.4.1: "qwe.qwe.sdd")
    gSlide = _dyld_get_image_vmaddr_slide(0);
    NSString *ver = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
    gV65 = [ver hasPrefix:@"6."];
    NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:@"oe_name"]; if (saved.length) gName = saved;
    OEToggle *b = [[OEToggle alloc] initWithFrame:CGRectMake(10, 10, 48, 48)];
    b.backgroundColor = [UIColor colorWithWhite:0 alpha:0.6]; b.layer.cornerRadius = 24;
    [w addSubview:b];
    static OEGesture *gh; gh = [OEGesture new];
    UITapGestureRecognizer *tg = [[UITapGestureRecognizer alloc] initWithTarget:gh action:@selector(three)];
    tg.numberOfTouchesRequired = 3; tg.numberOfTapsRequired = 1; tg.cancelsTouchesInView = NO; tg.delaysTouchesBegan = NO; tg.delaysTouchesEnded = NO; tg.delegate = gh;
    [w addGestureRecognizer:tg];
    [NSTimer scheduledTimerWithTimeInterval:1.5 repeats:YES block:^(NSTimer *t) { if (gAuto) { int c[2]; ApplyBoxes(c); } }];
    [NSTimer scheduledTimerWithTimeInterval:0.1 repeats:YES block:^(NSTimer *t) { Enforce(); }];
    [NSTimer scheduledTimerWithTimeInterval:0.02 repeats:YES block:^(NSTimer *t) { if (gAmmo) AmmoTick(); if (gJet) JetTick(); }];
}

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ OEBoot(); });
}
