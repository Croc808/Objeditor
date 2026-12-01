#!/usr/bin/env python3
"""
patch_tweak.py  -  fixes the one-line Tweak.xm and applies the v18.9 UI changes.

Usage:   python3 patch_tweak.py [path/to/Tweak.xm]      (default: Tweak.xm)

Step 1  Un-wraps / un-escapes the file so it is real multi-line Objective-C again
        (handles the {"language": ..., "code": "..."} wrapper AND a raw string full of \\n and \\").
Step 2  Applies: 8 new animated/rainbow themes (incl. RGB Outline + Woodland Camo), the animated
        rainbow border, and the redesigned always-centered "Welcome to SoftwareX" login screen.

Safe: if any anchor in your file is missing or ambiguous it prints what failed and writes NOTHING.
Running it twice is harmless (it skips the patch step if the themes are already there).
"""
import json, re, sys

PATH = sys.argv[1] if len(sys.argv) > 1 else "Tweak.xm"
src = open(PATH, encoding="utf-8").read().replace("\r\n", "\n")

# ----------------------------------------------------------------------------------------------
# Step 1: unwrap / unescape
# ----------------------------------------------------------------------------------------------
ESC = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\", "/": "/"}
def dec(s):
    return re.sub(r'\\(["\\/ntr])', lambda m: ESC[m.group(1)], s)

def unwrap(s):
    t = s.strip()
    if t.startswith("{") and '"code"' in t[:300]:
        try:
            return json.loads(t)["code"]
        except Exception:
            i = t.find('"code"'); j = t.find('"', t.find(":", i) + 1)
            body = re.sub(r'"\s*}\s*$', "", t[j + 1:])
            return dec(body)
    if t.count("\n") < 20 and t.count("\\n") > 50:      # raw escaped string, no JSON wrapper
        body = dec(t)
        if body.rstrip().endswith('}"'):
            body = body.rstrip()[:-1]
        return body
    return s                                            # already normal multi-line code

s = unwrap(src)
if not s.lstrip().startswith(("//", "#", "/*")):         # a pasted copy can lose the leading "//"
    s = "// " + s.lstrip()
if not s.endswith("\n"):
    s += "\n"

# ----------------------------------------------------------------------------------------------
# Step 2: patch blocks
# ----------------------------------------------------------------------------------------------
B_NAMES = r"""#define TH_RGBOUT 7
#define TH_CAMO 8
#define TH_RAINSHIFT 9
#define TH_AURORA 10
#define TH_INFERNO 11
#define TH_MATRIX 12
#define TH_CYBER 13
#define NTHEMES 14
static NSString *const kThemeNames[NTHEMES] = { @"Dark", @"Light", @"Navy", @"Red", @"Purple", @"Green", @"Custom (hex)",
    @"RGB Outline", @"Woodland Camo", @"Rainbow Shift", @"Aurora", @"Inferno", @"Matrix", @"Cyber Neon" };"""

B_ENGINE = r"""static CGFloat gPhase;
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
"""

B_TITLE = r"""static UIColor *cTitle(void) { UIColor *e = ThemeExt(7); return e ?: cAccent(); }
"""

B_BORDER = r"""@interface OEBorder : UIView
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

"""

B_APPLY = r"""- (void)applyTheme {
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
"""

B_GATE = r"""@interface OEGate : UIView <UITextFieldDelegate> @end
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
"""

# ----------------------------------------------------------------------------------------------
# apply
# ----------------------------------------------------------------------------------------------
errors = []
def count(old):
    return s.count(old)

def need_one(old, label):
    n = count(old)
    if n != 1:
        errors.append(f"  - {label}: expected exactly 1 match, found {n}")
        return False
    return True

if "TH_RGBOUT" in s:
    print("Themes/login already patched - only the unescape step was needed.")
