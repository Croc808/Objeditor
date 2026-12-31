// KickMenu.xm - standalone Theos tweak (builds to KickMenu.dylib).
// iOS/il2cpp port of the Unity OnGUI kick menu: a small toggle button top-left; when open it lists every other
// player in the Photon room with a "Kick: <name>" button that calls PhotonNetwork.CloseConnection(player).
// Photon only honours CloseConnection from the Master Client.
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <mach-o/dyld.h>
#import <stdint.h>
#import <string.h>

typedef void *(*fn_domain_get)(void);
typedef void *(*fn_domain_assembly_open)(void *, const char *);
typedef void *(*fn_assembly_get_image)(void *);
typedef void *(*fn_class_from_name)(void *, const char *, const char *);
typedef void *(*fn_class_get_methods)(void *, void **);
typedef const char *(*fn_method_get_name)(void *);
typedef unsigned (*fn_method_param_count)(void *);
typedef void *(*fn_runtime_invoke)(void *, void *, void **, void **);
typedef void *(*fn_object_get_class)(void *);
typedef void *(*fn_class_get_parent)(void *);
typedef const char *(*fn_class_get_name)(void *);
typedef void *(*fn_string_new)(const char *);

// Only the il2cpp exports that the main ObjEditor tweak already proves exist in this game build.
static fn_domain_get pDomain; static fn_domain_assembly_open pAsmOpen; static fn_assembly_get_image pImg;
static fn_class_from_name pClsName; static fn_class_get_methods pMethods; static fn_method_get_name pMName;
static fn_method_param_count pMParams; static fn_runtime_invoke pInvoke;
static fn_object_get_class pObjClass; static fn_class_get_parent pParent; static fn_class_get_name pClsNm; static fn_string_new pStrNew;

static void *kPN, *kPP;                                   // PhotonNetwork, PhotonPlayer classes
static void *mInRoom, *mMaster, *mOthers, *mClose, *mName, *mID, *mProps;    // methods (mProps = PhotonPlayer.customProperties, optional)
static NSString *gWhy = @"starting...";

// Didy 6.5.5 (dfxm) does not export its IL2CPP API through dlsym.
// Use the same in-image stubs and dyld slide as ObjEditor's 6.5.5 resolver.
static intptr_t KMDidySlide(void) {
    static BOOL tried = NO; static intptr_t slide = 0; static BOOL found = NO;
    if (tried) return found ? slide : 0;
    tried = YES;
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *p = _dyld_get_image_name(i);
        if (p && strstr(p, ".app/dfxm")) {
            slide = _dyld_get_image_vmaddr_slide(i); found = YES; break;
        }
    }
    return found ? slide : 0;
}
static void *KMSymbol(const char *name) {
    void *p = dlsym(RTLD_DEFAULT, name);
    if (p) return p;
    static const struct { const char *name; uintptr_t address; } map[] = {
        { "il2cpp_domain_get", 0x10185c82c },
        { "il2cpp_domain_assembly_open", 0x10185c830 },
        { "il2cpp_assembly_get_image", 0x10185c7c0 },
        { "il2cpp_class_from_name", 0x10185c7dc },
        { "il2cpp_class_get_methods", 0x10185c7e8 },
        { "il2cpp_method_get_name", 0x10185c880 },
        { "il2cpp_method_get_param_count", 0x10185c890 },
        { "il2cpp_runtime_invoke", 0x10185c900 },
        { "il2cpp_object_get_class", 0x10185c8a0 },
        { "il2cpp_class_get_parent", 0x10185c7f4 },
        { "il2cpp_class_get_name", 0x10185c7ec },
        { "il2cpp_string_new", 0x10185c934 },
    };
    intptr_t slide = KMDidySlide();
    if (!slide) return NULL;
    for (size_t i = 0; i < sizeof map / sizeof map[0]; i++)
        if (!strcmp(name, map[i].name)) return (void *)(map[i].address + slide);
    return NULL;
}

