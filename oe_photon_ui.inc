// oe_photon_ui.inc - ObjEditor v20.2 "Photon Host" tab (page index 7).  Include INSIDE @implementation OEPanel:  #import "oe_photon_ui.inc"
// Needs these ivars in @interface OEPanel (already there):  UILabel *_phLobby, *_phRoom, *_phFeed; CGFloat _phTop;
// All other state lives in static variables in oe_photon.h / oe_photon_host.h (which oe_photon.h imports), so the main file needs no
// other changes. Because this .inc is imported inside @implementation, oe_photon.h MUST be imported earlier in the file.
- (UILabel *)phLabelPg:(int)pg {
    UIScrollView *sv = _scrolls[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, _cy[pg], _cw - 4, 20)];
    l.numberOfLines = 0; l.font = [UIFont monospacedSystemFontOfSize:10 weight:UIFontWeightMedium]; l.text = @"";
    [sv addSubview:l]; [_texts addObject:l]; return l;
}
- (void)phSetTitle:(UIButton *)b text:(NSString *)t {
    for (UIView *v in b.subviews) if ([v isKindOfClass:UILabel.class]) ((UILabel *)v).text = t;
}
- (void)phLog:(NSString *)s {
    [self setInfo:s];
    [self addLog:s.length > 90 ? [s substringToIndex:90] : s on:YES];
}
- (void)phDump:(NSString *)s {
    for (NSUInteger i = 0; i < s.length; i += 60) [self addLog:[s substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, s.length - i))] on:YES];
}
- (void)phPick:(int)i {
    NSDictionary *d = i < (int)gPhPlayers.count ? gPhPlayers[i] : nil;
    gPhSelID = d[@"id"]; gPhArmID = nil;
    [self setInfo:d ? [NSString stringWithFormat:@"Selected %@  actor #%@  %@", d[@"id"], d[@"actor"], d[@"name"]] : @"Nothing there"];
    [self phRefresh];
}
// v28.3: one tap kicks (the old "tap twice within 0.1 s" arming was impossible to hit). A 0.35 s debounce stops accidental double fires;
// the button flashes SENT (green) or FAILED (orange + shake) and the full reason goes to the info bar + Log tab.
- (BOOL)phOnScreen {
    if (_page != 7 || !self.window || self.window.hidden) return NO;
    for (UIView *v = self; v; v = v.superview) if (v.hidden || v.alpha < 0.01) return NO;
    return YES;
}
- (void)phKickRun:(NSString *)sx btn:(PhKickButton *)btn {
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - gPhArmT < 0.35) return;
    gPhArmT = now; gPhArmID = sx;
    NSString *r = PhKick(sx);
    [self phLog:r];
    BOOL ok = [r hasPrefix:@"Kick sent"];
    [btn flash:ok ? @"SENT" : @"FAILED" ok:ok];
    [self phRefresh];
}
- (void)phKickTap {
    NSDictionary *d = PhSelected();
    if (!d) { [self setInfo:@"Select a player first (tap one in the list)"]; return; }
    [self phKickRun:gPhSelID btn:nil];
}
- (void)phKickRow:(int)i {
    if (i < 0 || i >= (int)gPhPlayers.count) { [self phLog:@"Kick not sent: player row is no longer available; refresh the list."]; return; }
    NSDictionary *d = gPhPlayers[i];
    if (![d[@"id"] isKindOfClass:NSString.class] || [d[@"me"] boolValue]) { [self phLog:@"Kick not sent: invalid player selection."]; return; }
    [self phKickRun:d[@"id"] btn:(i < (int)gPhKickBtns.count ? gPhKickBtns[i] : nil)];
}
- (void)phMsgRow:(int)i {
    if (i >= (int)gPhPlayers.count) return;
    NSDictionary *d = gPhPlayers[i];
    if ([d[@"me"] boolValue]) { [self setInfo:@"That's you"]; return; }
    NSValue *pv = [d[@"ptr"] isKindOfClass:NSValue.class] ? d[@"ptr"] : nil; void *p = pv ? pv.pointerValue : NULL;
    if ((!p || !PhValid(p)) && [d[@"actor"] intValue] > 0) p = PhPtrForActor([d[@"actor"] intValue]);
    if (!p) { [self setInfo:@"Can't message: no live Photon player object for this row"]; return; }
    [self phLog:PhChatSend(kPhChatText, p)];
}
- (void)buildPhotonPage {
    __unsafe_unretained OEPanel *me = self; const int pg = 7;
    [self note:@"PHOTON HOST: live lobby stats + the players of your match with Photon actor number and a permanent SX- ID. Tap a player to select. KICK uses Photon's own CloseConnection and only works while YOU are Master Client; otherwise it says why it is unavailable. Pickup spawning is not offered." pg:pg];
    [self check:@"Live monitor (updates only while this tab is open)" pg:pg on:gPhOn act:^(BOOL on) {
        gPhOn = on; [me setInfo:on ? @"Photon Host monitor ON" : @"Photon Host monitor OFF"]; [me phRefresh]; }];
    [self action:@"Refresh now" pg:pg act:^{ PhPollRoom(); PhLobbyRead(); [me phRefresh]; [me setInfo:@"Photon Host refreshed"]; }];
    [self action:@"Copy players + actor IDs + lobby report" pg:pg act:^{
        UIPasteboard.generalPasteboard.string = PhReportText2(); [me setInfo:@"Photon Host report copied"]; }];
    [self action:@"Photon diagnostics (writes to the Log tab)" pg:pg act:^{ [me phDump:PhDiag()]; [me setInfo:@"Photon diagnostics done - see Log tab"]; }];
    [self action:@"Verify kick handler (writes to the Log tab)" pg:pg act:^{ [me phDump:PhKickVerify()]; [me setInfo:@"Handler check done - see Log tab"]; }];
    [self action:@"Find pickup names (read-only, be in a mission)" pg:pg act:^{
        [me phDump:PhPickupScan()]; [me setInfo:@"Pickup scan done - see Log tab (nothing was spawned)"]; }];
    _phTop = _cy[pg];
    gPhLayout = [NSMutableArray array]; gPhPool = [NSMutableArray array];
    _phLobby = [self phLabelPg:pg]; _phRoom = [self phLabelPg:pg]; _phFeed = [self phLabelPg:pg]; gPhSelL = [self phLabelPg:pg];
    [gPhLayout addObject:_phLobby]; [gPhLayout addObject:_phRoom];
    [gPhLayout addObject:[self check:@"Broadcast \"SoftwareX is superior!\" to room chat (every 0.1 s)" pg:pg on:gPhChatOn act:^(BOOL on) {
        gPhChatOn = on; gPhChatAt = 0; [me setInfo:on ? @"Chat broadcast ON (uses the current guessed RPC name)" : @"Chat broadcast OFF"]; }]];
    [gPhLayout addObject:[self action:@"Try next chat RPC name" pg:pg act:^{
        gPhChatNamePick = (gPhChatNamePick + 1) % N_CHAT_GUESSES;
        [me setInfo:[NSString stringWithFormat:@"Now trying RPC name \"%s\" (%d of %lu)", kChatNameGuesses[gPhChatNamePick], gPhChatNamePick + 1, (unsigned long)N_CHAT_GUESSES]]; }]];
    [gPhLayout addObject:[self action:@"Chat RPC diagnostics (writes to the Log tab)" pg:pg act:^{ [me phDump:PhChatDiag()]; [me setInfo:@"Chat diagnostics done - see Log tab"]; }]];
    gPhNameLbls = [NSMutableArray array]; gPhKickBtns = [NSMutableArray array]; gPhMsgBtns = [NSMutableArray array];
    for (int i = 0; i < 16; i++) {   // player rows (reused every refresh): name + inline Kick + inline Msg
        int idx = i;
        UIView *row = [[UIView alloc] initWithFrame:CGRectMake(0, 0, _cw, 34)]; row.hidden = YES;
        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectMake(4, 0, _cw - 4 - 172, 34)];
        lbl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; lbl.textColor = cTxt();
        lbl.adjustsFontSizeToFitWidth = YES; lbl.minimumScaleFactor = 0.6; [row addSubview:lbl]; [_texts addObject:lbl];
        PhKickButton *kickBtn = [[PhKickButton alloc] initWithFrame:CGRectMake(_cw - 168, 0, 94, 34)];
        kickBtn.onTap = ^{ [me phKickRow:idx]; }; [row addSubview:kickBtn];
        OEBtn *msgBtn  = [self miniBtn:@"Msg"  frame:CGRectMake(_cw - 70, 0, 66, 34) in:row act:^{ [me phMsgRow:idx]; }];
        [_boxes addObject:msgBtn]; [_stepBtns addObject:msgBtn];
        [_scrolls[pg] addSubview:row];
        [gPhNameLbls addObject:lbl]; [gPhKickBtns addObject:kickBtn]; [gPhMsgBtns addObject:msgBtn];
        [gPhPool addObject:row]; [gPhLayout addObject:row];
    }
    [gPhLayout addObject:[self action:@"Drop pickups (unavailable by design)" pg:pg act:^{ [me phLog:PhDrop(nil, 0, gPhSelID)]; }]];
    [gPhLayout addObject:_phFeed];
    gPhUI = ^{ [me phRefresh]; };
    gPhOpen = ^BOOL{ return [me phOnScreen]; };
    [self applyTheme];
    [self phRefresh];
}
- (void)phRefresh {
    if (_page != 7 || !_phLobby || !gPhLayout) return;
    UIScrollView *sv = _scrolls[7];
    for (int i = 0; i < (int)gPhPool.count; i++) {
        UIView *row = gPhPool[i];
        if (i < (int)gPhPlayers.count) {
            NSDictionary *d = gPhPlayers[i];
            ((UILabel *)gPhNameLbls[i]).text = [NSString stringWithFormat:@"%@  #%@  %@%@%@", d[@"id"], d[@"actor"], d[@"name"], [d[@"master"] boolValue] ? @"  [host]" : @"", [d[@"me"] boolValue] ? @"  (you)" : @""];
            [(PhKickButton *)gPhKickBtns[i] setKickable:![d[@"me"] boolValue] && ([d[@"ptr"] isKindOfClass:NSValue.class] || [d[@"actor"] intValue] > 0)];
            row.hidden = NO;
        } else row.hidden = YES;
    }
    _phLobby.text = PhLobbyText(); _phRoom.text = PhRoomHeader(); _phFeed.text = PhFeedText();
    CGFloat y = _phTop;
    for (UIView *v in gPhLayout) {
        if (v.hidden) continue;
        if ([v isKindOfClass:UILabel.class]) {
            CGSize s = [(UILabel *)v sizeThatFits:CGSizeMake(_cw - 4, CGFLOAT_MAX)];
            v.frame = CGRectMake(4, y, _cw - 4, s.height); y += s.height + 10;
        } else { v.frame = CGRectMake(0, y, _cw, 34); y += 38; }
    }
    _cy[7] = y; sv.contentSize = CGSizeMake(_cw, y + 8); [self updBar:7];
}
