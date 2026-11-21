// ObjEditor - in-game object picker/mover/scaler for Unity 5.3 IL2CPP (offline testing only)
// Calls Unity icalls directly by address (extracted from the 6.5.6 arm64 binary).
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <mach-o/dyld.h>

typedef struct { float x, y, z; } V3;
typedef struct { V3 origin, dir; } Ray;
typedef struct { V3 point, normal; int faceID; float distance; float uv[2]; void *collider; } RaycastHit; // 5.3 layout: check

// Addresses extracted from the arm64 slice of Block City Wars 6.5.6 (standard), vmaddr incl. 0x100000000 base.
// Valid ONLY for this exact binary. Runtime address = vmaddr + ASLR slide.
static intptr_t gSlide;
static void *IcallAddr(const char *n) {
    static const struct { const char *n; uintptr_t a; } T[] = {
        {"UnityEngine.Camera::get_main",                           0x101828ccc},
        {"UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay",     0x101828c74},
        {"UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast",    0x101663e2c},
        {"UnityEngine.Transform::INTERNAL_get_position",           0x10182c0e4},
        {"UnityEngine.Transform::INTERNAL_set_position",           0x10182c12c},
        {"UnityEngine.Transform::INTERNAL_get_localScale",         0x10182c33c},
        {"UnityEngine.Transform::INTERNAL_set_localScale",         0x10182c37c},
        {"UnityEngine.Component::get_transform",                   0x10182abc0},
        {"UnityEngine.Screen::get_width",                          0x10181f02c},
        {"UnityEngine.Screen::get_height",                         0x10181f048},
    };
    for (size_t i = 0; i < sizeof T / sizeof T[0]; i++) if (!strcmp(T[i].n, n)) return (void *)(T[i].a + gSlide);
    return NULL;
}
#define ICALL(var, name) static void *var; if (!var) var = IcallAddr(name)

static void *MainCam(void)      { ICALL(f, "UnityEngine.Camera::get_main"); return f ? ((void *(*)(void))f)() : NULL; }
static int ScreenW(void)        { ICALL(f, "UnityEngine.Screen::get_width");  return f ? ((int (*)(void))f)() : 0; }
static int ScreenH(void)        { ICALL(f, "UnityEngine.Screen::get_height"); return f ? ((int (*)(void))f)() : 0; }
static void *GetTransform(void *comp) { ICALL(f, "UnityEngine.Component::get_transform"); return f ? ((void *(*)(void *))f)(comp) : NULL; }

static BOOL Pick(CGPoint p, void **outTransform) {
    void *cam = MainCam(); if (!cam) return NO;
    ICALL(s2r, "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay");
    ICALL(rc,  "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast");
    if (!s2r || !rc) return NO;
    float sx = (float)ScreenW() / UIScreen.mainScreen.bounds.size.width;
    float sy = (float)ScreenH() / UIScreen.mainScreen.bounds.size.height;
    V3 sp = { p.x * sx, ScreenH() - p.y * sy, 0 };
    Ray ray; RaycastHit hit; memset(&hit, 0, sizeof hit);
    ((void (*)(void *, V3 *, Ray *))s2r)(cam, &sp, &ray);
    BOOL ok = ((BOOL (*)(V3 *, V3 *, RaycastHit *, float, int, int))rc)(&ray.origin, &ray.dir, &hit, 1000.f, -5, 0);
    if (!ok || !hit.collider) return NO;
    *outTransform = GetTransform(hit.collider);
    return *outTransform != NULL;
}

