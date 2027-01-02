// oe_photon_host.h - ObjEditor v20.2 "Photon Host" ACTIONS layer.
// Imported automatically by the last line of oe_photon.h (and it imports oe_photon.h itself, so either order works).
// Everything here is either READ-ONLY or a Master-Client-only Photon kick that is re-verified at the moment you tap it:
//   KICK  -> you are in a room, you ARE the Master Client (the Photon server ignores everyone else), the target is a different player that
//            still has a live Photon player object, and PhotonNetwork.CloseConnection(<Player>) exists with exactly one parameter whose
//            type name says "Player". If any check fails the status says exactly which one; nothing is sent.
//   PICKUP SPAWNING is NOT implemented (it would change other players' game state). PhDrop() only reports that it is unavailable.
#pragma once
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <ctype.h>
#import <QuartzCore/QuartzCore.h>
#import "oe_photon.h"

// ---------- v28.3: the red KICK button used next to every player name in the Photon tab ----------
// Gradient pill with a glow, a person-with-x icon, a press animation, and a result flash (SENT in green / FAILED in orange + shake).
@interface PhKickButton : UIButton
@property (nonatomic, copy) void (^onTap)(void);
- (void)setKickable:(BOOL)k;
- (void)flash:(NSString *)txt ok:(BOOL)ok;
@end
@implementation PhKickButton {
    CAGradientLayer *_g; UIImageView *_ic; UILabel *_lb; NSInteger _flashGen;
}
static NSArray *PhKickCols(BOOL ok, BOOL warn) {
    UIColor *a = ok ? [UIColor colorWithRed:0.20 green:0.85 blue:0.45 alpha:1] : warn ? [UIColor colorWithRed:1.00 green:0.65 blue:0.15 alpha:1] : [UIColor colorWithRed:1.00 green:0.30 blue:0.38 alpha:1];
    UIColor *b = ok ? [UIColor colorWithRed:0.05 green:0.50 blue:0.25 alpha:1] : warn ? [UIColor colorWithRed:0.75 green:0.30 blue:0.05 alpha:1] : [UIColor colorWithRed:0.68 green:0.06 blue:0.17 alpha:1];
    return @[ (id)a.CGColor, (id)b.CGColor ];
}
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    self.layer.cornerRadius = 12; self.layer.masksToBounds = NO;
    self.layer.borderWidth = 1; self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.28].CGColor;
    self.layer.shadowColor = [UIColor colorWithRed:1 green:0.15 blue:0.25 alpha:1].CGColor;
    self.layer.shadowOpacity = 0.55; self.layer.shadowRadius = 7; self.layer.shadowOffset = CGSizeMake(0, 2);
    _g = [CAGradientLayer layer]; _g.colors = PhKickCols(NO, NO); _g.startPoint = CGPointMake(0.5, 0); _g.endPoint = CGPointMake(0.5, 1);
    _g.cornerRadius = 12; [self.layer insertSublayer:_g atIndex:0];
    UIImage *img = [UIImage systemImageNamed:@"person.fill.xmark"] ?: [UIImage systemImageNamed:@"xmark.circle.fill"];
    _ic = [[UIImageView alloc] initWithImage:[img imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate]];
    _ic.tintColor = UIColor.whiteColor; _ic.contentMode = UIViewContentModeScaleAspectFit; _ic.userInteractionEnabled = NO; [self addSubview:_ic];
    _lb = [UILabel new]; _lb.textColor = UIColor.whiteColor; _lb.userInteractionEnabled = NO; _lb.textAlignment = NSTextAlignmentCenter;
    _lb.font = [UIFont systemFontOfSize:12 weight:UIFontWeightHeavy]; _lb.adjustsFontSizeToFitWidth = YES; _lb.minimumScaleFactor = 0.6;
    _lb.attributedText = [[NSAttributedString alloc] initWithString:@"KICK" attributes:@{ NSKernAttributeName: @1.2 }];
    [self addSubview:_lb];
    [self addTarget:self action:@selector(down) forControlEvents:UIControlEventTouchDown | UIControlEventTouchDragEnter];
    [self addTarget:self action:@selector(up) forControlEvents:UIControlEventTouchUpOutside | UIControlEventTouchCancel | UIControlEventTouchDragExit];
    [self addTarget:self action:@selector(tapped) forControlEvents:UIControlEventTouchUpInside];
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    [CATransaction begin]; [CATransaction setDisableActions:YES]; _g.frame = self.bounds; [CATransaction commit];
    CGFloat h = self.bounds.size.height; _ic.frame = CGRectMake(9, (h - 16) / 2, 16, 16);
    _lb.frame = CGRectMake(28, 0, self.bounds.size.width - 32, h);
}
- (void)down { [UIView animateWithDuration:0.08 animations:^{ self.transform = CGAffineTransformMakeScale(0.93, 0.93); self.layer.shadowRadius = 3; }]; }
- (void)up   { [UIView animateWithDuration:0.12 animations:^{ self.transform = CGAffineTransformIdentity; self.layer.shadowRadius = 7; }]; }
- (void)tapped { [self up]; if (self.onTap) self.onTap(); }
- (void)setKickable:(BOOL)k { self.alpha = k ? 1.0 : 0.45; self.layer.shadowOpacity = k ? 0.55 : 0; }
- (void)flash:(NSString *)txt ok:(BOOL)ok {
    NSInteger gen = ++_flashGen;
    _g.colors = PhKickCols(ok, !ok); _lb.attributedText = [[NSAttributedString alloc] initWithString:txt attributes:@{ NSKernAttributeName: @1.2 }];
    UINotificationFeedbackGenerator *fb = [UINotificationFeedbackGenerator new]; [fb notificationOccurred:ok ? UINotificationFeedbackTypeSuccess : UINotificationFeedbackTypeError];
    if (!ok) {
        CAKeyframeAnimation *sh = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
        sh.values = @[ @0, @-5, @5, @-4, @4, @0 ]; sh.duration = 0.3; [self.layer addAnimation:sh forKey:@"shake"];
    }
    __weak PhKickButton *ws = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        PhKickButton *s = ws; if (!s || s->_flashGen != gen) return;
        s->_g.colors = PhKickCols(NO, NO); s->_lb.attributedText = [[NSAttributedString alloc] initWithString:@"KICK" attributes:@{ NSKernAttributeName: @1.2 }];
    });
}
@end

