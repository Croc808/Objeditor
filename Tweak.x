// ObjEditor v14 - in-game editor for Unity IL2CPP (BCW 4.4.1 + 6.5.6, arm64). Offline single-player only.
// v14: everything is resolved by NAME through il2cpp reflection (class/field/method names), so it no longer depends on 6.5.6 addresses.
//      6.5.x (CFBundleShortVersionString "6.*") still uses its known-good hardcoded addresses and offsets.
//      New: Cheats tab (infinite jetpack + jetpack speed, unlock all, infinite currency), Sky tab uses the game's own skybox materials
//      with the fog set to each skybox's color, "Default" restores the game's original sky + fog, class dump for finding fields.
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <ctype.h>
#import <strings.h>
#import <mach-o/dyld.h>
#import <mach/mach.h>

typedef struct { float x, y, z; } V3;
typedef struct { float x, y, z, w; } Q4;
typedef struct { float r, g, b, a; } Col;
typedef struct { V3 origin, dir; } Ray;
typedef struct { V3 point, normal; int faceID; float distance; float uv[2]; void *collider; } RaycastHit;

static BOOL gLegacy;          // YES on 6.5.x: hardcoded icall addresses / offsets (known good)
static intptr_t gSlide;
static NSString *gILErr, *gLiveErr;

static BOOL SafeRead(const void *addr, void *buf, size_t n) {
    vm_size_t out = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)addr, n, (vm_address_t)buf, &out) == KERN_SUCCESS && out == n;
}
static void *ArrAt(void *arr, long long i) { void *p = NULL; return SafeRead((char *)arr + 0x20 + i * 8, &p, 8) ? p : NULL; }
// managed strings (UTF-16): length int @0x10, chars @0x14
static NSString *ReadMStr(void *s) {
    int len = 0; unichar b[64];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len < 0 || len > 63) return nil;
    if (len == 0) return @"";
    if (!SafeRead((char *)s + 0x14, b, len * 2)) return nil;
    return [NSString stringWithCharacters:b length:len];
}

// ======================= il2cpp reflection =======================
static struct {
    void *(*domain_get)(void);
    void **(*domain_get_assemblies)(void *, size_t *);
    void *(*assembly_get_image)(void *);
    void *(*class_from_name)(void *, const char *, const char *);
    void *(*class_get_fields)(void *, void **);
    void *(*class_get_parent)(void *);
    void *(*class_get_type)(void *);
    void *(*class_get_method_from_name)(void *, const char *, int);
    const char *(*class_get_name)(void *);
    const char *(*field_get_name)(void *);
    void *(*field_get_type)(void *);
    int (*field_get_flags)(void *);
    size_t (*field_get_offset)(void *);
    int (*type_get_type)(void *);
    void *(*type_get_object)(void *);
    void *(*string_new)(const char *);
    // optional
    const char *(*type_get_name)(void *);
    const char *(*image_get_name)(void *);
    size_t (*image_get_class_count)(void *);
    void *(*image_get_class)(void *, size_t);
    void (*field_static_get_value)(void *, void *);
    void (*field_static_set_value)(void *, void *);
    void *(*class_get_methods)(void *, void **);
    const char *(*method_get_name)(void *);
    unsigned (*method_get_param_count)(void *);
    void *(*method_get_param)(void *, unsigned);
    BOOL ok;
} IL;
static void *(*gAsmOpen)(void *, const char *);   // il2cpp_domain_assembly_open (fallback when domain_get_assemblies isn't exported)

static BOOL ILInit(void) {
    if (IL.ok) return YES;
    NSMutableString *miss = [NSMutableString string];
#define L(m, s) *(void **)&IL.m = dlsym(RTLD_DEFAULT, "il2cpp_" #s); if (!IL.m) [miss appendString:@" il2cpp_" #s];
    L(domain_get, domain_get) L(domain_get_assemblies, domain_get_assemblies) L(assembly_get_image, assembly_get_image)
    L(class_from_name, class_from_name) L(class_get_fields, class_get_fields) L(class_get_parent, class_get_parent)
    L(class_get_type, class_get_type) L(class_get_name, class_get_name)
    L(field_get_name, field_get_name) L(field_get_type, field_get_type) L(field_get_flags, field_get_flags)
    L(field_get_offset, field_get_offset) L(type_get_type, type_get_type) L(type_get_object, type_get_object)
    L(string_new, string_new)
#undef L
    *(void **)&gAsmOpen = dlsym(RTLD_DEFAULT, "il2cpp_domain_assembly_open");
    *(void **)&IL.class_get_method_from_name = dlsym(RTLD_DEFAULT, "il2cpp_class_get_method_from_name");
    *(void **)&IL.type_get_name = dlsym(RTLD_DEFAULT, "il2cpp_type_get_name");
    *(void **)&IL.image_get_name = dlsym(RTLD_DEFAULT, "il2cpp_image_get_name");
    *(void **)&IL.image_get_class_count = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count");
    *(void **)&IL.image_get_class = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class");
    *(void **)&IL.field_static_get_value = dlsym(RTLD_DEFAULT, "il2cpp_field_static_get_value");
    *(void **)&IL.field_static_set_value = dlsym(RTLD_DEFAULT, "il2cpp_field_static_set_value");
    *(void **)&IL.class_get_methods = dlsym(RTLD_DEFAULT, "il2cpp_class_get_methods");
    *(void **)&IL.method_get_name = dlsym(RTLD_DEFAULT, "il2cpp_method_get_name");
    *(void **)&IL.method_get_param_count = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param_count");
    *(void **)&IL.method_get_param = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param");
    if (!IL.domain_get_assemblies && gAsmOpen)
        [miss replaceOccurrencesOfString:@" il2cpp_domain_get_assemblies" withString:@"" options:0 range:NSMakeRange(0, miss.length)];
    if (miss.length) { gILErr = [@"il2cpp missing:" stringByAppendingString:miss]; return NO; }
    IL.ok = YES; return YES;
}
static const char *kAsmNames[] = { "UnityEngine", "UnityEngine.CoreModule", "UnityEngine.PhysicsModule", "UnityEngine.UI", "UnityEngine.UIModule",
                                   "Assembly-CSharp", "Assembly-CSharp-firstpass", NULL };
static void *FindClass(const char *ns, const char *name) {
    if (IL.domain_get_assemblies) {
        size_t cnt = 0; void **as = IL.domain_get_assemblies(IL.domain_get(), &cnt);
        for (size_t i = 0; as && i < cnt; i++) {
            void *img = IL.assembly_get_image(as[i]); if (!img) continue;
            void *k = IL.class_from_name(img, ns, name); if (k) return k;
        }
    }
    if (gAsmOpen) {
        for (int i = 0; kAsmNames[i]; i++) {
            void *a = gAsmOpen(IL.domain_get(), kAsmNames[i]); void *img = a ? IL.assembly_get_image(a) : NULL;
            void *k = img ? IL.class_from_name(img, ns, name) : NULL; if (k) return k;
        }
    }
    return NULL;
}
static void *Cls(const char *ns, const char *name) {
    static NSMutableDictionary *cache;
    if (!cache) cache = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%s.%s", ns, name];
    NSValue *v = cache[key]; if (v) return v.pointerValue;
    if (!ILInit()) return NULL;
    void *k = FindClass(ns, name);
    if (k) cache[key] = [NSValue valueWithPointer:k];
    return k;
}
static void *FindMethod(void *k, const char *nm, int argc) {
    if (IL.class_get_method_from_name) return IL.class_get_method_from_name(k, nm, argc);
    if (!IL.class_get_methods || !IL.method_get_name) return NULL;
    for (void *c = k; c; c = IL.class_get_parent(c)) {
        void *it = NULL, *m;
        while ((m = IL.class_get_methods(c, &it))) {
            const char *n = IL.method_get_name(m);
            if (n && !strcmp(n, nm) && (!IL.method_get_param_count || (int)IL.method_get_param_count(m) == argc)) return m;
        }
    }
    return NULL;
}
// p0 >= 0: pick the overload whose first parameter has that il2cpp type (14 = string, 8 = int)
static void *FindMethodT(void *k, const char *nm, int argc, int p0) {
    if (p0 >= 0 && IL.class_get_methods && IL.method_get_name && IL.method_get_param && IL.method_get_param_count) {
        for (void *c = k; c; c = IL.class_get_parent(c)) {
            void *it = NULL, *m;
            while ((m = IL.class_get_methods(c, &it))) {
                const char *n = IL.method_get_name(m);
                if (!n || strcmp(n, nm) || (int)IL.method_get_param_count(m) != argc) continue;
                void *pt = IL.method_get_param(m, 0);
                if (pt && IL.type_get_type(pt) == p0) return m;
            }
        }
    }
    return FindMethod(k, nm, argc);
}
// A resolved managed method: fn = methodPointer, mi = MethodInfo (passed as the last argument).
typedef struct { void *fn, *mi; double retry; } MS;
static BOOL Rs(MS *s, const char *ns, const char *cls, const char *nm, int argc, int p0) {
    if (s->fn) return YES;
    double now = CACurrentMediaTime(); if (now < s->retry) return NO;
    s->retry = now + 5;
    void *k = Cls(ns, cls); if (!k) return NO;
    void *mi = FindMethodT(k, nm, argc, p0), *p = NULL;
    if (!mi || !SafeRead(mi, &p, 8) || !p) return NO;
    s->fn = p; s->mi = mi; return YES;
}
#define RS(v, ns, cls, nm, argc) static MS v; if (!Rs(&v, ns, cls, nm, argc, -1))
#define RST(v, ns, cls, nm, argc, p0) static MS v; if (!Rs(&v, ns, cls, nm, argc, p0))

// instance field offset by name (walks parent classes), cached; -1 if unknown
static NSMutableDictionary *gFOC;
static int FOff(void *k, const char *name) {
    if (!k || !ILInit()) return -1;
    if (!gFOC) gFOC = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%p|%s", k, name];
    NSNumber *cv = gFOC[key]; if (cv) return cv.intValue;
    int r = -1;
    for (void *c2 = k; c2 && r < 0; c2 = IL.class_get_parent(c2)) {
        void *it = NULL, *fi;
        while ((fi = IL.class_get_fields(c2, &it))) {
            if (IL.field_get_flags(fi) & 0x10) continue;
            const char *fn = IL.field_get_name(fi);
            if (fn && !strcmp(fn, name)) { r = (int)IL.field_get_offset(fi); break; }
        }
    }
    gFOC[key] = @(r); return r;
}
// instance field offset by the field's TYPE name (e.g. the field of type "ThirdPersonController")
static int FOffType(void *k, const char *tname) {
    if (!k || !ILInit() || !IL.type_get_name) return -1;
    if (!gFOC) gFOC = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%p|T:%s", k, tname];
    NSNumber *cv = gFOC[key]; if (cv) return cv.intValue;
    int r = -1; size_t tl = strlen(tname);
    for (void *c2 = k; c2 && r < 0; c2 = IL.class_get_parent(c2)) {
        void *it = NULL, *fi;
        while ((fi = IL.class_get_fields(c2, &it))) {
            if (IL.field_get_flags(fi) & 0x10) continue;
            void *ty = IL.field_get_type(fi); const char *tn = ty ? IL.type_get_name(ty) : NULL; if (!tn) continue;
            size_t n = strlen(tn);
            if (!strcmp(tn, tname) || (n > tl && tn[n - tl - 1] == '.' && !strcmp(tn + n - tl, tname))) { r = (int)IL.field_get_offset(fi); break; }
        }
    }
    gFOC[key] = @(r); return r;
}
static void *KlassOf(void *obj) { void *k = NULL; return (obj && SafeRead(obj, &k, 8) && k) ? k : NULL; }
static int ObjOff(void *obj, const char *name) { return FOff(KlassOf(obj), name); }
static int ObjOffAny(void *obj, const char **names) { for (; *names; names++) { int o = ObjOff(obj, *names); if (o >= 0) return o; } return -1; }
static void *PtrAt(void *obj, int off) { void *p = NULL; return (obj && off >= 0 && SafeRead((char *)obj + off, &p, 8) && p) ? p : NULL; }

