// oe_skydiag.h - sky diagnostics log. Imported right AFTER oe_sky.h (it uses that file's sky helpers).
static NSMutableArray *gSkyLog;
static BOOL gSkyVerbose;
static void SkyD(NSString *fmt, ...) {
    if (!gSkyVerbose) return;
    if (!gSkyLog) gSkyLog = [NSMutableArray array];
    va_list ap; va_start(ap, fmt);
    NSString *s = [[NSString alloc] initWithFormat:fmt arguments:ap];
    va_end(ap);
    [gSkyLog addObject:s];
}
// Writes every step of the sky swap to gSkyLog (the menu moves it to the Log tab). Leaves the sky as it found it.
static void SkyDiagnose(void) {
    gSkyVerbose = YES; if (!gSkyLog) gSkyLog = [NSMutableArray array]; [gSkyLog removeAllObjects];
    SkyD(@"sky diag: gVer=%d gSub=%d", gVer, gSub);
    if (!SkyFnsOK()) { SkyD(@"sky swap needs a 6.5.6 build - nothing to test"); return; }
    SkyD(@"engine functions: all %d found", (int)SKY_NFN);
    SkyD(@"main camera: %@", MainCam() ? @"found" : @"NOT found (load into a map)");
    void *ps = SkyStr(@"_MainTex");
    SkyD(@"string class: %@", ps ? @"ok" : @"NOT found (open a map first)");
    if (!ps) return;
    int (*propid)(void *) = (int (*)(void *))SkyFn(SKY_FN_PROPID);
    void *(*gettex)(void *, int) = (void *(*)(void *, int))SkyFn(SKY_FN_GETTEX);
    int pid = propid(ps);
    SkyD(@"_MainTex property id: %d", pid);
    NSString *const names[3] = { @"sky_02", @"sky_02 up", @"sky_02 down" };
    for (int i = 0; i < 3; i++) {
        void *m = SkyMat(names[i]);
        if (!m) { SkyD(@"dome '%@': not found", names[i]); continue; }
        void *cur = gettex(m, pid);
        SkyD(@"dome '%@': material '%@', texture %@, class %@", names[i], NameOf(m),
             cur ? @"present" : @"missing", SkyTexKlass(cur) ? @"Texture2D ok" : @"unreadable");
    }
    int prev = gSkyKind; NSString *why = nil;
    BOOL ok = SkyApply(0, &why);
    SkyD(@"test swap (day picture): %@%@", ok ? @"OK" : @"FAILED - ", ok ? @"" : (why ?: @"unknown"));
    if (prev < 0) SkyRestore(); else { NSString *w2 = nil; SkyApply(prev, &w2); }
    SkyD(@"sky put back as it was. done.");
}
