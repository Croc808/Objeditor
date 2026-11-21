// ObjEditor v7 - in-game editor for Unity 5.3 IL2CPP, BCW 6.5.6 and 4.4.1 (arm64). Offline single-player only.
// Open/close the menu by tapping the screen with THREE fingers at once.
#import <UIKit/UIKit.h>
#import <mach-o/dyld.h>
#import <mach/mach.h>

typedef struct { float x, y, z; } V3;
typedef struct { float x, y, z, w; } Q4;
typedef struct { float r, g, b, a; } Col;
typedef struct { V3 origin, dir; } Ray;
typedef struct { V3 point, normal; int faceID; float distance; float uv[2]; void *collider; } RaycastHit;

static intptr_t gSlide; static int gVer; // 656 = BCW 6.5.6 ("standard"), 441 = BCW 4.4.1 ("qwe.qwe.sdd")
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
static BOOL IsBox(void *c) { char n[16]; ClassName(c, n); return !strcmp(n, "BoxCollider"); }
static V3 BoxGet(void *c, const char *nm) { void *f = IcallAddr(nm); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(c, &v); return v; }
static void BoxSet(void *c, const char *nm, V3 v) { void *f = IcallAddr(nm); if (f) ((void (*)(void *, V3 *))f)(c, &v); }
static NSString *NameOf(void *go) {
    ICALL(f, "UnityEngine.Object::get_name"); if (!f || !go) return @"?";
    void *s = ((void *(*)(void *))f)(go); int len = 0; unichar b[41];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len <= 0 || len > 40 || !SafeRead((char *)s + 0x14, b, len * 2)) return @"?";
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