// ======================= Unity API wrappers =======================
// 6.5.x: hardcoded icall addresses. Everything else: the managed method found by name.
static void *IcallAddr(const char *n) {
    static const struct { const char *n; uintptr_t a; } T[] = {
        {"UnityEngine.Camera::get_main", 0x101828ccc},
        {"UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay", 0x101828c74},
        {"UnityEngine.Camera::INTERNAL_get_backgroundColor", 0x101828750},
        {"UnityEngine.Camera::INTERNAL_set_backgroundColor", 0x101828794},
        {"UnityEngine.Camera::get_clearFlags", 0x101828a2c},
        {"UnityEngine.Camera::set_clearFlags", 0x101828a54},
        {"UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast", 0x101663e2c},
        {"UnityEngine.Physics::INTERNAL_CALL_OverlapSphere", 0x101663b10},
        {"UnityEngine.Transform::INTERNAL_get_position", 0x10182c0e4},
        {"UnityEngine.Transform::INTERNAL_set_position", 0x10182c12c},
        {"UnityEngine.Transform::INTERNAL_get_localScale", 0x10182c33c},
        {"UnityEngine.Transform::INTERNAL_set_localScale", 0x10182c37c},
        {"UnityEngine.Transform::INTERNAL_get_rotation", 0x10182c258},
        {"UnityEngine.Transform::INTERNAL_set_rotation", 0x10182c294},
        {"UnityEngine.Component::get_transform", 0x10182abc0},
        {"UnityEngine.Component::get_gameObject", 0x10182ac1c},
        {"UnityEngine.Screen::get_width", 0x10181f02c},
        {"UnityEngine.Screen::get_height", 0x10181f048},
        {"UnityEngine.BoxCollider::INTERNAL_get_size", 0x1016651c8},
        {"UnityEngine.BoxCollider::INTERNAL_set_size", 0x101665208},
        {"UnityEngine.BoxCollider::INTERNAL_get_center", 0x101665154},
        {"UnityEngine.BoxCollider::INTERNAL_set_center", 0x101665194},
        {"UnityEngine.Collider::set_enabled", 0x101664e68},
        {"UnityEngine.Object::Destroy", 0x10182a768},
        {"UnityEngine.Object::get_name", 0x10182a7d8},
        {"UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle", 0x10182a728},
        {"UnityEngine.GameObject::SetActive", 0x10182b798},
        {"UnityEngine.Time::set_timeScale", 0x10182ce50},
        {"UnityEngine.RenderSettings::set_fogDensity", 0x10181c374},
        {"UnityEngine.RenderSettings::INTERNAL_get_fogColor", 0x10181c304},
        {"UnityEngine.RenderSettings::INTERNAL_set_fogColor", 0x10181c338},
        {"UnityEngine.RenderSettings::INTERNAL_set_ambientLight", 0x10181c440},
    };
    for (size_t i = 0; i < sizeof T / sizeof T[0]; i++) if (!strcmp(T[i].n, n)) return (void *)(T[i].a + gSlide);
    return NULL;
}
#define ICALL(var, name) static void *var; if (!var) var = IcallAddr(name)