static BOOL KMLoadAPI(void) {
    #define KM(v, n) *(void **)&v = KMSymbol("il2cpp_" n); if (!v) { gWhy = @"il2cpp_" n " missing (6.5.5 stub lookup failed)"; return NO; }
    KM(pDomain, "domain_get") KM(pAsmOpen, "domain_assembly_open") KM(pImg, "assembly_get_image") KM(pClsName, "class_from_name")
    KM(pMethods, "class_get_methods") KM(pMName, "method_get_name") KM(pMParams, "method_get_param_count") KM(pInvoke, "runtime_invoke")
    KM(pObjClass, "object_get_class") KM(pParent, "class_get_parent") KM(pClsNm, "class_get_name") KM(pStrNew, "string_new")
    #undef KM
    return YES;
}

static void *KMFindClass(const char *name) {
    void *dom = pDomain(); if (!dom) return NULL;
    // Photon types can live in a separate PUN assembly/namespace. Search the game's
    // assemblies and the common PUN namespaces instead of assuming Assembly-CSharp/""
    // (the reference APK's OnGUI handler accesses PhotonPlayer through otherPlayers).
    static const char *asms[] = {
        "Assembly-CSharp", "Assembly-CSharp-firstpass",
        "PhotonUnityNetworking", "PhotonRealtime", "Photon3Unity3D"
    };
    static const char *namespaces[] = { "", "Photon", "Photon.Pun", "Photon.Realtime", "ExitGames.Client.Photon" };
    for (size_t i = 0; i < sizeof asms / sizeof asms[0]; i++) {
        void *a = pAsmOpen(dom, asms[i]); void *img = a ? pImg(a) : NULL;
        if (!img) continue;
        for (size_t j = 0; j < sizeof namespaces / sizeof namespaces[0]; j++) {
            void *c = pClsName(img, namespaces[j], name);
            if (c) return c;
        }
    }
    return NULL;
}

static void *KMMethod(void *cls, const char *name, unsigned nparams) {
    void *it = NULL, *m;
    while ((m = pMethods(cls, &it))) { const char *n = pMName(m); if (n && strcmp(n, name) == 0 && pMParams(m) == nparams) return m; }
    return NULL;
}

// Like KMMethod but also searches parent classes (Dictionary methods live on the base of Photon's Hashtable).
static void *KMMethodChain(void *cls, const char *name, unsigned nparams) {
    for (int depth = 0; cls && depth < 8; depth++, cls = pParent(cls)) { void *m = KMMethod(cls, name, nparams); if (m) return m; }
    return NULL;
}

static BOOL KMResolve(void) {
    if (mClose) return YES;
    if (!KMLoadAPI()) return NO;
    kPN = KMFindClass("PhotonNetwork"); kPP = KMFindClass("PhotonPlayer");
    if (!kPN || !kPP) { gWhy = @"PhotonNetwork/PhotonPlayer not found (names scrambled in this build?)"; return NO; }
    mInRoom = KMMethodChain(kPN, "get_inRoom", 0);
    mMaster = KMMethodChain(kPN, "get_isMasterClient", 0);
    mOthers = KMMethodChain(kPN, "get_otherPlayers", 0);
    mClose = KMMethodChain(kPN, "CloseConnection", 1);
    mName = KMMethodChain(kPP, "get_name", 0);
    mID = KMMethodChain(kPP, "get_ID", 0);
    mProps = KMMethodChain(kPP, "get_customProperties", 0);
    if (!mInRoom || !mMaster || !mOthers || !mClose || !mName || !mID) {
        gWhy = [NSString stringWithFormat:@"Photon method missing: inRoom=%d master=%d others=%d close=%d name=%d id=%d", mInRoom != 0, mMaster != 0, mOthers != 0, mClose != 0, mName != 0, mID != 0];
        mClose = NULL; return NO;
    }
    gWhy = nil; return YES;
}