static NSString *gPhSelID, *gPhArmID, *gPhSugJet, *gPhSugCash;   // selected player's SX- ID, armed-kick ID, names seen by the read-only pickup scan
static CFAbsoluteTime gPhArmT;
static UILabel *gPhSelL;                                          // "selected player" label in the tab
static NSMutableArray *gPhLayout, *gPhPool;                       // tab layout order / reusable player rows
static const char *const kPNMaster[] = { "get_isMasterClient", "get_IsMasterClient", NULL };
static NSMutableArray *gPhNameLbls, *gPhKickBtns, *gPhMsgBtns;     // per-row widgets, reused every refresh
static BOOL gPhChatOn; static int gPhChatNamePick; static CFAbsoluteTime gPhChatAt;
static NSString *gPhChatMsg = @"not sent yet";
static NSString *const kPhChatText = @"SoftwareX is superior!";
static const char *const kChatNameGuesses[] = {
    "ChatMessageRPC", "SendChatMessageRPC", "RPCChatMessage", "ChatRPC", "SendChatRPC",
    "RPCSendChat", "ReceiveChatMessage", "OnChatMessageRPC", "AddChatMessageRPC", "SendMessageRPC"
};
#define N_CHAT_GUESSES (sizeof(kChatNameGuesses) / sizeof(*kChatNameGuesses))

// ---------- il2cpp helpers ----------
static NSString *PhParamType(void *m, unsigned idx) {
    static void *(*gp)(void *, unsigned); static char *(*tn)(void *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&gp = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param"); *(void **)&tn = dlsym(RTLD_DEFAULT, "il2cpp_type_get_name"); }
    if (!gp || !tn || !m) return nil;
    void *t = gp(m, idx); if (!t) return nil;
    char *n = tn(t); return n ? [NSString stringWithUTF8String:n] : nil;
}
__attribute__((unused)) static int PhCountMethods(void *klass, const char *name, int pc) {
    int c = 0; void *it = NULL, *m;
    while ((m = gIL2.class_get_methods(klass, &it))) { const char *n = gIL2.method_get_name(m); if (n && !strcmp(n, name) && (int)gIL2.method_get_param_count(m) == pc) c++; }
    return c;
}
// First method called `name` with pcMin..pcMax parameters whose FIRST parameter type name contains `needle` (when type names are readable).
static void *PhFindMethod(void *klass, const char *name, int pcMin, int pcMax, const char *needle, BOOL *typeChecked) {
    if (typeChecked) *typeChecked = NO;
    void *it = NULL, *m;
    while ((m = gIL2.class_get_methods(klass, &it))) {
        const char *n = gIL2.method_get_name(m); if (!n || strcmp(n, name)) continue;
        int pc = (int)gIL2.method_get_param_count(m); if (pc < pcMin || pc > pcMax) continue;
        if (needle && pc > 0) {
            NSString *t = PhParamType(m, 0);
            if (t) { if (!strcasestr(t.UTF8String, needle)) continue; if (typeChecked) *typeChecked = YES; }
        }
        return m;
    }
    return NULL;
}
static NSString *PhExcMsg(void *exc) {
    void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL;
    NSString *s = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : nil;
    return s.length ? s : @"unknown error";
}
static void PhEachClass(void (^blk)(void *k, const char *cn)) {
    static unsigned long (*cnt)(void *); static void *(*get)(void *, unsigned long); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&cnt = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count"); *(void **)&get = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class"); }
    if (!cnt || !get || !IL2Ready()) return;
    static const char *asms[] = { "Assembly-CSharp", "Assembly-CSharp-firstpass" };
    for (size_t a = 0; a < 2; a++) {
        void *img = IL2Image(asms[a]); if (!img) continue;
        unsigned long n = cnt(img);
        for (unsigned long i = 0; i < n; i++) { void *k = get(img, i); const char *cn = k ? gIL2.class_get_name(k) : NULL; if (cn) blk(k, cn); }
    }
}