static void *MainCam(void) {
    if (gLegacy) { ICALL(f, "UnityEngine.Camera::get_main"); return f ? ((void *(*)(void))f)() : NULL; }
    RS(s, "UnityEngine", "Camera", "get_main", 0) return NULL;
    return ((void *(*)(void *))s.fn)(s.mi);
}
static int ScreenW(void) {
    if (gLegacy) { ICALL(f, "UnityEngine.Screen::get_width"); return f ? ((int (*)(void))f)() : 0; }
    RS(s, "UnityEngine", "Screen", "get_width", 0) return 0;
    return ((int (*)(void *))s.fn)(s.mi);
}
static int ScreenH(void) {
    if (gLegacy) { ICALL(f, "UnityEngine.Screen::get_height"); return f ? ((int (*)(void))f)() : 0; }
    RS(s, "UnityEngine", "Screen", "get_height", 0) return 0;
    return ((int (*)(void *))s.fn)(s.mi);
}
static void *GetTransform(void *c) {
    if (gLegacy) { ICALL(f, "UnityEngine.Component::get_transform"); return f ? ((void *(*)(void *))f)(c) : NULL; }
    RS(s, "UnityEngine", "Component", "get_transform", 0) return NULL;
    return ((void *(*)(void *, void *))s.fn)(c, s.mi);
}
static void *GOOf(void *c) {
    if (gLegacy) { ICALL(f, "UnityEngine.Component::get_gameObject"); return f ? ((void *(*)(void *))f)(c) : NULL; }
    RS(s, "UnityEngine", "Component", "get_gameObject", 0) return NULL;
    return ((void *(*)(void *, void *))s.fn)(c, s.mi);
}
static V3 GetPos(void *t) {
    V3 v = {0};
    if (gLegacy) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_position"); if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
    RS(s, "UnityEngine", "Transform", "get_position", 0) return v;
    return ((V3 (*)(void *, void *))s.fn)(t, s.mi);
}
static void SetPos(void *t, V3 v) {
    if (gLegacy) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_position"); if (f) ((void (*)(void *, V3 *))f)(t, &v); return; }
    RS(s, "UnityEngine", "Transform", "set_position", 1) return;
    ((void (*)(void *, V3, void *))s.fn)(t, v, s.mi);
}
static V3 GetScale(void *t) {
    V3 v = {1, 1, 1};
    if (gLegacy) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_localScale"); if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
    RS(s, "UnityEngine", "Transform", "get_localScale", 0) return v;
    return ((V3 (*)(void *, void *))s.fn)(t, s.mi);
}
static void SetScale(void *t, V3 v) {
    if (gLegacy) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_localScale"); if (f) ((void (*)(void *, V3 *))f)(t, &v); return; }
    RS(s, "UnityEngine", "Transform", "set_localScale", 1) return;
    ((void (*)(void *, V3, void *))s.fn)(t, v, s.mi);
}
static Q4 GetRot(void *t) {
    Q4 q = {0, 0, 0, 1};
    if (gLegacy) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_rotation"); if (f) ((void (*)(void *, Q4 *))f)(t, &q); return q; }
    RS(s, "UnityEngine", "Transform", "get_rotation", 0) return q;
    return ((Q4 (*)(void *, void *))s.fn)(t, s.mi);
}
static void SetRot(void *t, Q4 q) {
    if (gLegacy) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_rotation"); if (f) ((void (*)(void *, Q4 *))f)(t, &q); return; }
    RS(s, "UnityEngine", "Transform", "set_rotation", 1) return;
    ((void (*)(void *, Q4, void *))s.fn)(t, q, s.mi);
}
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
static NSString *ObjName(void *o) {
    if (!o) return @"?";
    void *str = NULL;
    if (gLegacy) { ICALL(f, "UnityEngine.Object::get_name"); if (f) str = ((void *(*)(void *))f)(o); }
    else { RS(s, "UnityEngine", "Object", "get_name", 0) return @"?"; str = ((void *(*)(void *, void *))s.fn)(o, s.mi); }
    NSString *n = ReadMStr(str); return n.length ? n : @"?";
}
static void ClassName(void *obj, char *out) {
    out[0] = 0; void *k = NULL; const char *np = NULL; char b[16] = {0};
    if (!obj || !SafeRead(obj, &k, 8) || !k) return;
    if (!SafeRead((char *)k + 0x10, &np, 8) || !np) return;
    if (!SafeRead(np, b, 15)) return;
    strncpy(out, b, 15); out[15] = 0;
}
static BOOL IsBox(void *c) { char n[16]; ClassName(c, n); return !strcmp(n, "BoxCollider"); }
static V3 BoxGet(void *c, int center) {
    V3 v = {0};
    if (gLegacy) { void *f = IcallAddr(center ? "UnityEngine.BoxCollider::INTERNAL_get_center" : "UnityEngine.BoxCollider::INTERNAL_get_size"); if (f) ((void (*)(void *, V3 *))f)(c, &v); return v; }
    RS(sz, "UnityEngine", "BoxCollider", "get_size", 0) return v;
    RS(ct, "UnityEngine", "BoxCollider", "get_center", 0) return v;
    MS *s = center ? &ct : &sz;
    return ((V3 (*)(void *, void *))s->fn)(c, s->mi);
}
static void BoxSet(void *c, int center, V3 v) {
    if (gLegacy) { void *f = IcallAddr(center ? "UnityEngine.BoxCollider::INTERNAL_set_center" : "UnityEngine.BoxCollider::INTERNAL_set_size"); if (f) ((void (*)(void *, V3 *))f)(c, &v); return; }
    RS(sz, "UnityEngine", "BoxCollider", "set_size", 1) return;
    RS(ct, "UnityEngine", "BoxCollider", "set_center", 1) return;
    MS *s = center ? &ct : &sz;
    ((void (*)(void *, V3, void *))s->fn)(c, v, s->mi);
}
static void ColEnable(void *c, BOOL on) {
    if (gLegacy) { ICALL(f, "UnityEngine.Collider::set_enabled"); if (f) ((void (*)(void *, BOOL))f)(c, on); return; }
    RS(s, "UnityEngine", "Collider", "set_enabled", 1) return;
    ((void (*)(void *, BOOL, void *))s.fn)(c, on, s.mi);
}
static void DestroyObj(void *o) {
    if (gLegacy) { ICALL(f, "UnityEngine.Object::Destroy"); if (f) ((void (*)(void *, float))f)(o, 0.f); return; }
    RS(s, "UnityEngine", "Object", "Destroy", 2) return;
    ((void (*)(void *, float, void *))s.fn)(o, 0.f, s.mi);
}
static void InstantiateObj(void *o, V3 p, Q4 q) {
    if (gLegacy) { ICALL(f, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (f) ((void *(*)(void *, V3 *, Q4 *))f)(o, &p, &q); return; }
    RS(s, "UnityEngine", "Object", "Instantiate", 3) return;
    ((void *(*)(void *, V3, Q4, void *))s.fn)(o, p, q, s.mi);
}
static void SetActiveGO(void *go, BOOL on) {
    if (gLegacy) { ICALL(f, "UnityEngine.GameObject::SetActive"); if (f) ((void (*)(void *, BOOL))f)(go, on); return; }
    RS(s, "UnityEngine", "GameObject", "SetActive", 1) return;
    ((void (*)(void *, BOOL, void *))s.fn)(go, on, s.mi);
}
static void SetTimeScale(float v) {
    if (gLegacy) { ICALL(f, "UnityEngine.Time::set_timeScale"); if (f) ((void (*)(float))f)(v); return; }
    RS(s, "UnityEngine", "Time", "set_timeScale", 1) return;
    ((void (*)(float, void *))s.fn)(v, s.mi);
}
static void SetFogDensity(float v) {
    if (gLegacy) { ICALL(f, "UnityEngine.RenderSettings::set_fogDensity"); if (f) ((void (*)(float))f)(v); return; }
    RS(s, "UnityEngine", "RenderSettings", "set_fogDensity", 1) return;
    ((void (*)(float, void *))s.fn)(v, s.mi);
}
static void SetAmbient(Col c) {
    if (gLegacy) { ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); if (f) ((void (*)(Col *))f)(&c); return; }
    RS(s, "UnityEngine", "RenderSettings", "set_ambientLight", 1) return;
    ((void (*)(Col, void *))s.fn)(c, s.mi);
}
static Col FogGet(void) {
    Col c = {0.5f, 0.5f, 0.5f, 1};
    if (gLegacy) { ICALL(f, "UnityEngine.RenderSettings::INTERNAL_get_fogColor"); if (f) ((void (*)(Col *))f)(&c); return c; }
    RS(s, "UnityEngine", "RenderSettings", "get_fogColor", 0) return c;
    return ((Col (*)(void *))s.fn)(s.mi);
}
static void FogSet(Col c) {
    if (gLegacy) { ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_fogColor"); if (f) ((void (*)(Col *))f)(&c); return; }
    RS(s, "UnityEngine", "RenderSettings", "set_fogColor", 1) return;
    ((void (*)(Col, void *))s.fn)(c, s.mi);
}
static int ClearGet(void *cam) {
    if (gLegacy) { ICALL(f, "UnityEngine.Camera::get_clearFlags"); return f ? ((int (*)(void *))f)(cam) : 1; }
    RS(s, "UnityEngine", "Camera", "get_clearFlags", 0) return 1;
    return ((int (*)(void *, void *))s.fn)(cam, s.mi);
}
static void ClearSet(void *cam, int v) {
    if (gLegacy) { ICALL(f, "UnityEngine.Camera::set_clearFlags"); if (f) ((void (*)(void *, int))f)(cam, v); return; }
    RS(s, "UnityEngine", "Camera", "set_clearFlags", 1) return;
    ((void (*)(void *, int, void *))s.fn)(cam, v, s.mi);
}
static Col BgGet(void *cam) {
    Col c = {0, 0, 0, 1};
    if (gLegacy) { ICALL(f, "UnityEngine.Camera::INTERNAL_get_backgroundColor"); if (f) ((void (*)(void *, Col *))f)(cam, &c); return c; }
    RS(s, "UnityEngine", "Camera", "get_backgroundColor", 0) return c;
    return ((Col (*)(void *, void *))s.fn)(cam, s.mi);
}
static void BgSet(void *cam, Col c) {
    if (gLegacy) { ICALL(f, "UnityEngine.Camera::INTERNAL_set_backgroundColor"); if (f) ((void (*)(void *, Col *))f)(cam, &c); return; }
    RS(s, "UnityEngine", "Camera", "set_backgroundColor", 1) return;
    ((void (*)(void *, Col, void *))s.fn)(cam, c, s.mi);
}
// skybox material (managed methods on every version)
static void *SkyGet(void) {
    RS(s, "UnityEngine", "RenderSettings", "get_skybox", 0) return NULL;
    return ((void *(*)(void *))s.fn)(s.mi);
}
static BOOL SkyPut(void *mat) {
    RS(s, "UnityEngine", "RenderSettings", "set_skybox", 1) return NO;
    ((void (*)(void *, void *))s.fn)(mat, s.mi); return YES;
}
static BOOL ScreenRay(void *cam, V3 sp, Ray *out) {
    if (gLegacy) { ICALL(f, "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay"); if (!f) return NO; ((void (*)(void *, V3 *, Ray *))f)(cam, &sp, out); return YES; }
    RS(s, "UnityEngine", "Camera", "ScreenPointToRay", 1) return NO;
    *out = ((Ray (*)(void *, V3, void *))s.fn)(cam, sp, s.mi); return YES;
}
static BOOL RayHit(Ray *r, RaycastHit *hit) {
    memset(hit, 0, sizeof *hit);
    if (gLegacy) {
        ICALL(f, "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast"); if (!f) return NO;
        return ((BOOL (*)(V3 *, V3 *, RaycastHit *, float, int, int))f)(&r->origin, &r->dir, hit, 1000.f, -1, 2);
    }
    static MS s6, s5;
    if (Rs(&s6, "UnityEngine", "Physics", "Internal_Raycast", 6, -1))
        return ((BOOL (*)(V3, V3, RaycastHit *, float, int, int, void *))s6.fn)(r->origin, r->dir, hit, 1000.f, -1, 2, s6.mi);
    if (Rs(&s5, "UnityEngine", "Physics", "Internal_Raycast", 5, -1))
        return ((BOOL (*)(V3, V3, RaycastHit *, float, int, void *))s5.fn)(r->origin, r->dir, hit, 1000.f, -1, s5.mi);
    return NO;
}
// Enumerate live colliders with Physics.OverlapSphere (huge radius). Returns the count; *arr is the managed array.
static long long Overlap(V3 c, void **arr) {
    *arr = NULL; void *a = NULL;
    if (gLegacy) {
        ICALL(f, "UnityEngine.Physics::INTERNAL_CALL_OverlapSphere"); if (!f) return 0;
        a = ((void *(*)(V3 *, float, int, int))f)(&c, 100000.f, -1, 2);
    } else {
        static MS s4, s3;
        if (Rs(&s4, "UnityEngine", "Physics", "OverlapSphere", 4, -1)) a = ((void *(*)(V3, float, int, int, void *))s4.fn)(c, 100000.f, -1, 2, s4.mi);
        else if (Rs(&s3, "UnityEngine", "Physics", "OverlapSphere", 3, -1)) a = ((void *(*)(V3, float, int, void *))s3.fn)(c, 100000.f, -1, s3.mi);
    }
    long long len = 0;
    if (!a || !SafeRead((char *)a + 0x18, &len, 8) || len <= 0 || len > 4000) return 0;
    *arr = a; return len;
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
// ======================= game: player, offsets (by name) =======================
// PlayerBehavior.get_MyPlayer (static) returns your player. 6.5.x: hardcoded address. Other versions: found by name.
static void *StaticPlayer(void) {
    static void *list[8]; static int nl = -1;
    void *pk = Cls("", "PlayerBehavior"); if (!pk || !IL.field_static_get_value) return NULL;
    if (nl < 0) {
        nl = 0;
        for (void *c = pk; c && nl < 8; c = IL.class_get_parent(c)) {
            void *it = NULL, *fi;
            while ((fi = IL.class_get_fields(c, &it)) && nl < 8) {
                if (!(IL.field_get_flags(fi) & 0x10)) continue;
                void *ty = IL.field_get_type(fi); if (!ty || IL.type_get_type(ty) != 18) continue;   // 18 = class reference
                list[nl++] = fi;
            }
        }
    }
    for (int i = 0; i < nl; i++) {
        void *v[16] = {0}; IL.field_static_get_value(list[i], v);
        if (v[0] && KlassOf(v[0]) == pk) return v[0];
    }
    return NULL;
}
static void *MyPlayer(void) {
    if (gLegacy) {
        if (!gSlide) return NULL;
        void *(*f)(void *) = (void *(*)(void *))(0x1004cc1cc + gSlide);
        return f(NULL);
    }
    static MS s;
    if (Rs(&s, "", "PlayerBehavior", "get_MyPlayer", 0, -1)) return ((void *(*)(void *))s.fn)(s.mi);
    return StaticPlayer();
}
// offsets on the player object (resolved once per class)
static struct { void *pk; BOOL ok; int tc, wm, nick, imm, hp, mhp, ar, mar; } GF;
static BOOL GFResolve(void *p) {
    void *k = KlassOf(p); if (!k) return NO;
    if (GF.pk == k && GF.ok) return YES;
    memset(&GF, 0, sizeof GF); GF.pk = k;
    if (gLegacy) { GF.tc = 544; GF.wm = 560; GF.nick = 864; GF.imm = 168; GF.hp = 124; GF.mhp = 136; GF.ar = 140; GF.mar = 152; GF.ok = YES; return YES; }
    if (!ILInit()) return NO;
    static const char *nImm[] = { "isImmortal", "immortal", "_isImmortal", "IsImmortal", NULL };
    static const char *nHp[] = { "_health", "health", "hp", "_hp", NULL };
    static const char *nMhp[] = { "_maxHealth", "maxHealth", "maxHp", NULL };
    static const char *nAr[] = { "_armor", "armor", "_armour", "armour", NULL };
    static const char *nMar[] = { "_maxArmor", "maxArmor", "maxArmour", NULL };
    GF.tc = FOffType(k, "ThirdPersonController"); if (GF.tc < 0) GF.tc = FOff(k, "tController");
    GF.wm = FOffType(k, "WeaponManager"); if (GF.wm < 0) GF.wm = FOff(k, "weaponManager");
    GF.nick = FOffType(k, "PlayerNick"); if (GF.nick < 0) GF.nick = FOff(k, "playerNickLableScript");
    GF.imm = ObjOffAny(p, nImm); GF.hp = ObjOffAny(p, nHp); GF.mhp = ObjOffAny(p, nMhp); GF.ar = ObjOffAny(p, nAr); GF.mar = ObjOffAny(p, nMar);
    GF.ok = YES; return YES;
}
static void *Player(void) { void *p = MyPlayer(); return (p && GFResolve(p)) ? p : NULL; }
static void *TC(void) { void *p = Player(); return (p && GF.tc >= 0) ? PtrAt(p, GF.tc) : NULL; }   // ThirdPersonController

// ---- General mods: speed / jump / jetpack are MULTIPLIERS of the original values (0.1x - 100x) ----
// Speed = ThirdPersonController walkSpeed/trotSpeed/runSpeed, Jump = jumpHeight, Jetpack = jetpackAcceleration.
typedef struct { int n; const char *nm[3]; int fb[3]; BOOL on; float val, orig[3]; } FMod;
static FMod gMod[3] = {
    { 3, { "walkSpeed", "trotSpeed", "runSpeed" }, { 172, 176, 180 }, NO, 1, { 0, 0, 0 } },
    { 1, { "jumpHeight" },          { 196 },       NO, 1, { 0, 0, 0 } },
    { 1, { "jetpackAcceleration" }, { 104 },       NO, 1, { 0, 0, 0 } },
};
static BOOL gGod, gAmmo, gJet, gCash, gUnlock;
static NSString *gName;
static int ModOff(FMod *f, int i, void *obj) {
    int o = ILInit() ? ObjOff(obj, f->nm[i]) : -1;
    if (o < 0 && gLegacy) o = f->fb[i];
    return o;
}
static BOOL FRead(FMod *f, float *out) {
    void *o = TC(); if (!o) return NO;
    for (int i = 0; i < f->n; i++) { int off = ModOff(f, i, o); if (off < 0 || !SafeRead((char *)o + off, &out[i], 4)) return NO; }
    return YES;
}
static BOOL FApply(FMod *f, float mult) {
    void *o = TC(); float t; if (!o) return NO;
    for (int i = 0; i < f->n; i++) {
        int off = ModOff(f, i, o);
        if (off < 0 || !SafeRead((char *)o + off, &t, 4)) return NO;
        *(float *)((char *)o + off) = f->orig[i] * mult;
    }
    return YES;
}
static float S2M(float s) { return 0.1f * powf(1000.f, s); }                       // slider 0..1 -> 0.1x..100x
static float M2S(float m) { m = MIN(MAX(m, 0.1f), 100.f); return log10f(m / 0.1f) / 3.f; }

// ---- god mode ----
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

// ---- weapons / infinite ammo: fills EVERY weapon in EVERY slot (runs at 50 Hz from its own timer) ----
// WeaponManager.slots (Dictionary) -> valueSlots (array of WeaponSlot), count; WeaponSlot.weapon, selected.
static int WeaponSlots(void **vals, void **dictOut) {
    void *p = Player(); if (!p || GF.wm < 0) return 0;
    void *wm = PtrAt(p, GF.wm); if (!wm) return 0;
    int so = ObjOff(wm, "slots"); if (so < 0) so = 104;
    void *dict = PtrAt(wm, so); if (!dict) return 0;
    int vo = ObjOff(dict, "valueSlots"), co = ObjOff(dict, "count"); if (vo < 0) vo = 40; if (co < 0) co = 56;
    void *v = PtrAt(dict, vo); int n = 0;
    if (!v || !SafeRead((char *)dict + co, &n, 4) || n <= 0 || n > 16) return 0;
    *vals = v; if (dictOut) *dictOut = dict; return n;
}
static void *SlotWeapon(void *slot, BOOL *selected) {
    int wo = ObjOff(slot, "weapon"), so = ObjOff(slot, "selected"); if (wo < 0) wo = 40; if (so < 0) so = 64;
    unsigned char sel = 0; SafeRead((char *)slot + so, &sel, 1); if (selected) *selected = sel == 1;
    return PtrAt(slot, wo);
}
static void *SelectedWeapon(void) {
    void *vals = NULL; int n = WeaponSlots(&vals, NULL);
    for (int i = 0; i < n; i++) {
        void *slot = ArrAt(vals, i); if (!slot) continue;
        BOOL sel = NO; void *w = SlotWeapon(slot, &sel);
        if (sel && w) return w;
    }
    return NULL;
}
static void AmmoFill(void *w) {
    static const char *N[4] = { "_chargerAmmo", "_ammo", "maxChargerAmmo", "maxAmmo" }; static const int FB[4] = { 136, 140, 144, 148 };
    int o[4];
    for (int i = 0; i < 4; i++) { o[i] = ObjOff(w, N[i]); if (o[i] < 0) o[i] = FB[i]; }
    int mc = 0, ma = 0, t = 0;
    if (SafeRead((char *)w + o[2], &mc, 4) && mc > 0 && mc < 100000 && SafeRead((char *)w + o[0], &t, 4)) *(int *)((char *)w + o[0]) = mc;
    if (SafeRead((char *)w + o[3], &ma, 4) && ma > 0 && ma < 100000 && SafeRead((char *)w + o[1], &t, 4)) *(int *)((char *)w + o[1]) = ma;
}
static void AmmoTick(void) {
    void *vals = NULL; int n = WeaponSlots(&vals, NULL);
    for (int i = 0; i < n; i++) {
        void *slot = ArrAt(vals, i); if (!slot) continue;
        void *w = SlotWeapon(slot, NULL); if (w) AmmoFill(w);
    }
}

// ---- infinite jetpack: keeps ThirdPersonController.stamina full and tops up fuel-like fields of the Jetpack object ----
static BOOL LowHas(const char *name, const char *w) {
    char l[64]; size_t n = strlen(name); if (n > 63) n = 63;
    for (size_t i = 0; i < n; i++) l[i] = (char)tolower((unsigned char)name[i]); l[n] = 0;
    return strstr(l, w) != NULL;
}
static void JetTick(void) {
    void *tc = TC(); if (!tc) return;
    int so = ObjOff(tc, "stamina"); if (so >= 0) { float t; if (SafeRead((char *)tc + so, &t, 4)) *(float *)((char *)tc + so) = 1.f; }
    int jo = ObjOff(tc, "jetpack"); if (jo < 0 && gLegacy) jo = 120;
    void *jet = PtrAt(tc, jo); if (!jet || !ILInit()) return;
    static const char *W[] = { "fuel", "energy", "charge", "battery", "power", "boost", "gas", "oil", "stamina", NULL };
    static const char *X[] = { "max", "speed", "consum", "rate", "drain", "use", "regen", "delay", "accel", "force", "sound", "effect", "particle", "time", NULL };
    for (void *c = KlassOf(jet); c; c = IL.class_get_parent(c)) {
        void *it = NULL, *fi;
        while ((fi = IL.class_get_fields(c, &it))) {
            if (IL.field_get_flags(fi) & 0x10) continue;
            const char *fn = IL.field_get_name(fi); void *ty = IL.field_get_type(fi); if (!fn || !ty) continue;
            int tt = IL.type_get_type(ty); if (tt != 12 && tt != 8) continue;      // float / int
            BOOL hit = NO; for (int i = 0; W[i]; i++) if (LowHas(fn, W[i])) hit = YES;
            for (int i = 0; X[i]; i++) if (LowHas(fn, X[i])) hit = NO;
            if (!hit) continue;
            int off = (int)IL.field_get_offset(fi); if (off > 4096) continue;
            const char *base = fn; while (*base == '_') base++;
            char cap[64]; snprintf(cap, sizeof cap, "%s", base); cap[0] = (char)toupper((unsigned char)cap[0]);
            char cand[4][80]; snprintf(cand[0], 80, "max%s", cap); snprintf(cand[1], 80, "_max%s", cap); snprintf(cand[2], 80, "%sMax", base); snprintf(cand[3], 80, "_%sMax", base);
            int mo = -1; for (int i = 0; i < 4 && mo < 0; i++) mo = ObjOff(jet, cand[i]);
            if (mo >= 0) { char tmp[4]; if (SafeRead((char *)jet + mo, tmp, 4)) memcpy((char *)jet + off, tmp, 4); }
            else if (tt == 12) { float v; if (SafeRead((char *)jet + off, &v, 4) && v >= 0 && v <= 1.0001f) *(float *)((char *)jet + off) = 1.f; }
        }
    }
}

// ---- managed name (the in-mission label): PlayerBehavior -> PlayerNick.nickname ----
static void WriteKeyName(NSString *n) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:n forKey:@"keyName"];
    [d setObject:n forKey:@"oe_name"];
    [d synchronize];
    if (!ILInit()) return;
    RS(ss, "UnityEngine", "PlayerPrefs", "SetString", 2) return;      // same key through Unity's own PlayerPrefs
    ((void (*)(void *, void *, void *))ss.fn)(IL.string_new("keyName"), IL.string_new(n.UTF8String), ss.mi);
    RS(sv, "UnityEngine", "PlayerPrefs", "Save", 0) return;
    ((void (*)(void *))sv.fn)(sv.mi);
}
static NSString *SetNick(NSString *n) {
    void *p = Player(); void *pn = (p && GF.nick >= 0) ? PtrAt(p, GF.nick) : NULL;
    if (!pn) return @"No player/name object yet - start a mission first";
    int no = ObjOff(pn, "nickname"); if (no < 0 && gLegacy) no = 224; if (no < 0) return @"nickname field not found";
    void *old = NULL; if (!SafeRead((char *)pn + no, &old, 8)) return @"Couldn't read the name field";
    static void *(*snew)(const char *); static BOOL tried;
    if (!tried) { tried = YES; snew = (void *(*)(const char *))dlsym(RTLD_DEFAULT, "il2cpp_string_new"); }
    if (snew) {
        void *s = snew(n.UTF8String);
        if (!s) return @"il2cpp_string_new failed";
        *(void **)((char *)pn + no) = s; return nil;
    }
    static void *capObj; static int cap; int len = 0;
    if (!old || !SafeRead((char *)old + 0x10, &len, 4) || len < 0 || len > 63) return @"Name string not found";
    if (old != capObj) { capObj = old; cap = len; }
    if (n.length > (NSUInteger)cap) return [NSString stringWithFormat:@"No string allocator found; this name slot only fits %d characters - try a shorter name", cap];
    unichar b[64]; [n getCharacters:b range:NSMakeRange(0, n.length)];
    memcpy((char *)old + 0x14, b, n.length * 2);
    *(int *)((char *)old + 0x10) = (int)n.length;
    return nil;
}
static void NameTick(void) {
    if (!gName.length) return;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (![[d stringForKey:@"keyName"] isEqualToString:gName]) [d setObject:gName forKey:@"keyName"];
    void *p = Player(); void *pn = (p && GF.nick >= 0) ? PtrAt(p, GF.nick) : NULL; if (!pn) return;
    int no = ObjOff(pn, "nickname"); if (no < 0 && gLegacy) no = 224; if (no < 0) return;
    void *old = NULL; if (!SafeRead((char *)pn + no, &old, 8)) return;
    NSString *cur = ReadMStr(old);
    if (!cur || ![cur isEqualToString:gName]) SetNick(gName);
}

