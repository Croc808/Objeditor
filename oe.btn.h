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
