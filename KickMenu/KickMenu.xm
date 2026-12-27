// KickMenu.xm - standalone Theos tweak (builds to KickMenu.dylib).
// iOS/il2cpp port of the Unity OnGUI kick menu: a small toggle button top-left; when open it lists every other
// player in the Photon room with a "Kick: <name>" button that calls PhotonNetwork.CloseConnection(player).
// Photon only honours CloseConnection from the Master Client.
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <string.h>

typedef void *(*fn_domain_get)(void);
typedef void *(*fn_domain_assembly_open)(void *, const char *);
typedef void *(*fn_assembly_get_image)(void *);
typedef void *(*fn_class_from_name)(void *, const char *, const char *);
typedef void *(*fn_class_get_methods)(void *, void **);
typedef const char *(*fn_method_get_name)(void *);
typedef unsigned (*fn_method_param_count)(void *);
typedef void *(*fn_runtime_invoke)(void *, void *, void **, void **);

// Only the il2cpp exports that the main ObjEditor tweak already proves exist in this game build.
static fn_domain_get pDomain; static fn_domain_assembly_open pAsmOpen; static fn_assembly_get_image pImg;
static fn_class_from_name pClsName; static fn_class_get_methods pMethods; static fn_method_get_name pMName;
static fn_method_param_count pMParams; static fn_runtime_invoke pInvoke;

static void *kPN, *kPP;                                   // PhotonNetwork, PhotonPlayer classes
static void *mInRoom, *mOthers, *mClose, *mName, *mID;    // methods
static NSString *gWhy = @"starting...";

static BOOL KMLoadAPI(void) {
    #define KM(v, n) *(void **)&v = dlsym(RTLD_DEFAULT, "il2cpp_" n); if (!v) { gWhy = @"il2cpp_" n " missing"; return NO; }
    KM(pDomain, "domain_get") KM(pAsmOpen, "domain_assembly_open") KM(pImg, "assembly_get_image") KM(pClsName, "class_from_name")
    KM(pMethods, "class_get_methods") KM(pMName, "method_get_name") KM(pMParams, "method_get_param_count") KM(pInvoke, "runtime_invoke")
    #undef KM
    return YES;
}

static void *KMFindClass(const char *name) {
    void *dom = pDomain(); if (!dom) return NULL;
    static const char *asms[] = { "Assembly-CSharp", "Assembly-CSharp-firstpass" };
    for (int i = 0; i < 2; i++) {
        void *a = pAsmOpen(dom, asms[i]); void *img = a ? pImg(a) : NULL;
        void *c = img ? pClsName(img, "", name) : NULL; if (c) return c;
    }
    return NULL;
}

static void *KMMethod(void *cls, const char *name, unsigned nparams) {
    void *it = NULL, *m;
    while ((m = pMethods(cls, &it))) { const char *n = pMName(m); if (n && strcmp(n, name) == 0 && pMParams(m) == nparams) return m; }
    return NULL;
}

static BOOL KMResolve(void) {
    if (mClose) return YES;
    if (!KMLoadAPI()) return NO;
    kPN = KMFindClass("PhotonNetwork"); kPP = KMFindClass("PhotonPlayer");
    if (!kPN || !kPP) { gWhy = @"PhotonNetwork/PhotonPlayer not found (names scrambled in this build?)"; return NO; }
    mInRoom = KMMethod(kPN, "get_inRoom", 0); mOthers = KMMethod(kPN, "get_otherPlayers", 0); mClose = KMMethod(kPN, "CloseConnection", 1);
    mName = KMMethod(kPP, "get_name", 0); mID = KMMethod(kPP, "get_ID", 0);
    if (!mInRoom || !mOthers || !mClose || !mName || !mID) {
        gWhy = [NSString stringWithFormat:@"Photon method missing: inRoom=%d others=%d close=%d name=%d id=%d", mInRoom != 0, mOthers != 0, mClose != 0, mName != 0, mID != 0];
        mClose = NULL; return NO;
    }
    gWhy = nil; return YES;
}

static NSString *KMString(void *s) {                       // Il2CppString: length at +0x10, UTF-16 chars at +0x14
    if (!s) return nil; int len = *(int *)((char *)s + 0x10); if (len <= 0 || len > 64) return nil;
    return [NSString stringWithCharacters:(const unichar *)((char *)s + 0x14) length:len];
}

static BOOL KMInRoom(void) {
    void *exc = NULL; void *r = pInvoke(mInRoom, NULL, NULL, &exc); return (!exc && r && *(char *)((char *)r + 0x10) != 0);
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
        int pid = (!exc && idb) ? *(int *)((char *)idb + 0x10) : 0;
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