static NSString *KMString(void *s) {                       // Il2CppString: length at +0x10, UTF-16 chars at +0x14
    if (!s) return nil; int len = *(int *)((char *)s + 0x10); if (len <= 0 || len > 100) return nil;
    return [NSString stringWithCharacters:(const unichar *)((char *)s + 0x14) length:len];
}

static BOOL KMTrue(void *boxedBool) { return boxedBool && *(char *)((char *)boxedBool + 0x10) != 0; }   // boxed bool: value follows the 16-byte header

// object.ToString() for any managed object (strings are read directly).
static NSString *KMObjStr(void *o) {
    if (!o) return nil;
    void *cls = pObjClass(o); const char *cn = cls ? pClsNm(cls) : NULL; if (!cn) return nil;
    if (strcmp(cn, "String") == 0) return KMString(o);
    void *m = KMMethodChain(cls, "ToString", 0); if (!m) return nil;
    void *exc = NULL; void *r = pInvoke(m, o, NULL, &exc); return exc ? nil : KMString(r);
}

// Fallback name from PhotonPlayer.customProperties: "name", then "nick", then the first short string value.
static NSString *KMCustomName(void *player) {
    if (!mProps) return nil;
    void *exc = NULL; void *props = pInvoke(mProps, player, NULL, &exc); if (exc || !props) return nil;
    void *pc = pObjClass(props); if (!pc) return nil;
    void *mCK = KMMethodChain(pc, "ContainsKey", 1), *mGI = KMMethodChain(pc, "get_Item", 1);
    if (mCK && mGI) {
        const char *keys[2] = { "name", "nick" };
        for (int k = 0; k < 2; k++) {
            void *key = pStrNew(keys[k]); void *args[1] = { key }; exc = NULL;
            if (!key || !KMTrue(pInvoke(mCK, props, args, &exc)) || exc) continue;
            exc = NULL; NSString *v = KMObjStr(pInvoke(mGI, props, args, &exc));
            if (!exc && v.length) return v;
        }
    }
    // any other value: 3..20 characters, not a "System.xxx" type name
    void *mV = KMMethodChain(pc, "get_Values", 0); if (!mV) return nil;
    exc = NULL; void *vals = pInvoke(mV, props, NULL, &exc); if (exc || !vals) return nil;
    void *mGE = KMMethodChain(pObjClass(vals), "GetEnumerator", 0); if (!mGE) return nil;
    exc = NULL; void *en = pInvoke(mGE, vals, NULL, &exc); if (exc || !en) return nil;
    void *ec = pObjClass(en); void *mMN = KMMethodChain(ec, "MoveNext", 0), *mCur = KMMethodChain(ec, "get_Current", 0);
    if (!mMN || !mCur) return nil;
    for (int n = 0; n < 64; n++) {
        exc = NULL; void *more = pInvoke(mMN, en, NULL, &exc); if (exc || !KMTrue(more)) break;
        exc = NULL; NSString *t = KMObjStr(pInvoke(mCur, en, NULL, &exc));
        if (!exc && t.length >= 3 && t.length <= 20 && [t rangeOfString:@"System."].location == NSNotFound) return t;
    }
    return nil;
}

static BOOL KMMaster(void) {
    if (!mMaster) return NO;
    void *exc = NULL;
    void *r = pInvoke(mMaster, NULL, NULL, &exc);
    return (!exc && r && *(char *)((char *)r + 0x10) != 0);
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
        if (!nm.length) nm = KMCustomName(p);
        exc = NULL;
        void *idb = pInvoke(mID, p, NULL, &exc);
        int pid = (!exc && idb) ? *(int *)((char *)idb + 0x10) : 0;
        NSString *displayName = nm.length ? nm : [NSString stringWithFormat:@"Player %d", pid];
        NSString *label = [[NSString stringWithFormat:@"#%d  ", pid] stringByAppendingString:displayName];
        [out addObject:@{ @"p": [NSValue valueWithPointer:p], @"label": label }];
    }
    return out;
}

