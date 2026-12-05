// oe_photon_ui.inc - ObjEditor v20.1 "Photon Host" tab (page index 7).  Include INSIDE @implementation OEPanel:  #import "oe_photon_ui.inc"
// Needs these ivars in @interface OEPanel (already there):  UILabel *_phLobby, *_phRoom, *_phFeed; CGFloat _phTop;
// All other state lives in static variables in oe_photon_host.h, so the main file needs no changes.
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
- (void)phKickTap {
    NSDictionary *d = PhSelected();
    if (!d) { [self setInfo:@"Select a player first (tap one in the list)"]; return; }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if ([gPhArmID isEqual:gPhSelID] && now - gPhArmT < 5.0) {
        gPhArmID = nil; [self phLog:PhKick(gPhSelID)]; [self phRefresh]; return;
    }
    gPhArmID = gPhSelID; gPhArmT = now;
    [self setInfo:[NSString stringWithFormat:@"Tap Kick again within 5 s to kick %@ (actor #%@)", d[@"name"], d[@"actor"]]];
}
- (void)phDrop:(int)kind {   // 0 = jetpack, 1 = cash
    UITextField *tf = kind ? gPhCashTf : gPhJetTf; NSString *key = kind ? @"oe_ph_cash" : @"oe_ph_jet";
    NSString *name = [tf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    [self endEditing:YES];
    if (name.length) [NSUserDefaults.standardUserDefaults setObject:name forKey:key];
    int count = kind ? MAX(1, MIN(25, gPhCashNTf.text.intValue)) : 1;
    [self phLog:PhDrop(name, count, gPhSelID)];
}
- (void)buildPhotonPage {
    __unsafe_unretained OEPanel *me = self; const int pg = 7;
    [self note:@"PHOTON HOST: live lobby stats + the players of your match, each with its Photon actor number and a permanent SX- ID. Tap a player to select them. KICK uses Photon's own CloseConnection and only works while YOU are Master Client (Photon ignores anyone else). DROP spawns a jetpack / cash pickup for everyone through Photon, so the prefab name must be one the game keeps in its Resources folder - use 'Find pickup prefab names' in a mission first." pg:pg];
    [self check:@"Live monitor (polls once a second)" pg:pg on:gPhOn act:^(BOOL on) {
        gPhOn = on; [me setInfo:on ? @"Photon Host monitor ON" : @"Photon Host monitor OFF"]; [me phRefresh]; }];
    [self action:@"Refresh now" pg:pg act:^{ PhPollRoom(); PhLobbyRead(); [me phRefresh]; [me setInfo:@"Photon Host refreshed"]; }];
    [self action:@"Copy players + actor IDs + lobby report" pg:pg act:^{
        UIPasteboard.generalPasteboard.string = PhReportText2(); [me setInfo:@"Photon Host report copied"]; }];
    [self action:@"Photon diagnostics (writes to the Log tab)" pg:pg act:^{ [me phDump:PhDiag()]; [me setInfo:@"Photon diagnostics done - see Log tab"]; }];
    [self action:@"Verify kick + spawn handlers (writes to the Log tab)" pg:pg act:^{ [me phDump:PhKickVerify()]; [me setInfo:@"Handler check done - see Log tab"]; }];
    [self action:@"Find pickup prefab names (be in a mission)" pg:pg act:^{
        [me phDump:PhPickupScan()];
        if (gPhSugJet.length && !gPhJetTf.text.length) gPhJetTf.text = gPhSugJet;
        if (gPhSugCash.length && !gPhCashTf.text.length) gPhCashTf.text = gPhSugCash;
        [me setInfo:@"Pickup scan done - see Log tab (matching names were filled in)"]; }];
    _phTop = _cy[pg];
    gPhLayout = [NSMutableArray array]; gPhPool = [NSMutableArray array];
    _phLobby = [self phLabelPg:pg]; _phRoom = [self phLabelPg:pg]; _phFeed = [self phLabelPg:pg]; gPhSelL = [self phLabelPg:pg];
    [gPhLayout addObject:_phLobby]; [gPhLayout addObject:_phRoom];
    for (int i = 0; i < 16; i++) {   // player rows (reused every refresh)
        OEBtn *b = [self rowWithTitle:@"" pg:pg on:NO]; int idx = i;
        b.act = ^{ [me phPick:idx]; }; b.hidden = YES;
        [gPhPool addObject:b]; [gPhLayout addObject:b];
    }
    [gPhLayout addObject:gPhSelL];
    [gPhLayout addObject:[self action:@"Kick selected player (Master Client only - tap twice)" pg:pg act:^{ [me phKickTap]; }]];
    [gPhLayout addObject:[self action:@"Copy selected player's SX ID + actor ID" pg:pg act:^{
        NSDictionary *d = PhSelected(); if (!d) { [me setInfo:@"Select a player first"]; return; }
        UIPasteboard.generalPasteboard.string = [NSString stringWithFormat:@"%@ actor #%@ %@", d[@"id"], d[@"actor"], d[@"name"]];
        [me setInfo:@"Copied SX ID + actor ID"]; }]];
    UIScrollView *sv = _scrolls[pg];
    gPhJetTf = [self nameField:CGRectMake(0, 0, _cw, 30) hint:@"Jetpack pickup prefab name" tag:200 in:sv];
    gPhJetTf.text = [NSUserDefaults.standardUserDefaults stringForKey:@"oe_ph_jet"];
    gPhCashTf = [self nameField:CGRectMake(0, 0, _cw, 30) hint:@"Cash pickup prefab name" tag:200 in:sv];
    gPhCashTf.text = [NSUserDefaults.standardUserDefaults stringForKey:@"oe_ph_cash"];
    gPhCashNTf = [self nameField:CGRectMake(0, 0, _cw, 30) hint:@"How many cash pickups (1-25)" tag:200 in:sv];
    gPhCashNTf.keyboardType = UIKeyboardTypeNumberPad; gPhCashNTf.text = @"5";
    [gPhLayout addObject:[self check:@"Spawn as room scene object (stays for everyone, Master Client only)" pg:pg on:NO act:^(BOOL on) { gPhScene = on; }]];
    [gPhLayout addObject:gPhJetTf];
    [gPhLayout addObject:[self action:@"Drop jetpack pickup (at selected player, else in front of you)" pg:pg act:^{ [me phDrop:0]; }]];
    [gPhLayout addObject:gPhCashTf]; [gPhLayout addObject:gPhCashNTf];
    [gPhLayout addObject:[self action:@"Drop cash pickups (at selected player, else in front of you)" pg:pg act:^{ [me phDrop:1]; }]];
    [gPhLayout addObject:_phFeed];
    gPhUI = ^{ [me phRefresh]; };
    [self applyTheme];
    [self phRefresh];
}
- (void)phRefresh {
    if (_page != 7 || !_phLobby || !gPhLayout) return;
    UIScrollView *sv = _scrolls[7];
    if (gPhSelID && !PhSelected()) gPhSelID = nil;   // the selected player left
    for (int i = 0; i < (int)gPhPool.count; i++) {
        OEBtn *b = gPhPool[i];
        if (i < (int)gPhPlayers.count) {
            NSDictionary *d = gPhPlayers[i];
            [self phSetTitle:b text:[NSString stringWithFormat:@"%@  #%@  %@%@%@", d[@"id"], d[@"actor"], d[@"name"], [d[@"master"] boolValue] ? @"  [host]" : @"", [d[@"me"] boolValue] ? @"  (you)" : @""]];
            b.hidden = NO; b.selected = [d[@"id"] isEqual:gPhSelID]; [self styleCheck:b];
        } else b.hidden = YES;
    }
    _phLobby.text = PhLobbyText(); _phRoom.text = PhRoomHeader(); gPhSelL.text = PhSelText(); _phFeed.text = PhFeedText();
    CGFloat y = _phTop;
    for (UIView *v in gPhLayout) {
        if (v.hidden) continue;
        if ([v isKindOfClass:UILabel.class]) {
            CGSize s = [(UILabel *)v sizeThatFits:CGSizeMake(_cw - 4, CGFLOAT_MAX)];
            v.frame = CGRectMake(4, y, _cw - 4, s.height); y += s.height + 10;
        } else if ([v isKindOfClass:UITextField.class]) { v.frame = CGRectMake(0, y, _cw, 30); y += 34; }
        else { v.frame = CGRectMake(0, y, _cw, 34); y += 38; }
    }
    _cy[7] = y; sv.contentSize = CGSizeMake(_cw, y + 8); [self updBar:7];
}