else:
    NAMES_OLD = 'static NSString *const kThemeNames[6] = { @"Dark", @"Light", @"Navy", @"Red", @"Purple", @"Green" };'
    CTX = {
        "cBg": 0, "cSide": 1, "cBox": 2, "cTxt": 3, "cSel": 4, "cThumb": 5, "cAccent": 6,
    }
    ok = need_one(NAMES_OLD, "kThemeNames line")
    for fn in CTX:
        ok &= need_one(f"static UIColor *{fn}(void) {{\n    switch (gTheme) {{", f"{fn}() header")
    ok &= need_one("static UIImage *ThumbImg(void) {", "ThumbImg()")
    ok &= need_one("@interface OEBtn : UIButton", "@interface OEBtn")
    ok &= need_one("- (void)applyTheme {", "-applyTheme")
    ok &= need_one("- (void)styleTabs {", "-styleTabs")
    ok &= need_one("@interface OEGate", "@interface OEGate")
    ok &= need_one("%ctor", "%ctor")
    ok &= need_one("if (gTheme < 0 || gTheme > TH_CUSTOM) gTheme = 0;", "ctor theme clamp")
    n_for1 = len(re.findall(r"for \(int i = 0; i < 6; i\+\+\) \{\s*int idx = i;", s))
    n_for2 = len(re.findall(r"for \(int j = 0; j < 6; j\+\+\) \{ OEBtn \*o = _themeChecks\[j\];", s))
    if n_for1 != 1: errors.append(f"  - theme-button creation loop: expected 1, found {n_for1}")
    if n_for2 != 2: errors.append(f"  - _themeChecks loops (setThemeIndex/applyHex): expected 2, found {n_for2}")

    if not errors:
        a = s.index("@interface OEGate"); b = s.index("%ctor", a)
        if s[a:b].count("@implementation") != 1:
            errors.append("  - the text between @interface OEGate and %ctor has more than just the OEGate class")
    if not errors:
        a = s.index("- (void)applyTheme {"); b = s.index("- (void)styleTabs {", a)
        s = s[:a] + B_APPLY + s[b:]
        a = s.index("@interface OEGate"); b = s.index("%ctor", a)
        s = s[:a] + B_GATE + "\n" + s[b:]
        s = s.replace(NAMES_OLD, B_NAMES)
        for fn, idx in CTX.items():
            s = s.replace(f"static UIColor *{fn}(void) {{\n    switch (gTheme) {{",
                          f"static UIColor *{fn}(void) {{\n    {{ UIColor *e = ThemeExt({idx}); if (e) return e; }}\n    switch (gTheme) {{")
        s = s.replace("static UIColor *cBg(void) {", B_ENGINE + "static UIColor *cBg(void) {", 1)
        s = s.replace("static UIImage *ThumbImg(void) {", B_TITLE + "static UIImage *ThumbImg(void) {", 1)
        s = s.replace("@interface OEBtn : UIButton", B_BORDER + "@interface OEBtn : UIButton", 1)
        s = re.sub(r"(for \(int i = 0; i < )6(; i\+\+\) \{\s*int idx = i;)", r"\1NTHEMES\2", s)
        s = re.sub(r"for \(int j = 0; j < 6; j\+\+\) \{ OEBtn \*o = _themeChecks\[j\];",
                   "for (int j = 0; j < NTHEMES; j++) { OEBtn *o = _themeChecks[j];", s)
        s = s.replace("if (gTheme < 0 || gTheme > TH_CUSTOM) gTheme = 0;", "if (gTheme < 0 || gTheme >= NTHEMES) gTheme = 0;")
        s = s.replace("// v18.8: Two fixes.",
                      "// v18.9: UI only - 8 new animated/rainbow themes (RGB Outline, Woodland Camo, Rainbow Shift, Aurora, Inferno, Matrix, Cyber Neon),\n"
                      "//   animated rainbow border, and a redesigned always-centered \"Welcome to SoftwareX\" login with animated rainbow corners.\n"
                      "// v18.8: Two fixes.", 1)

if errors:
    print("NOTHING WAS WRITTEN. These anchors didn't match your file:")
    print("\n".join(errors))
    print("Send me this message and I'll adjust the script.")
    sys.exit(1)

open(PATH, "w", encoding="utf-8", newline="\n").write(s)
print(f"OK: wrote {PATH}  ({s.count(chr(10))} lines)")
o, c = s.count("{"), s.count("}")
if o != c:
    print(f"note: '{{' count {o} vs '}}' count {c} - braces inside string literals can cause this; the compiler is the real check.")
