#!/usr/bin/env python3
# usage: python3 patch_objeditor.py YourMenu.xm   -> writes YourMenu.patched.xm
import sys, os
src = sys.argv[1]; s = open(src, encoding="utf-8").read()
def sub(a, b, new="", keep_end=True):
    global s
    i = s.find(a); j = s.find(b, i + len(a)) if i >= 0 else -1
    if i < 0 or j < 0: sys.exit("Anchor not found: %r ... %r" % (a, b))
    s = s[:i] + new + s[j if keep_end else j + len(b):]
def rep(old, new):
    global s
    if old not in s: sys.exit("Not found: %r" % old)
    s = s.replace(old, new, 1)

rep('#import "oe_sky.h"\n', ''); rep('#import "oe_skydiag.h"\n', '')
sub('// v19.6: persistent sky + fog (defined', 'static void Enforce(void)', 'static void OEEmoteTick(void);\n')
rep('    SkyTick();\n', '')
sub('    SkyPersistTick();', '    tick++;')
rep('    PhotonHostTick();\n', '    PhotonHostTick();\n    OEEmoteTick();\n')
sub('// Sky options. Day / Morning', 'static void *gCollider;')
sub("// Moves the sky code's step-by-step", '- (void)clearLog {')
sub('// v19.6: i: 0 Day', '- (void)tpEnemy {')
rep('_skyChecks, ', ''); rep('_skyChecks = [NSMutableArray array]; ', '')
rep('#define NPAGES 8', '#import "oe_emotes.h"\n#define NPAGES 8')

rep('static void FastTick(void) { ', 'static void OEMoveTick(void);\nstatic void FastTick(void) { OEMoveTick(); ')

ui = r'''    // ==== World tab (pg:4): effects + emotes ====
    [self note:@"EFFECTS: shown on you, and sent to other players with 0 damage. MOVES: everyone sees them. EMOTES: you, plus friends with this mod if sharing is on. For prison emotes, visit the prison map once per game launch." pg:4];
    for (int i = 0; i < 3; i++)
        [self check:@(kFx[i].label) pg:4 on:NO act:^(BOOL on) {
            gFx[i] = on; gFxSent[i] = 0; if (!on) FxClear(i);
            [me setInfo:[NSString stringWithFormat:@"%s %@", kFx[i].label, on ? @"ON" : @"OFF (gone for others within 3 s)"]]; }];
    [self action:@"Others can't see effects? Try next RPC method" pg:4 act:^{
        gRpcPick++; memset(gFxSent, 0, sizeof gFxSent); [me setInfo:[NSString stringWithFormat:@"Now using RPC choice %d (last: %@)", gRpcPick + 1, gRpcMsg]]; }];
    [self action:@"Effect send status" pg:4 act:^{ [me logStr:gRpcMsg]; [me setInfo:gRpcMsg]; }];
    [self check:@"Share emotes with mod friends (adds a hidden tag to your name)" pg:4 on:NO act:^(BOOL on) {
        gShare = on; SendTag(on ? gEmote : -1); [me setInfo:on ? @"Sharing ON (friends need it on too)" : @"Sharing OFF"]; }];
    NSMutableArray *moveBtns = [NSMutableArray array];
    for (int i = 0; i < 3; i++)
        [moveBtns addObject:[self check:[@"Move (everyone sees): " stringByAppendingString:@(kMoves[i])] pg:4 on:NO act:^(BOOL on) {
            for (int j = 0; j < 3; j++) if (j != i) { OEBtn *o = moveBtns[j]; o.selected = NO; [me styleCheck:o]; }
            gMove = on ? i : -1; gMoveP = NULL; }]];
    NSMutableArray *emoteBtns = [NSMutableArray array];
    for (int i = 0; i < NEMOTE; i++) {
        OEBtn *b = [self check:[@"Emote: " stringByAppendingString:@(kEmotes[i])] pg:4 on:NO act:^(BOOL on) {
            if (gEmote >= 0) EmoteApply(gEmote, NO);
            for (int j = 0; j < (int)emoteBtns.count; j++) if (j != i) { OEBtn *o = emoteBtns[j]; o.selected = NO; [me styleCheck:o]; }
            gEmote = on ? i : -1;
            if (gShare) SendTag(gEmote);
            int n = on ? EmoteApply(i, YES) : 0;
            [me setInfo:!on ? @"Emote OFF" : (n ? [NSString stringWithFormat:@"Playing %s", kEmotes[i]] : @"Clip not loaded here or not compatible with your model")]; }];
        [emoteBtns addObject:b];
    }
'''
sub('    // ==== World tab (pg:4) ====', '    for (int i = 0; i < 4; i++) [self action:[NSString stringWithFormat:@"Save slot', ui)

# put the new code inside the file itself, so you end up with one file
hdr = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "oe_emotes.h"), encoding="utf-8").read()
rep('#import "oe_emotes.h"\n', hdr + "\n")
out = os.path.splitext(src)[0] + ".patched" + os.path.splitext(src)[1]
open(out, "w", encoding="utf-8").write(s); print("Wrote", out)