// ======================= lobby: live scripts + string fields =======================
// All live MonoBehaviours as a managed array; *n = count. On failure returns NULL and sets gLiveErr.
static void *LiveBehaviours(long long *n) {
    *n = 0; gLiveErr = nil;
    if (!ILInit()) { gLiveErr = gILErr; return NULL; }
    void *mb = Cls("UnityEngine", "MonoBehaviour"); if (!mb) { gLiveErr = @"MonoBehaviour class not found"; return NULL; }
    void *t = IL.type_get_object(IL.class_get_type(mb)); if (!t) { gLiveErr = @"couldn't get the MonoBehaviour type object"; return NULL; }
    static MS sf, sa; void *arr = NULL; long long len = 0;
    if (Rs(&sf, "UnityEngine", "Object", "FindObjectsOfType", 1, -1)) arr = ((void *(*)(void *, void *))sf.fn)(t, sf.mi);
    if (!(arr && SafeRead((char *)arr + 0x18, &len, 8) && len > 0 && len <= 20000) && Rs(&sa, "UnityEngine", "Resources", "FindObjectsOfTypeAll", 1, -1)) {
        arr = ((void *(*)(void *, void *))sa.fn)(t, sa.mi); len = 0;
        if (arr) SafeRead((char *)arr + 0x18, &len, 8);
    }
    if (arr && len > 0 && len <= 20000) { *n = len; return arr; }
    gLiveErr = @"couldn't list live scripts (FindObjectsOfType not found or returned nothing)"; return NULL;
}
typedef void (^StrFieldCB)(void *obj, void *klass, const char *fname, size_t off, void *strPtr);
static void EachStringField(void *obj, StrFieldCB cb) {
    void *k = KlassOf(obj); if (!k) return;
    for (int depth = 0; k && depth < 10; depth++, k = IL.class_get_parent(k)) {
        void *iter = NULL, *fi;
        while ((fi = IL.class_get_fields(k, &iter))) {
            if (IL.field_get_flags(fi) & 0x10) continue;
            void *ty = IL.field_get_type(fi); if (!ty || IL.type_get_type(ty) != 14) continue;   // 14 = string
            size_t off = IL.field_get_offset(fi); if (off > 8192) continue;
            void *sp = NULL; if (!SafeRead((char *)obj + off, &sp, 8) || !sp) continue;
            cb(obj, k, IL.field_get_name(fi), off, sp);
        }
    }
}
// Replaces every string field equal to one of `olds` (on any live MonoBehaviour) with newName, then calls set_text / set_value so UI redraws.
static int LobbyRename(NSSet *olds, NSString *newName, int *objs) {
    *objs = 0; long long n = 0; void *arr = LiveBehaviours(&n); if (!arr) return -1;
    void *ns = IL.string_new(newName.UTF8String); if (!ns) { gLiveErr = @"il2cpp_string_new failed"; return -1; }
    __block int hits = 0;
    for (long long i = 0; i < n; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        __block BOOL any = NO;
        EachStringField(o, ^(void *obj, void *k, const char *fn, size_t off, void *sp) {
            NSString *cur = ReadMStr(sp);
            if (!cur || ![olds containsObject:cur]) return;
            *(void **)((char *)obj + off) = ns; hits++; any = YES;
            NSString *f = [NSString stringWithUTF8String:fn ? fn : ""];
            const char *setter = NULL;
            if ([f rangeOfString:@"alue"].location != NSNotFound) setter = "set_value";
            else if ([f rangeOfString:@"ext"].location != NSNotFound) setter = "set_text";
            if (setter) {
                void *mi = FindMethod(k, setter, 1), *mp = NULL;
                if (mi && SafeRead(mi, &mp, 8) && mp) ((void (*)(void *, void *, void *))mp)(obj, ns, mi);
            }
        });
        if (any) (*objs)++;
    }
    return hits;
}
static NSString *LobbyDump(void) {
    long long n = 0; void *arr = LiveBehaviours(&n); if (!arr) return nil;
    NSMutableString *s = [NSMutableString string]; __block int lines = 0;
    for (long long i = 0; i < n && lines < 400; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        EachStringField(o, ^(void *obj, void *k, const char *fn, size_t off, void *sp) {
            NSString *v = ReadMStr(sp); if (!v.length || lines >= 400) return;
            [s appendFormat:@"%s.%s = '%@'\n", IL.class_get_name(k), fn ? fn : "?", v]; lines++;
        });
    }
    return s.length ? s : @"(no string fields found)\n";
}
// The game's own assembly images (Assembly-CSharp*), for static-field scans.
static int GameImages(void **imgs, int max) {
    int ni = 0; if (!ILInit()) return 0;
    if (IL.domain_get_assemblies) {
        size_t cnt = 0; void **as = IL.domain_get_assemblies(IL.domain_get(), &cnt);
        for (size_t i = 0; as && i < cnt && ni < max; i++) {
            void *img = IL.assembly_get_image(as[i]); const char *nm = (img && IL.image_get_name) ? IL.image_get_name(img) : NULL;
            if (nm && strstr(nm, "Assembly-CSharp")) imgs[ni++] = img;
        }
    } else if (gAsmOpen) {
        const char *names[] = { "Assembly-CSharp", "Assembly-CSharp-firstpass" };
        for (int i = 0; i < 2 && ni < max; i++) {
            void *a = gAsmOpen(IL.domain_get(), names[i]); void *img = a ? IL.assembly_get_image(a) : NULL; if (img) imgs[ni++] = img;
        }
    }
    return ni;
}
static NSString *StaticDump(void) {
    if (!ILInit()) return nil;
    if (!IL.image_get_class_count || !IL.image_get_class || !IL.field_static_get_value) { gILErr = @"image_get_class API missing"; return nil; }
    void *imgs[8]; int ni = GameImages(imgs, 8);
    if (!ni) { gILErr = @"Assembly-CSharp image not found"; return nil; }
    NSMutableString *s = [NSMutableString string]; int lines = 0;
    for (int a = 0; a < ni && lines < 400; a++) {
        size_t cc = IL.image_get_class_count(imgs[a]);
        for (size_t j = 0; j < cc && lines < 400; j++) {
            void *k = IL.image_get_class(imgs[a], j); if (!k) continue;
            void *iter = NULL, *fi;
            while ((fi = IL.class_get_fields(k, &iter))) {
                int fl = IL.field_get_flags(fi);
                if (!(fl & 0x10) || (fl & 0x40)) continue;
                void *ty = IL.field_get_type(fi); if (!ty || IL.type_get_type(ty) != 14) continue;
                void *sp[2] = {0}; IL.field_static_get_value(fi, sp); if (!sp[0]) continue;
                NSString *v = ReadMStr(sp[0]); if (!v.length) continue;
                [s appendFormat:@"%s.%s = '%@'\n", IL.class_get_name(k), IL.field_get_name(fi), v]; lines++;
                if (lines >= 400) break;
            }
        }
    }
    return s.length ? s : @"(no static string fields found)\n";
}