// ---------- room chat: broadcast + per-player private send (v21.9) ----------
// Reuses the real PhotonView.RPC dispatcher (found the same way FxSend finds it: the 3-parameter method shaped string + enum + object[]).
// The exact PunRPC method NAME the game's own chat script expects is NOT known without the IPA - kChatNameGuesses is a guess-list,
// cycled with "Try next chat RPC name" until one works.
static void *PhRpcDispatcher(void *pv, int *countOut) {
    *countOut = 0;
    if (!PhValid(pv) || !IL2XReady()) return NULL;
    void *k = gIL2.object_get_class(pv), *it = NULL, *m, *found[8]; int c = 0;
    while ((m = gIL2.class_get_methods(k, &it)) && c < 8) {
        if (gIL2.method_get_param_count(m) != 3) continue;
        if (gIL2.type_get_type(gX.method_get_param(m, 0)) == 14 && gIL2.type_get_type(gX.method_get_param(m, 1)) == 17 &&
            gIL2.type_get_type(gX.method_get_param(m, 2)) == 29) found[c++] = m;
    }
    *countOut = c;
    return c ? found[0] : NULL;
}
// The sibling RPC(string, Player, object[]) overload: same name, 2nd param is a CLASS (not the RpcTarget enum), shape-checked by an "actorID" field.
static void *PhPlayerTargetedDispatcher(void *pv, void *dispatcher) {
    const char *dispName = gIL2.method_get_name(dispatcher); if (!dispName) return NULL;
    void *k = gIL2.object_get_class(pv), *it = NULL, *m;
    static void *(*cft)(void *); static BOOL ld; if (!ld) { ld = YES; *(void **)&cft = dlsym(RTLD_DEFAULT, "il2cpp_class_from_type"); }
    while ((m = gIL2.class_get_methods(k, &it))) {
        const char *n = gIL2.method_get_name(m); if (!n || strcmp(n, dispName)) continue;
        if (gIL2.method_get_param_count(m) != 3) continue;
        void *t1 = gX.method_get_param(m, 1); if (!t1 || gIL2.type_get_type(t1) != 18 || !cft) continue;
        void *pcls = cft(t1); if (!pcls) continue;
        void *fit = NULL, *fi; BOOL shaped = NO;
        while ((fi = gIL2.class_get_fields(pcls, &fit))) { const char *fn = gIL2.field_get_name(fi); if (fn && !strcmp(fn, "actorID")) { shaped = YES; break; } }
        if (shaped) return m;
    }
    return NULL;
}
static void *PhMyView(void) {
    void *p = MyPlayer(); if (!p) return NULL;
    void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "PhotonView", &arr);
    if (!n) n = CompsInChildren(GetTransform(p), "Assembly-CSharp-firstpass", "", "PhotonView", &arr);
    return n > 0 ? ArrAt(arr, 0) : NULL;
}
static void *PhArgsOf(NSString *text) {
    void *objK = gIL2.class_from_name(gX.get_corlib(), "System", "Object");
    void *args = gX.array_new(objK, 1); if (!args) return NULL;
    void **el = (void **)((char *)args + 0x20);
    el[0] = gIL2.string_new(text.UTF8String);
    return args;
}
// targetPlayerOrNil == NULL -> broadcast (RpcTarget.All, ordinal 0). Otherwise sent ONLY to that player's client.
static NSString *PhChatSend(NSString *text, void *targetPlayerOrNil) {
    if (gVer != 656 || !IL2XReady()) return @"Chat unavailable: reflection exports missing";
    void *pv = PhMyView(); if (!pv) return @"Chat unavailable: no PhotonView on your player";
    int c = 0; void *disp = PhRpcDispatcher(pv, &c);
    if (!disp) return @"Chat unavailable: RPC dispatcher not found (run Chat RPC diagnostics)";
    void *args = PhArgsOf(text); if (!args) return @"Chat unavailable: couldn't build arguments";
    NSString *rpcName = @(kChatNameGuesses[gPhChatNamePick % N_CHAT_GUESSES]);
    void *nameObj = gIL2.string_new(rpcName.UTF8String);
    void *exc = NULL; void *r = NULL;
    if (targetPlayerOrNil) {
        void *tdisp = PhPlayerTargetedDispatcher(pv, disp);
        if (!tdisp) return @"Private send unavailable: player-targeted RPC overload not found";
        void *a[3] = { nameObj, targetPlayerOrNil, args };
        r = gIL2.runtime_invoke(tdisp, pv, a, &exc);
    } else {
        int target = 0;   // RpcTarget.All
        void *a[3] = { nameObj, &target, args };
        r = gIL2.runtime_invoke(disp, pv, a, &exc);
    }
    (void)r;
    if (exc) return [NSString stringWithFormat:@"Chat send threw (RPC name \"%@\" may be wrong - try the next one): %@", rpcName, PhExcMsg(exc)];
    return [NSString stringWithFormat:@"Sent \"%@\" using RPC name \"%@\" - check the chat; if nothing showed up, try the next name", text, rpcName];
}
static void PhChatTick(void) {   // called from Enforce (0.1 s)
    if (!gPhChatOn) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - gPhChatAt < 0.1) return; gPhChatAt = now;
    gPhChatMsg = PhChatSend(kPhChatText, NULL);
}
__attribute__((unused)) static NSString *PhChatDiag(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    NSMutableString *s = [NSMutableString string]; __block int c = 0;
    PhEachClass(^(void *k, const char *cn) {
        void *it = NULL, *m;
        while (c < 60 && (m = gIL2.class_get_methods(k, &it))) {
            const char *mn = gIL2.method_get_name(m); if (!mn) continue;
            if (strcasestr(mn, "chat") || strcasestr(cn, "chat")) { [s appendFormat:@"%s::%s/%u, ", cn, mn, gIL2.method_get_param_count(m)]; c++; }
        }
    });
    void *pv = PhMyView(); int dc = 0; void *disp = PhRpcDispatcher(pv, &dc);
    [s appendFormat:@" | RPC dispatcher: %s | current name guess: \"%s\" (%d of %lu) | last send: %@",
        disp ? "found" : "NOT FOUND", kChatNameGuesses[gPhChatNamePick % N_CHAT_GUESSES], (int)(gPhChatNamePick % N_CHAT_GUESSES) + 1, (unsigned long)N_CHAT_GUESSES, gPhChatMsg];
    return c || disp ? s : @"No class/method name containing \"chat\" found - tell me and I'll widen the search";
}

