// KickMenu.xm - standalone Theos tweak (builds to KickMenu.dylib).
// iOS/il2cpp port of the Unity OnGUI kick menu: a small toggle button top-left; when open it lists every other
// player in the Photon room with a "Kick: <name>" button that calls PhotonNetwork.CloseConnection(player).
// Photon only honours CloseConnection from the Master Client.
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <string.h>

typedef void *(*fn_domain_get)(void);
typedef void *(*fn_thread_attach)(void *);
typedef void **(*fn_domain_get_assemblies)(void *, size_t *);
typedef void *(*fn_assembly_get_image)(void *);
typedef void *(*fn_class_from_name)(void *, const char *, const char *);
typedef void *(*fn_class_get_method)(void *, const char *, int);
typedef void *(*fn_runtime_invoke)(void *, void *, void **, void **);
typedef void *(*fn_object_unbox)(void *);

static fn_domain_get pDomain; static fn_thread_attach pAttach; static fn_domain_get_assemblies pAsms;
static fn_assembly_get_image pImg; static fn_class_from_name pClsName; static fn_class_get_method pMeth;
static fn_runtime_invoke pInvoke; static fn_object_unbox pUnbox;

static void *kPN, *kPP;                                   // PhotonNetwork, PhotonPlayer classes
static void *mInRoom, *mOthers, *mClose, *mName, *mID;    // methods
static NSString *gWhy = @"starting...";

static BOOL KMLoadAPI(void) {
    #define KM(v, n) *(void **)&v = dlsym(RTLD_DEFAULT, "il2cpp_" n); if (!v) return NO;
    KM(pDomain, "domain_get") KM(pAttach, "thread_attach") KM(pAsms, "domain_get_assemblies") KM(pImg, "assembly_get_image")
    KM(pClsName, "class_from_name") KM(pMeth, "class_get_method_from_name") KM(pInvoke, "runtime_invoke") KM(pUnbox, "object_unbox")
    #undef KM
    return YES;
}

static void *KMFindClass(const char *name) {
    size_t n = 0; void **asm_ = pAsms(pDomain(), &n);
    for (size_t i = 0; i < n; i++) { void *img = pImg(asm_[i]); void *c = img ? pClsName(img, "", name) : NULL; if (c) return c; }
    return NULL;
}

static BOOL KMResolve(void) {
    if (mClose) return YES;
    if (!KMLoadAPI()) { gWhy = @"il2cpp API not found"; return NO; }
    pAttach(pDomain());
    kPN = KMFindClass("PhotonNetwork"); kPP = KMFindClass("PhotonPlayer");
    if (!kPN || !kPP) { gWhy = @"PhotonNetwork/PhotonPlayer not found (names scrambled in this build?)"; return NO; }
    mInRoom = pMeth(kPN, "get_inRoom", 0); mOthers = pMeth(kPN, "get_otherPlayers", 0); mClose = pMeth(kPN, "CloseConnection", 1);
    mName = pMeth(kPP, "get_name", 0); mID = pMeth(kPP, "get_ID", 0);
    if (!mInRoom || !mOthers || !mClose || !mName || !mID) { mClose = NULL; gWhy = @"a Photon method was not found"; return NO; }
    gWhy = nil; return YES;
}

static NSString *KMString(void *s) {                       // Il2CppString: length at +0x10, UTF-16 chars at +0x14
    if (!s) return nil; int len = *(int *)((char *)s + 0x10); if (len <= 0 || len > 64) return nil;
    return [NSString stringWithCharacters:(const unichar *)((char *)s + 0x14) length:len];
}

static BOOL KMInRoom(void) {
    void *exc = NULL; void *r = pInvoke(mInRoom, NULL, NULL, &exc); return (!exc && r && *(char *)pUnbox(r) != 0);
}