static V3 GetPos(void *t)   { ICALL(f, "UnityEngine.Transform::INTERNAL_get_position"); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
static void SetPos(void *t, V3 v)   { ICALL(f, "UnityEngine.Transform::INTERNAL_set_position"); if (f) ((void (*)(void *, V3 *))f)(t, &v); }
static V3 GetScale(void *t) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_localScale"); V3 v = {1,1,1}; if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
static void SetScale(void *t, V3 v) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_localScale"); if (f) ((void (*)(void *, V3 *))f)(t, &v); }

// ---------------- UI ----------------
@interface OEPickLayer : UIView @end
@interface OEPanel : UIView
@property (nonatomic) void *sel;
@property (nonatomic) float step;
@property (nonatomic, strong) UILabel *info;
@property (nonatomic, strong) OEPickLayer *pick;
+ (instancetype)shared;
- (void)refresh;
@end

@implementation OEPickLayer
- (void)touchesEnded:(NSSet *)t withEvent:(UIEvent *)e {
    OEPanel *p = [OEPanel shared]; void *tr = NULL;
    if (Pick([t.anyObject locationInView:self], &tr)) { p.sel = tr; [p refresh]; }
    [self removeFromSuperview];
}
@end

@implementation OEPanel
+ (instancetype)shared {
    static OEPanel *m; static dispatch_once_t o;
    dispatch_once(&o, ^{ m = [[OEPanel alloc] initWithFrame:CGRectMake(10, 60, 250, 240)]; });
    return m;
}
- (instancetype)initWithFrame:(CGRect)f {
    if ((self = [super initWithFrame:f])) {
        self.step = 0.5f;
        self.backgroundColor = [UIColor colorWithWhite:0.08 alpha:0.9];
        self.layer.cornerRadius = 12;
        self.info = [[UILabel alloc] initWithFrame:CGRectMake(8, 4, 234, 40)];
        self.info.numberOfLines = 2; self.info.font = [UIFont systemFontOfSize:11];
        self.info.textColor = UIColor.whiteColor; self.info.text = @"Tap Select, then tap an object";
        [self addSubview:self.info];
        [self btn:@"Select" x:8 y:48 w:234 sel:@selector(startPick)];
        NSArray *ax = @[@"X", @"Y", @"Z"];
        for (int i = 0; i < 3; i++) {
            CGFloat y = 84 + i * 34;
            [self btn:[ax[i] stringByAppendingString:@"-"] x:8 y:y w:56 tag:i*2 sel:@selector(move:)];
            [self btn:[ax[i] stringByAppendingString:@"+"] x:68 y:y w:56 tag:i*2+1 sel:@selector(move:)];
        }
        [self btn:@"Size -" x:132 y:84 w:110 sel:@selector(shrink)];
        [self btn:@"Size +" x:132 y:118 w:110 sel:@selector(grow)];
        [self btn:@"Step x2" x:132 y:152 w:110 sel:@selector(stepUp)];
        [self btn:@"Step /2" x:8 y:190 w:116 sel:@selector(stepDown)];
        [self btn:@"Close" x:132 y:190 w:110 sel:@selector(closeMe)];
        [self addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    }
    return self;
}
- (UIButton *)btn:(NSString *)t x:(CGFloat)x y:(CGFloat)y w:(CGFloat)w sel:(SEL)s { return [self btn:t x:x y:y w:w tag:0 sel:s]; }
- (UIButton *)btn:(NSString *)t x:(CGFloat)x y:(CGFloat)y w:(CGFloat)w tag:(NSInteger)tag sel:(SEL)s {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(x, y, w, 30); b.tag = tag;
    b.backgroundColor = [UIColor colorWithWhite:0.25 alpha:1]; b.layer.cornerRadius = 6;
    [b setTitle:t forState:UIControlStateNormal];
    [b addTarget:self action:s forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:b]; return b;
}
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.superview];
    self.center = CGPointMake(self.center.x + p.x, self.center.y + p.y);
    [g setTranslation:CGPointZero inView:self.superview];
}
- (void)refresh {
    if (!self.sel) { self.info.text = @"Nothing selected"; return; }
    V3 p = GetPos(self.sel), s = GetScale(self.sel);
    self.info.text = [NSString stringWithFormat:@"pos %.1f %.1f %.1f\nscale %.2f %.2f %.2f  step %.2f", p.x,p.y,p.z,s.x,s.y,s.z,self.step];
}
- (void)startPick {
    OEPickLayer *l = [[OEPickLayer alloc] initWithFrame:self.superview.bounds];
    l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.01];
    [self.superview insertSubview:l belowSubview:self];
}
- (void)move:(UIButton *)b {
    if (!self.sel) return;
    V3 p = GetPos(self.sel); float d = (b.tag % 2) ? self.step : -self.step;
    switch (b.tag / 2) { case 0: p.x += d; break; case 1: p.y += d; break; default: p.z += d; }
    SetPos(self.sel, p); [self refresh];
}
- (void)grow   { [self scale:1.1f]; }
- (void)shrink { [self scale:0.9f]; }
- (void)scale:(float)k { if (!self.sel) return; V3 s = GetScale(self.sel); s.x*=k; s.y*=k; s.z*=k; SetScale(self.sel, s); [self refresh]; }
- (void)stepUp   { self.step *= 2; [self refresh]; }
- (void)stepDown { self.step /= 2; [self refresh]; }
- (void)closeMe { [self removeFromSuperview]; }
@end

@interface OEToggle : UIView @end
@implementation OEToggle
- (void)touchesEnded:(NSSet *)t withEvent:(UIEvent *)e {
    OEPanel *p = [OEPanel shared];
    if (p.superview) [p removeFromSuperview]; else [self.superview addSubview:p];
}
@end

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 8 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        // Under LiveContainer the game is a loaded image, not image 0: find it by name.
        BOOL found = NO;
        for (uint32_t i = 0; i < _dyld_image_count(); i++) {
            const char *p = _dyld_get_image_name(i);
            if (p && strstr(p, ".app/standard")) { gSlide = _dyld_get_image_vmaddr_slide(i); found = YES; break; }
        }
        if (!found) return;
        UIWindow *w = UIApplication.sharedApplication.windows.firstObject;
        OEToggle *b = [[OEToggle alloc] initWithFrame:CGRectMake(10, 10, 44, 44)];
        b.backgroundColor = [UIColor colorWithRed:0.1 green:0.5 blue:0.9 alpha:0.8]; b.layer.cornerRadius = 22;
        [w addSubview:b];
    });
}
