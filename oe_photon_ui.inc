// oe_photon_ui.inc - ObjEditor v20.0 "Photon Host" tab (page index 7).  Include INSIDE @implementation OEPanel:  #import "oe_photon_ui.inc"
// Needs these ivars in @interface OEPanel:  UILabel *_phLobby, *_phRoom, *_phFeed; CGFloat _phTop;
- (UILabel *)phLabelPg:(int)pg {
    UIScrollView *sv = _scrolls[pg];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, _cy[pg], _cw - 4, 20)];
    l.numberOfLines = 0; l.font = [UIFont monospacedSystemFontOfSize:10 weight:UIFontWeightMedium]; l.text = @"";
    [sv addSubview:l]; [_texts addObject:l]; return l;
}
- (void)buildPhotonPage {
    __unsafe_unretained OEPanel *me = self; const int pg = 7;
    [self note:@"PHOTON HOST (read-only): Photon's public lobby stats (players online, open rooms, rooms + players per game mode) and the players of the match YOU are in, each with a permanent SX- ID (saved on this device; the same player always gets the same ID). Photon only gives a client the names of the room it joined, so other rooms show counts only. Lobby numbers refresh while you are on the lobby / room-list screen." pg:pg];
    [self check:@"Live monitor (read-only, polls once a second)" pg:pg on:gPhOn act:^(BOOL on) {
        gPhOn = on; [me setInfo:on ? @"Photon Host monitor ON" : @"Photon Host monitor OFF"]; [me phRefresh]; }];
    [self action:@"Refresh now" pg:pg act:^{ PhPollRoom(); PhLobbyRead(); [me phRefresh]; [me setInfo:@"Photon Host refreshed"]; }];
    [self action:@"Copy players + IDs + lobby report" pg:pg act:^{
        UIPasteboard.generalPasteboard.string = PhReportText(); [me setInfo:@"Photon Host report copied"]; }];
    [self action:@"Photon diagnostics (writes to the Log tab)" pg:pg act:^{
        NSString *s = PhDiag();
        for (NSUInteger i = 0; i < s.length; i += 60) [me addLog:[s substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, s.length - i))] on:YES];
        [me setInfo:@"Photon diagnostics done - see Log tab"]; }];
    _phTop = _cy[pg];
    _phLobby = [self phLabelPg:pg]; _phRoom = [self phLabelPg:pg]; _phFeed = [self phLabelPg:pg];
    gPhUI = ^{ [me phRefresh]; };
    [self phRefresh];
}
- (void)phRefresh {
    if (_page != 7 || !_phLobby) return;
    UIScrollView *sv = _scrolls[7];
    NSArray *ls = @[_phLobby, _phRoom, _phFeed], *tx = @[PhLobbyText(), PhRoomText(), PhFeedText()];
    CGFloat y = _phTop;
    for (int i = 0; i < 3; i++) {
        UILabel *l = ls[i]; l.text = tx[i];
        CGSize s = [l sizeThatFits:CGSizeMake(_cw - 4, CGFLOAT_MAX)];
        l.frame = CGRectMake(4, y, _cw - 4, s.height); y += s.height + 12;
    }
    _cy[7] = y; sv.contentSize = CGSizeMake(_cw, y + 8); [self updBar:7];
}