// ---------- players: pointers, master status ----------
static void *PhPtrForActor(int actor) {
    void *pn = PhClass("PhotonNetwork");
    if (!pn) {   // v28.4: scrambled PhotonNetwork - look the actor up in its player list instead
        for (NSValue *k in PhScrambledPlayers()) { void *p = k.pointerValue; int a = 0; if (PhIntExact(p, "actorID", &a) && a == actor) return p; }
        return NULL;
    }
    void *list = PhCallAny(NULL, pn, kPList); long long n = PhArrLen(list);
    for (long long i = 0; i < n; i++) {
        void *p = ArrAt(list, i); if (!PhValid(p)) continue;
        int a = -1; if (PhUnbox(PhCallO(p, kActor), &a, 4) && a == actor) return p;
    }
    return NULL;
}
// 1 = you are Master Client, 0 = you are not, -1 = can't tell
// 1 = you are Master Client, 0 = you are not, -1 = can't tell.
// v20.5: this build's PhotonPlayer object has no stored master-client field at all (confirmed by diagnostics - real Photon computes
// it by comparing actor numbers against the room, which needs the Room/PhotonNetwork classes this build can't resolve by name).
// So the only TRUSTWORTHY source here is PhotonNetwork's own static getter; there is no reliable per-player fallback to fall back to -
// a fallback that read gPhPlayers[*]["master"] would just always read "false" and falsely claim you are never the Master Client.
static int PhHostActor(void);   // defined further down in this file
static int PhMyActor(void);
static int PhIsMaster(void) {   // 1 host, 0 not, -1 unknown
    void *pn = PhClass("PhotonNetwork"); int v = 0;
    if (pn && PhUnbox(PhCallAny(NULL, pn, kPNMaster), &v, 1)) return v == 1;
    int host = PhHostActor(), me = PhMyActor();
    return (host && me) ? host == me : -1;
}
static NSDictionary *PhSelected(void) {
    if (!gPhSelID) return nil;
    for (NSDictionary *d in gPhPlayers) if ([d[@"id"] isEqual:gPhSelID]) return d;
    return nil;
}