// Returns an array of @{@"p": NSValue(pointer), @"label": NSString}
static NSArray *KMPlayers(void) {
    NSMutableArray *out = [NSMutableArray array]; void *exc = NULL;
    void *arr = pInvoke(mOthers, NULL, NULL, &exc); if (exc || !arr) return out;
    uint64_t cnt = *(uint64_t *)((char *)arr + 0x18); if (cnt > 64) cnt = 64;
    void **el = (void **)((char *)arr + 0x20);
    for (uint64_t i = 0; i < cnt; i++) {
        void *p = el[i]; if (!p) continue; exc = NULL;
        NSString *nm = KMString(pInvoke(mName, p, NULL, &exc));
        void *idb = pInvoke(mID, p, NULL, &exc);
        int pid = (!exc && idb) ? *(int *)pUnbox(idb) : 0;
        [out addObject:@{ @"p": [NSValue valueWithPointer:p], @"label": [@"Kick: " stringByAppendingString:nm.length ? nm : [NSString stringWithFormat:@"Player %d", pid]] }];
    }
    return out;
}

@interface KickMenuUI : NSObject
@property (nonatomic, strong) UIButton *toggle;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSValue *> *targets;
@property (nonatomic) BOOL open;
+ (instancetype)shared;
- (void)start;
@end

@implementation KickMenuUI
+ (instancetype)shared { static KickMenuUI *s; static dispatch_once_t o; dispatch_once(&o, ^{ s = [KickMenuUI new]; s.targets = [NSMutableDictionary dictionary]; }); return s; }

- (UIWindow *)keyWindow {
    for (UIScene *sc in UIApplication.sharedApplication.connectedScenes)
        if ([sc isKindOfClass:UIWindowScene.class] && sc.activationState == UISceneActivationStateForegroundActive)
            for (UIWindow *w in ((UIWindowScene *)sc).windows) if (w.isKeyWindow) return w;
    return nil;
}

- (void)start {
    UIWindow *w = [self keyWindow];
    if (!w) { __weak typeof(self) ws = self; dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [ws start]; }); return; }
    self.toggle = [UIButton buttonWithType:UIButtonTypeSystem];
    self.toggle.frame = CGRectMake(20, 60, 160, 50);
    self.toggle.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7];
    self.toggle.layer.cornerRadius = 10; self.toggle.tintColor = UIColor.whiteColor;
    [self.toggle addTarget:self action:@selector(flip) forControlEvents:UIControlEventTouchUpInside];
    self.panel = [[UIView alloc] initWithFrame:CGRectMake(20, 120, 260, 0)];
    [w addSubview:self.panel]; [w addSubview:self.toggle];
    [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick) userInfo:nil repeats:YES];
    [self tick];
}

- (void)flip { self.open = !self.open; [self tick]; }

- (void)tick {
    BOOL ready = KMResolve(); BOOL inRoom = ready && KMInRoom();
    self.toggle.hidden = !inRoom && ready;                       // like the original: nothing unless in a room (status shown if API failed)
    [self.toggle setTitle:(!ready ? @"Kick Menu (!)" : self.open ? @"Kick Menu [X]" : @"Kick Menu") forState:UIControlStateNormal];
    for (UIView *v in self.panel.subviews.copy) [v removeFromSuperview];
    [self.targets removeAllObjects];
    CGFloat y = 0;
    if (self.open && !ready) {
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 260, 70)]; l.numberOfLines = 0; l.text = gWhy; l.textColor = UIColor.whiteColor;
        l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7]; l.font = [UIFont systemFontOfSize:12]; [self.panel addSubview:l]; y = 70;
    } else if (self.open && inRoom) {
        int i = 0;
        for (NSDictionary *d in KMPlayers()) {
            UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem]; b.frame = CGRectMake(0, y, 240, 50);
            b.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7]; b.layer.cornerRadius = 10; b.tintColor = UIColor.whiteColor;
            [b setTitle:d[@"label"] forState:UIControlStateNormal]; b.tag = ++i; self.targets[@(i)] = d[@"p"];
            [b addTarget:self action:@selector(kick:) forControlEvents:UIControlEventTouchUpInside];
            [self.panel addSubview:b]; y += 55;
        }
    }
    CGRect f = self.panel.frame; f.size.height = y; self.panel.frame = f;
}

- (void)kick:(UIButton *)b {
    NSValue *v = self.targets[@(b.tag)]; if (!v || !KMResolve()) return;
    void *p = v.pointerValue; void *args[1] = { p }; void *exc = NULL;
    pInvoke(mClose, NULL, args, &exc);
    [self tick];
}
@end

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [[KickMenuUI shared] start]; });
}