// ======================= cheats: infinite currency / unlock all (name based, best effort) =======================
// Looks for int/long/float fields named like money/coins/gold/gems/crystals (set to 999,999,999) and bool fields named like
// unlocked/bought/opened (true) or locked/closed/needBuy (false), on every live script and on the game's static fields.
static int KindFor(const char *name, int ty) {
    char l[64]; size_t n = strlen(name); if (n > 63) n = 63;
    for (size_t i = 0; i < n; i++) l[i] = (char)tolower((unsigned char)name[i]); l[n] = 0;
    const char *b = l; while (*b == '_') b++;
    if (ty == 2) {                                           // bool
        static const char *T[] = { "unlocked", "isunlocked", "isopen", "isopened", "opened", "bought", "isbought", "purchased", "ispurchased", "isavailable", "available", "owned", "isowned", "isbuy", "isbuyed", "hasbought", NULL };
        static const char *F[] = { "locked", "islocked", "isclosed", "closed", "needbuy", "isneedbuy", "needunlock", "isneedunlock", "notbought", "isnotbought", NULL };
        for (int i = 0; T[i]; i++) if (!strcmp(b, T[i])) return 2;
        for (int i = 0; F[i]; i++) if (!strcmp(b, F[i])) return 3;
        return -1;
    }
    if (ty == 8 || ty == 10 || ty == 12 || ty == 13) {       // int / long / float / double
        static const char *W[] = { "money", "coin", "gold", "cash", "crystal", "gem", "currency", "diamond", "credit", "bucks", NULL };
        static const char *X[] = { "max", "min", "price", "cost", "reward", "bonus", "add", "need", "spend", "sale", "discount", "text", "label", "name", "type", "index", "icon", "sprite", "time", "limit", "last", "old", "prev", "temp", "rate", "chance", "step", "speed", "delay", "timer", "manage", "percent", NULL };
        BOOL hit = NO; for (int i = 0; W[i]; i++) if (strstr(l, W[i])) hit = YES;
        for (int i = 0; X[i]; i++) if (strstr(l, X[i])) hit = NO;
        return hit ? ((ty == 12 || ty == 13) ? 1 : 0) : -1;
    }
    return -1;
}
static NSMutableDictionary *gCFC;
static NSArray *CFFor(void *k) {
    if (!gCFC) gCFC = [NSMutableDictionary dictionary];
    NSNumber *key = @((unsigned long long)k);
    NSArray *c = gCFC[key]; if (c) return c;
    NSMutableArray *a = [NSMutableArray array];
    for (void *c2 = k; c2; c2 = IL.class_get_parent(c2)) {
        void *it = NULL, *fi;
        while ((fi = IL.class_get_fields(c2, &it))) {
            if (IL.field_get_flags(fi) & 0x10) continue;
            void *ty = IL.field_get_type(fi); const char *fn = IL.field_get_name(fi); if (!ty || !fn) continue;
            int tt = IL.type_get_type(ty), kind = KindFor(fn, tt); if (kind < 0) continue;
            size_t off = IL.field_get_offset(fi); if (off > 8192) continue;
            [a addObject:@{ @"o": @(off), @"k": @(kind), @"t": @(tt), @"n": [NSString stringWithFormat:@"%s.%s", IL.class_get_name(c2), fn] }];
        }
    }
    gCFC[key] = a; return a;
}
static int CheatWrite(void *base, int off, int kind, int tt) {
    char tmp[8]; size_t sz = (tt == 2) ? 1 : (tt == 10 || tt == 13) ? 8 : 4;
    char *p = (char *)base + off; if (!SafeRead(p, tmp, sz)) return 0;
    if (kind == 0) { if (tt == 10) { long long v = 999999999LL; memcpy(p, &v, 8); } else { int v = 999999999; memcpy(p, &v, 4); } }
    else if (kind == 1) { if (tt == 13) { double v = 999999999.0; memcpy(p, &v, 8); } else { float v = 999999999.f; memcpy(p, &v, 4); } }
    else *(unsigned char *)p = (kind == 2) ? 1 : 0;
    return 1;
}
// static fields: found once, applied through il2cpp_field_static_set_value
static NSMutableArray *gStaticCheats;
static NSArray *StaticCheats(void) {
    if (gStaticCheats) return gStaticCheats;
    gStaticCheats = [NSMutableArray array];
    if (!ILInit() || !IL.image_get_class_count || !IL.image_get_class) return gStaticCheats;
    void *imgs[8]; int ni = GameImages(imgs, 8);
    for (int a = 0; a < ni && gStaticCheats.count < 300; a++) {
        size_t cc = IL.image_get_class_count(imgs[a]);
        for (size_t j = 0; j < cc && gStaticCheats.count < 300; j++) {
            void *k = IL.image_get_class(imgs[a], j); if (!k) continue;
            void *it = NULL, *fi;
            while ((fi = IL.class_get_fields(k, &it))) {
                int fl = IL.field_get_flags(fi); if (!(fl & 0x10) || (fl & 0x40)) continue;
                void *ty = IL.field_get_type(fi); const char *fn = IL.field_get_name(fi); if (!ty || !fn) continue;
                int tt = IL.type_get_type(ty), kind = KindFor(fn, tt); if (kind < 0) continue;
                [gStaticCheats addObject:@{ @"f": @((unsigned long long)fi), @"k": @(kind), @"t": @(tt), @"n": [NSString stringWithFormat:@"static %s.%s", IL.class_get_name(k), fn] }];
            }
        }
    }
    return gStaticCheats;
}
// apply: write the values; dump (optional): list what matched. Returns the number of fields written.
static int CheatScan(BOOL cash, BOOL unlock, NSMutableString *dump) {
    long long n = 0; void *arr = LiveBehaviours(&n); int written = 0; NSMutableSet *seen = [NSMutableSet set];
    for (long long i = 0; arr && i < n; i++) {
        void *o = ArrAt(arr, i); void *k = KlassOf(o); if (!k) continue;
        for (NSDictionary *e in CFFor(k)) {
            int kind = [e[@"k"] intValue];
            BOOL isCash = kind <= 1;
            if (dump && ![seen containsObject:e[@"n"]]) { [seen addObject:e[@"n"]]; [dump appendFormat:@"%@ (%s)\n", e[@"n"], isCash ? "currency" : "unlock"]; }
            if ((isCash && cash) || (!isCash && unlock)) written += CheatWrite(o, [e[@"o"] intValue], kind, [e[@"t"] intValue]);
        }
    }
    for (NSDictionary *e in StaticCheats()) {
        int kind = [e[@"k"] intValue], tt = [e[@"t"] intValue]; BOOL isCash = kind <= 1;
        if (dump) [dump appendFormat:@"%@ (%s)\n", e[@"n"], isCash ? "currency" : "unlock"];
        if (!((isCash && cash) || (!isCash && unlock)) || !IL.field_static_set_value) continue;
        void *fi = (void *)[e[@"f"] unsignedLongLongValue];
        if (kind == 0) { if (tt == 10) { long long v = 999999999LL; IL.field_static_set_value(fi, &v); } else { int v = 999999999; IL.field_static_set_value(fi, &v); } }
        else if (kind == 1) { if (tt == 13) { double v = 999999999.0; IL.field_static_set_value(fi, &v); } else { float v = 999999999.f; IL.field_static_set_value(fi, &v); } }
        else { unsigned char v = kind == 2; IL.field_static_set_value(fi, &v); }
        written++;
    }
    return written;
}