// ---- Sky presets: sky background + fog color together, with a reset to the originals ----
static const struct { const char *n; Col c; } kSky[8] = {
    {"Day", {0.45f, 0.70f, 1.00f, 1}}, {"Sunset", {1.00f, 0.55f, 0.30f, 1}}, {"Night", {0.03f, 0.04f, 0.12f, 1}}, {"Overcast", {0.60f, 0.65f, 0.70f, 1}},
    {"Dawn", {0.95f, 0.60f, 0.70f, 1}}, {"Toxic", {0.40f, 0.80f, 0.30f, 1}}, {"Void", {0.0f, 0.0f, 0.0f, 1}}, {"Snow", {0.90f, 0.93f, 0.97f, 1}},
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

// ---------------- UI (layout/design copied from the reference menu) ----------------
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

// slider row: [reset square][slider with dark pill][typed number box]
@interface OESldRow : UIView <UITextFieldDelegate>
@property (nonatomic, strong) UISlider *s; @property (nonatomic, strong) UITextField *tf; @property (nonatomic, strong) OEBtn *rs;
@property (nonatomic) float def, tmax; @property (nonatomic, copy) void (^act)(float);
- (void)setV:(float)v fire:(BOOL)f;
@end
@implementation OESldRow
- (instancetype)initWithFrame:(CGRect)f min:(float)mn max:(float)mx def:(float)d tmax:(float)tm act:(void (^)(float))a {
    if (!(self = [super initWithFrame:f])) return nil;
    self.def = d; self.tmax = tm; self.act = a; self.layer.cornerRadius = 8;
    CGFloat w = f.size.width, h = f.size.height;
    self.rs = [OEBtn buttonWithType:UIButtonTypeCustom]; self.rs.frame = CGRectMake(4, 4, h - 8, h - 8); self.rs.layer.cornerRadius = 6;
    [self.rs setTitle:@"\u21BA" forState:UIControlStateNormal]; self.rs.titleLabel.font = [UIFont systemFontOfSize:12];
    __unsafe_unretained OESldRow *me = self; self.rs.act = ^{ [me setV:me.def fire:YES]; };
    [self.rs addTarget:self.rs action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    self.s = [[UISlider alloc] initWithFrame:CGRectMake(h + 2, 0, w - h - 66, h)];
    self.s.minimumValue = mn; self.s.maximumValue = mx;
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
- (void)moved { self.tf.text = [NSString stringWithFormat:@"%.3g", self.s.value]; if (self.act) self.act(self.s.value); }
- (void)setV:(float)v fire:(BOOL)f { self.s.value = v; self.tf.text = [NSString stringWithFormat:@"%.3g", v]; if (f && self.act) self.act(v); }
- (BOOL)textFieldShouldReturn:(UITextField *)t {
    float v = [t.text floatValue]; v = MIN(MAX(v, self.s.minimumValue), self.tmax);
    [t resignFirstResponder]; [self setV:v fire:YES]; return YES;
}
@end

@interface OEPickLayer : UIView @end
@interface OEPanel : UIView <UIScrollViewDelegate> {
    void *_sel; float _step; int _page; CGFloat _cy[5], _cw;
    NSMutableArray *_scrolls, *_tracks, *_thumbs, *_tabs, *_boxes, *_texts, *_checks, *_sliders, *_stepBtns, *_colRows, *_hRows, *_skyChecks;
    UIView *_side, *_title; UILabel *_ttl, *_hud; CADisplayLink *_dl; int _frames; CFTimeInterval _last;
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
    _stepBtns = [NSMutableArray array]; _colRows = [NSMutableArray array]; _hRows = [NSMutableArray array]; _skyChecks = [NSMutableArray array];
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
    // sidebar with five icon tabs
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
    // ===== Page 0: General =====
    [self slider:@"Time Scale" pg:0 min:0.05f max:3.f def:1.f tmax:10.f act:^(float v) { ICALL(f, "UnityEngine.Time::set_timeScale"); if (f) ((void (*)(float))f)(v); }];
    [self slider:@"Fog Density" pg:0 min:0.f max:0.1f def:0.f tmax:1.f act:^(float v) { ICALL(f, "UnityEngine.RenderSettings::set_fogDensity"); if (f) ((void (*)(float))f)(v); }];
    [self slider:@"Ambient Light" pg:0 min:0.f max:2.f def:1.f tmax:4.f act:^(float v) {
        ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); Col c = {v, v, v, 1}; if (f) ((void (*)(Col *))f)(&c); }];
    [self check:@"FPS / position overlay" pg:0 on:NO act:^(BOOL on) { [me setHud:on]; }];
    [self check:@"Auto-sync hitboxes" pg:0 on:YES act:^(BOOL on) { gAuto = on; }];
    for (int i = 0; i < 3; i++)
        [self stepper:[@"Free camera " stringByAppendingString:ax[i]] pg:0 minus:^{ [me cam:i d:-1]; } plus:^{ [me cam:i d:1]; }];
    // ===== Page 1: Edit =====
    [self action:@"Select object (then tap it)" pg:1 act:^{ [me startPick]; }];
    [self slider:@"Move step" pg:1 min:0.05f max:20.f def:0.5f tmax:200.f act:^(float v) { me->_step = v; }];
    for (int i = 0; i < 3; i++)
        [self stepper:[@"Move " stringByAppendingString:ax[i]] pg:1 minus:^{ [me move:i d:-1]; } plus:^{ [me move:i d:1]; }];
    for (int i = 0; i < 3; i++)
        [self stepper:[@"Rotate " stringByAppendingString:ax[i]] pg:1 minus:^{ [me rot:i d:-1]; } plus:^{ [me rot:i d:1]; }];
    [self stepper:@"Size" pg:1 minus:^{ [me scale:0.9f]; } plus:^{ [me scale:1.1f]; }];
    [self action:@"Undo" pg:1 act:^{ [me undo]; }];
    [self action:@"Duplicate" pg:1 act:^{ [me dup]; }];
    [self action:@"Hide" pg:1 act:^{ [me hide]; }];
    [self action:@"Unhide" pg:1 act:^{ [me unhide]; }];
    [self action:@"Delete" pg:1 act:^{ [me del]; }];
    [self check:@"Collider enabled (off = walk through)" pg:1 on:YES act:^(BOOL on) {
        ICALL(f, "UnityEngine.Collider::set_enabled");
        if (f && gCollider) { gColOn = on; ((void (*)(void *, BOOL))f)(gCollider, on); } }];
    [self action:@"Load picked box collider values" pg:1 act:^{ [me loadCol]; }];
    NSArray *cn = @[@"Box Size X", @"Box Size Y", @"Box Size Z", @"Box Center X", @"Box Center Y", @"Box Center Z"];
    for (int i = 0; i < 6; i++) {
        OESldRow *r = [self slider:cn[i] pg:1 min:(i < 3 ? 0.05f : -10.f) max:(i < 3 ? 20.f : 10.f) def:(i < 3 ? 1.f : 0.f) tmax:(i < 3 ? 100.f : 100.f) act:^(float v) { [me colChanged]; }];
        [_colRows addObject:r];
    }
    // ===== Page 2: Hitbox =====
    for (int g = 0; g < 2; g++) {
        NSMutableArray *rows = [NSMutableArray array];
        for (int i = 0; i < 3; i++) {
            NSString *nm = [NSString stringWithFormat:@"%@ hitbox %@", g ? @"Body" : @"Head", ax[i]];
            OESldRow *r = [self slider:nm pg:2 min:0.1f max:55.f def:gDef[g][i] tmax:200.f act:^(float v) { gSz[g][i] = v; [me applyGroup:g]; }];
            [rows addObject:r];
        }
        [_hRows addObject:rows];
        [self action:(g ? @"Reset body hitbox" : @"Reset head hitbox") pg:2 act:^{ [me resetGroup:g]; }];
    }
    // ===== Page 3: World (sky + slots) =====
    for (int i = 0; i < 8; i++) {
        OEBtn *b = [self check:[NSString stringWithFormat:@"Sky: %s (fog matched)", kSky[i].n] pg:3 on:NO act:^(BOOL on) {
            if (on) { for (int j = 0; j < 8; j++) if (j != i) { OEBtn *o = me->_skyChecks[j]; o.selected = NO; [me styleCheck:o]; } [me sky:i]; }
            else [me skyReset]; }];
        [_skyChecks addObject:b];
    }
    [self action:@"Reset sky + fog" pg:3 act:^{
        for (OEBtn *o in me->_skyChecks) { o.selected = NO; [me styleCheck:o]; } [me skyReset]; }];
    for (int i = 0; i < 4; i++) [self action:[NSString stringWithFormat:@"Save slot %d (selected object)", i + 1] pg:3 act:^{ [me saveSlot:i]; }];
    for (int i = 0; i < 4; i++) [self action:[NSString stringWithFormat:@"Load slot %d (onto selected)", i + 1] pg:3 act:^{ [me loadSlot:i]; }];
    // ===== Page 4: Settings =====
    [self check:@"Theme" pg:4 on:NO act:^(BOOL on) { gDark = on; [me applyTheme]; }];
    [self action:@"Close menu" pg:4 act:^{ [me closeMenu]; }];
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
    l.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; l.userInteractionEnabled = NO;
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
- (OESldRow *)slider:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm act:(void (^)(float))a {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = t;
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv addSubview:l]; [_texts addObject:l];
    OESldRow *r = [[OESldRow alloc] initWithFrame:CGRectMake(0, y + 18, _cw, 30) min:mn max:mx def:d tmax:tm act:a];
    [sv addSubview:r]; [_sliders addObject:r];
    _cy[pg] = y + 54; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return r;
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
- (void)setInfo:(NSString *)s { _ttl.text = s; }
- (void)closeMenu { [self endEditing:YES]; [self removeFromSuperview]; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + p.x, self.center.y + p.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
// ---- sky ----
- (void)sky:(int)i {
    SkySave(); if (!gSkySaved) { [self setInfo:@"No camera yet - load into a map first"]; return; }
    SkySet(2, kSky[i].c, kSky[i].c); [self setInfo:[NSString stringWithFormat:@"Sky: %s (fog color matched; raise Fog Density to see it)", kSky[i].n]];
}
- (void)skyReset {
    if (!gSkySaved) { [self setInfo:@"Nothing to reset yet"]; return; }
    SkySet(gOrigClear, gOrigBg, gOrigFog); [self setInfo:@"Sky and fog restored to the originals"];
}
// ---- hitbox groups ----
- (void)applyGroup:(int)g {
    int c[2]; ApplyBoxes(c);
    [self setInfo:[NSString stringWithFormat:@"%@ hitbox %.3g x %.3g x %.3g applied to %d box(es)", g ? @"Body" : @"Head", gSz[g][0], gSz[g][1], gSz[g][2], c[g]]];
}
- (void)resetGroup:(int)g {
    for (int i = 0; i < 3; i++) { gSz[g][i] = gDef[g][i]; [(OESldRow *)_hRows[g][i] setV:gDef[g][i] fire:NO]; }
    [self applyGroup:g];
}
// ---- editing ----
- (void)selectTransform:(void *)t {
    _sel = t; V3 p = GetPos(t); char ct[16]; ClassName(gCollider, ct);
    [self setInfo:[NSString stringWithFormat:@"%@ [%s]  pos %.2f %.2f %.2f", NameOf(GOOf(t)), ct, p.x, p.y, p.z]];
}
- (void)startPick {
    [self setInfo:@"Tap the object (invisible barriers work too)"];
    OEPickLayer *l = [[OEPickLayer alloc] initWithFrame:self.superview.bounds];
    l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.01];
    [self.superview insertSubview:l belowSubview:self];
}
- (void)move:(int)i d:(float)d {
    if (!_sel) return; Push(_sel); V3 p = GetPos(_sel); float v = d * _step;
    if (i == 0) p.x += v; else if (i == 1) p.y += v; else p.z += v;
    SetPos(_sel, p); [self selectTransform:_sel];
}
- (void)scale:(float)k {
    if (!_sel) return; Push(_sel); V3 s = GetScale(_sel); s.x *= k; s.y *= k; s.z *= k; SetScale(_sel, s);
    [self setInfo:[NSString stringWithFormat:@"scale %.2f %.2f %.2f", s.x, s.y, s.z]];
}
- (void)rot:(int)i d:(float)d { if (!_sel) return; Push(_sel); SetRot(_sel, QMul(QAxis(i, d * 15.f), GetRot(_sel))); }
- (void)undo {
    if (!gUndo.count) return; Snap s; [gUndo.lastObject getBytes:&s length:sizeof s]; [gUndo removeLastObject];
    SetPos(s.t, s.p); SetScale(s.t, s.s); SetRot(s.t, s.r); [self selectTransform:s.t];
}
- (void)dup {
    if (!_sel) return; ICALL(f, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (!f) return;
    V3 p = GetPos(_sel); p.x += _step; Q4 q = GetRot(_sel);
    ((void *(*)(void *, V3 *, Q4 *))f)(GOOf(_sel), &p, &q);
    [self setInfo:@"Duplicate placed +X from the original. Select it to edit it."];
}
- (void)del {
    if (!_sel) return; ICALL(f, "UnityEngine.Object::Destroy"); if (!f) return;
    NSString *nm = NameOf(GOOf(_sel));
    ((void (*)(void *, float))f)(GOOf(_sel), 0.f); _sel = NULL; gCollider = NULL;
    [self setInfo:[NSString stringWithFormat:@"Deleted '%@' (comes back when the map reloads)", nm]];
}
- (void)hide {
    if (!_sel) return; ICALL(f, "UnityEngine.GameObject::SetActive"); if (!f) return;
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
    if (!gCollider) { [self setInfo:@"Select an object first"]; return; }
    if (!IsBox(gCollider)) { [self setInfo:[NSString stringWithFormat:@"Collider type '%s' - need a BoxCollider", n]]; return; }
    V3 sz = BoxGet(gCollider, "UnityEngine.BoxCollider::INTERNAL_get_size"), c = BoxGet(gCollider, "UnityEngine.BoxCollider::INTERNAL_get_center");
    float v[6] = { sz.x, sz.y, sz.z, c.x, c.y, c.z };
    for (int i = 0; i < 6; i++) [(OESldRow *)_colRows[i] setV:v[i] fire:NO];
    [self setInfo:@"BoxCollider loaded: use the Box sliders below"];
}
- (void)colChanged {
    if (!gCollider || !IsBox(gCollider)) { [self setInfo:@"Pick a BoxCollider first, then 'Load picked box collider values'"]; return; }
    float v[6]; for (int i = 0; i < 6; i++) v[i] = ((OESldRow *)_colRows[i]).s.value;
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
            if (strstr(p, ".app/standard")) { gVer = 656; gSlide = _dyld_get_image_vmaddr_slide(i); found = YES; break; }
            if (strstr(p, ".app/qwe.qwe.sdd")) { gVer = 441; gSlide = _dyld_get_image_vmaddr_slide(i); found = YES; break; }
        }
        if (!found) return;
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
    });
}