// ---------- v20.3: locate the SCRAMBLED PhotonNetwork.CloseConnection from the game's own il2cpp metadata ----------
// This build renames PhotonNetwork and its methods to unicode junk, so name lookups fail. The game ships Data/Managed/Metadata/global-metadata.dat
// (metadata v21). We read it (read-only) and find CloseConnection by its SHAPE, which survives renaming:
//   a static class (abstract+sealed) with a static method that takes ONE PhotonPlayer, returns bool, sits right after three 0-argument static
//   methods (GetPing / FetchServerTimestamp / SendOutgoingCommands) and right before SetMasterClient (the other bool(PhotonPlayer) method).
// The PhotonPlayer type is taken from the game's own OnPhotonPlayerConnected(PhotonPlayer) callback, so nothing is hard-coded per build.
static NSData *gPhMeta; static NSString *gPhKCls, *gPhKMeth, *gPhMetaWhy; static BOOL gPhMetaTried;
static NSString *gPhMe, *gPhHostM;   // scrambled names of PhotonNetwork.player / .masterClient getters
static NSString *gPhPL1, *gPhPL2;   // v28.4: scrambled names of PhotonNetwork's two static PhotonPlayer[] getters (playerList / otherPlayers), from the same metadata
static BOOL PhMetaFind(void) {
    if (gPhMetaTried) return gPhKCls != nil;
    gPhMetaTried = YES;
    NSString *path = [NSBundle.mainBundle.bundlePath stringByAppendingPathComponent:@"Data/Managed/Metadata/global-metadata.dat"];
    NSData *d = [NSData dataWithContentsOfFile:path options:NSDataReadingMappedIfSafe error:nil];
    if (d.length < 1000) { gPhMetaWhy = @"metadata file not found in the app bundle"; return NO; }
    const unsigned char *b = (const unsigned char *)d.bytes; const int *h = (const int *)b;
    if ((unsigned)h[0] != 0xFAB11BAFu || h[1] != 21) { gPhMetaWhy = [NSString stringWithFormat:@"unsupported metadata version %d (needs 21)", h[1]]; return NO; }
    gPhMeta = d;
    long strOff = h[6], mOff = h[12], pOff = h[22], tOff = h[40]; long mN = h[13] / 56, tN = h[41] / 120;
    #define MI(m, k) (*(const int *)(b + mOff + (long)(m) * 56 + (k) * 4))
    #define MU16(m, k) (*(const unsigned short *)(b + mOff + (long)(m) * 56 + 48 + (k) * 2))
    #define TI(t, k) (*(const int *)(b + tOff + (long)(t) * 120 + (k) * 4))
    #define TU16(t, k) (*(const unsigned short *)(b + tOff + (long)(t) * 120 + 96 + (k) * 2))
    #define PTYPE(m) (*(const int *)(b + pOff + (long)MI(m, 3) * 16 + 12))
    #define MNAME(m) ((const char *)b + strOff + MI(m, 0))
    int ppType = -1, boolType = -1;
    for (long m = 0; m < mN && (ppType < 0 || boolType < 0); m++) {
        const char *n = MNAME(m);
        if (ppType < 0 && !strcmp(n, "OnPhotonPlayerConnected") && MU16(m, 3) == 1) ppType = PTYPE(m);
        if (boolType < 0 && !strcmp(n, "Equals") && MU16(m, 3) == 1) boolType = MI(m, 2);
    }
    if (ppType < 0 || boolType < 0) { gPhMetaWhy = @"PhotonPlayer / bool type not found in metadata"; return NO; }
    int hits = 0; long hitT = -1; NSString *cn = nil, *mn = nil;
    for (long t = 0; t < tN; t++) {
        if ((TI(t, 15) & 0x180) != 0x180 || TU16(t, 0) < 60) continue;   // static class with many methods
        long ms = TI(t, 17); int mc = TU16(t, 0);
        for (int k = 3; k + 1 < mc; k++) {
            long m = ms + k;
            BOOL st = MU16(m, 0) & 0x10;
            if (!st || MU16(m, 3) != 1 || MI(m, 2) != boolType || PTYPE(m) != ppType) continue;
            long m2 = m + 1;   // next method must be the other bool(PhotonPlayer) one (SetMasterClient)
            if (!(MU16(m2, 0) & 0x10) || MU16(m2, 3) != 1 || MI(m2, 2) != boolType || PTYPE(m2) != ppType) continue;
            BOOL three = YES; for (int q = 1; q <= 3; q++) { long mq = m - q; if (!(MU16(mq, 0) & 0x10) || MU16(mq, 3) != 0) three = NO; }
            if (!three) continue;
            hits++; hitT = t; cn = [NSString stringWithUTF8String:(const char *)b + strOff + TI(t, 0)]; mn = [NSString stringWithUTF8String:MNAME(m)];
        }
    }
    // v28.4: PhotonNetwork's player-list getters, by shape too. In the declaration order of this class the metadata has
    //   [static PhotonPlayer get_player()] [static PhotonPlayer get_masterClient()] [static get_playerName()] [static set_playerName(1 arg)]
    //   [static X[] get_playerList()] [static X[] get_otherPlayers()]      (the last two return the SAME type: PhotonPlayer[])
    // so the two 0-argument static getters right after the setter that share one return type (not bool) are the player arrays.
    if (hits == 1) {
        long ms2 = TI(hitT, 17); int mc2 = TU16(hitT, 0);
        #define ST0(x) ((MU16(x, 0) & 0x10) && MU16(x, 3) == 0)
        for (int j = 0; j + 5 < mc2; j++) {
            long m0 = ms2 + j;
            if (!(ST0(m0) && ST0(m0 + 1) && MI(m0, 2) == ppType && MI(m0 + 1, 2) == ppType)) continue;                 // player, masterClient
            if (!ST0(m0 + 2) || !((MU16(m0 + 3, 0) & 0x10) && MU16(m0 + 3, 3) == 1)) continue;                        // playerName getter + setter
            if (!ST0(m0 + 4) || !ST0(m0 + 5) || MI(m0 + 4, 2) != MI(m0 + 5, 2) || MI(m0 + 4, 2) == boolType) continue; // two getters, same array type
            gPhMe = [NSString stringWithUTF8String:MNAME(m0)];
            gPhHostM = [NSString stringWithUTF8String:MNAME(m0 + 1)];
            gPhPL1 = [NSString stringWithUTF8String:MNAME(m0 + 4)]; gPhPL2 = [NSString stringWithUTF8String:MNAME(m0 + 5)]; break;
        }
        #undef ST0
    }
    #undef MI
    #undef MU16
    #undef TI
    #undef TU16
    #undef PTYPE
    #undef MNAME
    if (hits != 1) { gPhMetaWhy = [NSString stringWithFormat:@"shape match gave %d candidate(s), need exactly 1 - kick stays off", hits]; return NO; }
    gPhKCls = cn; gPhKMeth = mn; gPhMetaWhy = @"matched by shape (static bool(PhotonPlayer), after GetPing/FetchServerTimestamp/SendOutgoingCommands, before SetMasterClient)";
    return YES;
}
// The CloseConnection method: by its real name when the build has it, otherwise through the metadata match above.
static void *PhKickMethod(NSString **why) {
    if (!IL2Ready()) { *why = @"il2cpp reflection unavailable"; return NULL; }
    void *pn = PhClass("PhotonNetwork");
    if (pn) { BOOL chk = NO; void *m = PhFindMethod(pn, "CloseConnection", 1, 1, "Player", &chk); if (m) return m; }
    if (!PhMetaFind()) { *why = gPhMetaWhy ?: @"CloseConnection not found"; return NULL; }
    void *img = IL2Image("Assembly-CSharp"); if (!img) { *why = @"Assembly-CSharp image not found"; return NULL; }
    void *k = gIL2.class_from_name(img, "", gPhKCls.UTF8String);
    if (!k) { *why = @"scrambled PhotonNetwork class (from metadata) not loaded in this build - the metadata and the binary don't match"; return NULL; }
    void *m = IL2FindMethod(k, gPhKMeth.UTF8String, 1);
    if (!m) *why = @"scrambled CloseConnection method not found in the class";
    return m;
}
// ---------- v28.4: PhotonPlayer objects through the SCRAMBLED PhotonNetwork class ----------
// Diagnostics showed this build has no "PhotonNetwork" / "PhotonPlayer" by name, and a PhotonView only stores the owner's actor NUMBER, so
// there was no way to reach a PhotonPlayer object (-> "this player has no live Photon player object"). But CloseConnection IS resolved (by
// metadata shape, above), and it tells us two things at runtime: the scrambled PhotonNetwork class (its declaring class) and the PhotonPlayer
// type (its one parameter). PhotonNetwork's static player-list getters (playerList / otherPlayers) are the 0-argument static methods of that
// class whose RETURN TYPE is PhotonPlayer[] - found by type, not by name, so nothing here depends on the scrambled names. Only those array
// getters are ever invoked (never any other static method of the class).
static NSArray *PhScrambledPlayers(void) {
    static void *(*mRet)(void *); static void *(*cft)(void *); static void *(*elCls)(void *); static void *(*mCls)(void *);
    static void *(*mParam)(void *, unsigned); static unsigned (*mFlags)(void *, unsigned *);
    static NSMutableArray *cand; static BOOL ld;
    if (!IL2Ready()) { gPhSclWhy = @"needs il2cpp reflection"; return nil; }
    if (!cand) {
        NSString *kw0 = nil; void *km0 = PhKickMethod(&kw0);   // runs the metadata scan once (sets gPhKCls / gPhPL1 / gPhPL2)
        if (km0 && gPhKCls.length && gPhPL1.length && gPhPL2.length) {   // preferred: the two getters straight from the metadata match - no extra il2cpp exports needed
            void *img = IL2Image("Assembly-CSharp"); void *K0 = img ? gIL2.class_from_name(img, "", gPhKCls.UTF8String) : NULL;
            NSMutableArray *c0 = [NSMutableArray array];
            for (NSString *nm in @[ gPhPL1, gPhPL2 ]) { void *m = K0 ? IL2FindMethod(K0, nm.UTF8String, 0) : NULL; if (m) [c0 addObject:[NSValue valueWithPointer:m]]; }
            if (c0.count) { cand = c0; gPhSclWhy = [NSString stringWithFormat:@"scrambled PhotonNetwork '%@': %lu player-list getter(s) from metadata", gPhKCls, (unsigned long)c0.count]; }
        }
    }
    if (!cand) {
        if (!ld) { ld = YES;
            *(void **)&mRet = dlsym(RTLD_DEFAULT, "il2cpp_method_get_return_type"); *(void **)&cft = dlsym(RTLD_DEFAULT, "il2cpp_class_from_type");
            *(void **)&elCls = dlsym(RTLD_DEFAULT, "il2cpp_class_get_element_class"); *(void **)&mCls = dlsym(RTLD_DEFAULT, "il2cpp_method_get_class");
            *(void **)&mParam = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param"); *(void **)&mFlags = dlsym(RTLD_DEFAULT, "il2cpp_method_get_flags"); }
        if (!mRet || !cft || !elCls || !mParam) {
            gPhSclWhy = [NSString stringWithFormat:@"il2cpp exports missing: method_get_return_type=%d class_from_type=%d class_get_element_class=%d method_get_param=%d", mRet != 0, cft != 0, elCls != 0, mParam != 0];
            return nil;
        }
        NSString *kw = nil; void *km = PhKickMethod(&kw);   // (retried every poll until it resolves; the metadata scan itself only runs once)
        if (!km) { gPhSclWhy = [@"CloseConnection not resolved: " stringByAppendingString:kw ?: @"?"]; return nil; }
        void *K = mCls ? mCls(km) : NULL;
        if (!K && gPhKCls) { void *img = IL2Image("Assembly-CSharp"); K = img ? gIL2.class_from_name(img, "", gPhKCls.UTF8String) : NULL; }
        void *pt = mParam(km, 0); void *PP = pt ? cft(pt) : NULL;
        if (!K || !PP) { gPhSclWhy = @"couldn't read the PhotonNetwork class / PhotonPlayer type from CloseConnection"; return nil; }
        NSMutableArray *c = [NSMutableArray array]; void *it = NULL, *m;
        while ((m = gIL2.class_get_methods(K, &it))) {
            if (gIL2.method_get_param_count(m) != 0) continue;
            unsigned ifl = 0; if (mFlags && !(mFlags(m, &ifl) & 0x10)) continue;   // static only
            void *rt = mRet(m); if (!rt || gIL2.type_get_type(rt) != 29) continue; // returns an SZARRAY ...
            void *ac = cft(rt); void *ec = ac ? elCls(ac) : NULL;
            if (ec == PP) [c addObject:[NSValue valueWithPointer:m]];               // ... of PhotonPlayer
        }
        cand = c;
        gPhSclWhy = [NSString stringWithFormat:@"scrambled PhotonNetwork class '%@' has %lu PhotonPlayer[] getter(s)", gPhKCls ?: @"(found by name)", (unsigned long)c.count];
    }
    NSMutableArray *out = [NSMutableArray array]; NSMutableSet *seen = [NSMutableSet set];
    for (NSValue *mv in cand) {
        void *exc = NULL; void *arr = gIL2.runtime_invoke(mv.pointerValue, NULL, NULL, &exc); if (exc) continue;
        long long n = PhArrLen(arr);
        for (long long i = 0; i < n; i++) {
            void *p = ArrAt(arr, i); if (!p || !PhLooksLikePlayerObj(p)) continue;
            NSValue *k = [NSValue valueWithPointer:p]; if ([seen containsObject:k]) continue; [seen addObject:k]; [out addObject:k];
        }
    }
    return out;
}

// Only a method that is provably "static, no arguments, returns an object with an int field actorID" is ever invoked.
// (The getters are found by their position in the scrambled metadata, so a wrong guess must never be called blind.)
static BOOL PhRetHasActor(void *m) {
    static void *(*grt)(void *); static void *(*cft)(void *); static uint32_t (*mfl)(void *, uint32_t *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&grt = IL2Sym("il2cpp_method_get_return_type"); *(void **)&cft = IL2Sym("il2cpp_class_from_type"); *(void **)&mfl = IL2Sym("il2cpp_method_get_flags"); }
    if (!m || !grt || !cft || !mfl) return NO;
    uint32_t ifl = 0; if (!(mfl(m, &ifl) & 0x10)) return NO;               // must be static
    void *rt = grt(m); if (!rt || gIL2.type_get_type(rt) != 0x12) return NO;   // must return a class
    void *rk = cft(rt); if (!rk) return NO;
    void *it = NULL, *f;
    while ((f = gIL2.class_get_fields(rk, &it))) { const char *n = gIL2.field_get_name(f); if (n && !strcmp(n, "actorID")) return YES; }
    return NO;
}
static int PhGetterActor(NSString *name) {
    if (!name.length || !gPhKCls.length) return 0;
    static NSMutableDictionary *ok;   // name -> NSValue(method) when verified, NSNull when rejected
    if (!ok) ok = [NSMutableDictionary dictionary];
    id c = ok[name]; void *m = NULL;
    if ([c isKindOfClass:NSNull.class]) return 0;
    if (c) m = [(NSValue *)c pointerValue];
    else {
        void *img = IL2Image("Assembly-CSharp");
        void *k = img ? gIL2.class_from_name(img, "", gPhKCls.UTF8String) : NULL;
        void *mm = k ? IL2FindMethod(k, name.UTF8String, 0) : NULL;
        if (mm && PhRetHasActor(mm)) { ok[name] = [NSValue valueWithPointer:mm]; m = mm; } else { ok[name] = NSNull.null; return 0; }
    }
    void *exc = NULL, *p = gIL2.runtime_invoke(m, NULL, NULL, &exc); int a = 0;
    if (exc || !PhValid(p) || !PhIntExact(p, "actorID", &a)) return 0;
    return a > 0 ? a : 0;
}
static int PhHostActor(void) { return (IL2Ready() && PhMetaFind()) ? PhGetterActor(gPhHostM) : 0; }
static int PhMyActor(void)   { return (IL2Ready() && PhMetaFind()) ? PhGetterActor(gPhMe) : 0; }

// ---------- KICK (Photon's own CloseConnection; the game/Photon only honours the Master Client) ----------
static NSString *PhKick(NSString *sx) {
    if (gVer != 656 || !IL2Ready()) return @"Kick unavailable: needs the 6.5.6 build with il2cpp reflection";
    NSString *room = nil, *why = nil; NSDictionary *t = nil;
    for (NSDictionary *d in PhPlayersNow(&room, &why)) if ([d[@"id"] isEqual:sx]) t = d;
    if (!t) return @"Kick unavailable: that player is no longer in the room";
    if ([t[@"me"] boolValue]) return @"Kick unavailable: that is you";
    // v20.5: master-client status can't be read reliably on this build (see PhIsMaster), so it is no longer used to block the
    // attempt locally - CloseConnection itself checks it server-side and returns false / does nothing if you are not Master Client,
    // which PhKick already reports below. Attempting it is what the real game's own UI does too; it does not pre-check locally either.
    NSValue *pv = [t[@"ptr"] isKindOfClass:NSValue.class] ? t[@"ptr"] : nil; void *p = pv ? pv.pointerValue : NULL;
    if (!p) { int a = [t[@"actor"] intValue]; if (a > 0) p = PhPtrForActor(a); }   // v28.4: works without the named PhotonNetwork class too
    if (!p || !PhValid(p)) return @"Kick unavailable: this player has no live Photon player object";
    NSString *kw = nil; void *km = PhKickMethod(&kw);
    if (!km) return [@"Kick unavailable: " stringByAppendingString:kw ?: @"CloseConnection not found"];
    void *args[1] = { p }, *exc = NULL; void *r = gIL2.runtime_invoke(km, NULL, args, &exc);
    if (exc) return [@"Kick failed: " stringByAppendingString:PhExcMsg(exc)];
    int ok = 0; if (!r || !PhUnbox(r, &ok, 1)) return @"Kick: Photon returned nothing readable - check whether the player left";
    if (ok == 0) return @"Photon refused the kick (CloseConnection returned false: you are not Master Client, or that player is gone)";
    PhFeedAdd([NSString stringWithFormat:@"kick sent: %@ #%@ %@", sx, t[@"actor"], t[@"name"]]);
    return [NSString stringWithFormat:@"Kick sent: %@  actor #%@  %@", sx, t[@"actor"], t[@"name"]];
}

// ---------- pickup spawning: intentionally NOT implemented ----------
// v20.1 called PhotonNetwork.Instantiate / InstantiateSceneObject here, which creates objects on OTHER players' games. That is network
// spawning, so it was removed. This function never calls Photon and never reports success.
static NSString *PhDrop(NSString *prefab, int count, NSString *forSelID) {
    (void)prefab; (void)count; (void)forSelID;
    return @"Pickup spawning is unavailable by design: it would create objects on other players' games. Use 'Find pickup names' for read-only info.";
}

// ---------- read-only scans ----------
static NSString *PhKickVerify(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    NSMutableString *s = [NSMutableString stringWithString:@"[photon files v28.4] "]; void *pn = PhClass("PhotonNetwork");
    [s appendFormat:@"PhotonNetwork:%s PhotonPlayer:%s Player:%s | ", pn ? "found" : "missing", PhClass("PhotonPlayer") ? "found" : "missing", PhClass("Player") ? "found" : "missing"];
    if (pn) {
        [s appendFormat:@"inRoom=%s master=%d (1 yes, 0 no, -1 unknown) | ", PhCallAny(NULL, pn, kRoom) ? "yes" : "no", PhIsMaster()];
        void *it = NULL, *m; int c = 0;
        while ((m = gIL2.class_get_methods(pn, &it)) && c < 40) {
            const char *nm = gIL2.method_get_name(m); if (!nm) continue;
            if (strcasestr(nm, "CloseConnection") || strcasestr(nm, "kick") || strcasestr(nm, "DestroyPlayer")) {
                unsigned pc = gIL2.method_get_param_count(m); [s appendFormat:@"%s(%u, first=%@) ", nm, pc, pc ? (PhParamType(m, 0) ?: @"?") : @"-"]; c++; }
        }
        BOOL chk = NO; BOOL kick = PhFindMethod(pn, "CloseConnection", 1, 1, "Player", &chk) != NULL;
        [s appendFormat:@"| kick handler %s%s | ", kick ? "OK" : "NOT FOUND", (kick && !chk) ? " (param type unreadable)" : ""];
    } else [s appendString:@"kick handler NOT FOUND (no PhotonNetwork class) | "];
    { NSString *kw = nil; void *km = PhKickMethod(&kw);
      [s appendFormat:@"CloseConnection %s | metadata: %@ class/method=%@ / %@ | ", km ? "RESOLVED" : "NOT resolved", gPhMetaWhy ?: @"-", gPhKCls ?: @"-", gPhKMeth ?: @"-"];
      if (!km && kw) [s appendFormat:@"why: %@ | ", kw]; }
    { NSArray *sp = PhScrambledPlayers(); [s appendFormat:@"scrambled player list: %lu object(s) | %@ | ", (unsigned long)sp.count, gPhSclWhy ?: @"-"]; }
    NSDictionary *sel = PhSelected();
    [s appendFormat:@"selected: %@ | ", sel ? [NSString stringWithFormat:@"%@ actor #%@ ptr %s", sel[@"id"], sel[@"actor"], PhPtrForActor([sel[@"actor"] intValue]) ? "ok" : "none"] : @"none"];
    [s appendString:@"game-side names: "];
    __block int c2 = 0; NSMutableString *g = [NSMutableString string];
    PhEachClass(^(void *k, const char *cn) {
        void *it = NULL, *m;
        while (c2 < 30 && (m = gIL2.class_get_methods(k, &it))) {
            const char *nm = gIL2.method_get_name(m);
            if (nm && (strcasestr(nm, "kick") || strcasestr(nm, "removeplayer"))) { [g appendFormat:@"%s::%s/%u, ", cn, nm, gIL2.method_get_param_count(m)]; c2++; }
        }
    });
    [s appendString:g.length ? g : @"none"];
    [s appendString:@" | (game-side kick code is only listed, never called)"];
    return s;
}
// Lists live objects that look like pickups (jetpack / cash / coin / money / pickup / loot / bonus). READ-ONLY information.
static NSString *PhPickupScan(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    static const char *terms[] = { "jetpack", "cash", "coin", "money", "pickup", "loot", "bonus" };
    NSMutableString *s = [NSMutableString string]; NSMutableSet *seen = [NSMutableSet set];
    void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, NO); int c = 0;
    gPhSugJet = gPhSugCash = nil;
    for (long long i = 0; i < n && arr && c < 50; i++) {
        void *o = ArrAt(arr, i); if (!o) continue;
        NSString *cls = ObjClassName(o); if ([cls isEqualToString:@"JetpackBehavior"]) continue;
        void *go = GOOf(o); NSString *nm = go ? NameOf(go) : @"?";
        NSString *lc = [cls lowercaseString], *ln = [nm lowercaseString]; BOOL hit = NO;
        for (size_t t = 0; t < sizeof terms / sizeof *terms && !hit; t++) hit = [lc containsString:@(terms[t])] || [ln containsString:@(terms[t])];
        if (!hit) continue;
        NSString *key = [NSString stringWithFormat:@"%@|%@", cls, nm]; if ([seen containsObject:key]) continue; [seen addObject:key];
        BOOL clone = [nm hasSuffix:@"(Clone)"];
        NSString *base = clone ? [nm substringToIndex:nm.length - 7] : nm;
        if (!gPhSugJet && [ln containsString:@"jet"]) gPhSugJet = base;
        if (!gPhSugCash && ([ln containsString:@"cash"] || [ln containsString:@"money"] || [ln containsString:@"coin"])) gPhSugCash = base;
        [s appendFormat:@"%@ / '%@' %@ | ", cls, nm, clone ? @"(live clone)" : @"(prefab or scene original)"]; c++;
    }
    [s appendFormat:@"-> names seen: jetpack='%@' cash='%@' (information only; nothing is spawned)", gPhSugJet ?: @"-", gPhSugCash ?: @"-"];
    return c ? s : @"No pickup-like objects loaded right now - be in a mission where jetpacks/cash exist, then scan again";
}