// keyName is re-asserted every tick so the game can't put the old name back
static void ForceKeyName(void) {
    if (!gName.length) return;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    if (![[d stringForKey:@"keyName"] isEqualToString:gName]) { [d setObject:gName forKey:@"keyName"]; [d synchronize]; }
}
// Runs ~10x per second so the game can't quietly put the values back (ammo + jetpack have their own faster timer).
static void Enforce(void) {
    static int tick;
    for (int m = 0; m < 3; m++) if (gMod[m].on) FApply(&gMod[m], gMod[m].val);
    if (gGod) GodTick();
    tick++;
    ForceKeyName();
    if (tick % 10 == 0) NameTick();
    if (tick % 20 == 0 && (gCash || gUnlock)) CheatScan(gCash, gUnlock, nil);
}

// ======================= dumps =======================
static NSString *TypeStr(void *ty) {
    int tt = IL.type_get_type(ty); const char *tn = IL.type_get_name ? IL.type_get_name(ty) : NULL;
    return tn ? [NSString stringWithUTF8String:tn] : [NSString stringWithFormat:@"type%d", tt];
}
static NSString *ClassDump(void) {
    if (!ILInit()) return nil;
    NSMutableString *s = [NSMutableString string];
    const char *names[] = { "PlayerBehavior", "Mortal", "ThirdPersonController", "Jetpack", "WeaponManager", "WeaponSlot", "BaseWeapon", "PlayerNick", NULL };
    for (int i = 0; names[i]; i++) {
        void *k = Cls("", names[i]);
        if (!k) { [s appendFormat:@"[%s] class not found\n", names[i]]; continue; }
        for (void *c = k; c; c = IL.class_get_parent(c)) {
            const char *cn = IL.class_get_name(c); if (cn && (!strcmp(cn, "MonoBehaviour") || !strcmp(cn, "Object") || !strcmp(cn, "Behaviour") || !strcmp(cn, "Component"))) break;
            [s appendFormat:@"[%s]\n", cn ? cn : "?"];
            void *it = NULL, *fi;
            while ((fi = IL.class_get_fields(c, &it))) {
                void *ty = IL.field_get_type(fi);
                [s appendFormat:@"  %s%s %s @%d\n", (IL.field_get_flags(fi) & 0x10) ? "static " : "", ty ? TypeStr(ty).UTF8String : "?", IL.field_get_name(fi), (int)IL.field_get_offset(fi)];
            }
        }
    }
    return s;
}
// raw field dumps (work without il2cpp reflection)
static BOOL GoodName(const char *nb) {
    if (!nb[0]) return NO;
    for (int j = 0; nb[j]; j++) { unsigned char c = nb[j]; if (!(isalnum(c) || c == '_' || c == '<' || c == '>' || c == '$' || c == '.' || c == '[' || c == ']' || c == '`')) return NO; }
    return YES;
}
static BOOL KlassOK(void *k) {
    const char *np = NULL; char b[40] = {0};
    if (!k || !SafeRead((char *)k + 0x10, &np, 8) || !np || !SafeRead(np, b, 32)) return NO;
    b[31] = 0; return GoodName(b);
}
static NSString *KlassName(void *k) {
    const char *np = NULL; char b[40] = {0};
    if (!k || !SafeRead((char *)k + 0x10, &np, 8) || !np || !SafeRead(np, b, 31)) return @"?";
    return [NSString stringWithUTF8String:b];
}
static void *FindFields(void *k, int *stride) {
    for (int off = 0x40; off <= 0xC0; off += 8) {
        void *fl = NULL; if (!SafeRead((char *)k + off, &fl, 8) || !fl) continue;
        int sts[2] = { 32, 40 };
        for (int s = 0; s < 2; s++) {
            int good = 0;
            for (int i = 0; i < 4; i++) {
                void *np = NULL; char nb[24] = {0}; int fo = 0;
                if (!SafeRead((char *)fl + i * sts[s], &np, 8) || !np || !SafeRead(np, nb, 20)) break;
                BOOL id = nb[0] != 0;
                for (int j = 0; j < 20 && nb[j]; j++) if (!(isalnum((unsigned char)nb[j]) || nb[j] == '_' || nb[j] == '<' || nb[j] == '>' || nb[j] == '$' || nb[j] == '.')) { id = NO; break; }
                if (!id || !SafeRead((char *)fl + i * sts[s] + 0x18, &fo, 4) || fo < -1 || fo > 8192) break;
                good++;
            }
            if (good == 4) { *stride = sts[s]; return fl; }
        }
    }
    return NULL;
}
static void DumpFields(NSMutableString *s, void *o, void *k, int *total) {
    int stride = 0; void *fl = FindFields(k, &stride);
    if (!fl) { [s appendString:@"  (no field table)\n"]; return; }
    int last = -1;
    for (int i = 0; i < 120; i++) {
        void *np = NULL; char nb[40] = {0}; int fo = 0;
        if (!SafeRead((char *)fl + i * stride, &np, 8) || !np || !SafeRead(np, nb, 32)) break;
        nb[31] = 0; if (!GoodName(nb)) break;
        if (!SafeRead((char *)fl + i * stride + 0x18, &fo, 4) || fo < 0 || fo > 8192) continue;
        int iv = 0; float fv = 0; unsigned long long pv = 0;
        SafeRead((char *)o + fo, &iv, 4); memcpy(&fv, &iv, 4); SafeRead((char *)o + fo, &pv, 8);
        [s appendFormat:@"%s%s @%d int=%d float=%.3f ptr=0x%llx\n", fo < last ? "(static?) " : "", nb, fo, iv, fv, pv];
        if (fo >= last) last = fo;
        (*total)++;
    }
}
static void DumpChain(NSMutableString *s, void *o, NSString *label, int *total) {
    void *k = KlassOf(o); if (!k || !KlassOK(k)) { [s appendFormat:@"[%@] not readable\n", label]; return; }
    [s appendFormat:@"[%@] obj %p class %@\n", label, o, KlassName(k)];
    DumpFields(s, o, k, total);
    void *seen[6] = { k }; int ns = 1; void *cur = k;
    for (int depth = 0; depth < 3; depth++) {
        void *par = NULL; int poff = 0;
        for (int off = 0x30; off <= 0x90 && !par; off += 8) {
            void *q = NULL;
            if (!SafeRead((char *)cur + off, &q, 8) || !q || !KlassOK(q)) continue;
            BOOL dup = NO; for (int i = 0; i < ns; i++) if (seen[i] == q) dup = YES;
            if (!dup) { par = q; poff = off; }
        }
        if (!par) break;
        seen[ns++] = par;
        [s appendFormat:@"[%@ :: parent class %@ (klass+0x%x)]\n", label, KlassName(par), poff];
        DumpFields(s, o, par, total);
        cur = par;
    }
}
static NSString *Dump(int *total) {
    void *p = Player(); *total = 0;
    if (!p) return nil;
    NSMutableString *s = [NSMutableString string];
    DumpChain(s, p, @"player", total);
    DumpChain(s, TC(), @"tController", total);
    DumpChain(s, SelectedWeapon(), @"selected weapon", total);
    return s;
}