@interface KickMenuUI : NSObject <UIGestureRecognizerDelegate>
@property (nonatomic, strong) UIButton *toggle;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) UITapGestureRecognizer *threeFingerTap;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSValue *> *targets;
@property (nonatomic) BOOL open;
@property (nonatomic) BOOL iconVisible;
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
    self.toggle.frame = CGRectMake(180, 60, 160, 50);
    self.toggle.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7];
    self.toggle.layer.cornerRadius = 10; self.toggle.tintColor = UIColor.whiteColor;
    [self.toggle addTarget:self action:@selector(flip) forControlEvents:UIControlEventTouchUpInside];
    self.iconVisible = NO; self.toggle.hidden = YES; self.panel.hidden = YES;
    self.panel = [[UIView alloc] initWithFrame:CGRectMake(180, 120, 260, 0)];
    [w addSubview:self.panel]; [w addSubview:self.toggle];
    self.threeFingerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(threeFingerToggle:)];
    self.threeFingerTap.numberOfTouchesRequired = 3; self.threeFingerTap.numberOfTapsRequired = 1;
    self.threeFingerTap.cancelsTouchesInView = NO; self.threeFingerTap.delaysTouchesBegan = NO;
    self.threeFingerTap.delegate = self; [w addGestureRecognizer:self.threeFingerTap];
    [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick) userInfo:nil repeats:YES];
    [self tick];
}

- (void)flip { if (!self.iconVisible) return; self.open = !self.open; [self tick]; }
- (void)threeFingerToggle:(UITapGestureRecognizer *)gesture {
    if (gesture.state != UIGestureRecognizerStateRecognized) return;
    self.iconVisible = !self.iconVisible;
    if (!self.iconVisible) self.open = NO;
    [self tick];
}
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer { return YES; }

- (void)tick {
    BOOL ready = KMResolve(); BOOL inRoom = ready && KMInRoom();
    self.toggle.hidden = !self.iconVisible;
    self.panel.hidden = !self.iconVisible || !self.open;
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
            b.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7]; b.layer.cornerRadius = 10; b.tintColor = UIColor.whiteColor; b.enabled = YES; b.alpha = 1.0; // No local Master Client gate; Photon/server authority still decides whether CloseConnection is accepted.
            [b setTitle:d[@"label"] forState:UIControlStateNormal]; b.tag = ++i; self.targets[@(i)] = d[@"p"];
            [b addTarget:self action:@selector(kick:) forControlEvents:UIControlEventTouchUpInside];
            [self.panel addSubview:b]; y += 55;
        }
    }
    CGRect f = self.panel.frame; f.size.height = y; self.panel.frame = f;
}

- (void)kick:(UIButton *)b {
    // The button is associated with the PhotonPlayer object used to build the
    // visible row. Re-read the live room before invoking CloseConnection so a
    // player who left (or a row refreshed) cannot leave us using a stale pointer.
    NSValue *selected = self.targets[@(b.tag)];
    if (!selected || !KMResolve() || !KMInRoom()) { [self tick]; return; }

    void *selectedPlayer = selected.pointerValue;
    void *livePlayer = NULL;
    for (NSDictionary *row in KMPlayers()) {
        NSValue *candidate = row[@"p"];
        if (candidate && candidate.pointerValue == selectedPlayer) {
            livePlayer = candidate.pointerValue;
            break;
        }
    }
    if (!livePlayer) { [self tick]; return; }

    // CloseConnection expects the actual PhotonPlayer object as its sole
    // argument. Photon/server-side Master Client authorization remains intact.
    void *args[1] = { livePlayer };
    void *exc = NULL;
    pInvoke(mClose, NULL, args, &exc);
    [self tick];
}
@end

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [[KickMenuUI shared] start]; });
}