// ---------- text ----------
static NSString *PhRoomHeader(void) {
    if (!gPhRoom.length) return @"CURRENT MATCH\nNot in a match. Join one and the players show up here in real time.";
    NSMutableString *s = [NSMutableString stringWithFormat:@"CURRENT MATCH: %@   (%lu players) - tap a player to select\n", gPhRoom, (unsigned long)gPhPlayers.count];
    if (gPhWhy) [s appendString:gPhWhy];
    return s;
}
__attribute__((unused)) static NSString *PhSelText(void) {
    NSDictionary *d = PhSelected(); int m = PhIsMaster();
    NSString *ms = m == 1 ? @"you are Master Client - kick available"
                 : m == 0 ? @"PhotonNetwork says you are NOT Master Client - Photon will refuse the kick"
                          : @"Master Client status unknown on this build - kick will still be tried; Photon itself decides and the result is shown";
    if (!d) return [NSString stringWithFormat:@"SELECTED: none\n%@", ms];
    NSString *extra = [d[@"actor"] intValue] > 0 ? @"" : @"  (no actor ID: on-screen list only)";
    return [NSString stringWithFormat:@"SELECTED: %@  actor #%@  %@%@\n%@", d[@"id"], d[@"actor"], d[@"name"], extra, ms];
}
static NSString *PhReportText2(void) {
    NSMutableString *s = [NSMutableString stringWithString:PhReportText()];
    [s appendString:@"\n\nPLAYERS (SX ID / actor / name):\n"];
    for (NSDictionary *d in gPhPlayers) [s appendFormat:@"%@  #%@  %@%@%@\n", d[@"id"], d[@"actor"], d[@"name"], [d[@"master"] boolValue] ? @"  [host]" : @"", [d[@"me"] boolValue] ? @"  (you)" : @""];
    return s;
}