// ---- snapshot / diff: finds where the game really keeps a value (e.g. ammo). Snap, fire a few shots, Diff. ----
static NSMutableArray *gSnapA;
static void SnapAdd(NSMutableArray *a, NSString *name, void *base, int size) {
    if (!base) return;
    NSMutableData *d = [NSMutableData dataWithLength:size];
    if (!SafeRead(base, d.mutableBytes, size)) return;
    [a addObject:@{ @"n": name, @"p": @((unsigned long long)base), @"d": d }];
}
static NSMutableArray *SnapTake(void) {
    NSMutableArray *a = [NSMutableArray array]; void *p = Player(); if (!p) return a;
    SnapAdd(a, @"player", p, 1100);
    SnapAdd(a, @"tController", TC(), 420);
    void *wm = GF.wm >= 0 ? PtrAt(p, GF.wm) : NULL; if (wm) SnapAdd(a, @"weaponManager", wm, 320);
    void *vals = NULL, *dict = NULL; int n = WeaponSlots(&vals, &dict);
    if (n > 0) {
        SnapAdd(a, @"slotsDict", dict, 96);
        for (int i = 0; i < n; i++) {
            void *slot = ArrAt(vals, i); if (!slot) continue;
            SnapAdd(a, [NSString stringWithFormat:@"slot%d", i], slot, 128);
            void *w = SlotWeapon(slot, NULL); if (w) SnapAdd(a, [NSString stringWithFormat:@"weapon%d", i], w, 512);
        }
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
// ======================= sky: the game's own skybox materials =======================
static BOOL gSkySaved; static int gOrigClear; static Col gOrigBg, gOrigFog; static void *gOrigSky;
static NSMutableArray *gSkies;      // entries: @{ m: ptr, n: name, s: shader, t: [r,g,b] or nil, f: [r,g,b] fog }
static int gSkyIdx = -1;
static void SkySave(void) {
    if (gSkySaved) return; void *cam = MainCam(); if (!cam) return;
    gOrigClear = ClearGet(cam); gOrigBg = BgGet(cam); gOrigFog = FogGet(); gOrigSky = SkyGet();
    gSkySaved = YES;
}
static BOOL MatColor(void *m, const char *prop, Col *out) {
    void *ps = IL.string_new(prop); if (!ps) return NO;
    RST(sh, "UnityEngine", "Material", "HasProperty", 1, 14) return NO;
    if (!((BOOL (*)(void *, void *, void *))sh.fn)(m, ps, sh.mi)) return NO;
    RST(sg, "UnityEngine", "Material", "GetColor", 1, 14) return NO;
    *out = ((Col (*)(void *, void *, void *))sg.fn)(m, ps, sg.mi); return YES;
}
static void NameColor(NSString *name, float rgb[3]) {
    NSString *l = name.lowercaseString;
    static const struct { const char *k; float c[3]; } T[] = {
        {"night", {0.03f, 0.04f, 0.12f}}, {"dark", {0.03f, 0.04f, 0.12f}}, {"star", {0.03f, 0.04f, 0.12f}}, {"moon", {0.03f, 0.04f, 0.12f}},
        {"sunset", {0.95f, 0.50f, 0.30f}}, {"dusk", {0.95f, 0.50f, 0.30f}}, {"evening", {0.95f, 0.50f, 0.30f}}, {"orange", {0.95f, 0.50f, 0.30f}}, {"red", {0.85f, 0.30f, 0.25f}},
        {"dawn", {0.95f, 0.60f, 0.70f}}, {"sunrise", {0.95f, 0.60f, 0.70f}}, {"pink", {0.95f, 0.60f, 0.70f}},
        {"overcast", {0.60f, 0.65f, 0.70f}}, {"cloud", {0.60f, 0.65f, 0.70f}}, {"gray", {0.60f, 0.65f, 0.70f}}, {"grey", {0.60f, 0.65f, 0.70f}}, {"storm", {0.45f, 0.50f, 0.55f}}, {"rain", {0.50f, 0.55f, 0.60f}},
        {"toxic", {0.40f, 0.80f, 0.30f}}, {"green", {0.40f, 0.75f, 0.35f}}, {"acid", {0.40f, 0.80f, 0.30f}},
        {"snow", {0.90f, 0.93f, 0.97f}}, {"white", {0.90f, 0.93f, 0.97f}}, {"winter", {0.85f, 0.90f, 0.96f}},
        {"space", {0.0f, 0.0f, 0.0f}}, {"void", {0.0f, 0.0f, 0.0f}}, {"black", {0.0f, 0.0f, 0.0f}},
        {"day", {0.45f, 0.70f, 1.00f}}, {"blue", {0.40f, 0.62f, 0.95f}}, {"sunny", {0.45f, 0.70f, 1.00f}}, {"clear", {0.45f, 0.70f, 1.00f}},
    };
    for (size_t i = 0; i < sizeof T / sizeof T[0]; i++) if ([l rangeOfString:[NSString stringWithUTF8String:T[i].k]].location != NSNotFound) { memcpy(rgb, T[i].c, 12); return; }
    rgb[0] = 0.50f; rgb[1] = 0.62f; rgb[2] = 0.80f;
}
// Scans loaded materials (and Resources/*) for skybox materials. Returns the count, or -1 (see gLiveErr).
static int ScanSkies(void) {
    gLiveErr = nil;
    if (!ILInit()) { gLiveErr = gILErr; return -1; }
    void *mk = Cls("UnityEngine", "Material"); if (!mk) { gLiveErr = @"Material class not found"; return -1; }
    void *tobj = IL.type_get_object(IL.class_get_type(mk));
    NSMutableArray *found = [NSMutableArray array]; NSMutableSet *seen = [NSMutableSet set];
    for (int pass = 0; pass < 2; pass++) {
        void *arr = NULL;
        if (pass == 0) { RS(sa, "UnityEngine", "Resources", "FindObjectsOfTypeAll", 1) continue; arr = ((void *(*)(void *, void *))sa.fn)(tobj, sa.mi); }
        else { if (found.count >= 4) break; RS(sl, "UnityEngine", "Resources", "LoadAll", 2) continue; arr = ((void *(*)(void *, void *, void *))sl.fn)(IL.string_new(""), tobj, sl.mi); }
        long long len = 0; if (!arr || !SafeRead((char *)arr + 0x18, &len, 8) || len <= 0 || len > 20000) continue;
        for (long long i = 0; i < len; i++) {
            void *m = ArrAt(arr, i); if (!m) continue;
            NSNumber *key = @((unsigned long long)m); if ([seen containsObject:key]) continue; [seen addObject:key];
            NSString *name = ObjName(m), *shn = @"";
            RS(gs, "UnityEngine", "Material", "get_shader", 0) continue;
            void *sh = ((void *(*)(void *, void *))gs.fn)(m, gs.mi); if (sh) shn = ObjName(sh);
            BOOL isSky = [shn rangeOfString:@"Skybox" options:NSCaseInsensitiveSearch].location != NSNotFound ||
                         [name rangeOfString:@"sky" options:NSCaseInsensitiveSearch].location != NSNotFound;
            if (!isSky) continue;
            // color: material tint if it is a real color, otherwise a name-based guess
            Col c = {0}; float fog[3]; NSArray *tint = nil; BOOL got = NO; BOOL x2 = NO;
            const char *props[] = { "_SkyTint", "_Tint", "_TintColor", "_Color", NULL };
            for (int p = 0; props[p] && !got; p++) if (MatColor(m, props[p], &c)) { got = YES; x2 = !strcmp(props[p], "_Tint"); }
            BOOL neutral = got && fabsf(c.r - c.g) < 0.06f && fabsf(c.g - c.b) < 0.06f;
            if (got) tint = @[@(c.r), @(c.g), @(c.b)];
            if (got && !neutral) { float k = x2 ? 2.f : 1.f; fog[0] = MIN(c.r * k, 1.f); fog[1] = MIN(c.g * k, 1.f); fog[2] = MIN(c.b * k, 1.f); }
            else NameColor(name, fog);
            [found addObject:@{ @"m": key, @"n": name, @"s": shn, @"t": tint ?: @[], @"f": @[@(fog[0]), @(fog[1]), @(fog[2])] }];
        }
    }
    [found sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) { return [a[@"n"] compare:b[@"n"]]; }];
    gSkies = found; return (int)found.count;
}
static NSString *ApplySky(int i) {
    if (i < 0 || i >= (int)gSkies.count) return @"No such skybox";
    SkySave(); void *cam = MainCam(); if (!cam) return @"No camera yet - load into a map first";
    NSDictionary *e = gSkies[i]; void *mat = (void *)[e[@"m"] unsignedLongLongValue];
    if (!SkyPut(mat)) return @"RenderSettings.set_skybox not found";
    ClearSet(cam, 1);                                        // 1 = Skybox
    NSArray *f = e[@"f"]; Col fc = { [f[0] floatValue], [f[1] floatValue], [f[2] floatValue], 1 };
    FogSet(fc); gSkyIdx = i;
    return [NSString stringWithFormat:@"Sky %d/%d: %@  (fog %.2f %.2f %.2f)", i + 1, (int)gSkies.count, e[@"n"], fc.r, fc.g, fc.b];
}
static NSString *SkyDefault(void) {
    if (!gSkySaved) return @"Nothing to restore yet";
    void *cam = MainCam(); if (cam) { ClearSet(cam, gOrigClear); BgSet(cam, gOrigBg); }
    SkyPut(gOrigSky); FogSet(gOrigFog); gSkyIdx = -1;
    return @"Default skybox, background and fog restored";
}
static NSString *SkyList(void) {
    NSMutableString *s = [NSMutableString string];
    for (int i = 0; i < (int)gSkies.count; i++) {
        NSDictionary *e = gSkies[i]; NSArray *t = e[@"t"], *f = e[@"f"];
        [s appendFormat:@"%d. %@ | shader %@ | tint %@ | fog %.2f %.2f %.2f\n", i + 1, e[@"n"], e[@"s"],
            t.count ? [NSString stringWithFormat:@"%.2f %.2f %.2f", [t[0] floatValue], [t[1] floatValue], [t[2] floatValue]] : @"-", [f[0] floatValue], [f[1] floatValue], [f[2] floatValue]];
    }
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
    // title bar
    _title = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 444, 24)]; _title.backgroundColor = RGB(0x2B4A8B); [self addSubview:_title];
    _ttl = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, 200, 24)]; _ttl.text = @"ObjEditor"; _ttl.textColor = UIColor.whiteColor;
    _ttl.font = [UIFont boldSystemFontOfSize:11]; [_title addSubview:_ttl];
    UIButton *x = [UIButton buttonWithType:UIButtonTypeSystem]; x.frame = CGRectMake(414, 0, 30, 24);
    [x setTitle:@"\u00D7" forState:UIControlStateNormal]; [x setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [x addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside]; [_title addSubview:x];
    // sidebar (icons indexed by page id; kOrder sets the vertical order)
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
    // ---- Page 1: Collider sliders (picked collider) ----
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
    _oldTf = [self field:@"old name (as shown in lobby)" pg:4 c:0 r:2 span:2 tag:13];
    [self btn:@"Static strings" pg:4 c:2 r:2 span:2 act:^{ [me copyStatics]; }];
    // ---- Pages 5 (Head) and 6 (Body): typed values, sliders, Apply / Reset / Auto ----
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
    // ---- Page 7: Sky (the game's own skybox materials, fog follows the skybox color) ----
    _skySl = [self slider:@"Sky #" pg:7 r:0 min:1 max:38 val:1 act:^(float v) { [me skyGo:(int)lroundf(v) - 1]; }];
    [self btn:@"< Prev" pg:7 c:0 r:1 span:1 act:^{ [me skyStep:-1]; }];
    [self btn:@"Next >" pg:7 c:1 r:1 span:1 act:^{ [me skyStep:1]; }];
    [self btn:@"Scan" pg:7 c:2 r:1 span:1 act:^{ [me skyScan]; }];
    [self btn:@"Default" pg:7 c:3 r:1 span:1 act:^{ [me setInfo:SkyDefault()]; }];
    [self btn:@"Copy sky list" pg:7 c:0 r:2 span:2 act:^{ [me skyCopy]; }];
    // ---- Page 8: General (keyName on top; speed and jump sliders are log-scale multipliers, 0.1x - 100x) ----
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
    [self btn:@"Copy field dump" pg:4 c:0 r:3 span:2 act:^{ [me copyDump]; }];
    [self btn:@"Lobby strings" pg:4 c:2 r:3 span:2 act:^{ [me copyLobby]; }];
    // ---- Page 9: Cheats ----
    [_mSl addObject:[self slider:@"Jet x" pg:9 r:0 min:0 max:1 val:M2S(1) act:^(float s) { [me setMod:2 value:S2M(s)]; }]];
    [_mTf addObject:[self field:@"jet x" pg:9 c:0 r:1 span:1 tag:14]];
    [self btn:@"Apply" pg:9 c:1 r:1 span:1 act:^{ [me applyMod:2]; }];
    [self btn:@"Reset jet" pg:9 c:2 r:1 span:2 act:^{ [me resetMod:2]; }];
    _jetB = [self btn:@"Inf jetpack: off" pg:9 c:0 r:2 span:2 act:^{ [me toggleJet]; }];
    _unlockB = [self btn:@"Unlock all: off" pg:9 c:2 r:2 span:2 act:^{ [me toggleUnlock]; }];
    _cashB = [self btn:@"Inf currency: off" pg:9 c:0 r:3 span:2 act:^{ [me toggleCash]; }];
    [self btn:@"Cheat fields" pg:9 c:2 r:3 span:2 act:^{ [me copyCheats]; }];
    [self btn:@"Class dump" pg:9 c:0 r:4 span:4 act:^{ [me copyClasses]; }];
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
    else if (pg == 4) _info.text = @"Settings. Snap A, fire a few shots, Diff = finds where ammo lives. Old name = the name the lobby shows now (used by Set name).";
    else if (pg == 5 || pg == 6) { [self syncGroup:pg - 5]; _info.text = [NSString stringWithFormat:@"%@ hitbox: type X/Y/Z then Done, or use the sliders. Reset = default size. Auto keeps newly spawned mobs in sync.", pg == 5 ? @"Head" : @"Body"]; }
    else if (pg == 7) _info.text = gSkies.count ? [NSString stringWithFormat:@"%d skyboxes scanned. Slider / Prev / Next apply one (fog follows its color). Default restores the game's sky.", (int)gSkies.count] : @"Tap Scan to find the game's own skybox materials (needs a loaded map).";
    else if (pg == 8) _info.text = @"General: Force keyName (top) works in the lobby and in missions. Speed/jump are multipliers (0.1x-100x): slider, or type a value + Apply.";
    else if (pg == 9) _info.text = @"Cheats: jetpack speed (x) + infinite fuel, unlock all, infinite currency (name-based, best effort - see Cheat fields).";
    else [self refresh];
}
// ---- general mods (multipliers of the original values) ----
- (void)syncMod:(int)m {
    ((UISlider *)_mSl[m]).value = M2S(gMod[m].val);
    ((UITextField *)_mTf[m]).text = [NSString stringWithFormat:@"%.3g", gMod[m].val];
}
- (void)setMod:(int)m value:(float)v {
    FMod *f = &gMod[m]; NSString *nm = m == 0 ? @"Speed" : m == 1 ? @"Jump" : @"Jetpack";
    if (!f->on) {
        float cur[3] = {0, 0, 0};
        if (!FRead(f, cur)) { _info.text = [NSString stringWithFormat:@"%@: no player / field not found yet - start a mission (Class dump shows the fields). %@", nm, gILErr ?: @""]; return; }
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
    _info.text = !gGod ? @"God mode OFF" : have ? @"God mode ON (immortal flag + health/armor kept full)." : @"God mode ON, but the player/immortal field wasn't found yet - start a mission (Class dump shows the fields).";
}
- (void)toggleAmmo {
    gAmmo = !gAmmo; [_ammoB setTitle:(gAmmo ? @"Infinite ammo: on" : @"Infinite ammo: off") forState:UIControlStateNormal];
    if (gAmmo) AmmoTick();
    _info.text = gAmmo ? @"Infinite ammo ON (every weapon filled 50x/second). If it still drains, use Settings > Snap A / Diff." : @"Infinite ammo OFF";
}
- (void)toggleJet {
    gJet = !gJet; [_jetB setTitle:(gJet ? @"Inf jetpack: on" : @"Inf jetpack: off") forState:UIControlStateNormal];
    _info.text = gJet ? @"Infinite jetpack ON (stamina + fuel-like fields of the Jetpack object kept full). Start a mission if nothing happens." : @"Infinite jetpack OFF";
}
- (void)toggleCash {
    gCash = !gCash; [_cashB setTitle:(gCash ? @"Inf currency: on" : @"Inf currency: off") forState:UIControlStateNormal];
    if (!gCash) { _info.text = @"Infinite currency OFF"; return; }
    int n = CheatScan(YES, NO, nil);
    _info.text = n ? [NSString stringWithFormat:@"Infinite currency ON - set %d field(s) to 999,999,999 (re-applied every 2 s). Wrong/no effect? tap Cheat fields.", n] : [NSString stringWithFormat:@"Infinite currency ON, but no matching field found yet. %@", gLiveErr ?: @"Tap Cheat fields and send me the list."];
}
- (void)toggleUnlock {
    gUnlock = !gUnlock; [_unlockB setTitle:(gUnlock ? @"Unlock all: on" : @"Unlock all: off") forState:UIControlStateNormal];
    if (!gUnlock) { _info.text = @"Unlock all OFF"; return; }
    int n = CheatScan(NO, YES, nil);
    _info.text = n ? [NSString stringWithFormat:@"Unlock all ON - set %d flag(s) (re-applied every 2 s). Open the shop/arsenal screen so its items are live.", n] : [NSString stringWithFormat:@"Unlock all ON, but no matching flag found yet (open the shop/arsenal first). %@", gLiveErr ?: @""];
}
- (void)copyCheats {
    NSMutableString *d = [NSMutableString string]; CheatScan(NO, NO, d);
    if (!d.length) { _info.text = [NSString stringWithFormat:@"Nothing matched. %@", gLiveErr ?: @"Open the shop/arsenal first."]; return; }
    UIPasteboard.generalPasteboard.string = d;
    _info.text = @"Copied the matching currency/unlock fields to the clipboard - paste them into the chat";
}
- (void)copyClasses {
    NSString *d = ClassDump();
    if (!d) { _info.text = [NSString stringWithFormat:@"Class dump unavailable: %@", gILErr ?: @"il2cpp reflection missing"]; return; }
    UIPasteboard.generalPasteboard.string = d;
    _info.text = @"Copied the field list of the player/weapon classes to the clipboard - paste it into the chat";
}
- (void)nameApply {
    NSString *n = [_nameTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]; [self endEditing:YES];
    if (!n.length) { _info.text = @"Type a name first"; return; }
    if (n.length > 60) n = [n substringToIndex:60];
    NSMutableSet *olds = [NSMutableSet set];
    NSString *od = [_oldTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    if (od.length) [olds addObject:od];
    NSString *k0 = [NSUserDefaults.standardUserDefaults stringForKey:@"keyName"];
    if (k0.length) [olds addObject:k0];
    if (gName.length) [olds addObject:gName];
    void *pp = Player(); void *pn = (pp && GF.nick >= 0) ? PtrAt(pp, GF.nick) : NULL;
    if (pn) { int no = ObjOff(pn, "nickname"); if (no < 0 && gLegacy) no = 224; void *oo = NULL;
        if (no >= 0 && SafeRead((char *)pn + no, &oo, 8)) { NSString *c = ReadMStr(oo); if (c.length) [olds addObject:c]; } }
    [olds removeObject:n];
    WriteKeyName(n);
    gName = n;
    NSString *err = SetNick(n);
    int objs = 0; int hits = LobbyRename(olds, n, &objs);
    if (hits < 0) _info.text = [NSString stringWithFormat:@"keyName saved. Lobby scan failed: %@", gLiveErr ?: @"unknown"];
    else if (hits > 0) _info.text = [NSString stringWithFormat:@"Name '%@' saved to keyName; changed %d field(s) in %d object(s).", n, hits, objs];
    else if (!err) _info.text = [NSString stringWithFormat:@"Name '%@' saved to keyName and applied to the in-game label.", n];
    else _info.text = @"keyName saved, but no script held the old name. Type the shown name in Settings > old name, or send me Lobby strings.";
}
- (void)copyDump {
    int total = 0; NSString *d = Dump(&total);
    if (!d) { _info.text = @"No player yet - start a mission first"; return; }
    UIPasteboard.generalPasteboard.string = d;
    _info.text = [NSString stringWithFormat:@"Copied %d fields to the clipboard - paste them into the chat", total];
}
- (void)copyLobby {
    NSString *d = LobbyDump();
    if (!d) { _info.text = [NSString stringWithFormat:@"Lobby strings failed: %@", gLiveErr ?: @"unknown"]; return; }
    UIPasteboard.generalPasteboard.string = d;
    _info.text = @"Copied the string fields of all live scripts to the clipboard - paste them into the chat";
}
- (void)copyStatics {
    NSString *d = StaticDump();
    if (!d) { _info.text = [NSString stringWithFormat:@"Static strings unavailable: %@", gILErr ?: @"il2cpp class listing API missing"]; return; }
    UIPasteboard.generalPasteboard.string = d;
    _info.text = @"Copied the game's static string fields to the clipboard - paste them into the chat";
}
- (void)snapA {
    gSnapA = SnapTake();
    _info.text = gSnapA.count ? [NSString stringWithFormat:@"Snapshot A taken (%d regions). Fire some shots, then tap Diff.", (int)gSnapA.count] : @"No player yet - start a mission first";
}
- (void)diffA {
    if (!gSnapA.count) { _info.text = @"Take Snap A first"; return; }
    UIPasteboard.generalPasteboard.string = SnapDiff(gSnapA);
    _info.text = @"Diff copied to the clipboard - paste it into the chat";
}
// ---- sky ----
- (void)skyScan {
    int n = ScanSkies();
    if (n < 0) { _info.text = [NSString stringWithFormat:@"Sky scan failed: %@", gLiveErr ?: @"unknown"]; return; }
    _skySl.maximumValue = MAX(n, 2); if (_skySl.value > n) _skySl.value = 1;
    _info.text = n ? [NSString stringWithFormat:@"Found %d skybox material(s). Use the slider / Prev / Next.", n] : @"No skybox materials found (load into a map first, then Scan again).";
}
- (void)skyGo:(int)i { if (!gSkies.count) { [self skyScan]; if (!gSkies.count) return; } _info.text = ApplySky(MIN(MAX(i, 0), (int)gSkies.count - 1)); }
- (void)skyStep:(int)d {
    if (!gSkies.count) { [self skyScan]; if (!gSkies.count) return; }
    int n = (int)gSkies.count, i = gSkyIdx < 0 ? (d > 0 ? 0 : n - 1) : (gSkyIdx + d + n) % n;
    _info.text = ApplySky(i); _skySl.value = i + 1;
}
- (void)skyCopy {
    if (!gSkies.count) { [self skyScan]; }
    UIPasteboard.generalPasteboard.string = SkyList();
    _info.text = @"Copied the skybox list (name, shader, tint, fog color) to the clipboard";
}
// ---- teleports (offline testing; the game may snap you back) ----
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
- (void)tap { OEPanel *p = [OEPanel shared]; if (p.superview) [p removeFromSuperview]; else [self.superview addSubview:p]; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint t = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + t.x, self.center.y + t.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
@end

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 8 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        BOOL found = NO;
        for (uint32_t i = 0; i < _dyld_image_count(); i++) {
            const char *p = _dyld_get_image_name(i);
            if (p && strstr(p, ".app/standard")) { gSlide = _dyld_get_image_vmaddr_slide(i); found = YES; break; }
        }
        if (!found) return;
        // 6.5.x keeps the known-good hardcoded addresses; every other version (e.g. 4.4.1) resolves everything by name.
        NSString *ver = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
        gLegacy = [ver hasPrefix:@"6."];
        NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:@"oe_name"];
        if (saved.length) gName = saved;
        UIWindow *w = UIApplication.sharedApplication.windows.firstObject;
        OEToggle *b = [[OEToggle alloc] initWithFrame:CGRectMake(10, 10, 48, 48)];
        b.backgroundColor = [UIColor colorWithWhite:0 alpha:0.6]; b.layer.cornerRadius = 24;
        [w addSubview:b];
        [NSTimer scheduledTimerWithTimeInterval:1.5 repeats:YES block:^(NSTimer *t) {
            if (gAuto) { int c[2]; ApplyBoxes(c); }
        }];
        [NSTimer scheduledTimerWithTimeInterval:0.1 repeats:YES block:^(NSTimer *t) { Enforce(); }];
        [NSTimer scheduledTimerWithTimeInterval:0.02 repeats:YES block:^(NSTimer *t) { if (gAmmo) AmmoTick(); if (gJet) JetTick(); }];
    });
}
