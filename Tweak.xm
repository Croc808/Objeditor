// v27: Weapon Lab shows the weapon you hold with its built-in AG picture (oe_wicons.h, 165 icons) in a big hero card; matched by sprite name, object name or display name.
// v25: Anti-fire tile (General > Immunity) + Weapon Lab engine (oe_weapon.h, merged in): per-weapon stat multipliers saved and re-applied whenever you hold the weapon; Weapon Lab section at the bottom of the Accessibility tab.
// v24: new menu look (tile grids, gauges, compact axis rows, previews), new Accessibility tab (black bars / stretched look / stretched resolution), Voxel + Crosshair + Dev Panel + Emotes + Settings + Log rebuilt.
// v23.8: stars: sky texture now Repeat (the game's dome wraps it 4x around, Clamp left 3/4 of the sky empty/streaked); stars sized + spread by the dome's real mapping; amount is per quarter sky.
// v23.6: Sky tab: fog colour / start / end / ambient now also written into LodCamera (the far-city camera that draws the pale distant buildings); stars are generated (all over the sky, any template, amount + size sliders).
// v23.7: crosshair re-centres every frame (rotation / aspect ratio safe); 16 new tryhard styles (26 total) with dark outlines; default colour red-pink; colour + style saved across launches; 8 colour presets.
// v23.6: icon quad flipped 180 deg + Unlit/Texture shader (icons were rendering the quad's back face); StealPrepDriver forces driver/control fields after entering; driver seat 0 only.
// v23.5: Sky tab rebuilt: no more scene-wide scans (fixes the 'fog follows skybox' lag); fog colour / density / ambient written EVERY frame + into the game's fog script; per-template eye-level fog colour; ambient + sun controls; the game's 283 night stars; new Sky Lab UI (live scene preview, switch tiles, template gallery); Sky tab moved next to Emotes.
// v23.5: icon lookup tries ASG_/AG_/SB_ prefixes + 12 more vehicle rows; door button only within 3.5 m of a claimed car (removed from FastTick).
// v23.4: vehicle icon table = the real atlasgame/ASG_<name> textures (shopcars/ guess removed).
// v23.3: Sky tab: fog/ambient also written into the game's own water-fog script fields (startFog*/previousFog*/previousAmbientLight) so the game stops overwriting them; 'fog follows skybox' auto colour;
//   ambient strength; 'load this scene's values' button; 5 skybox templates (Day, Morning, Route 66, Night, Night horizon) read from the game's own sky textures.
// v23.2: door enter via GetIn(Humanoid, seat); door button forced every 20 ms; shop icons via a GPU quad screenshot (DevTexScreenshotAsync); async icon pumps.
// v23.1: vehicle pictures via GetPixels32 / Metal read (Blit is stripped); layered car entry (DevForceEnter); richer icon + garage diagnostics.
// v23 (v22.16 NPC skins): NPC spawner grid menu from the mobtypes/ + enemies/ scans; menu version is now v23 (shown on the login screen).
// v22.16: Sky tab fix. Skybox texture filled via Texture2D.LoadImage (PNG) because SetPixels32 is stripped from this build; read back + verified before it is applied (no more grey sky).
//   Sun strength = directional Light.intensity (halo/flare setters are stripped). Fog on/off = density 0 + far start/end. Flat ambient only. Scene change = main camera changes.
// v22.14: networked Pixelmon spawns (pixelmon/<Capitalized> prefabs carry a PhotonView), 10 'Pixelmon net' buttons.
// v22.13: folder scan via Resources.LoadAll (real names + PhotonView flags), 'spawn next found-with-PV' cycle button.
// v22.12: vehicle pictures from atlasgame/ag_* (lookup table), spawned garage cars claimed as yours (nearest/want car + door button), Icon + garage diagnostics.
// v22.11: visual vehicle spawner grid (tap a car picture to spawn it); garage cars tried under four folder spellings; icons copied via render texture.
// v22.10: vehicle spawner (Resources cars/* and privatecars/*, Photon-spawned when the prefab has a PhotonView, else local; optional get-in).
// v22.9: networked-prefab finder (mobtypes/* and enemies/* tested for a PhotonView), 'Spawn dog/bunny (tries network)' with local fallback, Scan + cycle buttons.
// v22.8: NPC buttons say 'only you see it' (dog/bunny cannot be networked); Pixelmon trigger lifts maxCountPixelmonOnScene; diag no longer misprints list fields; 'bring all existing Pixelmon' button.
// v22.7: Pixelmon spawns (game trigger + per-species direct), dog uses the Resources copy when it has a PhotonView, Dog/bunny network check.
// v22.6: spawned-NPC size slider (applied to the spawned object, networked or local); Emote RPC diagnostics (lists the player's animation/emote/RPC-like methods).
// v22.5: drops try the NON-local bonuseManager methods first (visible to other players) with a toggle; PhotonNetwork found by .NET reflection (type with an InstantiateInRoomOnly field).
// v22.4: Dev Panel kinds follow the real flags enum (Boost/Armor/Respect/Item added); PhotonNetwork found by name via the PhotonView's image (no class enumeration).
// v22.3: Dev Panel rewrite - enum values resolved BY NAME at runtime, drops verified + placed at your feet, star/XP via reward methods, PUN finder fixed.
// v22.2: cash/health/ammo/jetpack/star/XP drops instantiate the pickup prefab from the game's pool list over PUN (visible to others); nitro/chest/everything stay local.
// v22.1: Dev Panel uses InstantLocalBonuse(kind, pos) for drops, spiral spread, 8 drop kinds, alternate-numbering toggle, bunny spawn.
// v22.0: Dev Panel tab (death drops via the game's bonuseManager, single-player NPC spawns, diagnostics).
// v21.12: Infinite ammo and Anti-godmode removed (UpdateFiredFlag shot detection removed with it).
// v21.11: Fast reload, character motion blur toggle and Smooth frames removed.
// v21.10: lag fixes (motion blur scan once per player / 4 s, ReloadTick gated, CurWeapon field cache, Broadcast back to 3 s) + WeaponModsTick liveness guard.
// v21.9b: crash guards at the shared helpers (ObjLive: Unity objects need a live m_CachedPtr, plain managed objects only need a readable class), CurWeapon/HeldWeapon guarded; chat + per-row Kick/Msg live in the Photon files.
// v21.9: Broadcast name repeats every 0.1 s instead of 5 s.
// v21.8: Infinite currency removed entirely (K_CASH_VALUE, gCash, CashTick, FindSettingsObj, CashFieldTick, setCash, ECONOMY row).
// v21.7b: LivePlayers uses UAlive; Silent aim / Melee range restore originals when off; Hide controls/crosshair use NGUI alpha (rescan 0.5 s) instead of disabling; 10 crosshair styles.
// v21.7: Hide controls/crosshair target NGUI UISprite (scan once); custom crosshair overlay + Crosshair tab; Melee soft aim = melee weapons' own range field; Silent aim = gun range field (no kill code);
//   Infinite range skips melee weapons; Silent aim / Melee rows reorganised.
// v21.6c: player-scale renderer type check; anti-godmode by aim-line math (no raycast); silent aim 80 ms floor; fast reload = 0 s and ignores speed fields; ammo top-up no longer scans the scene.
// v21.6b: Infinite ammo reworked (reserve only, loaded clip untouched, applied on toggle + 1 s top-up); Fast reload toggle; range diagnostics row removed.
// v21.6: shot detection via the weapon's shoot flag (UpdateFiredFlag) for Anti-godmode + Silent aim (now fires per shot from FastTick); enemy scale skips your own root; player-scale liveness guards;
//   Hide controls re-scans + diagnostics; Telekill replaced by Melee soft aim.
// v21.5: UAlive() (Unity m_CachedPtr check) replaces SafeObj() wherever an object is about to be touched; Unlock all removed; anti-godmode fallback search + diagnostics; Silent aim also kills players in radius;
//   Telekill turns off Animator root motion; enemy scale targets the root; Infinite range (+ diagnostics); Hide gameplay controls.
// v21.4: narrow named targets for currency (live "settings" object) and unlock (on-screen shop buttons); anti-godmode reworked (hit, then watch health ~0.3 s); shared held-weapon cache.
// v21.3: (1) screen-wide blur overlay (OEMotion) removed - Smooth frames kept; (2) motion blur now switched off on characters (yours + other players) instead; (3) both toggles moved next to Free camera;
//   (4) anti-godmode + ammo lock use HeldWeapon() (CurWeapon() returns nothing on this build); new AmmoHeldTick re-locks whatever is in your hand every 20 ms;
//   (5) currency / unlock also write the live in-memory fields (CashFieldTick / UnlockFieldTick), not just PlayerPrefs.
// v21.2: (1) shared scene-scan cache (LiveActive / LiveAll, 0.5 s) used by every per-tick object scan; (2) Motion-blur fix: your own renderers are set to ForceNoMotion;
//   (3) ANTI-GODMODE toggle (General tab); (4) World tab renamed Emotes (face.smiling icon); (5) Infinite currency = 2147413647 and Unlock all now work on the 6.5.6 build too (PlayerPrefs);
//   (6) ammo lock is now 666/666.
// v21.1 UI REDESIGN: (1) whole menu restyled - glowing header + accent line, gradient tab pill, card rows with an accent edge, glow switches, thicker glow sliders with detent ticks,
//   section headers, spring/flash press feel, page reveal animation. All 14 themes + custom hex still drive every colour (accent / box / text / bg are read live, animated themes included).
//   (2) SAVED SETTINGS: every toggle, slider value, the last open tab and the panel position are saved and re-applied automatically a moment after the mod starts (no need to open the menu).
//   (3) The Hitbox tab is now the Voxel tab.
// ObjEditor v20.3 (v20.2 + Akimbo fix + Weapon size slider; v20.2 = Telekill rewrite, Akimbo, player teleports, POI teleports) - in-game editor for Unity 5.3 IL2CPP, BCW 4.4.1 ("qwe.qwe.sdd") and TWO 6.5.6 "standard" builds, arm64. Online multi-player only.
// Open/close the menu by tapping the screen with THREE fingers at once.
// v20.3: (1) AKIMBO FIX. Your Akimbo diagnostics showed WeaponManager has no usable current-weapon field (so nothing could be cloned) and that the clone was being mirrored across your body, which lands on top of the
//   original (it only looked bigger). Now: the held weapon is found as the ACTIVE BaseWeapon under your player (fallbacks: currentWeapon* fields, active slot weapon); the game's own weaponHolderLeft / weaponHolderRight
//   transforms are used (found by field name, else by transform name): the clone is parented to the OTHER holder and gets the original's local position/rotation/scale, so it sits in your empty hand.
//   (2) WEAPON SIZE slider (General tab): scales every weapon under your player (and the Akimbo copy) x0.1 - x20, re-applied every 20 ms; 1.0 puts the original size back.
// v20.2: (1) TELEKILL now grabs EVERY other player in the match automatically (no radius slider). Players are found as live PlayerBehavior objects (not yours), held in a stable grid in front of
//   you (base = your position + the camera's yaw, slots never swap), every 20 ms AND every display frame. The game's own position-sync fields on each remote player (Vector3 fields named
//   correct/network/sync/target/... pos) are written too, and net-interpolation scripts (class names with TransformView/Interpolat/...) are switched off while Telekill is on, so they can't snap back.
//   (2) AKIMBO toggle (General tab): clones the weapon in your hand (found through the WeaponManager), strips the clone's scripts/colliders while it is still inactive, mirrors its pose across your body and parents it to
//   the opposite hand bone. Visual replica only (the second gun does not shoot by itself). Akimbo diagnostics button writes the hand search to the Log tab.
//   (3) EDIT TAB (lock icon): "Players in this match" list with a Teleport button per player + Refresh, then 12 POI buttons (Port, Statue, Hospital, China Town, Beach, Police Station, Fire Station, Base, Carrier,
//   Construction Site, Stadium, Zombie Land). A POI is found by object names in the scene; you are sent to the nearest live spawn point to that landmark. POI diagnostics writes what was found to the Log tab.
// v19.7: VEHICLES TAB. (1) The on-screen NITRO button is gone. (2) "Nitro boost power" (slider now up to 1000) acts only while the game's own CarBoostButton is held
//   (found by reflection; falls back to watching the NoS fuel drain). (3) Infinite nitro pins the NoS fuel at its maximum. (4) Steal cars: also sets ownership/lock flags on the target car by NAME
//   (isMine / locked / busy ...) before the game's GetInCar runs, and switches on the game's own "buttonGetInCar" object while a car is within 12 m. Steal diagnostics button added.
//   (5) New "Remove car spawn cooldown" toggle: every int/float field with car + respawn/cooldown/spawntime/wait in its name is held at 0 (originals restored when off) + a diagnostics button.
//   Fields are found at runtime through il2cpp reflection (FieldList), so no new hard-coded offsets are used.
// v19.6: WORLD TAB. Picking a sky option (Day / Morning / Route 66 / Night / Night horizon) is now PERSISTENT: the sky picture is swapped in AND the fog color of
//   EVERY scene (all level files, not just the one you are in) is forced to that sky's bottom color. The fog color is re-applied every 0.1 s, and every time a new scene/camera appears
//   the sky picture is swapped again (retried a few times while the scene finishes loading). The scene's own sky/fog/background are captured per scene, so the "Default" option puts back the
//   scene's REAL look instead of the first scene's. There is no "Roofs" skybox in the game files (Roofs is a map name, not a sky texture), so no Roofs option was added.
// v19.5: The game's own SendMyInfo()/0 (and AddPlayerInfo/5 on receivers) is the name sender. It is now called automatically 3 s and 8 s after your player object appears (after props.nickname
//   is held on your name), exceptions are caught and their message is shown, and diagnostics show the last broadcast result. Photon's own method names are scrambled in this build (that is why RPC/get_owner never matched).
// v19.4: "Broadcast name" button: after props.nickname is held, calls the game's own 0-argument sync/send methods on your player (names containing sync/send + info/nick/name/player)
//   so the game's own network code can push the name to other players; diagnostics list the player's sync/send/rpc methods, the PhotonView class's methods and the _photonPlayer fields.
// v19.3: (1) props.nickname is HELD on your player every 20 ms (the game rewrote it ~2 s after a one-time overwrite); (2) NSUserDefaults/PlayerPrefs entries holding an old name are rewritten and listed;
//   (3) BCWServer.playerNameToSync is set and updatePlayerDataRequested raised so the game's own server sync sends the name; (4) Photon / RPC failures now say WHY; diagnostics list old-name copies without
//   UI labels and the prefs keys that hold names.
// v19.2: Set name now also deep-walks EVERY live object (lobby included) to overwrite the profile/data copies of your old name (the game copies props.nickname from somewhere at spawn); the Log shows what changed; diagnostics list where old-name copies live.
// v19.1: CRASH FIX. The deep name walk followed raw pointers (value-type fields, generic structs, array slots) and ran automatically when a match started. Every object it follows is now
//   validated through a safe class-name read, depth is 2, and the deep walk / Nick read run ONLY when you tap Set name (never automatically at spawn). New button: "Learn the name the lobby shows".
// v19.0: NAME. Reads the game's own Nick before/after, remembers old names across launches, deep-walks everything reachable from your player (fields, arrays, Dictionary/Hashtable) and overwrites every copy of the old name; UI pass also covers uGUI Text/InputField; diagnostics show where Nick lives.
// v18.9: NAME. (1) IL2Image tries "Name" and "Name.dll" and derives images from your player's class chain; (2) live-object search no longer gives up forever after one failed try;
//   (3) the PhotonView/owner is found from a field on your PlayerBehavior (no PhotonNetwork lookup needed) and its name is set; (4) the setName RPC no longer depends on the
//   static-field API (not exported in this binary); (5) diagnostics print the class chain, assembly names and the game's own Nick value.
// v18.8: NAME, deeper methods: UI label/input pass that learns what the lobby shows, static-field pass, PhotonView RPC setName, Name diagnostics button.
// v18.7: NAME. The Set name box now acts like the game's own name box: it finds the live NGUI UIInput showing your old name, sets the new text and
//   calls its own Submit(). It also sets PhotonNetwork.player.name so other players in the room get it. Colour codes use NGUI markup
//   [RRGGBB]text[-]; new buttons add rainbow / fire / ice colours per letter, or remove them. ReadMStr now reads up to 2047 characters.
// v18.6: Three changes.
//   1) STEAL CARS / ENTER NEAREST CAR: no longer depends on the game having already filled PlayerBehavior.nearestCar. FindNearestCar() scans
//      every live CarBehavior (subclasses included, via KindOf) within 12 m, writes it into nearestCar AND carIWantGet, then (for the button)
//      calls the game's own GetInCar(). Steal cars rescans 4x per second.
//   2) NAME: set once, stays put, local only. The 3-second SetNick re-apply loop is gone. The name is applied when you tap Set name, once
//      whenever a new player object appears (new mission / respawn), and once a few seconds after login (lobby). keyName is saved for next launch.
//   3) ONLY-PLAYER ONLY: Silent aim and Telekill now only affect real-online enemies. They no longer look for or touch NPC/offline enemies.
// v18.5: KindOf hierarchy walk, FindObjectsOfTypeAll fallback, forced own-name fields always overwritten.
// v18.4: Auto shoot rewrite, infinite ammo on every live weapon, name scan remembers old names first.
// v18.3: Free camera offsets, invisibility hides every renderer, set name pushes through PlayerPrefs.
// v18.2: Overlap() cap raised to 20000. Fly rewritten.
// v18.1: Fly toggle, Auto shoot toggle.
// v18.0: Infinite jetpack rewrite. Silent aim + radius slider.
// v17.9: Player size slider fix. v17.8: Enemy size slider fix. v17.7: real skybox pictures via oe_sky.h.
// v17.6: Light theme + custom hex theme. v17.5: 6-theme system. v17.4: redesigned login screen (OEGate).
// v17.3: on-screen NITRO / JUMP / DRIFT buttons. v17.2: vehicle speed rewrite. v17.1: addresses for the new "standard" build (gSub==1).
// v17.0: second 6.5.6 build support (gSub). v16.0: vehicle/Titan offsets. v15.x: login, Anti-water, FOV, Invisibility, Car jump, Steal cars, etc.
#import <UIKit/UIKit.h>
#import <mach-o/dyld.h>
#import <mach-o/loader.h>
#import <mach/mach.h>
#import <string.h>
#import <strings.h>
#import <dlfcn.h>
#import <stdlib.h>
#import "oe_btn.h"
#import <Metal/Metal.h>   // v23.1
#import "oe_wicons.h"      // v27: the 165 weapon pictures (kWkIco) for the Weapon Lab

typedef struct { float x, y, z; } V3;
typedef struct { float x, y, z, w; } Q4;
typedef struct { float r, g, b, a; } Col;
typedef struct { V3 origin, dir; } Ray;
typedef struct { V3 point, normal; int faceID; float distance; float uv[2]; void *collider; } RaycastHit;

static intptr_t gSlide; static int gVer; // 656 = BCW 6.5.6 ("standard"), 441 = BCW 4.4.1 ("qwe.qwe.sdd")
static int gSub; // for gVer==656 only: 0 = original build (croc v13), 1 = the newer "standard" build with a different binary hash
static const struct mach_header_64 *gHdr;
static UIWindow *gWin;
static BOOL UAlive(void *o);     // defined after SafeObj
static BOOL ObjLive(void *o);    // defined after UAlive
#define NKI 32
#define NKT (NKI + 6)
static const char *kN[NKT] = {
    "UnityEngine.Camera::get_main", "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay",
    "UnityEngine.Camera::INTERNAL_get_backgroundColor", "UnityEngine.Camera::INTERNAL_set_backgroundColor",
    "UnityEngine.Camera::get_clearFlags", "UnityEngine.Camera::set_clearFlags",
    "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast", "UnityEngine.Physics::INTERNAL_CALL_OverlapSphere",
    "UnityEngine.Transform::INTERNAL_get_position", "UnityEngine.Transform::INTERNAL_set_position",
    "UnityEngine.Transform::INTERNAL_get_localScale", "UnityEngine.Transform::INTERNAL_set_localScale",
    "UnityEngine.Transform::INTERNAL_get_rotation", "UnityEngine.Transform::INTERNAL_set_rotation",
    "UnityEngine.Component::get_transform", "UnityEngine.Component::get_gameObject",
    "UnityEngine.Screen::get_width", "UnityEngine.Screen::get_height",
    "UnityEngine.BoxCollider::INTERNAL_get_size", "UnityEngine.BoxCollider::INTERNAL_set_size",
    "UnityEngine.BoxCollider::INTERNAL_get_center", "UnityEngine.BoxCollider::INTERNAL_set_center",
    "UnityEngine.Collider::set_enabled", "UnityEngine.Object::Destroy", "UnityEngine.Object::get_name",
    "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle", "UnityEngine.GameObject::SetActive",
    "UnityEngine.Time::set_timeScale", "UnityEngine.RenderSettings::set_fogDensity",
    "UnityEngine.RenderSettings::INTERNAL_get_fogColor", "UnityEngine.RenderSettings::INTERNAL_set_fogColor",
    "UnityEngine.RenderSettings::INTERNAL_set_ambientLight",
    "UnityEngine.Camera::get_fieldOfView", "UnityEngine.Camera::set_fieldOfView", "UnityEngine.Renderer::set_enabled",
    "UnityEngine.Rigidbody::INTERNAL_get_velocity", "UnityEngine.Rigidbody::INTERNAL_set_velocity", "UnityEngine.Rigidbody::INTERNAL_CALL_AddForce",
};
// gSub == 0 (the original "croc v13" binary). The last 3 (Rigidbody) are not extracted for this build.
static const uintptr_t kA656_old[NKT] = {
    0x101828ccc, 0x101828c74, 0x101828750, 0x101828794, 0x101828a2c, 0x101828a54, 0x101663e2c, 0x101663b10,
    0x10182c0e4, 0x10182c12c, 0x10182c33c, 0x10182c37c, 0x10182c258, 0x10182c294, 0x10182abc0, 0x10182ac1c,
    0x10181f02c, 0x10181f048, 0x1016651c8, 0x101665208, 0x101665154, 0x101665194, 0x101664e68, 0x10182a768,
    0x10182a7d8, 0x10182a728, 0x10182b798, 0x10182ce50, 0x10181c374, 0x10181c304, 0x10181c338, 0x10181c440,
    0x1018283bc, 0x1018283e0, 0x10181e2a0,
    0, 0, 0,
};
// gSub == 1 (the new "standard" binary), extracted directly from that binary
static const uintptr_t kA656_new[NKT] = {
    0x101be898c, 0x101be8934, 0x101be8410, 0x101be8454, 0x101be86ec, 0x101be8714, 0x101a25d20, 0x101a25a04,
    0x101bebda4, 0x101bebdec, 0x101bebffc, 0x101bec03c, 0x101bebf18, 0x101bebf54, 0x101bea880, 0x101bea8dc,
    0x101bdf330, 0x101bdf34c, 0x101a270bc, 0x101a270fc, 0x101a27048, 0x101a27088, 0x101a26d5c, 0x101bea428,
    0x101bea498, 0x101bea3e8, 0x101beb458, 0x101becb10, 0x101bdc708, 0x101bdc698, 0x101bdc6cc, 0x101bdc7d4,
    0x101be807c, 0x101be80a0, 0x101bde5a4,
    0x101a25fac, 0x101a25ff4, 0x101a262b0,
};
static const uintptr_t kA441[NKT] = {
    0x1010d7604, 0x1010d75ac, 0x1010d7110, 0x1010d7154, 0x1010d7364, 0x1010d738c, 0x100f4e654, 0x100f4e508,
    0x1010daa28, 0x1010daa70, 0x1010dac80, 0x1010dacc0, 0x1010dab9c, 0x1010dabd8, 0x1010d9770, 0x1010d97cc,
    0x1010cd938, 0x1010cd954, 0x100f4f6a4, 0x100f4f6e4, 0x100f4f630, 0x100f4f670, 0x100f4f378, 0x1010d9318,
    0x1010d9388, 0x1010d92d8, 0x1010da0c0, 0x1010db718, 0x1010cade4, 0x1010cad74, 0x1010cada8, 0x1010caeb0,
    0 /*TODO*/, 0 /*TODO*/, 0 /*TODO*/,
    0, 0, 0,
};
static void *IcallAddr(const char *n) {
    for (int i = 0; i < NKT; i++) {
        if (strcmp(kN[i], n)) continue;
        uintptr_t a = gVer == 441 ? kA441[i] : (gSub == 1 ? kA656_new[i] : kA656_old[i]);
        return a ? (void *)(a + gSlide) : NULL; // 0 = not filled in yet
    }
    return NULL;
}
#define ICALL(var, name) static void *var; if (!var) var = IcallAddr(name)

static void *MainCam(void) { ICALL(f, "UnityEngine.Camera::get_main"); return f ? ((void *(*)(void))f)() : NULL; }
static int ScreenW(void) { ICALL(f, "UnityEngine.Screen::get_width"); return f ? ((int (*)(void))f)() : 0; }
static int ScreenH(void) { ICALL(f, "UnityEngine.Screen::get_height"); return f ? ((int (*)(void))f)() : 0; }
static void *GetTransform(void *c) { ICALL(f, "UnityEngine.Component::get_transform"); return f ? ((void *(*)(void *))f)(c) : NULL; }
static void *GOOf(void *c) { ICALL(f, "UnityEngine.Component::get_gameObject"); return f ? ((void *(*)(void *))f)(c) : NULL; }

static V3 GetPos(void *t) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_position"); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
static void SetPos(void *t, V3 v) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_position"); if (f) ((void (*)(void *, V3 *))f)(t, &v); }
static V3 GetScale(void *t) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_localScale"); V3 v = {1,1,1}; if (f) ((void (*)(void *, V3 *))f)(t, &v); return v; }
static void SetScale(void *t, V3 v) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_localScale"); if (f) ((void (*)(void *, V3 *))f)(t, &v); }
static Q4 GetRot(void *t) { ICALL(f, "UnityEngine.Transform::INTERNAL_get_rotation"); Q4 q = {0,0,0,1}; if (f) ((void (*)(void *, Q4 *))f)(t, &q); return q; }
static void SetRot(void *t, Q4 q) { ICALL(f, "UnityEngine.Transform::INTERNAL_set_rotation"); if (f) ((void (*)(void *, Q4 *))f)(t, &q); }
static Q4 QMul(Q4 a, Q4 b) {
    Q4 r = { a.w*b.x + a.x*b.w + a.y*b.z - a.z*b.y, a.w*b.y + a.y*b.w + a.z*b.x - a.x*b.z,
             a.w*b.z + a.z*b.w + a.x*b.y - a.y*b.x, a.w*b.w - a.x*b.x - a.y*b.y - a.z*b.z };
    return r;
}
static Q4 QAxis(int axis, float deg) {
    float h = deg * (float)M_PI / 360.f, s = sinf(h);
    Q4 q = { axis == 0 ? s : 0, axis == 1 ? s : 0, axis == 2 ? s : 0, cosf(h) };
    return q;
}

static BOOL SafeRead(const void *addr, void *buf, size_t n) {
    vm_size_t out = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)addr, n, (vm_address_t)buf, &out) == KERN_SUCCESS && out == n;
}
static void ClassName(void *obj, char *out) {
    out[0] = 0; void *k = NULL; const char *np = NULL; char b[16] = {0};
    if (!obj || !SafeRead(obj, &k, 8) || !k) return;
    if (!SafeRead((char *)k + 0x10, &np, 8) || !np) return;
    if (!SafeRead(np, b, 15)) return;
    strncpy(out, b, 15); out[15] = 0;
}
static BOOL KIs(void *k, const char *n) {
    const char *np = NULL; char b[40] = {0};
    if (!k || (uintptr_t)k < 0x100000000ULL || !SafeRead((char *)k + 0x10, &np, 8) || !np) return NO;
    if (!SafeRead(np, b, 39)) {   // the 39-byte read can run past the end of a mapped page: fall back to byte-by-byte
        memset(b, 0, sizeof b);
        size_t want = strlen(n) + 1; if (want > 39) want = 39;
        for (size_t i = 0; i < want; i++) { if (!SafeRead(np + i, &b[i], 1)) return NO; if (!b[i]) break; }
    }
    b[39] = 0; return !strcmp(b, n);
}
static BOOL ObjIs(void *o, const char *n) { void *k = NULL; return o && SafeRead(o, &k, 8) && KIs(k, n); }
static BOOL IsBox(void *c) { char n[16]; ClassName(c, n); return !strcmp(n, "BoxCollider"); }
static V3 BoxGet(void *c, const char *nm) { void *f = IcallAddr(nm); V3 v = {0}; if (f) ((void (*)(void *, V3 *))f)(c, &v); return v; }
static void BoxSet(void *c, const char *nm, V3 v) { void *f = IcallAddr(nm); if (f) ((void (*)(void *, V3 *))f)(c, &v); }
static void *NameStrOf(void *go) {
    ICALL(f, "UnityEngine.Object::get_name"); if (!f || !go) return NULL;
    return ((void *(*)(void *))f)(go);
}
static NSString *NameOf(void *go) {
    void *s = NameStrOf(go); int len = 0; unichar b[41];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len <= 0 || len > 40 || !SafeRead((char *)s + 0x14, b, len * 2)) return @"?";
    return [NSString stringWithCharacters:b length:len];
}
// v18.7: buffer raised from 256 to 2048 so long colour-coded names can be read back.
static NSString *ReadMStr(void *s) {
    int len = 0; unichar b[2048];
    if (!s || !SafeRead((char *)s + 0x10, &len, 4) || len < 0 || len > 2047) return nil;
    if (len == 0) return @"";
    if (!SafeRead((char *)s + 0x14, b, len * 2)) return nil;
    return [NSString stringWithCharacters:b length:len];
}

static long long Overlap(V3 c, void **arr) {
    ICALL(f, "UnityEngine.Physics::INTERNAL_CALL_OverlapSphere"); *arr = NULL; if (!f) return 0;
    *arr = ((void *(*)(V3 *, float, int, int))f)(&c, 100000.f, -1, 2);
    long long len = 0;
    if (!*arr || !SafeRead((char *)*arr + 0x18, &len, 8) || len <= 0 || len > 20000) return 0;   // v18.2: cap raised from 4000
    return len;
}
static void *ArrAt(void *arr, long long i) { void *p = NULL; return SafeRead((char *)arr + 0x20 + i * 8, &p, 8) ? p : NULL; }

static const float gDef[2][3] = { {0.55f, 0.5f, 0.55f}, {1.0f, 1.4f, 0.5f} };
static float gSz[2][3] = { {0.55f, 0.5f, 0.55f}, {1.0f, 1.4f, 0.5f} };
static BOOL gAuto = YES;
static void ApplyBoxes(int counts[2]) {
    counts[0] = counts[1] = 0; void *cam = MainCam(); if (!cam) return;
    void *arr; long long len = Overlap(GetPos(GetTransform(cam)), &arr);
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col || !IsBox(col)) continue;
        NSString *nm = NameOf(GOOf(col)).lowercaseString; int g = -1;
        if ([nm isEqualToString:@"collidepointhead"] || [nm isEqualToString:@"collidepointhead(clone)"]) g = 0;
        else if ([nm isEqualToString:@"collidepoint"] || [nm isEqualToString:@"collidepoint(clone)"]) g = 1;
        if (g < 0) continue;
        V3 sz = { gSz[g][0], gSz[g][1], gSz[g][2] };
        BoxSet(col, "UnityEngine.BoxCollider::INTERNAL_set_size", sz); counts[g]++;
    }
}

static struct { int pTC, pWM, pNick, walk, trot, run, jump, jetAcc, jetpack, hp, maxhp, armor, maxarmor, immortal, wmSlots, ch, am, mch, mam, wDmg, wTbs, wSpread, wMin, wMax, wGrowth, wBul, wCBul, fallMin, carDmg,
    respawnPos, carJumpBase, carJumpOff, rendererField, carSpeedOff, waterWalk, waterRun; } L;
static uintptr_t gSetNameAddr, gGetInCarAddr, gMyPlayerAddr;
typedef struct { int base, n, off[3]; BOOL on; float val, orig[3]; } FMod;
static FMod gMod[3];   // 0 = speed, 1 = jump height, 2 = jetpack speed
static BOOL gGod, gJet, gUnlock, gRapid, gNoSpread, gSuperSpread, gOneShot;
static BOOL gAntiFreeze, gAntiSnow, gNoFall, gAntiBulldoze;
static BOOL gInvis, gAntiWater, gLockRespawn, gTitanAmmo, gTitanRapid;
static __attribute__((unused)) BOOL gAntiInvis;
static float gFOV = -1.f;
static V3 gLockedRespawn; static BOOL gHaveLockedRespawn;
static void InitLayout(void) {
    if (gVer == 441) {
        L.pTC = 320; L.pWM = 336; L.pNick = 416; L.walk = 168; L.trot = 172; L.run = 176; L.jump = 192; L.jetAcc = 96; L.jetpack = 112;
        L.hp = 100; L.maxhp = 112; L.armor = 116; L.maxarmor = 128; L.immortal = 140; L.wmSlots = 72; L.ch = 104; L.am = 108; L.mch = 112; L.mam = 116;
        L.wDmg = 148; L.wTbs = 196; L.wSpread = 172; L.wMin = 176; L.wMax = 180; L.wGrowth = 188;
        L.wBul = -1; L.wCBul = -1; L.fallMin = -1; L.carDmg = -1; gSetNameAddr = 0; gGetInCarAddr = 0; gMyPlayerAddr = 0;
        L.respawnPos = -1; L.carJumpBase = -1; L.carJumpOff = -1; L.rendererField = -1; L.carSpeedOff = -1; L.waterWalk = -1; L.waterRun = -1;
    } else {
        L.pTC = 544;       // PlayerBehavior.tController
        L.pWM = 560;       // PlayerBehavior.weaponManager
        L.pNick = -1; L.walk = 172; L.trot = 176; L.run = 180; L.jump = 196; L.jetAcc = 104; L.jetpack = -1;
        L.hp = 124; L.maxhp = 136; L.armor = 140; L.maxarmor = 152; L.immortal = 168; L.wmSlots = 104; L.ch = 136; L.am = 140; L.mch = 144; L.mam = 148;
        L.wDmg = 188; L.wTbs = 248; L.wSpread = 212; L.wMin = 216; L.wMax = 224; L.wGrowth = 232;
        L.wBul = 260;      // BaseWeapon.bulletInOneShoot
        L.wCBul = 400;     // BaseWeapon.cBulletInOneShoot
        L.fallMin = 320;   // ThirdPersonController.minHighForDamage
        L.carDmg = 667;    // PlayerBehavior.damageFromCar - DamageCar() returns immediately when this byte is nonzero
        gSetNameAddr  = (gSub == 1) ? 0x1005f91bc : 0x1004e25f8; // PlayerBehavior::setName
        gGetInCarAddr = (gSub == 1) ? 0x10060279c : 0x1004eb824; // PlayerBehavior::GetInCar
        gMyPlayerAddr = (gSub == 1) ? 0x1005df074 : 0x1004cc1cc; // PlayerBehavior::get_MyPlayer
        L.respawnPos = -1; L.carJumpBase = 696; L.carJumpOff = 1064; L.rendererField = 496; L.carSpeedOff = 824; L.waterWalk = 184; L.waterRun = 188;
    }
    FMod s = { L.pTC, 3, { L.walk, L.trot, L.run }, NO, 1, { 0, 0, 0 } };
    FMod j = { L.pTC, 1, { L.jump, 0, 0 }, NO, 1, { 0, 0, 0 } };
    FMod a = { L.pTC, 1, { L.jetAcc, 0, 0 }, NO, 1, { 0, 0, 0 } };
    gMod[0] = s; gMod[1] = j; gMod[2] = a;
}
static void *G(uintptr_t a) { return (void *)(a + gSlide); }

static const int kIdx[2][5] = { { 1, 27, 2171, 4722, 4740 }, { 1, 64, 3602, 21821, 4682 } };
static void **gTT; static int gTTmode; static CFAbsoluteTime gTTlast;
static void FindTT(void) {
    if (gTT || gVer != 441 || !gHdr) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gTTlast < 2.0) return; gTTlast = now;
    uintptr_t ds = 0, dz = 0;
    const struct load_command *lc = (const struct load_command *)(gHdr + 1);
    for (uint32_t i = 0; i < gHdr->ncmds; i++) {
        if (lc->cmd == LC_SEGMENT_64) { const struct segment_command_64 *sg = (const struct segment_command_64 *)lc; if (!strcmp(sg->segname, "__DATA")) { ds = (uintptr_t)(sg->vmaddr + gSlide); dz = (uintptr_t)sg->vmsize; } }
        lc = (const struct load_command *)((const char *)lc + lc->cmdsize);
    }
    if (!ds) return;
    const uint64_t *q = (const uint64_t *)ds;
    for (size_t i = 0; i < dz / 8; i++) {
        uint64_t v = q[i];
        if (v < 0x100000000ULL || v > 0x1000000000ULL || (v & 7)) continue;
        for (int m = 0; m < 2; m++) {
            void *a = NULL, *b = NULL, *c = NULL;
            if (!SafeRead((void *)(v + 8 * kIdx[m][0]), &a, 8) || !a || !KIs(a, "Object")) continue;
            if (!SafeRead((void *)(v + 8 * kIdx[m][1]), &b, 8) || !b || !KIs(b, "String")) continue;
            if (!SafeRead((void *)(v + 8 * kIdx[m][2]), &c, 8) || !c || !KIs(c, "MonoBehaviour")) continue;
            gTT = (void **)v; gTTmode = m; return;
        }
    }
}
static void *KlassAt(int which) {
    FindTT(); void *k = NULL;
    if (!gTT || !SafeRead((void *)((uintptr_t)gTT + 8 * kIdx[gTTmode][which]), &k, 8)) return NULL;
    return k;
}
static void *GameCtl(void) {
    void *k = KlassAt(3); if (!k) return NULL;
    for (int off = 0x60; off <= 0xD0; off += 8) {
        void *sf = NULL, *obj = NULL, *ok = NULL;
        if (!SafeRead((char *)k + off, &sf, 8) || !sf || (uintptr_t)sf < 0x100000000ULL) continue;
        if (!SafeRead(sf, &obj, 8) || !obj) continue;
        if (!SafeRead(obj, &ok, 8) || ok != k) continue;
        return obj;
    }
    return NULL;
}
static void *MyPlayer(void) {
    if (!gSlide) return NULL;
    if (gVer == 656) {
        if (!gMyPlayerAddr) return NULL;
        void *(*f)(void *) = (void *(*)(void *))G(gMyPlayerAddr); return f(NULL);
    }
    if (gVer == 441) {
        void *gc = GameCtl(); if (!gc) return NULL;
        void *p = NULL; if (!SafeRead((char *)gc + 104, &p, 8) || !p || !ObjIs(p, "PlayerBehavior")) return NULL;
        return p;
    }
    return NULL;
}
static void *StrKlass(void) {
    static void *k656;
    if (gVer == 441) return KlassAt(1);
    if (k656) return k656;
    void *p = MyPlayer(); if (!p) return NULL;
    void *s = NameStrOf(GOOf(p)), *k = NULL;
    if (!s || !SafeRead(s, &k, 8) || !k || !KIs(k, "String")) return NULL;
    k656 = k; return k;
}
static void *FakeStr(NSString *s) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSValue *v = cache[s]; if (v) return v.pointerValue;
    void *sk = StrKlass(); NSUInteger n = s.length; if (!sk || n > 20000) return NULL;
    unsigned char *m = (unsigned char *)calloc(1, 0x14 + (n + 1) * 2);
    *(void **)m = sk; *(int *)(m + 0x10) = (int)n; [s getCharacters:(unichar *)(m + 0x14) range:NSMakeRange(0, n)];
    cache[s] = [NSValue valueWithPointer:m]; return m;
}
static void StorageSetInt(const char *key, int v) {
    if (gVer != 441) return; void *s = FakeStr([NSString stringWithUTF8String:key]); if (!s) return;
    ((void (*)(void *, int, void *))G(0x10005bc48))(s, v, NULL);
}
static void FullHealthAndArmor(void *p) { ((void (*)(void *, void *))G(0x100314174))(p, NULL); }
static void SaveFloatSet(void *o, float v) { ((void (*)(void *, float, void *))G(0x1000e96cc))(o, v, NULL); }

#define OFF_JBFUEL 48
#define RAPID_BULLETS 300

static void *ModObj(int base) {
    void *p = MyPlayer(); if (!p) return NULL;
    void *c = NULL;
    return (SafeRead((char *)p + base, &c, 8) && c) ? c : NULL;
}
static BOOL FRead(FMod *f, float *out) {
    void *o = ModObj(f->base); if (!o) return NO;
    for (int i = 0; i < f->n; i++) if (!SafeRead((char *)o + f->off[i], &out[i], 4)) return NO;
    return YES;
}
static BOOL FApply(FMod *f, float mult) {
    void *o = ModObj(f->base); float t; if (!o) return NO;
    for (int i = 0; i < f->n; i++) {
        if (!SafeRead((char *)o + f->off[i], &t, 4)) return NO;
        *(float *)((char *)o + f->off[i]) = f->orig[i] * mult;
    }
    return YES;
}
static void SetImmortal(BOOL on) {
    void *p = MyPlayer(); if (!p) return;
    *(unsigned char *)((char *)p + L.immortal) = on ? 1 : 0;
}
static void GodTick(void) {
    void *p = MyPlayer(); if (!p) return;
    *(unsigned char *)((char *)p + L.immortal) = 1;
    int hp = 0, mh = 0, ar = 0, ma = 0;
    SafeRead((char *)p + L.hp, &hp, 4); SafeRead((char *)p + L.maxhp, &mh, 4); SafeRead((char *)p + L.armor, &ar, 4); SafeRead((char *)p + L.maxarmor, &ma, 4);
    if (gVer == 441) { if (hp < mh || ar < ma) FullHealthAndArmor(p); return; }
    if (mh > 0 && mh < 1000000) *(int *)((char *)p + L.hp) = mh;
    if (ma > 0 && ma < 1000000) *(int *)((char *)p + L.armor) = ma;
}
// Infinite jetpack: the real implementation (JetTick) lives further down, after the il2cpp reflection helpers it uses.
static BOOL gJetOK;
static void JetTick(void);
static BOOL IL2Ready(void);   // defined further down with the il2cpp reflection helpers
static void IL2PrefsSetInts(const char *const *keys, size_t n, int val);
static const char *kUnlock[] = {
    "keyKeychainGun1", "keyKeychainGun2", "keyKeychainGun3", "keyKeychainGunBat", "keyKeychainGunSniper", "keyKeychainGunMinigun", "keyKeychainJetpack",
    "keyKeychainSpas12", "keyKeychainBrass", "keyKeychainRevolver", "keyKeychainKnife", "keyKeychainChainsaw", "keyKeychainGlock", "keyKeychainArmor",
    "SMG", "shotgun", "ak47", "SniperRifle", "molotov", "molotovPatrick", "Revolver", "Knife", "easterGrenade", "easterGrenade_v2", "Chainsaw", "glock18", "SPAS12", "Brass_knuckles", "Electroshock", "flamethrower", "thompson", "rpg", "ICS_190_GLM", "molotovStolichnaya", "Gun_grenade_Matroshka", "Snowball", "Petard", "FrostGrenade", "PatricksDrink", "Cloverball", "Brass_knuckles_up1", "Brass_knuckles_up2", "Club", "Police_Baton_up1", "GunKnife_up1", "GunElectroshock_up1", "GunChainSaw_up1", "Golf_Club", "Golf_Club_up1", "Golf_Club_up2", "AxeFire", "GunBat_up1", "GunBat_up2", "AxeGolden", "katana", "katana_up1", "AxeFire_up1", "Candy", "Lightsaber", "CloverBat", "eaglGold", "eaglGold_up1", "eagl_Glushak", "eaglGlushak_up1", "Revolver_Pritcel", "Revolver_Pritcel_up1", "Beretta", "Beretta_Dual", "KelTec_Dual", "KelTec_Dual_up1", "EagleGolg_Dual", "EagleGolg_Dual_up1", "Eagle_Dual", "KelTec", "Revolvers_Dual", "Revolvers_Dual_up1", "Glock_Dual", "Glock_Dual_up1", "Beretta_Dual_up1", "KelTec_up1", "Unica", "Unica_UP1", "Flaregun", "RailRevolver", "RailRevolver_up1", "RailRevolver_up2", "Blaster", "Blaster_up1", "GunAk47_up1", "GunAk47_up2", "SPAS12_up1", "m16", "GunM16_up1", "Thompson_up1", "obrez", "mp5", "Beretta_ARX_160", "GunARX160_up1", "M2_tactikal", "KelTec_KSG15", "KelTec_KSG15_up1", "SMG_Dual", "ak74_Gold", "ak74_Gold_UP1", "ak74_Gold_UP2", "P90", "Famas_UP0", "Famas_UP1", "Famas_UP2", "obrez_up1", "obrez_up2", "SMG_Dual_up1", "SMG_up1", "SMG_up2", "Vector", "Vector_UP1", "Vector_UP2", "GunRemington_up0", "GunRemington_up1", "GunRemington_up2", "GunMinigun_up1", "SniperRifle_up1", "SniperBarrett", "SniperBarrett_up1", "ICS_190_GLM_up1", "GunRpg_up1", "m249", "M249_up1", "M249_up2", "M202", "ICS_190_easter", "ICS_190_easter_up1", "ICS_190_easter_up2", "M_14", "M_14_up1", "M_14_up2", "ToxicFlame", "LMG_249", "SVD", "SniperBarrett_Up2", "M202_up1", "Railgun", "SniperRifle_up2", "GunMinigun_up2", "Railgun_up2", "Railgun_up1", "Christmaszooka", "GunCrossbow", "GunBowLove"
};
static void UnlockTick(void) {
    if (gVer == 441) { if (!KlassAt(1)) return; for (size_t i = 0; i < sizeof kUnlock / sizeof kUnlock[0]; i++) StorageSetInt(kUnlock[i], 1); return; }
    if (gVer == 656 && IL2Ready()) IL2PrefsSetInts(kUnlock, sizeof kUnlock / sizeof kUnlock[0], 1);
}

// ---- Anti-freeze / anti-snow: WeaponEffectWatcher immunity flags; No fall damage: ThirdPersonController.minHighForDamage ----
static BOOL gImmunBad;
static int gWFreeze = -1, gWStun = -1;
static void *FindWatcher(void *p) {
    for (int off = 96; off <= 400; off += 8) {
        void *w = NULL;
        if (!SafeRead((char *)p + off, &w, 8) || !w || !ObjIs(w, "WeaponEffectWatcher")) continue;
        int last = -1;
        for (int o = 0x20; o <= 0x90; o += 8) { void *b = NULL; if (SafeRead((char *)w + o, &b, 8) && b == p) last = o; }
        if (last < 0) { gImmunBad = YES; return NULL; }
        unsigned char f = 9, s = 9;
        int fo = (gVer == 656) ? 0x62 : last + 0x12, so = (gVer == 656) ? 0x63 : last + 0x13;
        if (!SafeRead((char *)w + fo, &f, 1) || !SafeRead((char *)w + so, &s, 1) || f > 1 || s > 1) { gImmunBad = YES; return NULL; }
        gWFreeze = fo; gWStun = so; gImmunBad = NO; return w;
    }
    return NULL;
}
static void ImmunTick(void) {
    static void *wo; static unsigned char of, os; static BOOL af, as;
    if (!gAntiFreeze && !gAntiSnow && !af && !as) return;
    void *p = MyPlayer(); if (!p) return;
    void *w = FindWatcher(p); if (!w) return;
    if (w != wo) { wo = w; af = as = NO; of = os = 0; SafeRead((char *)w + gWFreeze, &of, 1); SafeRead((char *)w + gWStun, &os, 1); }
    unsigned char *pf = (unsigned char *)w + gWFreeze, *ps = (unsigned char *)w + gWStun;
    if (gAntiFreeze) { *pf = 1; af = YES; } else if (af) { *pf = of; af = NO; }
    if (gAntiSnow) { *ps = 1; as = YES; } else if (as) { *ps = os; as = NO; }
}
static void NoFallTick(void) {
    static void *obj; static float orig = 3.f; static BOOL applied;
    if (L.fallMin < 0) return;
    if (!gNoFall && !applied) return;
    void *tc = ModObj(L.pTC); if (!tc) return;
    float cur = 0; if (!SafeRead((char *)tc + L.fallMin, &cur, 4)) return;
    if (tc != obj) { obj = tc; applied = NO; if (cur == cur && cur >= 0 && cur < 1e8f) orig = cur; }
    float *pv = (float *)((char *)tc + L.fallMin);
    if (gNoFall) { if (cur != 1e9f) *pv = 1e9f; applied = YES; }
    else if (applied) { *pv = orig; applied = NO; }
}
// Anti-bulldoze: PlayerBehavior.damageFromCar (+667). DamageCar() returns immediately when this byte is nonzero.
static void BulldozeTick(void) {
    static BOOL applied;
    if (L.carDmg < 0) return;
    if (!gAntiBulldoze && !applied) return;
    void *p = MyPlayer(); if (!p) return;
    unsigned char *pv = (unsigned char *)p + L.carDmg;
    unsigned char cur = 0; if (!SafeRead(pv, &cur, 1)) return;
    if (gAntiBulldoze) { if (cur != 1) *pv = 1; applied = YES; }
    else if (applied) { *pv = 0; applied = NO; }
}

// ---- Anti-Water: ThirdPersonController.waterWalkSpeed/waterRunSpeed (6.5.6: +184/+188) are set equal to the normal walk/run speeds ----
static void WaterTick(void) {
    static void *obj; static float ow = 0, orr = 0; static BOOL applied;
    if (L.waterWalk <= 0) return;
    if (!gAntiWater && !applied) return;
    void *tc = ModObj(L.pTC); if (!tc) return;
    float ww = 0, wr = 0, w = 0, r = 0;
    if (!SafeRead((char *)tc + L.waterWalk, &ww, 4) || !SafeRead((char *)tc + L.waterRun, &wr, 4) ||
        !SafeRead((char *)tc + L.walk, &w, 4) || !SafeRead((char *)tc + L.run, &r, 4)) return;
    if (tc != obj) { obj = tc; applied = NO; }
    if (gAntiWater) {
        if (!applied) { ow = ww; orr = wr; applied = YES; }
        *(float *)((char *)tc + L.waterWalk) = w; *(float *)((char *)tc + L.waterRun) = r;
    } else if (applied) {
        *(float *)((char *)tc + L.waterWalk) = ow; *(float *)((char *)tc + L.waterRun) = orr; applied = NO;
    }
}
static void IceWaterTick(void) { WaterTick(); }

// ---- Invisibility (v18.3): PlayerBehavior.playerMesh (+496) -> Renderer::set_enabled, PLUS every Renderer under your player
//   (SetAllRenderers, defined after the il2cpp helpers). Local only: it only changes what YOUR screen draws. ----
static BOOL gInvisBad;
static void SetAllRenderers(void *p, BOOL vis);   // defined further down, after the il2cpp reflection helpers
static void InvisTick(void) {
    static BOOL applied;
    if (!gInvis && !applied) return;
    if (L.rendererField < 0) return;
    ICALL(f, "UnityEngine.Renderer::set_enabled"); if (!f) return;
    void *p = MyPlayer(); if (!p) return;
    void *rend = NULL; if (!SafeRead((char *)p + L.rendererField, &rend, 8) || !rend) return;
    if (!ObjIs(rend, "SkinnedMeshRenderer") && !ObjIs(rend, "MeshRenderer")) {
        gInvisBad = YES;
        SetAllRenderers(p, !gInvis);
        applied = gInvis;
        return;
    }
    gInvisBad = NO;
    ((void (*)(void *, BOOL))f)(rend, !gInvis);
    SetAllRenderers(p, !gInvis);   // v18.3: also every other renderer on the model (weapons, hair, clothes, etc.)
    applied = gInvis;
}

// ---- FOV: Camera get/set_fieldOfView icalls. gFOV < 0 = leave the game's own FOV alone (original is restored when you go back to -1). ----
static void FOVTick(void) {
    static BOOL applied; static float orig;
    if (gFOV < 0 && !applied) return;
    ICALL(sf, "UnityEngine.Camera::set_fieldOfView"); ICALL(gf, "UnityEngine.Camera::get_fieldOfView"); void *cam = MainCam();
    if (!sf || !gf || !cam) return;
    if (gFOV >= 0) { if (!applied) { orig = ((float (*)(void *))gf)(cam); applied = YES; } ((void (*)(void *, float))sf)(cam, gFOV); }
    else { ((void (*)(void *, float))sf)(cam, orig); applied = NO; }
}

// ---- Lock Respawn Position: remembers where you are; the moment your health goes from dead (<=0) to alive you are put back there. ----
static void LockRespawnCapture(void) {
    void *p = MyPlayer(); if (!p) return;
    gLockedRespawn = GetPos(GetTransform(p)); gHaveLockedRespawn = YES;
}
static void LockRespawnTick(void) {
    static int prevHp = 1, hold;
    if (!gLockRespawn || !gHaveLockedRespawn) { prevHp = 1; hold = 0; return; }
    void *p = MyPlayer(); if (!p) return;
    int hp = 1; if (!SafeRead((char *)p + L.hp, &hp, 4)) return;
    if (prevHp <= 0 && hp > 0) hold = 20;   // just respawned: keep putting you back for ~0.4 s so the game's own spawn can't win
    prevHp = hp;
    if (hold > 0) { hold--; void *t = GetTransform(p); if (t) SetPos(t, gLockedRespawn); }
}

// ---- Cars (6.5.6). Offsets verified from the field-offset table + your CHECK ALL / float dumps (identical on both builds):
//   PlayerBehavior: currentCar +696, nearestCar +512, carIWantGet +704, damageFromCar +667
//   CarBehavior   : BasicInput +760, RCCcar +824, initialMaxSpeed +832, initialEngineTorque +836, jumpForce +1064
//   RCC_CarControllerV3: gearSpeed[] +216, engineTorque +224, defMaxSpeed +280, maxspeed +284,
//                        gasInput +488, brakeInput +492, handbrakeInput +504, turboBoost +732, NoS +736, NoSConsumption +740, NoSRegenerateTime +744 ----
#define OFF_RCC_GEAR 216
#define OFF_RCC_TORQUE 224
#define OFF_RCC_DEFMAX 280
#define OFF_RCC_MAXSPD 284
#define OFF_RCC_GAS 488
#define OFF_RCC_BRAKE 492
#define OFF_RCC_NOS 736
#define OFF_RCC_NOSUSE 740
#define OFF_RCC_NOSREGEN 744
#define OFF_CAR_INITSPD 832
#define OFF_CAR_INITTQ 836
#define OFF_NEARCAR 512   // PlayerBehavior.nearestCar
#define OFF_WANTCAR 704   // PlayerBehavior.carIWantGet
#define SPEED_PUSH 8.0f   // extra forward acceleration (m/s^2) per +1.0 of the speed multiplier, while gas is held
#define SPEED_CAP 1000.f  // never push beyond this many m/s
#define JUMP_BASE 7.0f    // m/s of upward speed per 1.0 of the car jump multiplier (JUMP button)
static BOOL gCarJumpOn, gCarSpeedOn, gSteal; static float gCarJumpMult = 1.f, gCarSpeedMult = 1.f;
static BOOL gNitroOn;   // v19.7: the on-screen NITRO button is gone; nitro power now acts while the game's CarBoostButton is held
static BOOL gInfNitro; static float gNitroMult = 1.f;
static BOOL SaneF(float v) { return v == v && fabsf(v) > 0.001f && fabsf(v) < 1e6f; }
static BOOL RdF(void *b, int off, float *o) { return b && SafeRead((char *)b + off, o, 4) && SaneF(*o); }
static void WrF(void *b, int off, float v) { float t; if (b && SafeRead((char *)b + off, &t, 4)) *(float *)((char *)b + off) = v; }
static void *CurCar(void) {
    void *p = MyPlayer(); if (!p || L.carJumpBase < 0) return NULL;
    void *c = NULL;
    if (!SafeRead((char *)p + L.carJumpBase, &c, 8) || !c || !ObjIs(c, "CarBehavior")) return NULL;
    return c;
}
static void *RccOf(void *car) {
    void *r = NULL;
    if (!car || L.carSpeedOff < 0 || !SafeRead((char *)car + L.carSpeedOff, &r, 8) || !r) return NULL;
    char n[16]; ClassName(r, n);
    if (strncmp(n, "RCC_CarControll", 15)) return NULL;   // name check matches any version suffix
    return r;
}
// The car's Rigidbody (RCC.rigid): found by class name so no hard-coded offset is needed.
static void *RigOf(void *r) {
    static int off = -1;
    if (!r) return NULL;
    void *p = NULL;
    if (off >= 0) { if (SafeRead((char *)r + off, &p, 8) && p && ObjIs(p, "Rigidbody")) return p; off = -1; }
    for (int o = 24; o < 200; o += 8) {
        p = NULL; if (!SafeRead((char *)r + o, &p, 8) || (uintptr_t)p < 0x100000000ULL) continue;
        char n[16]; ClassName(p, n);
        if (!strcmp(n, "Rigidbody")) { off = o; return p; }
    }
    return NULL;
}
static BOOL PhysOK(void) {
    return IcallAddr("UnityEngine.Rigidbody::INTERNAL_get_velocity") && IcallAddr("UnityEngine.Rigidbody::INTERNAL_set_velocity") && IcallAddr("UnityEngine.Rigidbody::INTERNAL_CALL_AddForce");
}
static BOOL RigVel(void *rb, V3 *v) { ICALL(g, "UnityEngine.Rigidbody::INTERNAL_get_velocity"); if (!g || !rb) return NO; ((void (*)(void *, V3 *))g)(rb, v); return YES; }
static BOOL RigSetVel(void *rb, V3 v) { ICALL(s, "UnityEngine.Rigidbody::INTERNAL_set_velocity"); if (!s || !rb) return NO; ((void (*)(void *, V3 *))s)(rb, &v); return YES; }
static void RigAccel(void *rb, V3 dir, float a) {   // ForceMode.Acceleration (5): mass-independent push
    ICALL(af, "UnityEngine.Rigidbody::INTERNAL_CALL_AddForce"); if (!af || !rb) return;
    V3 f = { dir.x * a, dir.y * a, dir.z * a }; ((void (*)(void *, V3 *, int))af)(rb, &f, 5);
}
static BOOL CarFwd(void *car, V3 *f) {
    void *t = GetTransform(car); if (!t) return NO;
    Q4 q = GetRot(t);
    f->x = 2 * (q.x * q.z + q.w * q.y); f->y = 2 * (q.y * q.z - q.w * q.x); f->z = 1 - 2 * (q.x * q.x + q.y * q.y);
    return YES;
}
// RCC gearSpeed is a float[] (IL2CPP array: length at +0x18, elements from +0x20). Used for display in CHECK ALL only.
static float *GearArr(void *r, int *n) {
    void *arr = NULL; long long len = 0;
    if (!r || !SafeRead((char *)r + OFF_RCC_GEAR, &arr, 8) || !arr || (uintptr_t)arr < 0x100000000ULL) return NULL;
    if (!SafeRead((char *)arr + 0x18, &len, 8) || len < 1 || len > 16) return NULL;
    for (long long i = 0; i < len; i++) { float t; if (!SafeRead((char *)arr + 0x20 + i * 4, &t, 4) || t != t || fabsf(t) > 1e5f) return NULL; }
    *n = (int)len; return (float *)((char *)arr + 0x20);
}
typedef struct { void *car; BOOL aj, as, hd, hi; float oj, om, od, oi; } CarSave;
static CarSave gCS;
static void CarRestoreSpeed(CarSave *z, void *c) {
    void *r = RccOf(c);
    if (r) { WrF(r, OFF_RCC_MAXSPD, z->om); if (z->hd) WrF(r, OFF_RCC_DEFMAX, z->od); }
    if (z->hi) WrF(c, OFF_CAR_INITSPD, z->oi);
    z->as = NO;
}
static void CarRestore(CarSave *z) {
    void *c = z->car;
    if (c && ObjIs(c, "CarBehavior")) {
        if (z->aj) WrF(c, L.carJumpOff, z->oj);
        if (z->as) CarRestoreSpeed(z, c);
    }
    memset(z, 0, sizeof *z);
}
// Vehicle speed: lifts the game's own top-speed limits (RCC maxspeed/defMaxSpeed and CarBehavior.initialMaxSpeed) by the multiplier and,
// while gas is held, adds forward acceleration so the car really gets there. Gears and torque are left alone (scaling them starved the RPM).
static void CarModsTick(void) {
    CarSave *z = &gCS;
    BOOL wj = gCarJumpOn && L.carJumpOff >= 0, ws = gCarSpeedOn && L.carSpeedOff >= 0;
    if (!wj && !ws && !z->aj && !z->as) return;
    void *c = CurCar();
    if (c != z->car) { CarRestore(z); z->car = c; }   // left the car or changed car: put the old one back first
    if (!c) return;
    float v = 0;
    if (wj) {   // jumpForce is only used by the game's own jump button (e.g. Rocket Ball); our JUMP button uses the multiplier directly
        if (RdF(c, L.carJumpOff, &v) || z->aj) {
            if (!z->aj) { z->oj = v; z->aj = YES; }
            WrF(c, L.carJumpOff, z->oj * gCarJumpMult);
        }
    } else if (z->aj) { WrF(c, L.carJumpOff, z->oj); z->aj = NO; }
    void *r = RccOf(c);
    if (ws && r) {
        float ms = 0;
        if (z->as || RdF(r, OFF_RCC_MAXSPD, &ms)) {
            if (!z->as) {
                z->om = ms; z->hd = RdF(r, OFF_RCC_DEFMAX, &z->od); z->hi = RdF(c, OFF_CAR_INITSPD, &z->oi); z->as = YES;
            }
            float m = gCarSpeedMult;
            WrF(r, OFF_RCC_MAXSPD, z->om * m);
            if (z->hd) WrF(r, OFF_RCC_DEFMAX, z->od * m);
            if (z->hi) WrF(c, OFF_CAR_INITSPD, z->oi * m);
            if (m > 1.001f && PhysOK()) {
                float gas = 0, brk = 0; V3 vel = {0}, fw;
                BOOL g = SafeRead((char *)r + OFF_RCC_GAS, &gas, 4) && gas == gas && gas > 0.1f && gas <= 1.5f;
                BOOL b = SafeRead((char *)r + OFF_RCC_BRAKE, &brk, 4) && brk == brk && brk > 0.1f && brk <= 1.5f;
                void *rb = RigOf(r);
                if (g && !b && rb && RigVel(rb, &vel) && CarFwd(c, &fw) && sqrtf(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z) < SPEED_CAP)
                    RigAccel(rb, fw, (m - 1.f) * SPEED_PUSH);
            }
        }
    } else if (z->as && !ws) CarRestoreSpeed(z, c);
}
// Nitro (v19.7): the power slider acts only while the game's own CarBoostButton is held (BoostButtonHeld, defined with the reflection helpers),
// or while the NoS fuel is visibly draining (the game is boosting). Infinite nitro pins the NoS fuel at its maximum.
static BOOL BoostButtonHeld(void);
static void NitroTick(void) {
    static void *car; static float maxNos, last; static CFAbsoluteTime boostUntil;
    if (!gNitroOn && !gInfNitro) { car = NULL; return; }
    void *c = CurCar(); void *r = c ? RccOf(c) : NULL;
    if (!r) { car = NULL; return; }
    float nos = 0;
    if (!SafeRead((char *)r + OFF_RCC_NOS, &nos, 4) || nos != nos || nos < -1.f || nos > 1e6f) return;
    if (r != car) { car = r; maxNos = nos; last = nos; boostUntil = 0; }
    if (nos > maxNos) maxNos = nos;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (nos < last - 0.0005f) boostUntil = now + 0.15;   // the game's own boost is draining fuel right now
    BOOL held = BoostButtonHeld() || now < boostUntil;    // CarBoostButton pressed OR fuel draining
    if (gNitroOn && held && PhysOK()) {
        void *rb = RigOf(r); V3 vel = {0}, fw;
        if (rb && RigVel(rb, &vel) && CarFwd(c, &fw) && sqrtf(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z) < SPEED_CAP)
            RigAccel(rb, fw, (gNitroMult - 1.f) * SPEED_PUSH);   // power slider only acts while the boost button is down
    }
    if (gInfNitro && nos < maxNos) { *(float *)((char *)r + OFF_RCC_NOS) = maxNos; nos = maxNos; }   // fuel pinned at full
    last = nos;
}
// Drift: while the on-screen DRIFT button is held, the car's handbrake input is forced to 1 (works on every car).
#define OFF_RCC_HAND 504   // RCC_CarControllerV3.handbrakeInput
static BOOL gDriftOn, gDriftHeld;
static void DriftTick(void) {
    if (!gDriftOn || !gDriftHeld) return;
    void *c = CurCar(); void *r = c ? RccOf(c) : NULL; if (!r) return;
    float t = 0; if (SafeRead((char *)r + OFF_RCC_HAND, &t, 4) && t == t && fabsf(t) < 10.f) *(float *)((char *)r + OFF_RCC_HAND) = 1.f;
}
// Car jump (JUMP button): adds upward speed = JUMP_BASE x the car jump multiplier.
static NSString *DoCarJump(void) {
    if (!PhysOK()) return @"Car jump button needs the newer 6.5.6 build";
    void *c = CurCar(); if (!c) return @"Sit in a car first";
    void *rb = RigOf(RccOf(c)); V3 v = {0};
    if (!rb || !RigVel(rb, &v)) return @"Car rigidbody not found";
    v.y += JUMP_BASE * gCarJumpMult; RigSetVel(rb, v);
    return @"Jump!";
}
// ---- Steal cars (v18.6). The game only fills nearestCar when its own trigger fires, so we find the nearest car ourselves: every live
//   CarBehavior (subclasses included, via KindOf) within 12 m. forward declarations: these are defined further down with the il2cpp helpers.
//   v19.7: StealPrepCar() sets ownership/lock flags on the target car by name, ShowGetInCarButton() switches on the game's own get-in button. ----
static BOOL KindOf(void *o, const char *nm);
static long long IL2LiveBehavioursEx(void **arr, BOOL activeOnly);
static long long LiveActive(void **arr);
static BOOL IL2Ready(void);
static void StealPrepCar(void *car);
static void ShowGetInCarButton(void);
static void DevForceEnter(void *car);
static void *FindNearestCar(void) {
    void *p = MyPlayer(); if (!p || !IL2Ready()) return NULL;
    void *pt = GetTransform(p); if (!pt) return NULL;
    V3 pp = GetPos(pt);
    void *arr = NULL; long long n = LiveActive(&arr);
    void *best = NULL; float bd = 12.f * 12.f;   // max grab distance: 12 m
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i);
        if (!o || !KindOf(o, "CarBehavior")) continue;
        void *t = GetTransform(o); if (!t) continue;
        V3 q = GetPos(t); float dx = q.x - pp.x, dy = q.y - pp.y, dz = q.z - pp.z, d = dx*dx + dy*dy + dz*dz;
        if (d < bd) { bd = d; best = o; }
    }
    return best;
}
#define CAR_DOOR_RANGE 3.5f
static void ShowGetInCarButtonNear(void *car) {
    if (!car) return;
    void *p = MyPlayer(); void *pt = p ? GetTransform(p) : NULL, *ct = car ? GetTransform(car) : NULL;
    if (!pt || !ct) return;
    V3 pp = GetPos(pt), cp = GetPos(ct);
    float dx = pp.x - cp.x, dy = pp.y - cp.y, dz = pp.z - cp.z;
    if (dx*dx + dy*dy + dz*dz > CAR_DOOR_RANGE * CAR_DOOR_RANGE) return;   // only near the car, like the game's own trigger
    ShowGetInCarButton();
}
// Steal cars: every 0.25 s points the game's own "nearest car" and "car I want to get into" at the nearest car, so the door button targets it.
static void StealTick(void) {
    static CFAbsoluteTime last;
    if (!gSteal || gVer != 656) return;
    void *p = MyPlayer(); if (!p) return;
    void *cur = NULL; if (!SafeRead((char *)p + L.carJumpBase, &cur, 8) || cur) return;   // already driving
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - last < 0.25) return; last = now;   // scan 4x/second, not every tick
    void *nc = FindNearestCar(); if (!nc) return;
    *(void **)((char *)p + OFF_NEARCAR) = nc;
    *(void **)((char *)p + OFF_WANTCAR) = nc;
    StealPrepCar(nc);          // v19.7: make the car look like yours (ownership/lock flags by name)
    ShowGetInCarButtonNear(nc);   // v23.5: the door button only within 3.5 m of the car (was: forced whenever a car was within 12 m)
}
// "Enter nearest car now": finds the nearest car, sets nearestCar + carIWantGet, then calls the game's own PlayerBehavior::GetInCar() (no arguments).
static NSString *EnterNearestCar(void) {
    if (gVer != 656) return @"Steal cars is 6.5.6 only";
    if (!gGetInCarAddr) return @"GetInCar address isn't verified for this build yet";
    void *p = MyPlayer(); if (!p) return @"No player yet - start a mission first";
    void *cur = NULL; SafeRead((char *)p + L.carJumpBase, &cur, 8);
    if (cur) return @"You are already in a car";
    void *nc = FindNearestCar(); if (!nc) return @"No car within 12 m";
    *(void **)((char *)p + OFF_NEARCAR) = nc;
    *(void **)((char *)p + OFF_WANTCAR) = nc;
    StealPrepCar(nc);
    DevForceEnter(nc);
    return @"Tried to enter the nearest car";
}
// Car offset scanner: lists player/car fields that point at Car* or RCC* objects, with their byte offsets.
static NSString *CarScan(void) {
    void *p = MyPlayer(); if (!p) return @"No player yet - start a mission first";
    NSMutableString *o = [NSMutableString string]; void *first = NULL;
    for (int off = 0; off < 1400; off += 8) {
        void *c = NULL; if (!SafeRead((char *)p + off, &c, 8) || (uintptr_t)c < 0x100000000ULL) continue;
        char n[16]; ClassName(c, n);
        if (strncmp(n, "Car", 3) && strncmp(n, "RCC", 3) && strncmp(n, "Titan", 5)) continue;
        [o appendFormat:@"player+%d=%s | ", off, n];
        if (!first && !strncmp(n, "CarBehavior", 11)) first = c;
    }
    if (first) for (int off = 0; off < 1400; off += 8) {
        void *c = NULL; if (!SafeRead((char *)first + off, &c, 8) || (uintptr_t)c < 0x100000000ULL) continue;
        char n[16]; ClassName(c, n);
        if (strncmp(n, "RCC", 3) && strncmp(n, "Basic", 5)) continue;
        [o appendFormat:@"car+%d=%s | ", off, n];
    }
    return o.length ? o : @"Nothing found - sit in a car first";
}
// Dumps plausible float fields of the RCC controller (which=0) or the CarBehavior (which=1). '*' marks values 30-500 (likely speed/torque).
static NSString *CarFloatDump(int which) {
    void *c = CurCar(); if (!c) return @"Sit in a car first";
    void *o = which == 0 ? RccOf(c) : c; if (!o) return @"RCC object not found - run Scan car offsets";
    NSMutableString *s = [NSMutableString string];
    for (int off = 0; off < (which == 0 ? 780 : 1400); off += 4) {
        float v = 0; if (!SafeRead((char *)o + off, &v, 4) || !SaneF(v)) continue;
        [s appendFormat:@"%d=%.4g%s ", off, v, (fabsf(v) >= 30 && fabsf(v) <= 500) ? "*" : ""];
    }
    return s.length ? s : @"No float fields found";
}
// Checks every mod on the Vehicles tab and reports what it can read.
static NSString *CarVerify(void) {
    void *p = MyPlayer(); if (!p) return @"No player yet - start a mission first";
    NSMutableString *s = [NSMutableString string]; char n[16];
    void *c = CurCar(); void *r = c ? RccOf(c) : NULL; float v = 0;
    [s appendFormat:@"Car (player+%d): %s | ", L.carJumpBase, c ? "OK" : "NOT IN CAR"];
    if (c && SafeRead((char *)c + L.carJumpOff, &v, 4)) [s appendFormat:@"jumpForce @%d = %.4g%s | ", L.carJumpOff, v, SaneF(v) ? "" : " (odd value)"];
    else [s appendFormat:@"jumpForce @%d: unreadable | ", L.carJumpOff];
    if (c && SafeRead((char *)c + OFF_CAR_INITSPD, &v, 4)) [s appendFormat:@"initialMaxSpeed @%d = %.4g | ", OFF_CAR_INITSPD, v];
    if (c && SafeRead((char *)c + OFF_CAR_INITTQ, &v, 4)) [s appendFormat:@"initialEngineTorque @%d = %.4g | ", OFF_CAR_INITTQ, v];
    [s appendFormat:@"RCC (car+%d): %s | ", L.carSpeedOff, r ? "OK" : "NOT FOUND"];
    if (r && SafeRead((char *)r + OFF_RCC_MAXSPD, &v, 4)) [s appendFormat:@"maxspeed @%d = %.4g%s | ", OFF_RCC_MAXSPD, v, SaneF(v) ? "" : " (odd value)"];
    if (r && SafeRead((char *)r + OFF_RCC_DEFMAX, &v, 4)) [s appendFormat:@"defMaxSpeed @%d = %.4g | ", OFF_RCC_DEFMAX, v];
    if (r && SafeRead((char *)r + OFF_RCC_TORQUE, &v, 4)) [s appendFormat:@"engineTorque @%d = %.4g | ", OFF_RCC_TORQUE, v];
    if (r && SafeRead((char *)r + OFF_RCC_GAS, &v, 4)) [s appendFormat:@"gasInput @%d = %.3g (hold gas and re-check: should be ~1) | ", OFF_RCC_GAS, v];
    if (r && SafeRead((char *)r + OFF_RCC_BRAKE, &v, 4)) [s appendFormat:@"brakeInput @%d = %.3g | ", OFF_RCC_BRAKE, v];
    if (r && SafeRead((char *)r + OFF_RCC_HAND, &v, 4)) [s appendFormat:@"handbrake @%d = %.3g (hold DRIFT and re-check: should be 1) | ", OFF_RCC_HAND, v];
    if (r && SafeRead((char *)r + OFF_RCC_NOS, &v, 4)) [s appendFormat:@"NoS @%d = %.4g | ", OFF_RCC_NOS, v];
    if (r && SafeRead((char *)r + OFF_RCC_NOSUSE, &v, 4)) [s appendFormat:@"NoSConsumption @%d = %.4g | ", OFF_RCC_NOSUSE, v];
    if (r && SafeRead((char *)r + OFF_RCC_NOSREGEN, &v, 4)) [s appendFormat:@"NoSRegen @%d = %.4g | ", OFF_RCC_NOSREGEN, v];
    int gn = 0; float *g = r ? GearArr(r, &gn) : NULL;
    if (g) { [s appendString:@"gearSpeed[] = "]; for (int i = 0; i < gn; i++) [s appendFormat:@"%.4g ", g[i]]; [s appendString:@"| "]; }
    else if (r) [s appendString:@"gearSpeed[]: not readable | "];
    [s appendFormat:@"Physics icalls (nitro/jump/speed push): %s | ", PhysOK() ? "OK" : "MISSING - older build, those features are off"];
    void *rb = r ? RigOf(r) : NULL; V3 vel = {0};
    [s appendFormat:@"Rigidbody: %s", rb ? "OK" : "NOT FOUND"];
    if (rb && RigVel(rb, &vel)) [s appendFormat:@" (speed %.1f m/s)", sqrtf(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z)];
    [s appendString:@" | "];
    unsigned char b = 9; BOOL okb = L.carDmg >= 0 && SafeRead((char *)p + L.carDmg, &b, 1);
    [s appendFormat:@"Anti-bulldoze byte @%d = %d %s | ", L.carDmg, b, (okb && b <= 1) ? "(ok)" : "(not a 0/1 flag)"];
    void *nc = NULL; SafeRead((char *)p + OFF_NEARCAR, &nc, 8); ClassName(nc, n);
    [s appendFormat:@"nearestCar @%d = %s | ", OFF_NEARCAR, nc ? n : "null (walk next to a car)"];
    void *wc = NULL; SafeRead((char *)p + OFF_WANTCAR, &wc, 8); ClassName(wc, n);
    [s appendFormat:@"carIWantGet @%d = %s | ", OFF_WANTCAR, wc ? n : "null"];
    void *cc = NULL; SafeRead((char *)p + L.carJumpBase, &cc, 8); ClassName(cc, n);
    [s appendFormat:@"currentCar = %s%s | ", cc ? n : "null", (cc && !strncmp(n, "TitanBehavior", 13)) ? " (Titan)" : ""];
    return s;
}

// ---- Titan (6.5.6). When you drive a Titan, PlayerBehavior.currentCar (+696) is a TitanBehavior. Offsets from the field-offset table:
//   TitanBehavior: titanController +712, initialMaxSpeed +900, mainWeaponsMaxTimeToReload +932, mainWeaponsCurrentTimeToReload +936,
//                  reloadMainWeaponsTime +940, reloadingMainWeapons +944 (bool), additionalWeaponsShootingTime +948,
//                  reloadAdditionalWeaponsTime +952, additionalWeaponsCurrentTimeToReload +956
//   TitanController: moveSpeed +32 ----
#define OFF_TB_CTRL 712
#define OFF_TB_INITSPD 900
#define OFF_TB_MAXRELOAD 932
#define OFF_TB_CURRELOAD 936
#define OFF_TB_RELOAD 940
#define OFF_TB_RELOADING 944
#define OFF_TB_ADDSHOOT 948
#define OFF_TB_ADDRELOAD 952
#define OFF_TB_ADDCUR 956
#define OFF_TC_MOVE 32
#define TITAN_RAPID 0.1f
static FMod gTitanSpeedMod;
static void *CurTitan(void) {
    void *p = MyPlayer(); if (!p || gVer != 656 || L.carJumpBase < 0) return NULL;
    void *c = NULL;
    if (!SafeRead((char *)p + L.carJumpBase, &c, 8) || !c || !ObjIs(c, "TitanBehavior")) return NULL;
    return c;
}
static const int kTRapid[4] = { OFF_TB_MAXRELOAD, OFF_TB_RELOAD, OFF_TB_ADDSHOOT, OFF_TB_ADDRELOAD };
typedef struct { void *t; BOOL as, ar; float spd, init, rp[4]; BOOL hs, hi, hr[4]; } TitanSave;
static TitanSave gTS;
static void TitanRestore(TitanSave *z) {
    void *t = z->t;
    if (t && ObjIs(t, "TitanBehavior")) {
        void *tc = NULL; SafeRead((char *)t + OFF_TB_CTRL, &tc, 8);
        if (z->as) { if (z->hs && tc && ObjIs(tc, "TitanController")) WrF(tc, OFF_TC_MOVE, z->spd); if (z->hi) WrF(t, OFF_TB_INITSPD, z->init); }
        if (z->ar) for (int i = 0; i < 4; i++) if (z->hr[i]) WrF(t, kTRapid[i], z->rp[i]);
    }
    memset(z, 0, sizeof *z);
}
static void TitanTick(void) {
    TitanSave *z = &gTS;
    BOOL ws = gTitanSpeedMod.on && gVer == 656, wr = gTitanRapid && gVer == 656, wa = gTitanAmmo && gVer == 656;
    if (!ws && !wr && !wa && !z->as && !z->ar) return;
    void *t = CurTitan();
    if (t != z->t) { TitanRestore(z); z->t = t; }   // left the Titan or changed Titan: put the old one back
    if (!t) return;
    void *tc = NULL; SafeRead((char *)t + OFF_TB_CTRL, &tc, 8);
    BOOL tcOk = tc && ObjIs(tc, "TitanController");
    if (ws && tcOk) {
        if (!z->as) { z->hs = RdF(tc, OFF_TC_MOVE, &z->spd); z->hi = RdF(t, OFF_TB_INITSPD, &z->init); z->as = (z->hs || z->hi); }
        float m = gTitanSpeedMod.val > 0 ? gTitanSpeedMod.val : 1.f;
        if (z->hs) WrF(tc, OFF_TC_MOVE, z->spd * m);
        if (z->hi) WrF(t, OFF_TB_INITSPD, z->init * m);
    } else if (z->as && !ws) {
        if (z->hs && tcOk) WrF(tc, OFF_TC_MOVE, z->spd);
        if (z->hi) WrF(t, OFF_TB_INITSPD, z->init);
        z->as = NO; z->hs = z->hi = NO;
    }
    if (wr) {
        if (!z->ar) { for (int i = 0; i < 4; i++) z->hr[i] = RdF(t, kTRapid[i], &z->rp[i]); z->ar = YES; }
        for (int i = 0; i < 4; i++) if (z->hr[i]) WrF(t, kTRapid[i], z->rp[i] * TITAN_RAPID);
    } else if (z->ar) {
        for (int i = 0; i < 4; i++) if (z->hr[i]) WrF(t, kTRapid[i], z->rp[i]);
        z->ar = NO; memset(z->hr, 0, sizeof z->hr);
    }
    if (wa) {
        unsigned char b = 0; float zero = 0.f, tmp;
        if (SafeRead((char *)t + OFF_TB_RELOADING, &b, 1) && b <= 1) *(unsigned char *)((char *)t + OFF_TB_RELOADING) = 0;
        if (SafeRead((char *)t + OFF_TB_CURRELOAD, &tmp, 4)) *(float *)((char *)t + OFF_TB_CURRELOAD) = zero;
        if (SafeRead((char *)t + OFF_TB_ADDCUR, &tmp, 4)) *(float *)((char *)t + OFF_TB_ADDCUR) = zero;
    }
}

static int WeaponSlots(void **vals) {
    void *p = MyPlayer(), *wm = NULL, *dict = NULL, *v = NULL; int n = 0;
    if (!p || !SafeRead((char *)p + L.pWM, &wm, 8) || !wm || !SafeRead((char *)wm + L.wmSlots, &dict, 8) || !dict ||
        !SafeRead((char *)dict + 40, &v, 8) || !v || !SafeRead((char *)dict + 56, &n, 4) || n <= 0 || n > 16) return 0;
    *vals = v; return n;
}

// applied bits: 1 = one shot, 2 = rapid rate, 4 = spread, 8 = rapid bullets, 16 = ammo lock
typedef struct { float o[6]; int applied; int bo[2]; int ao[2]; } WSave;
static NSMutableDictionary *gWSave;
static void WRead(void *w, WSave *z) {
    int offs[6] = { L.wDmg, L.wTbs, L.wSpread, L.wMin, L.wMax, L.wGrowth };
    for (int i = 0; i < 6; i++) { z->o[i] = 0; SafeRead((char *)w + offs[i], &z->o[i], 4); }
    z->bo[0] = z->bo[1] = 0;
    if (L.wBul > 0) { SafeRead((char *)w + L.wBul, &z->bo[0], 4); SafeRead((char *)w + L.wCBul, &z->bo[1], 4); }
    z->ao[0] = z->ao[1] = 0;
    SafeRead((char *)w + L.mch, &z->ao[0], 4); SafeRead((char *)w + L.mam, &z->ao[1], 4);
}
static void WPut(void *w, int idx, float v) {
    int offs[6] = { L.wDmg, L.wTbs, L.wSpread, L.wMin, L.wMax, L.wGrowth }; float t;
    if (SafeRead((char *)w + offs[idx], &t, 4)) *(float *)((char *)w + offs[idx]) = v;
}
static void WPutI(void *w, int off, int v) {
    int t; if (off > 0 && SafeRead((char *)w + off, &t, 4)) *(int *)((char *)w + off) = v;
}
static void WeaponModsTick(void) {
    BOOL any = gRapid || gNoSpread || gSuperSpread || gOneShot;
    if (!gWSave) gWSave = [NSMutableDictionary dictionary];
    if (!any && !gWSave.count) return;
    void *vals = NULL; int n = WeaponSlots(&vals);
    for (int i = 0; i < n; i++) {
        void *slot = ArrAt(vals, i), *w = NULL;
        if (!slot || !SafeRead((char *)slot + 40, &w, 8) || !w || !UAlive(w)) continue;   // v21.10: the missing liveness check
        NSValue *key = [NSValue valueWithPointer:w];
        NSMutableData *d = gWSave[key]; WSave *sv = d ? (WSave *)d.mutableBytes : NULL;
        if (!sv && any) { WSave z; memset(&z, 0, sizeof z); WRead(w, &z); d = [NSMutableData dataWithBytes:&z length:sizeof z]; gWSave[key] = d; sv = (WSave *)d.mutableBytes; }
        if (!sv) continue;
        if (gOneShot) { WPut(w, 0, 99999999.f); sv->applied |= 1; }
        else if (sv->applied & 1) { WPut(w, 0, sv->o[0]); sv->applied &= ~1; }
        if (gRapid) { WPut(w, 1, MAX(sv->o[1] * 0.2f, 0.02f)); sv->applied |= 2; }
        else if (sv->applied & 2) { WPut(w, 1, sv->o[1]); sv->applied &= ~2; }
        if (gNoSpread || gSuperSpread) {
            float v = gNoSpread ? 0.f : 30.f;
            WPut(w, 2, v); WPut(w, 3, v); WPut(w, 4, v); WPut(w, 5, 0.f); sv->applied |= 4;
        } else if (sv->applied & 4) { for (int k = 2; k < 6; k++) WPut(w, k, sv->o[k]); sv->applied &= ~4; }
        if (gRapid && L.wBul > 0 && sv->bo[0] > 0 && sv->bo[0] < 1000) { WPutI(w, L.wBul, RAPID_BULLETS); WPutI(w, L.wCBul, RAPID_BULLETS); sv->applied |= 8; }
        else if (sv->applied & 8) { WPutI(w, L.wBul, sv->bo[0]); WPutI(w, L.wCBul, sv->bo[1]); sv->applied &= ~8; }
        if (!any && !sv->applied) [gWSave removeObjectForKey:key];
    }
}

// ---- Free camera X/Y/Z (v18.3): the General-tab "Free camera X/Y/Z - / +" buttons add to gCamOff, and CamTick keeps the main camera at
//   (the game's own camera position + that offset) every 20 ms. If the game moves the camera itself, the new position becomes the base.
//   When all three offsets are back at 0 the camera is simply left on the game's position. ----
static float gCamOff[3]; static BOOL gCamActive; static V3 gCamBase, gCamLast; static void *gCamT;
static void CamTick(void) {
    BOOL nz = gCamOff[0] != 0 || gCamOff[1] != 0 || gCamOff[2] != 0;
    if (!nz && !gCamActive) return;
    void *cam = MainCam(); void *t = cam ? GetTransform(cam) : NULL; if (!t) return;
    V3 cur = GetPos(t);
    float dx = cur.x - gCamLast.x, dy = cur.y - gCamLast.y, dz = cur.z - gCamLast.z;
    if (t != gCamT || !gCamActive || dx*dx + dy*dy + dz*dz > 1e-6f) { gCamT = t; gCamBase = cur; }  // game moved it: new base
    gCamActive = YES;
    V3 n = { gCamBase.x + gCamOff[0], gCamBase.y + gCamOff[1], gCamBase.z + gCamOff[2] };
    SetPos(t, n); gCamLast = n;
    if (!nz) gCamActive = NO;   // offsets back to 0: camera was just put back on the game's position
}

// runs every 20 ms: weapons + ammo + the vehicle/Titan/respawn/nitro/drift/player-scale/jetpack/fly/auto-shoot/telekill hooks so the game
// can't overwrite them between the slower 0.1 s ticks
static void PlayerScaleTick(void);   // defined further down with the size sliders
__attribute__((unused)) static void TelekillMove(void);      // Telekill (defined further down; v21.6: no longer called)
static void MeleeRangeTick(void);
static void SilentAimTick(void);
static void FlyTick(void);           // Fly (defined further down)
static void AutoShootTick(void);     // Auto shoot (defined further down)
static BOOL gNoCarCD;                // v19.7: remove car spawn cooldown (defined further down with the reflection helpers)
static void CooldownTick(void);
static void WeaponScaleTick(void);   // v20.3 weapon size slider (defined after Akimbo)
static void OEMoveTick(void);
static void FastTick(void) { OEMoveTick(); WeaponScaleTick(); WeaponModsTick(); CarModsTick(); NitroTick(); DriftTick(); TitanTick(); CooldownTick(); LockRespawnTick(); PlayerScaleTick(); FlyTick(); AutoShootTick(); SilentAimTick(); MeleeRangeTick(); CamTick(); if (gJet) JetTick(); }

// ===================== REAL IL2CPP REFLECTION (6.5.6 only - both builds export the full embedding API) =====================
// Confirmed present in the standard binary's dyld export trie: domain_get, domain_assembly_open, assembly_get_image, class_from_name,
// class_get_type, type_get_object, class_get_methods, method_get_name, method_get_param_count, runtime_invoke, string_new,
// class_get_parent, class_get_fields, field_get_name, field_get_type, field_get_offset, field_get_flags, type_get_type,
// object_get_class, class_get_name. This lets the lobby-name scan work the same way the old 4.4.1 LobbyRename did, but through the
// real embedding API instead of hand-walking Il2CppClass, so it needs no struct-layout offsets at all.
typedef struct { void *(*domain_get)(void); void *(*domain_assembly_open)(void *, const char *); void *(*assembly_get_image)(void *);
    void *(*class_from_name)(void *, const char *, const char *); void *(*class_get_type)(void *); void *(*type_get_object)(void *);
    void *(*class_get_methods)(void *, void **); const char *(*method_get_name)(void *); unsigned (*method_get_param_count)(void *);
    void *(*runtime_invoke)(void *, void *, void **, void **); void *(*string_new)(const char *); void *(*class_get_parent)(void *);
    void *(*class_get_fields)(void *, void **); const char *(*field_get_name)(void *); void *(*field_get_type)(void *);
    size_t (*field_get_offset)(void *); int (*field_get_flags)(void *); int (*type_get_type)(void *);
    void *(*object_get_class)(void *); const char *(*class_get_name)(void *); BOOL ok, tried; } IL2Api;
static IL2Api gIL2;
static BOOL IL2Ready(void) {
    if (gVer != 656) return NO;
    if (gIL2.tried) return gIL2.ok;
    gIL2.tried = YES;
#define DL(f) (*(void **)&gIL2.f = dlsym(RTLD_DEFAULT, "il2cpp_" #f))
    BOOL ok = DL(domain_get) && DL(domain_assembly_open) && DL(assembly_get_image) && DL(class_from_name) && DL(class_get_type) &&
        DL(type_get_object) && DL(class_get_methods) && DL(method_get_name) && DL(method_get_param_count) && DL(runtime_invoke) &&
        DL(string_new) && DL(class_get_parent) && DL(class_get_fields) && DL(field_get_name) && DL(field_get_type) &&
        DL(field_get_offset) && DL(field_get_flags) && DL(type_get_type) && DL(object_get_class) && DL(class_get_name);
#undef DL
    gIL2.ok = ok; return ok;
}
static void *IL2Image(const char *asmName) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithUTF8String:asmName];
    NSValue *cv = cache[key]; if (cv) return cv.pointerValue;
    void *dom = gIL2.domain_get(); if (!dom) return NULL;
    void *img = NULL; char dll[160]; snprintf(dll, sizeof dll, "%s.dll", asmName);
    const char *tries[2] = { asmName, dll };
    for (int i = 0; i < 2 && !img; i++) { void *a = gIL2.domain_assembly_open(dom, tries[i]); if (a) img = gIL2.assembly_get_image(a); }
    if (!img) {   // fall back to the image of a class in your player's inheritance chain whose assembly name matches
        static const char *(*cgan)(void *); static void *(*cgi)(void *); static BOOL ld;
        if (!ld) { ld = YES; *(void **)&cgan = dlsym(RTLD_DEFAULT, "il2cpp_class_get_assemblyname"); *(void **)&cgi = dlsym(RTLD_DEFAULT, "il2cpp_class_get_image"); }
        void *pl = MyPlayer();
        if (pl && cgan && cgi) for (void *k = gIL2.object_get_class(pl); k && !img; k = gIL2.class_get_parent(k)) { const char *an = cgan(k); if (an && strstr(an, asmName)) img = cgi(k); }
    }
    if (img) cache[key] = [NSValue valueWithPointer:img];
    return img;
}
static void *IL2FindMethod(void *klass, const char *name, int paramCount) {
    void *it = NULL, *m;
    while ((m = gIL2.class_get_methods(klass, &it))) {
        const char *n = gIL2.method_get_name(m);
        if (n && !strcmp(n, name) && (paramCount < 0 || (int)gIL2.method_get_param_count(m) == paramCount)) return m;
    }
    return NULL;
}
// v18.3: Invisibility helper (declared near InvisTick). Calls Component.GetComponentsInChildren(Type, bool includeInactive) with
// typeof(Renderer) on your player and sets every returned Renderer enabled/disabled. Local only - changes what YOUR screen draws.
static void SetAllRenderers(void *p, BOOL vis) {
    static void *m, *rt; static BOOL tried;
    ICALL(sf, "UnityEngine.Renderer::set_enabled"); if (!sf || !p || !IL2Ready()) return;
    if (!tried) {
        tried = YES;
        void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
        void *rk = img ? gIL2.class_from_name(img, "UnityEngine", "Renderer") : NULL;
        if (rk) { void *ty = gIL2.class_get_type(rk); if (ty) rt = gIL2.type_get_object(ty); }
        void *ck = img ? gIL2.class_from_name(img, "UnityEngine", "Component") : NULL;
        if (ck) m = IL2FindMethod(ck, "GetComponentsInChildren", 2);
    }
    if (!m || !rt) return;
    BOOL inc = YES; void *args[2] = { rt, &inc }, *exc = NULL;
    void *arr = gIL2.runtime_invoke(m, p, args, &exc);
    long long n = 0;
    if (exc || !arr || !SafeRead((char *)arr + 0x18, &n, 8) || n <= 0 || n > 500) return;
    for (long long i = 0; i < n; i++) { void *r = ArrAt(arr, i); if (r) ((void (*)(void *, BOOL))sf)(r, vis); }
}
// Every live MonoBehaviour-derived object in the game right now (lobby UI included), via the real UnityEngine.Object.FindObjectsOfType(Type)
// (falling back to Resources.FindObjectsOfTypeAll, which also catches inactive objects). Returns the count; *arr is the managed array.
// activeOnly = YES prefers FindObjectsOfType (active scene objects, never prefabs/assets) - used to find live weapons and cars - but
// v18.5: if that active-only scan finds nothing, it falls back to FindObjectsOfTypeAll anyway.
static long long IL2LiveBehavioursEx(void **arr, BOOL activeOnly) {
    *arr = NULL; if (!IL2Ready()) return 0;
    static void *mbType, *objKlass, *resKlass, *findM, *findAllM; static CFAbsoluteTime lastTry;
    if (!mbType && CFAbsoluteTimeGetCurrent() - lastTry > 2.0) {   // v18.9: retry every 2 s until it works (used to give up forever after one failure)
        lastTry = CFAbsoluteTimeGetCurrent();
        void *imgUE = IL2Image("UnityEngine"); if (!imgUE) imgUE = IL2Image("UnityEngine.CoreModule");
        void *mbKlass = imgUE ? gIL2.class_from_name(imgUE, "UnityEngine", "MonoBehaviour") : NULL;
        if (mbKlass) { void *ty = gIL2.class_get_type(mbKlass); if (ty) mbType = gIL2.type_get_object(ty); }
        objKlass = imgUE ? gIL2.class_from_name(imgUE, "UnityEngine", "Object") : NULL;
        resKlass = imgUE ? gIL2.class_from_name(imgUE, "UnityEngine", "Resources") : NULL;
        if (objKlass) findM = IL2FindMethod(objKlass, "FindObjectsOfType", 1);
        if (resKlass) findAllM = IL2FindMethod(resKlass, "FindObjectsOfTypeAll", 1);
    }
    if (!mbType) return 0;
    void *exc = NULL; void *ret = NULL; void *args[1] = { mbType };
    if (!activeOnly && findAllM) { exc = NULL; ret = gIL2.runtime_invoke(findAllM, NULL, args, &exc); if (exc) ret = NULL; }
    if (!ret && findM) { exc = NULL; ret = gIL2.runtime_invoke(findM, NULL, args, &exc); if (exc) ret = NULL; }
    if (!ret && activeOnly && findAllM) { exc = NULL; ret = gIL2.runtime_invoke(findAllM, NULL, args, &exc); if (exc) ret = NULL; }   // v18.5 fallback
    if (!ret) return 0;
    long long len = 0;
    if (!SafeRead((char *)ret + 0x18, &len, 8) || len <= 0 || len > 20000) return 0;
    *arr = ret; return len;
}
__attribute__((unused)) static long long IL2LiveBehaviours(void **arr) { return IL2LiveBehavioursEx(arr, NO); }
// v21.2: one shared scene scan per 0.5 s instead of every feature re-scanning the whole scene on its own timer.
static void *gLCArrA; static long long gLCLenA; static CFAbsoluteTime gLCAtA;
static void *gLCArrN; static long long gLCLenN; static CFAbsoluteTime gLCAtN;
static long long LiveActive(void **arr) {   // shared cache for every "active objects" scan
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - gLCAtA > 0.5) { gLCAtA = now; gLCArrA = NULL; gLCLenA = IL2LiveBehavioursEx(&gLCArrA, YES); }
    *arr = gLCArrA; return gLCLenA;
}
static long long LiveAll(void **arr) {   // shared cache for every "all objects, inactive included" scan
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - gLCAtN > 0.5) { gLCAtN = now; gLCArrN = NULL; gLCLenN = IL2LiveBehavioursEx(&gLCArrN, NO); }
    *arr = gLCArrN; return gLCLenN;
}
// v21.2: sets PlayerPrefs ints through il2cpp (6.5.6 build) - used by Infinite currency and Unlock all.
static void IL2PrefsSetInts(const char *const *keys, size_t n, int val) {
    void *ue = IL2Image("UnityEngine"); if (!ue) ue = IL2Image("UnityEngine.CoreModule");
    void *k = ue ? gIL2.class_from_name(ue, "UnityEngine", "PlayerPrefs") : NULL;
    void *setI = k ? IL2FindMethod(k, "SetInt", 2) : NULL; if (!setI) return;
    for (size_t i = 0; i < n; i++) {
        void *sk = gIL2.string_new(keys[i]); int v = val; void *args[2] = { sk, &v }, *exc = NULL;
        gIL2.runtime_invoke(setI, NULL, args, &exc);
    }
    void *sv = IL2FindMethod(k, "Save", 0); if (sv) { void *e = NULL; gIL2.runtime_invoke(sv, NULL, NULL, &e); }
}
typedef struct { unsigned long (*image_get_class_count)(void *); void *(*image_get_class)(void *, unsigned long);
    void (*field_static_get_value)(void *, void *); void (*field_static_set_value)(void *, void *);
    void *(*array_new)(void *, unsigned long); void *(*get_corlib)(void); void *(*method_get_param)(void *, unsigned);
    const char *(*class_get_namespace)(void *); void *(*class_get_image)(void *);
    BOOL tried, ok; } IL2X;
static IL2X gX;
static BOOL IL2XReady(void) {
    if (!IL2Ready()) return NO;
    if (gX.tried) return gX.ok;
    gX.tried = YES;
    *(void **)&gX.image_get_class_count = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count");
    *(void **)&gX.image_get_class = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class");
    *(void **)&gX.field_static_get_value = dlsym(RTLD_DEFAULT, "il2cpp_field_static_get_value");
    *(void **)&gX.field_static_set_value = dlsym(RTLD_DEFAULT, "il2cpp_field_static_set_value");
    *(void **)&gX.array_new = dlsym(RTLD_DEFAULT, "il2cpp_array_new");
    *(void **)&gX.get_corlib = dlsym(RTLD_DEFAULT, "il2cpp_get_corlib");
    *(void **)&gX.method_get_param = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param");
    *(void **)&gX.class_get_namespace = dlsym(RTLD_DEFAULT, "il2cpp_class_get_namespace");
    *(void **)&gX.class_get_image = dlsym(RTLD_DEFAULT, "il2cpp_class_get_image");
    gX.ok = gX.array_new && gX.get_corlib && gX.method_get_param;   // v18.9: the static-field functions are NOT exported by this binary, so they are optional
    return gX.ok;
}

// ===================== PHOTON / MATCH API DISCOVERY (READ-ONLY) =====================
// This deliberately enumerates method names and parameter counts only. It does NOT invoke
// Photon or game methods: metadata names alone do not establish safe signatures or authority.
static NSString *OERoomAPIScan(BOOL matchOnly) {
    if (gVer != 656) return @"Room API scan: this build is 6.5.6 only";
    if (!IL2Ready()) return @"Room API scan: core IL2CPP reflection exports unavailable";
    // Do not gate this scanner on IL2XReady(): that helper also requires unrelated
    // array/static-field exports. Class enumeration needs only these two exports.
    if (!gX.image_get_class_count)
        *(void **)&gX.image_get_class_count = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class_count");
    if (!gX.image_get_class)
        *(void **)&gX.image_get_class = dlsym(RTLD_DEFAULT, "il2cpp_image_get_class");
    if (!gX.image_get_class_count || !gX.image_get_class)
        return [NSString stringWithFormat:@"Room API scan: class enumeration symbols missing (count=%@, class=%@)",
            gX.image_get_class_count ? @"found" : @"missing",
            gX.image_get_class ? @"found" : @"missing"];
    const char *assemblies[] = {
        "Assembly-CSharp", "Assembly-CSharp-firstpass",
        "PhotonUnityNetworking", "PhotonRealtime", "Photon3Unity3D"
    };
    const char *roomTerms[] = {
        "CreateRoom", "JoinRoom", "LeaveRoom", "OnJoinedRoom", "OnLeftRoom",
        "OnCreatedRoom", "OnConnectedToMaster", "OnJoinedLobby",
        "isMasterClient", "IsMasterClient", "isOpen", "IsOpen",
        "isVisible", "IsVisible", "CloseConnection", "set_isOpen",
        "set_isVisible", "CurrentRoom", "get_room"
    };
    const char *matchTerms[] = {
        "startPVP", "StartPVP", "EndPVP", "EndGame", "StartRace",
        "StartRound", "SetRoomStartTimestamp", "showEndGameHolder",
        "butCreateRoomPVP", "butCreateRoomAndPlay", "butEndGameExitMenu"
    };
    NSMutableString *report = [NSMutableString stringWithFormat:
        @"%@ API scan (read-only)\n", matchOnly ? @"Match" : @"Photon room"];
    int hits = 0, classes = 0;
    for (unsigned ai = 0; ai < sizeof(assemblies)/sizeof(assemblies[0]); ai++) {
        void *img = IL2Image(assemblies[ai]);
        if (!img) continue;
        unsigned long count = gX.image_get_class_count ? gX.image_get_class_count(img) : 0;
        for (unsigned long ci = 0; ci < count; ci++) {
            void *k = gX.image_get_class(img, ci);
            if (!k) continue;
            const char *cn = gIL2.class_get_name(k);
            const char *ns = gX.class_get_namespace ? gX.class_get_namespace(k) : "";
            if (!cn) continue;
            void *it = NULL, *m;
            while ((m = gIL2.class_get_methods(k, &it))) {
                const char *mn = gIL2.method_get_name(m);
                if (!mn) continue;
                BOOL match = NO;
                const char **terms = matchOnly ? matchTerms : roomTerms;
                unsigned tn = matchOnly ? (unsigned)(sizeof(matchTerms)/sizeof(matchTerms[0]))
                                         : (unsigned)(sizeof(roomTerms)/sizeof(roomTerms[0]));
                for (unsigned ti = 0; ti < tn; ti++) {
                    if (strcasestr(mn, terms[ti])) { match = YES; break; }
                }
                if (!match) continue;
                if (hits < 90) {
                    [report appendFormat:@"%@::%@  (%u parameter(s))\n",
                        (ns && *ns) ? [NSString stringWithUTF8String:ns] : @"",
                        [NSString stringWithUTF8String:cn],
                        (unsigned)gIL2.method_get_param_count(m)];
                    [report appendFormat:@"  %@\n", [NSString stringWithUTF8String:mn]];
                }
                hits++;
            }
            classes++;
        }
    }
    [report appendFormat:@"\nScanned %d class(es); %d matching method(s).", classes, hits];
    if (!hits) [report appendString:@"\nNo matching runtime methods were found in the scanned assemblies."];
    [report appendString:@"\nNames/counts are discovery evidence only; no methods were called."];
    return report;
}
static void *IL2MethodUp(void *k, const char *nm, int pc) {
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) { void *m = IL2FindMethod(k, nm, pc); if (m) return m; }
    return NULL;
}
// KindOf: walks the whole il2cpp class hierarchy by name (v18.5). Used for cars, weapons and to skip other PlayerBehavior objects.
static BOOL KindOf(void *o, const char *nm) {
    if (!ObjLive(o)) return NO;   // v21.9
    void *k = gIL2.object_get_class(o);
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) { const char *n = gIL2.class_get_name(k); if (n && !strcmp(n, nm)) return YES; }
    return NO;
}

// ===== v19.7: field-by-name helpers, CarBoostButton, steal prep, car cooldown =====
// FieldList: [name, il2cpp type (2 bool, 8 int, 12 float, 18 class), offset] for every instance field of an object's class chain (cached per class).
static NSArray *FieldList(void *obj) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    if (!obj || !IL2Ready() || !ObjLive(obj)) return nil;   // v21.9
    void *k0 = gIL2.object_get_class(obj); if (!k0) return nil;
    NSValue *key = [NSValue valueWithPointer:k0]; NSArray *hit = cache[key]; if (hit) return hit;
    NSMutableArray *a = [NSMutableArray array]; void *k = k0;
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;   // skip static fields
            const char *fn = gIL2.field_get_name(fi); if (!fn) continue;
            void *ty = gIL2.field_get_type(fi); int tt = ty ? gIL2.type_get_type(ty) : 0;
            size_t off = gIL2.field_get_offset(fi); if (!off || off > 8192) continue;
            [a addObject:@[[NSString stringWithUTF8String:fn], @(tt), @(off)]];
        }
    }
    cache[key] = a; return a;
}
static NSString *ObjClassName(void *o) {
    const char *n = (o && IL2Ready() && ObjLive(o)) ? gIL2.class_get_name(gIL2.object_get_class(o)) : NULL;   // v21.9
    return n ? [NSString stringWithUTF8String:n] : @"?";
}

// CarBoostButton: the game's on-screen boost button. "Held" = any bool field named press/hold/down/held is true.
static void *gBB, *gBBk; static CFAbsoluteTime gBBt;
static BOOL BoostButtonHeld(void) {
    if (gVer != 656 || !IL2Ready()) return NO;
    if (gBB) { void *k = NULL; if (!SafeRead(gBB, &k, 8) || k != gBBk) gBB = NULL; }
    if (!gBB) {
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gBBt < 0.5) return NO; gBBt = now;
        void *arr = NULL; long long n = LiveActive(&arr);
        for (long long i = 0; i < n && arr; i++) { void *o = ArrAt(arr, i); if (o && KindOf(o, "CarBoostButton")) { gBB = o; SafeRead(o, &gBBk, 8); break; } }
        if (!gBB) return NO;
    }
    for (NSArray *f in FieldList(gBB)) {
        if ([f[1] intValue] != 2) continue;
        NSString *n = [f[0] lowercaseString];
        if (![n containsString:@"press"] && ![n containsString:@"hold"] && ![n containsString:@"down"] && ![n containsString:@"held"]) continue;
        unsigned char v = 0; if (SafeRead((char *)gBB + [f[2] intValue], &v, 1) && v == 1) return YES;
    }
    return NO;
}

// Steal cars: make the target car look like "yours" (ownership / lock flags found by name) before the game's GetInCar runs.
static void StealPrepCar(void *car) {
    static const char *allow[] = { "isMine", "_isMine", "photonIsMine", "canGetIn", "canGetInCar", "mayGetIn" };
    static const char *block[] = { "locked", "isLocked", "isBusy", "busy", "hasDriver", "isOccupied", "occupied", "isOwned", "owned" };
    for (NSArray *f in FieldList(car)) {
        if ([f[1] intValue] != 2) continue;
        const char *n = [f[0] UTF8String]; int v = -1;
        for (size_t i = 0; i < sizeof allow / sizeof *allow; i++) if (!strcasecmp(n, allow[i])) v = 1;
        for (size_t i = 0; i < sizeof block / sizeof *block; i++) if (!strcasecmp(n, block[i])) v = 0;
        if (v < 0) continue;
        unsigned char *p = (unsigned char *)car + [f[2] intValue], cur = 9;
        if (SafeRead(p, &cur, 1) && cur <= 1) *p = (unsigned char)v;
    }
}
static void StealPrepDriver(void *car, void *player) {
    static const char *driverNames[] = { "driver", "currentDriver", "driverPlayer", "pilot", "myDriver" };
    for (NSArray *f in FieldList(car)) {
        if ([f[1] intValue] != 18) continue;   // class-typed field
        const char *n = [f[0] UTF8String]; BOOL match = NO;
        for (size_t i = 0; i < sizeof driverNames / sizeof *driverNames; i++) if (!strcasecmp(n, driverNames[i])) { match = YES; break; }
        if (!match) continue;
        void *cur = NULL; if (SafeRead((char *)car + [f[2] intValue], &cur, 8) && cur == player) continue;
        *(void **)((char *)car + [f[2] intValue]) = player;
    }
    void *r = RccOf(car); if (!r) return;
    static const char *onNames[] = { "canControl", "isControllable", "playerControl", "manualControl", "useInput" };
    static const char *offNames[] = { "aiControl", "autoDrive", "isAI", "aiInput" };
    for (NSArray *f in FieldList(r)) {
        if ([f[1] intValue] != 2) continue;
        const char *n = [f[0] UTF8String]; int v = -1;
        for (size_t i = 0; i < sizeof onNames / sizeof *onNames; i++) if (!strcasecmp(n, onNames[i])) v = 1;
        for (size_t i = 0; i < sizeof offNames / sizeof *offNames; i++) if (!strcasecmp(n, offNames[i])) v = 0;
        if (v < 0) continue;
        unsigned char *p = (unsigned char *)r + [f[2] intValue], cur = 9;
        if (SafeRead(p, &cur, 1) && cur <= 1) *p = (unsigned char)v;
    }
}
// Door button: finds a live object holding a class-typed field called "buttonGetInCar" and switches its GameObject on (best effort, 6.5.6 only).
static void ShowGetInCarButton(void) {
    static void *holder, *holderK; static int off = -1; static CFAbsoluteTime t;
    ICALL(sa, "UnityEngine.GameObject::SetActive"); if (!sa || !IL2Ready()) return;
    if (holder) { void *k = NULL; if (!SafeRead(holder, &k, 8) || k != holderK) holder = NULL; }
    if (!holder) {
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - t < 2.0) return; t = now;
        void *arr = NULL; long long n = LiveAll(&arr);
        for (long long i = 0; i < n && arr && !holder; i++) { void *o = ArrAt(arr, i); if (!o) continue;
            for (NSArray *f in FieldList(o)) if ([f[1] intValue] == 18 && !strcasecmp([f[0] UTF8String], "buttonGetInCar")) { holder = o; off = [f[2] intValue]; SafeRead(o, &holderK, 8); break; } }
        if (!holder) return;
    }
    void *b = NULL; if (off < 0 || !SafeRead((char *)holder + off, &b, 8) || !b || (uintptr_t)b < 0x100000000ULL) return;
    void *go = KindOf(b, "GameObject") ? b : GOOf(b); if (!go) return;
    ((void (*)(void *, BOOL))sa)(go, YES);
}
static NSString *StealDiag(void) {
    void *c = CurCar() ?: FindNearestCar(); void *p = MyPlayer();
    if (!c || !p) return @"Stand next to a car (or sit in one) in a mission first";
    NSMutableString *s = [NSMutableString stringWithFormat:@"%@ bool fields: ", ObjClassName(c)];
    for (NSArray *f in FieldList(c)) if ([f[1] intValue] == 2) {
        unsigned char v = 9; SafeRead((char *)c + [f[2] intValue], &v, 1); [s appendFormat:@"%@=%d, ", f[0], v]; }
    [s appendString:@"| player methods: "];
    void *k = gIL2.object_get_class(p);
    for (int d = 0; k && d < 6; d++, k = gIL2.class_get_parent(k)) { void *it = NULL, *m;
        while ((m = gIL2.class_get_methods(k, &it))) { const char *n = gIL2.method_get_name(m);
            if (n && (strcasestr(n, "getin") || strcasestr(n, "maygetin") || strcasestr(n, "car"))) [s appendFormat:@"%s/%u, ", n, gIL2.method_get_param_count(m)]; } }
    return s;
}

// Remove car spawn cooldown: every int/float field whose name has "car" + respawn/cooldown/spawntime/wait (chase cars excluded) is held at 0; originals are restored when it is turned off.
static NSMutableArray *gCDList; static CFAbsoluteTime gCDT; static NSMutableDictionary *gCDOrig;
static BOOL CDName(const char *cn) {
    NSString *s = [NSString stringWithUTF8String:cn].lowercaseString;
    if ([s containsString:@"chase"] || ![s containsString:@"car"]) return NO;
    return [s containsString:@"respawn"] || [s containsString:@"cooldown"] || [s containsString:@"spawntime"] || [s containsString:@"wait"];
}
static NSArray *CDFields(void *o) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    void *k = NULL; if (!SafeRead(o, &k, 8)) return nil;
    NSValue *key = [NSValue valueWithPointer:k]; NSArray *h = cache[key]; if (h) return h;
    NSMutableArray *a = [NSMutableArray array];
    for (NSArray *f in FieldList(o)) { int t = [f[1] intValue]; if ((t == 12 || t == 8) && CDName([f[0] UTF8String])) [a addObject:f]; }
    cache[key] = a; return a;
}
static void CooldownTick(void) {
    if (!gCDOrig) gCDOrig = [NSMutableDictionary dictionary];
    if (!gNoCarCD) {
        for (NSArray *e in gCDList) { void *o = [e[0] pointerValue], *k = [e[1] pointerValue], *k2 = NULL;
            NSNumber *orig = gCDOrig[[NSString stringWithFormat:@"%p:%@", o, e[2]]];
            if (orig && SafeRead(o, &k2, 8) && k2 == k) WPutI(o, [e[2] intValue], (int)orig.unsignedIntValue); }
        gCDList = nil; [gCDOrig removeAllObjects]; return;
    }
    if (gVer != 656 || !IL2Ready()) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (!gCDList || now - gCDT > 1.0) {
        gCDT = now; NSMutableArray *a = [NSMutableArray array];
        void *arr = NULL; long long n = LiveAll(&arr);
        for (long long i = 0; i < n && arr; i++) { void *o = ArrAt(arr, i); if (!o) continue;
            NSArray *fl = CDFields(o); if (!fl.count) continue; void *k = NULL; SafeRead(o, &k, 8);
            for (NSArray *f in fl) [a addObject:@[[NSValue valueWithPointer:o], [NSValue valueWithPointer:k], f[2]]]; }
        gCDList = a;
    }
    for (NSArray *e in gCDList) {
        void *o = [e[0] pointerValue], *k = [e[1] pointerValue], *k2 = NULL; int off = [e[2] intValue];
        if (!SafeRead(o, &k2, 8) || k2 != k) continue;
        unsigned cur = 0; if (!SafeRead((char *)o + off, &cur, 4)) continue;
        NSString *key = [NSString stringWithFormat:@"%p:%@", o, e[2]];
        if (!gCDOrig[key]) gCDOrig[key] = @(cur);
        if (cur) WPutI(o, off, 0);
    }
}
static NSString *CooldownDiag(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection (6.5.6 only)";
    NSMutableString *s = [NSMutableString string]; void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, NO); int cnt = 0;
    for (long long i = 0; i < n && arr && cnt < 60; i++) { void *o = ArrAt(arr, i); if (!o) continue;
        for (NSArray *f in FieldList(o)) { int t = [f[1] intValue]; NSString *nm = [f[0] lowercaseString];
            if ((t != 12 && t != 8) || (![nm containsString:@"respawn"] && ![nm containsString:@"cooldown"])) continue;
            int raw = 0; SafeRead((char *)o + [f[2] intValue], &raw, 4);
            if (t == 12) { float fv; memcpy(&fv, &raw, 4); [s appendFormat:@"%@.%@(f)=%.4g%s, ", ObjClassName(o), f[0], fv, CDName([f[0] UTF8String]) ? " [ZEROED]" : ""]; }
            else [s appendFormat:@"%@.%@(i)=%d%s, ", ObjClassName(o), f[0], raw, CDName([f[0] UTF8String]) ? " [ZEROED]" : ""];
            cnt++; } }
    return s.length ? s : @"No respawn/cooldown fields found on live objects - open the car spawn menu first";
}

static BOOL SafeObj(void *o);   // defined further down (v20.2 helpers)
// Marks every shop button currently ON SCREEN as owned via its own "product" field. Only ever touches live
// MarketProductButton/MarketVehicleSkinButton/MarketVehicleUpgradeButton instances, which only exist while the shop is open.
__attribute__((unused)) static void UnlockFieldTick(void) {
    if (!gUnlock || gVer != 656 || !IL2Ready()) return;
    void *arr = NULL; long long n = LiveActive(&arr);
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o || !SafeObj(o)) continue;
        if (!KindOf(o, "MarketProductButton") && !KindOf(o, "MarketVehicleSkinButton") && !KindOf(o, "MarketVehicleUpgradeButton")) continue;
        void *prod = NULL;
        for (NSArray *f in FieldList(o)) {
            if ([f[1] intValue] != 18) continue;
            const char *fn = [f[0] UTF8String]; if (strcasecmp(fn, "product") && strcasecmp(fn, "productToBuy")) continue;
            if (SafeRead((char *)o + [f[2] intValue], &prod, 8) && prod) break;
            prod = NULL;
        }
        if (!prod || !SafeObj(prod)) continue;
        for (NSArray *f in FieldList(prod)) {
            if ([f[1] intValue] != 2) continue;
            const char *fn = [f[0] UTF8String]; if (strcasecmp(fn, "_purchased") && strcasecmp(fn, "purchased")) continue;
            unsigned char *p = (unsigned char *)prod + [f[2] intValue], cur = 0;
            if (SafeRead(p, &cur, 1) && cur != 1) *p = 1;
        }
    }
}

// ---- Gradient name builder + broadcast toggle ----

static NSString *NameStripTags(NSString *s) {
    NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:@"\\[([0-9A-Fa-f]{6}|-|/?[bBiIuUsS])\\]" options:0 error:nil];
    return [re stringByReplacingMatchesInString:s options:0 range:NSMakeRange(0, s.length) withTemplate:@""];
}
static BOOL gRainbow;
static unsigned RainbowAt(NSUInteger i, NSUInteger n) {   // red -> violet across the name
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [[UIColor colorWithHue:(n > 1 ? 0.83 * i / (n - 1) : 0) saturation:1 brightness:1 alpha:1] getRed:&r green:&g blue:&b alpha:&a];
    return ((unsigned)(r * 255 + 0.5) << 16) | ((unsigned)(g * 255 + 0.5) << 8) | (unsigned)(b * 255 + 0.5);
}
static BOOL HexParse(NSString *s, unsigned *out) {
    s = [[(s ?: @"") stringByReplacingOccurrencesOfString:@"#" withString:@""] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    NSCharacterSet *bad = [NSCharacterSet characterSetWithCharactersInString:@"0123456789abcdefABCDEF"].invertedSet;
    if (s.length == 3) {   // short form: f00 -> ff0000
        NSMutableString *l = [NSMutableString string];
        for (NSUInteger i = 0; i < 3; i++) { unichar c = [s characterAtIndex:i]; [l appendFormat:@"%C%C", c, c]; }
        s = l;
    }
    if (s.length != 6 || [s rangeOfCharacterFromSet:bad].location != NSNotFound) return NO;
    return [[NSScanner scannerWithString:s] scanHexInt:out];
}
static UIColor *NameUIColor(unsigned c) {
    return [UIColor colorWithRed:((c >> 16) & 255) / 255.0 green:((c >> 8) & 255) / 255.0 blue:(c & 255) / 255.0 alpha:1];
}
static unsigned NameMix(unsigned a, unsigned b, float t) {
    unsigned r = 0;
    for (int sh = 16; sh >= 0; sh -= 8) r |= (unsigned)(((a >> sh) & 255) * (1 - t) + ((b >> sh) & 255) * t + 0.5f) << sh;
    return r;
}
static void NameAdd(NSMutableAttributedString *p, NSString *s, unsigned c) {
    [p appendAttributedString:[[NSAttributedString alloc] initWithString:s attributes:@{NSForegroundColorAttributeName: NameUIColor(c)}]];
}
// Returns the text to copy (with colour tags) and fills `preview` with how it should look.
static NSString *NameBuild(NSString *text, BOOL grad, unsigned c1, unsigned c2, BOOL soft, NSMutableAttributedString *preview) {
    NSMutableString *out = [NSMutableString string];
    NSString *plain = NameStripTags(text);
    if (grad || gRainbow) {
        NSMutableArray *chars = [NSMutableArray array];
        [plain enumerateSubstringsInRange:NSMakeRange(0, plain.length) options:NSStringEnumerationByComposedCharacterSequences
                               usingBlock:^(NSString *sub, NSRange r, NSRange er, BOOL *stop) { [chars addObject:sub]; }];
        NSUInteger n = chars.count;
        for (NSUInteger i = 0; i < n; i++) {
            NSString *ch = chars[i];
            unsigned c = gRainbow ? RainbowAt(i, n) : NameMix(c1, c2, n > 1 ? (float)i / (n - 1) : 0.f);
            if ([ch isEqualToString:@" "]) [out appendString:ch];
            else [out appendFormat:@"[%06X]%@", c, ch];
            NameAdd(preview, ch, c);
        }
        if (!soft) [out appendString:@"[-]"];
    } else {
        [out appendString:text];
        NameAdd(preview, plain, 0xFFFFFF);
    }
    if (soft) {
        if (out.length && ![plain hasSuffix:@" "]) { [out appendString:@" "]; NameAdd(preview, @" ", 0xFFFFFF); }
        [out appendString:@"[ffffff]Software[ff0000]X"];
        NameAdd(preview, @"Software", 0xFFFFFF);
        NameAdd(preview, @"X", 0xFF0000);
    }
    return out;
}

// ---- Broadcast toggle: calls the game's own 0-argument sync/send methods on your player ----
static BOOL gBroadcast;
static CFAbsoluteTime gBroadcastAt;
static BOOL SyncCandidate(const char *nm) {
    if (!nm) return NO;
    static const char *no[] = { "pos", "rot", "anim", "car", "health", "weapon", "shoot", "damage", "ammo", "team", "score", "skin", "money", "cash", "kill" };
    for (size_t i = 0; i < sizeof no / sizeof no[0]; i++) if (strcasestr(nm, no[i])) return NO;
    BOOL what = strcasestr(nm, "info") || strcasestr(nm, "nick") || strcasestr(nm, "name") || strcasestr(nm, "player");
    return (strcasestr(nm, "sync") && what) || (strcasestr(nm, "send") && (strcasestr(nm, "info") || strcasestr(nm, "nick") || strcasestr(nm, "name")));
}
static NSString *IL2BroadcastName(void) {
    if (gVer != 656 || !IL2Ready()) return @"Broadcast is 6.5.6 only";
    void *p = MyPlayer(); if (!p) return @"Broadcast waiting - join a match";
    int called = 0; NSString *err = nil;
    void *k = gIL2.object_get_class(p);
    for (int d = 0; k && d < 7; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *m;
        while ((m = gIL2.class_get_methods(k, &it))) {
            if (!SyncCandidate(gIL2.method_get_name(m)) || gIL2.method_get_param_count(m) != 0) continue;
            void *exc = NULL; gIL2.runtime_invoke(m, p, NULL, &exc);
            if (!exc) { called++; continue; }
            void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL;
            err = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : @"unknown error";
        }
    }
    if (err) return [@"Broadcast error: " stringByAppendingString:err];
    return called ? [NSString stringWithFormat:@"Broadcast sent (%d method(s))", called] : @"No sync/send method found";
}
static void BroadcastTick(void) {   // v21.10: every 3 s while the toggle is on (a full method-enumeration call, not cheap)
    if (!gBroadcast) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - gBroadcastAt < 3.0) return;
    gBroadcastAt = now; IL2BroadcastName();
}

// ===================== INFINITE JETPACK (v18.0 rewrite) =====================
// 1) Find the JetpackBehavior: on the ThirdPersonController, then anywhere in the PlayerBehavior, then (6.5.6) among every live
//    MonoBehaviour through il2cpp reflection (rate-limited to once a second while nothing is found).
// 2) Find the fuel field(s) by NAME through il2cpp reflection: any non-static field whose name contains "fuel", except max/capacity
//    (used only as the fill target) and consumption/rate/regen/speed/time-style fields (never written). Float fields and one-float
//    value types are written in place; a class-typed field (a SaveFloat object) has its first float field written. If reflection
//    finds nothing, falls back to the old +36 float (SaveFloat struct from the 6.5.6 metadata).
// 3) Runs from FastTick (every 20 ms), so the game can't drain the tank between checks.
#define OFF_JB_FUEL_656 36
typedef struct { int off, sub, kind, role; } JFld;   // kind 0 = float at off, 2 = object pointer at off with the float at sub; role 0 = fuel, 1 = max
static void *gJB, *gJPlayer; static JFld gJF[8]; static int gJFn; static CFAbsoluteTime gJLive;
static BOOL JetFieldSkipName(const char *fn) {
    static const char *bad[] = { "consum", "rate", "regen", "speed", "time", "usage", "spend", "cost", "price", "burn", "drain", "per", "delay", "reduc", "recover" };
    for (size_t i = 0; i < sizeof bad / sizeof bad[0]; i++) if (strcasestr(fn, bad[i])) return YES;
    return NO;
}
static void JetScanFields(void *jb) {
    gJFn = 0;
    if (IL2Ready()) {
        void *k = gIL2.object_get_class(jb);
        for (int d = 0; k && d < 8 && gJFn < 8; d++, k = gIL2.class_get_parent(k)) {
            void *it = NULL, *fi;
            while (gJFn < 8 && (fi = gIL2.class_get_fields(k, &it))) {
                if (gIL2.field_get_flags(fi) & 0x10) continue;
                const char *fn = gIL2.field_get_name(fi); if (!fn || !strcasestr(fn, "fuel")) continue;
                void *ty = gIL2.field_get_type(fi); int tt = ty ? gIL2.type_get_type(ty) : 0;
                size_t off = gIL2.field_get_offset(fi); if (off == 0 || off > 4096) continue;
                int role = (strcasestr(fn, "max") || strcasestr(fn, "capac")) ? 1 : (JetFieldSkipName(fn) ? 2 : 0);
                if (role == 2) continue;
                if (tt == 12 || tt == 17) { gJF[gJFn].off = (int)off; gJF[gJFn].sub = 0; gJF[gJFn].kind = 0; gJF[gJFn].role = role; gJFn++; }
                else if (tt == 18) {   // SaveFloat-style object: write its first non-static float field
                    void *o = NULL; if (!SafeRead((char *)jb + off, &o, 8) || !o || (uintptr_t)o < 0x100000000ULL) continue;
                    void *ok = gIL2.object_get_class(o); int sub = -1;
                    for (int dd = 0; ok && dd < 4 && sub < 0; dd++, ok = gIL2.class_get_parent(ok)) {
                        void *it2 = NULL, *f2;
                        while ((f2 = gIL2.class_get_fields(ok, &it2))) {
                            if (gIL2.field_get_flags(f2) & 0x10) continue;
                            void *t2 = gIL2.field_get_type(f2);
                            if (t2 && gIL2.type_get_type(t2) == 12) { sub = (int)gIL2.field_get_offset(f2); break; }
                        }
                    }
                    if (sub > 0) { gJF[gJFn].off = (int)off; gJF[gJFn].sub = sub; gJF[gJFn].kind = 2; gJF[gJFn].role = role; gJFn++; }
                }
            }
        }
    }
    BOOL haveFuel = NO; for (int i = 0; i < gJFn; i++) if (gJF[i].role == 0) haveFuel = YES;
    if (!haveFuel) {   // reflection found no usable fuel field: old hard-coded guess
        gJF[gJFn].off = OFF_JB_FUEL_656; gJF[gJFn].sub = 0; gJF[gJFn].kind = 0; gJF[gJFn].role = 0; gJFn++;
    }
}
static void *JetFieldAddr(void *jb, JFld *f) {
    if (f->kind == 0) return (char *)jb + f->off;
    void *o = NULL; if (!SafeRead((char *)jb + f->off, &o, 8) || !o || (uintptr_t)o < 0x100000000ULL) return NULL;
    return (char *)o + f->sub;
}
static void *JetFind(void *p, void *tc) {
    void *c = NULL;
    if (tc) for (int o = 32; o <= 512; o += 8) {
        c = NULL; if (!SafeRead((char *)tc + o, &c, 8) || (uintptr_t)c < 0x100000000ULL || !ObjIs(c, "JetpackBehavior")) continue;
        return c;
    }
    for (int o = 32; o <= 1400; o += 8) {
        c = NULL; if (!SafeRead((char *)p + o, &c, 8) || (uintptr_t)c < 0x100000000ULL || !ObjIs(c, "JetpackBehavior")) continue;
        return c;
    }
    if (IL2Ready()) {
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        if (now - gJLive < 1.0) return NULL;
        gJLive = now;
        void *arr = NULL; long long n = LiveAll(&arr);
        for (long long i = 0; i < n && arr; i++) { void *o = ArrAt(arr, i); if (o && ObjIs(o, "JetpackBehavior")) return o; }
    }
    return NULL;
}
static void JetTick(void) {
    void *p = MyPlayer(); if (!p) return;
    void *tc = NULL, *jb = NULL, *fuel = NULL;
    SafeRead((char *)p + L.pTC, &tc, 8);
    if (gVer == 441) {
        if (!tc || !SafeRead((char *)tc + L.jetpack, &jb, 8) || !jb || !ObjIs(jb, "JetpackBehavior")) return;
        if (!SafeRead((char *)jb + OFF_JBFUEL, &fuel, 8) || !fuel || !ObjIs(fuel, "SaveFloat")) return;
        SaveFloatSet(fuel, 1000.f);
        return;
    }
    if (p != gJPlayer) { gJPlayer = p; gJB = NULL; gJFn = 0; }   // new player object (new mission): search again
    if (gJB && !ObjIs(gJB, "JetpackBehavior")) { gJB = NULL; gJFn = 0; }
    if (!gJB) {
        gJB = JetFind(p, tc);
        if (gJB) JetScanFields(gJB);
    }
    gJetOK = NO;
    if (!gJB || !gJFn) return;
    float maxv = 0;
    for (int i = 0; i < gJFn; i++) {
        if (gJF[i].role != 1) continue;
        float *a = (float *)JetFieldAddr(gJB, &gJF[i]), v = 0;
        if (a && SafeRead(a, &v, 4) && v == v && v > maxv && v < 1e7f) maxv = v;
    }
    float target = maxv > 1.f ? maxv : 1000.f;
    for (int i = 0; i < gJFn; i++) {
        if (gJF[i].role != 0) continue;
        float *a = (float *)JetFieldAddr(gJB, &gJF[i]), f = 0;
        if (!a || !SafeRead(a, &f, 4) || f != f || f < -1.f || f > 1e7f) continue;
        gJetOK = YES;
        if (f < target - 0.01f) *a = target;
    }
}

// ===================== v20.2 HELPERS: safe object checks, reflection calls, other players =====================
static BOOL KlassOK(void *k) {
    const char *np = NULL; char b = 0;
    return k && (uintptr_t)k >= 0x100000000ULL && SafeRead((char *)k + 0x10, &np, 8) && np && SafeRead(np, &b, 1);
}
static BOOL SafeObj(void *o) {   // true only when o is a readable pointer whose first word is a valid il2cpp class
    void *k = NULL;
    return o && (uintptr_t)o >= 0x100000000ULL && SafeRead(o, &k, 8) && KlassOK(k);
}
// v21.5: SafeObj only proves the wrapper is readable, not that Unity hasn't already destroyed the native object (weapon equip,
// leaving a match, respawn). m_CachedPtr is the first field after the header on every UnityEngine.Object and is zeroed the
// instant the native side dies - this is the real "safe to touch" check.
static BOOL UAlive(void *o) {
    if (!SafeObj(o)) return NO;
    void *cached = NULL;
    return SafeRead((char *)o + 0x10, &cached, 8) && cached != NULL;
}
// v21.9: guard for helpers that run on BOTH Unity objects and plain managed objects (Photon players, props, SaveFloat...):
// a UnityEngine.Object needs a live m_CachedPtr; a plain C# object only needs a readable class pointer.
static BOOL ObjLive(void *o) {
    if (!SafeObj(o)) return NO;
    if (!IL2Ready()) return YES;
    static void *ck[64]; static signed char cv[64];
    void *k = NULL; if (!SafeRead(o, &k, 8) || !k) return NO;
    unsigned h = (unsigned)(((uintptr_t)k >> 4) & 63); BOOL uni;
    if (ck[h] == k) uni = cv[h] != 0;
    else {
        uni = NO; void *c = k;
        for (int d = 0; c && d < 14; d++) {
            const char *n = gIL2.class_get_name(c); void *par = gIL2.class_get_parent(c);
            if (n && !strcmp(n, "Object") && par) { uni = YES; break; }   // UnityEngine.Object (System.Object has no parent)
            c = par;
        }
        ck[h] = k; cv[h] = uni ? 1 : 0;
    }
    if (!uni) return YES;
    void *cached = NULL; return SafeRead((char *)o + 0x10, &cached, 8) && cached != NULL;
}
// Finds an il2cpp method by assembly/namespace/class/name/param-count (cached, searches parent classes too).
static void *MethodOn(const char *asmName, const char *ns, const char *cn, const char *mn, int pc) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%s|%s|%s|%d", asmName, cn, mn, pc];
    NSValue *v = cache[key]; if (v) return v.pointerValue;
    if (!IL2Ready()) return NULL;
    void *img = IL2Image(asmName); if (!img && !strcmp(asmName, "UnityEngine")) img = IL2Image("UnityEngine.CoreModule");
    void *k = img ? gIL2.class_from_name(img, ns, cn) : NULL;
    void *m = k ? IL2MethodUp(k, mn, pc) : NULL;
    if (m) cache[key] = [NSValue valueWithPointer:m];
    return m;
}
static void *TypeObj(const char *asmName, const char *ns, const char *cn) {   // System.Type object for a class
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSString *key = [NSString stringWithFormat:@"%s|%s|%s", asmName, ns, cn];
    NSValue *v = cache[key]; if (v) return v.pointerValue;
    if (!IL2Ready()) return NULL;
    void *img = IL2Image(asmName); if (!img && !strcmp(asmName, "UnityEngine")) img = IL2Image("UnityEngine.CoreModule");
    void *k = img ? gIL2.class_from_name(img, ns, cn) : NULL;
    void *ty = k ? gIL2.class_get_type(k) : NULL;
    void *o = ty ? gIL2.type_get_object(ty) : NULL;
    if (o) cache[key] = [NSValue valueWithPointer:o];
    return o;
}
static void *Inv(void *m, void *obj, void **args) {   // runtime_invoke that swallows managed exceptions (returns NULL on exception)
    if (!m) return NULL;
    void *exc = NULL; void *r = gIL2.runtime_invoke(m, obj, args, &exc);
    return exc ? NULL : r;
}
// Component.GetComponentsInChildren(Type, includeInactive=true) on `comp` for the class asm/ns/cn. Returns the count; *arr is the managed array.
static long long CompsInChildren(void *comp, const char *asmName, const char *ns, const char *cn, void **arr) {
    *arr = NULL; if (!comp || !IL2Ready() || !UAlive(comp)) return 0;   // v21.9
    void *ty = TypeObj(asmName, ns, cn), *m = MethodOn("UnityEngine", "UnityEngine", "Component", "GetComponentsInChildren", 2);
    if (!ty || !m) return 0;
    BOOL inc = YES; void *args[2] = { ty, &inc };
    void *r = Inv(m, comp, args); long long n = 0;
    if (!r || !SafeRead((char *)r + 0x18, &n, 8) || n <= 0 || n > 4000) return 0;
    *arr = r; return n;
}
// UnityEngine.Object.FindObjectsOfType(typeof(cn)) - every ACTIVE object of that UnityEngine class in the scene.
static long long FindAll(const char *cn, void **arr) {
    *arr = NULL; if (!IL2Ready()) return 0;
    void *ty = TypeObj("UnityEngine", "UnityEngine", cn), *m = MethodOn("UnityEngine", "UnityEngine", "Object", "FindObjectsOfType", 1);
    if (!ty || !m) return 0;
    void *args[1] = { ty }; void *r = Inv(m, NULL, args); long long n = 0;
    if (!r || !SafeRead((char *)r + 0x18, &n, 8) || n <= 0 || n > 300000) return 0;
    *arr = r; return n;
}
static void BehaviourEnable(void *b, BOOL on) {
    void *m = MethodOn("UnityEngine", "UnityEngine", "Behaviour", "set_enabled", 1);
    if (!m || !SafeObj(b)) return;
    BOOL v = on; void *args[1] = { &v }; Inv(m, b, args);
}
static void SpriteSetAlpha(void *o, float a) {
    if (!UAlive(o)) return;
    void *k = gIL2.object_get_class(o); void *m = IL2MethodUp(k, "set_alpha", 1);
    void *args[1] = { &a }; Inv(m, o, args);
}
static float SpriteGetAlpha(void *o) {
    if (!UAlive(o)) return 1.f;
    void *k = gIL2.object_get_class(o); void *m = IL2MethodUp(k, "get_alpha", 0);
    void *r = Inv(m, o, NULL); float a = 1.f;
    if (r) SafeRead((char *)r + 0x10, &a, 4);
    return a;
}
static void *TParent(void *t) { return Inv(MethodOn("UnityEngine", "UnityEngine", "Transform", "get_parent", 0), t, NULL); }
static void *GOTransform(void *go) { return Inv(MethodOn("UnityEngine", "UnityEngine", "GameObject", "get_transform", 0), go, NULL); }
static void TSetParent(void *t, void *parent, BOOL stay) {
    void *m = MethodOn("UnityEngine", "UnityEngine", "Transform", "SetParent", 2); BOOL s = stay; void *args[2] = { parent, &s };
    Inv(m, t, args);
}
static void ObjDestroy(void *o) { void *args[1] = { o }; Inv(MethodOn("UnityEngine", "UnityEngine", "Object", "Destroy", 1), NULL, args); }
static void ObjDestroyNow(void *o) { void *args[1] = { o }; Inv(MethodOn("UnityEngine", "UnityEngine", "Object", "DestroyImmediate", 1), NULL, args); }
static BOOL KindOfPrefix(void *o, const char *pre) {
    void *k = gIL2.object_get_class(o);
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) { const char *n = gIL2.class_get_name(k); if (n && !strncmp(n, pre, strlen(pre))) return YES; }
    return NO;
}
static __attribute__((unused)) Q4 QConj(Q4 q) { Q4 r = { -q.x, -q.y, -q.z, q.w }; return r; }
static __attribute__((unused)) V3 QRotV(Q4 q, V3 v) { Q4 p = { v.x, v.y, v.z, 0 }; Q4 r = QMul(QMul(q, p), QConj(q)); V3 o = { r.x, r.y, r.z }; return o; }

// Vector3 instance fields of an object's class chain: [name, offset] (cached per class). If il2cpp_class_from_type isn't exported, every value-type field is offered
// (callers filter by name and sanity-check the floats).
static NSArray *V3FieldList(void *obj) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    static void *(*cft)(void *); static BOOL ld;
    if (!obj || !IL2Ready() || !ObjLive(obj)) return nil;   // v21.9
    if (!ld) { ld = YES; *(void **)&cft = dlsym(RTLD_DEFAULT, "il2cpp_class_from_type"); }
    void *k0 = gIL2.object_get_class(obj); if (!k0) return nil;
    NSValue *key = [NSValue valueWithPointer:k0]; NSArray *hit = cache[key]; if (hit) return hit;
    NSMutableArray *a = [NSMutableArray array]; void *k = k0;
    for (int d = 0; k && d < 10; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 17) continue;   // 17 = value type
            if (!cft) continue;   // v20.4: can't confirm this is really a Vector3 - skip it rather than risk writing through a mismatched field (Telekill WRITES through this list)
            void *kk = cft(ty); const char *cn = kk ? gIL2.class_get_name(kk) : NULL; if (!cn || strcmp(cn, "Vector3")) continue;
            const char *fn = gIL2.field_get_name(fi); size_t off = gIL2.field_get_offset(fi);
            if (!fn || !off || off > 8192) continue;
            [a addObject:@[[NSString stringWithUTF8String:fn], @(off)]];
        }
    }
    cache[key] = a; return a;
}

// Every live, active PlayerBehavior that is NOT you = the other players in the match. Returns the count (max `max`).
static int LivePlayers(void **out, int max) {
    if (gVer != 656 || !IL2Ready()) return 0;
    void *me = MyPlayer(); void *mt = me ? GetTransform(me) : NULL;
    void *arr = NULL; long long n = LiveActive(&arr); int c = 0;
    for (long long i = 0; i < n && arr && c < max; i++) {
        void *o = ArrAt(arr, i);
        if (!o || o == me || !UAlive(o) || !KindOf(o, "PlayerBehavior")) continue;
        void *t = GetTransform(o); if (!t || t == mt) continue;
        BOOL dup = NO; for (int j = 0; j < c; j++) if (out[j] == o) { dup = YES; break; }
        if (!dup) out[c++] = o;
    }
    return c;
}
// A player's display name: the PlayerNick component's nickname string (colour tags stripped), else any string field with "nick" in its name, else the GameObject name.
static NSString *PlayerLabel(void *pb) {
    if (!SafeObj(pb)) return @"?";
    void *arr = NULL; long long n = CompsInChildren(GetTransform(pb), "Assembly-CSharp", "", "PlayerNick", &arr);
    for (long long i = 0; i < n && arr; i++) {
        void *c = ArrAt(arr, i); if (!SafeObj(c)) continue;
        for (NSArray *g in FieldList(c)) {
            if ([g[1] intValue] != 14 || !strcasestr([g[0] UTF8String], "nick")) continue;
            void *s = NULL;
            if (SafeRead((char *)c + [g[2] intValue], &s, 8) && s) { NSString *r = ReadMStr(s); if (r.length) return NameStripTags(r); }
        }
    }
    for (NSArray *g in FieldList(pb)) {
        if ([g[1] intValue] != 14 || !strcasestr([g[0] UTF8String], "nick")) continue;
        void *s = NULL;
        if (SafeRead((char *)pb + [g[2] intValue], &s, 8) && s) { NSString *r = ReadMStr(s); if (r.length) return NameStripTags(r); }
    }
    return NameOf(GOOf(pb));
}

// ===================== SILENT AIM + TELEKILL (v18.6: mission enemies ONLY) =====================
// Targets are mission enemies: colliders whose name starts with "enemy" or "collidepoint" (the same objects Tp to enemy uses).
// A target's "object" is its root Transform (Transform.get_root). Your own root is never touched.
static BOOL gSilent; static float gSilentR = 50.f; static int gSilentKills;
static void *TransformRoot(void *t) {
    static void *m; static BOOL tried;
    if (!t || !IL2Ready()) return NULL;
    if (!tried) {
        tried = YES;
        void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
        void *k = img ? gIL2.class_from_name(img, "UnityEngine", "Transform") : NULL;
        if (k) m = IL2FindMethod(k, "get_root", 0);
    }
    if (!m) return NULL;
    void *exc = NULL; void *r = gIL2.runtime_invoke(m, t, NULL, &exc);
    return exc ? NULL : r;
}
// Kills every mission enemy closer than R metres to you (the object is destroyed). The `players` flag is kept for compatibility but callers pass NO.
__attribute__((unused)) static int KillInRadiusEx(float R, BOOL players) {
    void *p = MyPlayer(); if (!p) return 0;
    void *pt = GetTransform(p); if (!pt) return 0;
    ICALL(df, "UnityEngine.Object::Destroy"); if (!df) return 0;
    V3 pp = GetPos(pt); void *proot = TransformRoot(pt);
    float r2 = R * R;
    void *arr = NULL; long long len = Overlap(pp, &arr);
    NSMutableSet *done = [NSMutableSet set]; int n = 0;
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        void *go = GOOf(col); if (!go) continue;
        NSString *nm = NameOf(go).lowercaseString;
        if (![nm hasPrefix:@"enemy"] && ![nm hasPrefix:@"collidepoint"]) continue;
        void *ct = GetTransform(col); if (!ct) continue;
        V3 ep = GetPos(ct); float dx = ep.x - pp.x, dy = ep.y - pp.y, dz = ep.z - pp.z;
        if (dx*dx + dy*dy + dz*dz > r2) continue;
        void *root = TransformRoot(ct);
        if (root && (root == pt || (proot && root == proot))) continue;   // never kill yourself
        void *victim = root ? GOOf(root) : go; if (!victim) continue;
        NSValue *k = [NSValue valueWithPointer:victim]; if ([done containsObject:k]) continue;
        [done addObject:k]; ((void (*)(void *, float))df)(victim, 0.f); n++;
    }
    if (players && gVer == 656 && IL2Ready()) {   // v21.5: other players, local-only (same technique as anti-godmode)
        void *live[32]; int nl = LivePlayers(live, 32);
        for (int i = 0; i < nl; i++) {
            void *pb = live[i]; if (!UAlive(pb)) continue;
            void *lt = GetTransform(pb); if (!lt) continue;
            V3 lp = GetPos(lt); float dx = lp.x - pp.x, dy = lp.y - pp.y, dz = lp.z - pp.z;
            if (dx*dx + dy*dy + dz*dz > r2) continue;
            if (L.hp > 0) *(int *)((char *)pb + L.hp) = 0;
            void *root = TransformRoot(lt); void *victim = root ? GOOf(root) : GOOf(pb);
            if (!victim) continue;
            NSValue *k = [NSValue valueWithPointer:victim]; if ([done containsObject:k]) continue;
            [done addObject:k]; ((void (*)(void *, float))df)(victim, 0.f); n++;
        }
    }
    return n;
}

// ---- Telekill (v20.2). Grabs EVERY other player in the match (live PlayerBehavior objects that are not yours; no radius) and holds them in a fixed grid in front of you.
//   * Slots are stable: a player keeps the same slot until they leave, so nobody swaps places. The grid is anchored on YOUR position and the camera's yaw (flattened),
//     8 players per row, rows stacked further away.
//   * The game keeps pulling remote players back to their network position, so besides setting the transform (every 20 ms from FastTick AND every display frame)
//     (a) every Vector3 field on the player's scripts named like a network target position (correct/net/sync/target/real/receiv/remote/lerp/interp/smooth/dest/desired/next + "pos") is written too, and
//     (b) net-interpolation scripts (class name with TransformView / Interpolat / NetworkPos / SyncPos / NetworkTransform) are switched OFF while Telekill is on (switched back on when it is turned off).
//   Local only: it only changes where those players are drawn/simulated on YOUR device. ----
static BOOL gTelekill; static float gTkFront = 6.f; static int gTkN;
#define TK_MAX 32
typedef struct { void *pb, *k; int nf; void *fo[12], *fk[12]; int foff[12]; } TkV;
static TkV gTkV[TK_MAX]; static int gTkVn; static CFAbsoluteTime gTkScanAt;
static void *gTkDis[64], *gTkDisK[64]; static int gTkDisN;
static BOOL TkSyncClass(const char *cn) {
    return cn && (strcasestr(cn, "TransformView") || strcasestr(cn, "Interpolat") || strcasestr(cn, "NetworkPos") || strcasestr(cn, "SyncPos") || strcasestr(cn, "NetworkTransform"));
}
static BOOL TkPosField(const char *fn) {
    if (!strcasestr(fn, "pos") || strcasestr(fn, "rot")) return NO;
    static const char *no[] = { "spawn", "start", "init", "origin", "home", "default", "save", "cam" };
    static const char *yes[] = { "correct", "net", "sync", "target", "real", "receiv", "remote", "lerp", "interp", "smooth", "dest", "desired", "next" };
    for (size_t i = 0; i < sizeof no / sizeof *no; i++) if (strcasestr(fn, no[i])) return NO;
    for (size_t i = 0; i < sizeof yes / sizeof *yes; i++) if (strcasestr(fn, yes[i])) return YES;
    return NO;
}
static void TkRelease(void) {   // put every switched-off script back on
    for (int i = 0; i < gTkDisN; i++) {
        void *k = NULL;
        if (SafeRead(gTkDis[i], &k, 8) && k == gTkDisK[i]) BehaviourEnable(gTkDis[i], YES);
    }
    for (int i = 0; i < gTkVn; i++) {
        void *pb = gTkV[i].pb; if (!UAlive(pb)) continue;
        void *aArr = NULL; long long an = CompsInChildren(GetTransform(pb), "UnityEngine", "UnityEngine", "Animator", &aArr);
        for (long long j = 0; j < an && aArr; j++) {
            void *a = ArrAt(aArr, j); if (!UAlive(a)) continue;
            BOOL on = YES; void *args[1] = { &on };
            Inv(MethodOn("UnityEngine", "UnityEngine", "Animator", "set_applyRootMotion", 1), a, args);
        }
    }
    gTkDisN = 0; gTkVn = 0;
}
static void TkScanOne(TkV *v) {
    v->nf = 0;
    void *arr = NULL; long long n = CompsInChildren(GetTransform(v->pb), "UnityEngine", "UnityEngine", "MonoBehaviour", &arr);
    for (long long i = 0; i < n && arr; i++) {
        void *c = ArrAt(arr, i); if (!UAlive(c)) continue;
        void *ck = NULL; SafeRead(c, &ck, 8);
        const char *cn = gIL2.class_get_name(gIL2.object_get_class(c));
        if (c != v->pb && TkSyncClass(cn) && gTkDisN < 64) {
            BOOL have = NO; for (int j = 0; j < gTkDisN; j++) if (gTkDis[j] == c) { have = YES; break; }
            if (!have) { gTkDis[gTkDisN] = c; gTkDisK[gTkDisN] = ck; gTkDisN++; BehaviourEnable(c, NO); }
        }
        for (NSArray *f in V3FieldList(c)) {
            if (v->nf >= 12) break;
            if (!TkPosField([f[0] UTF8String])) continue;
            int off = [f[1] intValue]; V3 cur;
            if (!SafeRead((char *)c + off, &cur, sizeof cur)) continue;
            if (!(cur.x == cur.x && cur.y == cur.y && cur.z == cur.z && fabsf(cur.x) < 1e5f && fabsf(cur.y) < 1e5f && fabsf(cur.z) < 1e5f)) continue;
            v->fo[v->nf] = c; v->fk[v->nf] = ck; v->foff[v->nf] = off; v->nf++;
        }
    }
    void *aArr = NULL; long long an = CompsInChildren(GetTransform(v->pb), "UnityEngine", "UnityEngine", "Animator", &aArr);
    for (long long i = 0; i < an && aArr; i++) {
        void *a = ArrAt(aArr, i); if (!UAlive(a)) continue;
        BOOL off = NO; void *args[1] = { &off };
        Inv(MethodOn("UnityEngine", "UnityEngine", "Animator", "set_applyRootMotion", 1), a, args);
    }
}
static void TelekillScan(void) {   // 0.1 s tick from Enforce; re-reads the player list every 0.5 s
    if (!gTelekill) { if (gTkVn || gTkDisN) TkRelease(); gTkN = 0; return; }
    if (gVer != 656 || !IL2Ready()) return;
    if (!MyPlayer()) { gTkVn = 0; gTkN = 0; return; }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - gTkScanAt < 0.5) return; gTkScanAt = now;
    void *live[TK_MAX]; int nl = LivePlayers(live, TK_MAX);
    TkV nv[TK_MAX]; int nn = 0;
    for (int i = 0; i < gTkVn; i++) for (int j = 0; j < nl; j++) if (live[j] == gTkV[i].pb) {   // keep existing players in their old slots
        nv[nn].pb = live[j]; nv[nn].k = gTkV[i].k; nn++; live[j] = NULL; break;
    }
    for (int j = 0; j < nl && nn < TK_MAX; j++) if (live[j]) { nv[nn].pb = live[j]; nv[nn].k = NULL; SafeRead(live[j], &nv[nn].k, 8); nn++; }
    for (int i = 0; i < nn; i++) TkScanOne(&nv[i]);
    memcpy(gTkV, nv, sizeof(TkV) * (size_t)nn); gTkVn = nn; gTkN = nn;
}
static BOOL gMeleeAim; static float gMeleeRange = 50.f;
static void TelekillMove(void) {   // 20 ms from FastTick + every display frame
    if (!gTelekill || !gTkVn) return;
    void *p = MyPlayer(); void *pt = p ? GetTransform(p) : NULL, *cam = MainCam(); if (!pt || !cam) return;
    void *ct = GetTransform(cam); if (!ct) return;
    V3 pp = GetPos(pt); Q4 q = GetRot(ct);
    V3 f = { 2 * (q.x * q.z + q.w * q.y), 0, 1 - 2 * (q.x * q.x + q.y * q.y) };
    float fl = sqrtf(f.x * f.x + f.z * f.z); if (fl < 0.001f) return;
    f.x /= fl; f.z /= fl;
    V3 r = { f.z, 0, -f.x };
    for (int i = 0; i < gTkVn; i++) {
        TkV *v = &gTkV[i]; void *k = NULL;
        if (!UAlive(v->pb) || !SafeRead(v->pb, &k, 8) || k != v->k) continue;   // object gone
        int row = i / 8, col = i % 8, inRow = MIN(8, gTkVn - row * 8);
        float lat = (col - (inRow - 1) * 0.5f) * 1.4f, dist = gTkFront + row * 1.6f;
        V3 pos = { pp.x + f.x * dist + r.x * lat, pp.y, pp.z + f.z * dist + r.z * lat };
        void *t = GetTransform(v->pb); if (t) SetPos(t, pos);
        for (int j = 0; j < v->nf; j++) {
            void *k2 = NULL; V3 tmp;
            if (SafeRead(v->fo[j], &k2, 8) && k2 == v->fk[j] && SafeRead((char *)v->fo[j] + v->foff[j], &tmp, sizeof tmp))
                *(V3 *)((char *)v->fo[j] + v->foff[j]) = pos;
        }
    }
}

// ---- Enemy size slider (General tab). Scale = x the object's real size; 1.0 puts everything back.
//   Matches the SAME way "Tp to enemy" already does (collider name starts with "enemy" OR "collidepoint"), plus a
//   looser "name contains enemy anywhere" fallback, in case the matched enemy objects don't literally start with "enemy". ----
static float gEScale = 1.f;
static NSMutableDictionary *gEOrig; static BOOL gEApplied; static int gEN;
static BOOL LooksLikeEnemy(NSString *nmLower) {
    if (!nmLower.length) return NO;
    if ([nmLower hasPrefix:@"enemy"] || [nmLower hasPrefix:@"collidepoint"]) return YES;
    if ([nmLower rangeOfString:@"enemy"].location != NSNotFound) return YES;
    return NO;
}
static void EnemyScaleTick(void) {
    if (gEScale == 1.f && !gEApplied) return;
    void *cam = MainCam(); if (!cam) return;
    void *myRoot = NULL;
    if (gVer == 656 && IL2Ready()) {
        void *me = MyPlayer();
        if (me) { void *mt = GetTransform(me); myRoot = mt ? (TransformRoot(mt) ?: mt) : NULL; }
    }
    void *arr = NULL; long long len = Overlap(GetPos(GetTransform(cam)), &arr);
    NSMutableDictionary *seen = [NSMutableDictionary dictionary]; int n = 0;
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        void *go = GOOf(col); if (!go) continue;
        if (!LooksLikeEnemy(NameOf(go).lowercaseString)) continue;
        void *ct = GetTransform(col); if (!ct) continue;
        void *t = (gVer == 656 && IL2Ready()) ? (TransformRoot(ct) ?: ct) : ct;   // v21.5: scale the ROOT, where the mesh actually lives
        if (myRoot && t == myRoot) continue;   // v21.6: never scale the container your own player shares with enemies
        NSValue *k = [NSValue valueWithPointer:t]; if (seen[k]) continue;
        NSData *od = gEOrig[k]; V3 o;
        if (od) [od getBytes:&o length:sizeof o]; else { o = GetScale(t); od = [NSData dataWithBytes:&o length:sizeof o]; }
        seen[k] = od;
        if (gEScale == 1.f) SetScale(t, o);
        else { V3 s = { o.x * gEScale, o.y * gEScale, o.z * gEScale }; SetScale(t, s); }
        n++;
    }
    gEOrig = (gEScale == 1.f) ? nil : seen;
    gEN = n; gEApplied = (gEScale != 1.f);
}

// ---- Fly v18.2: instead of teleporting you back to a fixed height every tick (which fought the character controller and made walking
//   choppy), this zeroes the ThirdPersonController's gravity / vertical-speed float fields (found by NAME through il2cpp reflection)
//   so you simply float and walk normally. Falls back to the old height-lock only if no such field is found (or on 4.4.1).
//   gFlyY can be nudged with the Fly height +/- stepper (applied once per nudge). ----
static BOOL gFly, gFlyWas; static float gFlyY, gFlyApplied;
typedef struct { void *tc; int n, off[6], zero[6]; float orig[6]; BOOL grav; } FlyFld;
static FlyFld gFF;
static void FlyRestore(void) {
    if (gFF.tc && gFF.n && ObjIs(gFF.tc, "ThirdPersonController"))
        for (int i = 0; i < gFF.n; i++) if (!gFF.zero[i]) WrF(gFF.tc, gFF.off[i], gFF.orig[i]);   // put the gravity field(s) back
    memset(&gFF, 0, sizeof gFF);
}
static void FlyScan(void *tc) {
    memset(&gFF, 0, sizeof gFF); gFF.tc = tc;
    if (!IL2Ready()) return;
    void *k = gIL2.object_get_class(tc);
    for (int d = 0; k && d < 8 && gFF.n < 6; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while (gFF.n < 6 && (fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 12) continue;   // 12 = float
            const char *fn = gIL2.field_get_name(fi); if (!fn) continue;
            BOOL g = strcasestr(fn, "gravity") != NULL;
            BOOL v = strcasestr(fn, "verticalspeed") || strcasestr(fn, "vertspeed") || strcasestr(fn, "verticalvelocity") || strcasestr(fn, "yvelocity") || strcasestr(fn, "yspeed");
            if (!g && !v) continue;
            if (strcasestr(fn, "input") || strcasestr(fn, "axis") || strcasestr(fn, "jump") || strcasestr(fn, "max") || strcasestr(fn, "min")) continue;
            size_t off = gIL2.field_get_offset(fi); if (!off || off > 4096) continue;
            float o = 0; SafeRead((char *)tc + off, &o, 4);
            gFF.off[gFF.n] = (int)off; gFF.zero[gFF.n] = v ? 1 : 0; gFF.orig[gFF.n] = o; gFF.n++;
            if (g) gFF.grav = YES;
        }
    }
}
static void FlyCapture(void) { void *p = MyPlayer(); if (!p) return; gFlyY = gFlyApplied = GetPos(GetTransform(p)).y; }
static void FlyTick(void) {
    if (!gFly) { if (gFlyWas) { FlyRestore(); gFlyWas = NO; } return; }
    void *p = MyPlayer(); if (!p) return;
    void *tc = ModObj(L.pTC);
    if (tc && tc != gFF.tc) { FlyRestore(); FlyScan(tc); }
    gFlyWas = YES;
    for (int i = 0; i < gFF.n; i++) WrF(gFF.tc, gFF.off[i], 0.f);   // no gravity, no falling speed
    void *t = GetTransform(p); if (!t) return;
    V3 v = GetPos(t);
    if (fabsf(gFlyY - gFlyApplied) > 0.0001f) { v.y = gFlyY; SetPos(t, v); gFlyApplied = gFlyY; return; }   // Fly height +/- stepper
    if (gFF.grav) { if (fabsf(v.y - gFlyY) > 0.75f) { v.y = gFlyY; SetPos(t, v); } }   // only fix big drift, never fight normal movement
    else if (fabsf(v.y - gFlyY) > 0.001f) { v.y = gFlyY; SetPos(t, v); }               // fallback: old height-lock behaviour
}

// ---- Auto shoot (v18.4). The game keeps "the shoot button is down" in bool fields called isShooting / _isShooting / isShootHold (names from
//   the IPA metadata). Every 20 ms those flags are held true on your weapon, weapon manager, player and controller (found by name through
//   il2cpp reflection, offsets cached per class), AND the weapon's own Shoot/Fire method (0-argument) is called at the weapon's fire
//   interval. Turning it off sets the flags back to false. 6.5.6 only. ----
static BOOL gAutoShoot;
static NSMutableDictionary *gShootFlagCache;
static BOOL IsShootFlagName(const char *fn) {
    static const char *ok[] = { "isShooting", "_isShooting", "isShootHold", "shootHold", "isShoot", "isFiring", "isFire", "shootPressed", "firePressed", "isAttacking" };
    for (size_t i = 0; i < sizeof ok / sizeof ok[0]; i++) if (!strcasecmp(fn, ok[i])) return YES;
    return NO;
}
// Writes val (1/0) to every shoot flag found on o; returns how many flags it found.
static int ShootFlags(void *o, int val) {
    if (!o || !IL2Ready()) return 0;
    void *k0 = gIL2.object_get_class(o); if (!k0) return 0;
    if (!gShootFlagCache) gShootFlagCache = [NSMutableDictionary dictionary];
    NSValue *key = [NSValue valueWithPointer:k0];
    NSArray *offs = gShootFlagCache[key];
    if (!offs) {
        NSMutableArray *a = [NSMutableArray array];
        void *k = k0;
        for (int d = 0; k && d < 8; d++, k = gIL2.class_get_parent(k)) {
            void *it = NULL, *fi;
            while ((fi = gIL2.class_get_fields(k, &it))) {
                if (gIL2.field_get_flags(fi) & 0x10) continue;
                void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 2) continue;   // 2 = bool
                const char *fn = gIL2.field_get_name(fi); if (!fn || !IsShootFlagName(fn)) continue;
                size_t off = gIL2.field_get_offset(fi); if (!off || off > 4096) continue;
                [a addObject:@(off)];
            }
        }
        gShootFlagCache[key] = a; offs = a;
    }
    int n = 0;
    for (NSNumber *x in offs) {
        unsigned char *pb = (unsigned char *)o + x.intValue, cur = 0;
        if (SafeRead(pb, &cur, 1)) { *pb = (unsigned char)val; n++; }
    }
    return n;
}
static void *IL2FindDeep(void *k, const char *nm) {
    for (int d = 0; k && d < 8; d++, k = gIL2.class_get_parent(k)) { void *m = IL2FindMethod(k, nm, 0); if (m) return m; }
    return NULL;
}
static NSMutableDictionary *gCurWeaponFieldCache;
static void *CurWeapon(void **all, int *nAll) {
    void *p = MyPlayer(), *wm = NULL; *nAll = 0;
    if (!p || !SafeRead((char *)p + L.pWM, &wm, 8) || !wm) return NULL;
    void *vals = NULL; int n = WeaponSlots(&vals); void *ws[16]; int c = 0;
    for (int i = 0; i < n && c < 16; i++) { void *slot = ArrAt(vals, i), *w = NULL; if (slot && SafeRead((char *)slot + 40, &w, 8) && w) ws[c++] = w; }
    for (int i = 0; i < c; i++) all[i] = ws[i];
    *nAll = c;
    if (!IL2Ready() || !ObjLive(wm)) return NULL;   // v21.9: wm must be proven alive before any native call touches it
    void *k = gIL2.object_get_class(wm);
    if (!gCurWeaponFieldCache) gCurWeaponFieldCache = [NSMutableDictionary dictionary];   // v21.10
    NSValue *ckey = [NSValue valueWithPointer:k]; NSNumber *cachedOff = gCurWeaponFieldCache[ckey];
    if (cachedOff) {
        int coff = cachedOff.intValue; void *o = NULL;
        if (coff > 0 && SafeRead((char *)wm + coff, &o, 8) && o) for (int i = 0; i < c; i++) if (ws[i] == o) return o;
        return NULL;
    }
    for (int d = 0; k && d < 6; d++, k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            const char *fn = gIL2.field_get_name(fi); if (!fn) continue;
            if (!strcasestr(fn, "cur") && !strcasestr(fn, "act") && !strcasestr(fn, "sel") && !strcasestr(fn, "hold") && !strcasestr(fn, "equip")) continue;
            size_t off = gIL2.field_get_offset(fi); void *o = NULL;
            if (!off || off > 2048 || !SafeRead((char *)wm + off, &o, 8) || !o) continue;
            for (int i = 0; i < c; i++) if (ws[i] == o) { gCurWeaponFieldCache[ckey] = @((int)off); return o; }
        }
    }
    return NULL;
}
static const char *kFireNames[] = { "Shoot", "StartShoot", "Fire", "ShootAndAltShoot", "Attack", "OnShoot", "TryShoot", "DoShoot", "ShootBullet", "MakeShoot", "Shot", "FireAlways" };
static void AutoShootObjs(int val) {
    void *p = MyPlayer(); if (!p) return;
    void *all[16]; int n; void *w = CurWeapon(all, &n);
    ShootFlags(p, val); ShootFlags(ModObj(L.pTC), val); ShootFlags(ModObj(L.pWM), val); if (w) ShootFlags(w, val);
}
static NSString *AutoShootProbe(void) {
    if (gVer != 656 || !IL2Ready()) return @"Auto shoot needs the 6.5.6 build (il2cpp reflection)";
    void *p = MyPlayer(); if (!p) return @"Auto shoot ON - starts once a mission is running";
    void *all[16]; int n; void *w = CurWeapon(all, &n);
    int flags = ShootFlags(p, 0) + ShootFlags(ModObj(L.pTC), 0) + ShootFlags(ModObj(L.pWM), 0) + (w ? ShootFlags(w, 0) : 0);   // count only (set to 0, the tick sets them to 1)
    const char *meth = NULL;
    if (w) for (size_t i = 0; i < sizeof kFireNames / sizeof kFireNames[0] && !meth; i++) if (IL2FindDeep(gIL2.object_get_class(w), kFireNames[i])) meth = kFireNames[i];
    return [NSString stringWithFormat:@"Auto shoot ON (%d shoot flag(s) held, fire method: %s%s)", flags, meth ?: "none found", w ? "" : ", current weapon not found"];
}
static void AutoShootTick(void) {
    static CFAbsoluteTime lastShot;
    if (!gAutoShoot || gVer != 656 || !IL2Ready()) return;
    void *p = MyPlayer(); if (!p) return;
    void *all[16]; int n; void *w = CurWeapon(all, &n);
    ShootFlags(p, 1); ShootFlags(ModObj(L.pTC), 1); ShootFlags(ModObj(L.pWM), 1); if (w) ShootFlags(w, 1);   // "shoot button is down"
    if (!w) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    float tbs = 0.1f; SafeRead((char *)w + L.wTbs, &tbs, 4);
    if (!(tbs > 0.02f && tbs < 5.f)) tbs = 0.1f;
    if (now - lastShot < tbs) return;
    static void *kCls, *kM;
    void *cls = gIL2.object_get_class(w);
    if (cls != kCls) {
        kCls = cls; kM = NULL;
        for (size_t i = 0; i < sizeof kFireNames / sizeof kFireNames[0] && !kM; i++) kM = IL2FindDeep(cls, kFireNames[i]);
    }
    if (!kM) return;
    lastShot = now;
    void *exc = NULL; gIL2.runtime_invoke(kM, w, NULL, &exc);
}

static void *HeldWeapon(void);
static void *HeldWeaponCached(void);
static NSMutableDictionary *gSilentOrig, *gMeleeOrig;

// ---- AKIMBO (v20.2). Reads the weapon in your hand (WeaponManager current weapon -> BaseWeapon component -> its GameObject) and builds a replica in your empty hand:
//   1. v20.3: the held weapon = the ACTIVE BaseWeapon under your player. The game's own weaponHolderLeft / weaponHolderRight transforms are looked up (field name first, then transform name); the clone goes to the
//      OTHER holder with the original's local position/rotation/scale. Fallback when the holders can't be found: the opposite left/right hand bone (Hand_L / Hand_R).
//   2. The weapon's GameObject is switched off for an instant, Object.Instantiate'd (so the clone is born INACTIVE - no Awake/OnEnable runs on its scripts), switched back on.
//   3. While the clone is still inactive every MonoBehaviour, Collider and Rigidbody on it is DestroyImmediate'd (so it can't register as a second weapon, shoot, collide or sync over the network).
//   4. The clone's pose is the original's pose mirrored across your body (your own left/right axis), then it is parented to the target hand bone (world pose kept) and switched on.
//   It is a VISUAL replica: the second gun does not fire by itself. Rebuilt automatically when you switch weapons. 6.5.6 only. ----
static BOOL gAkimbo;
static void *gAkClone, *gAkCloneK, *gAkSrc, *gAkSrcK, *gAkPlayer; static CFAbsoluteTime gAkAt; static NSString *gAkMsg = @"";
static NSArray *NameTokens(NSString *lo) {
    NSMutableArray *a = [NSMutableArray array]; NSMutableString *cur = [NSMutableString string];
    for (NSUInteger i = 0; i < lo.length; i++) {
        unichar c = [lo characterAtIndex:i]; BOOL al = (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9');
        if (al) [cur appendFormat:@"%C", c];
        else if (cur.length) { [a addObject:[cur copy]]; [cur setString:@""]; }
    }
    if (cur.length) [a addObject:[cur copy]];
    return a;
}
static int HandSide(NSString *lo) {   // -1 = left, +1 = right, 0 = no side in the name
    if ([lo containsString:@"left"]) return -1;
    if ([lo containsString:@"right"]) return 1;
    for (NSString *t in NameTokens(lo)) {
        if ([t isEqualToString:@"l"] || [t isEqualToString:@"lhand"] || [t isEqualToString:@"lh"]) return -1;
        if ([t isEqualToString:@"r"] || [t isEqualToString:@"rhand"] || [t isEqualToString:@"rh"]) return 1;
    }
    return 0;
}
static NSString *HandKey(NSString *lo) {   // the name with the side removed, so "bip001 l hand" and "bip001 r hand" give the same key
    lo = [[lo stringByReplacingOccurrencesOfString:@"left" withString:@" "] stringByReplacingOccurrencesOfString:@"right" withString:@" "];
    NSMutableArray *k = [NSMutableArray array];
    for (NSString *t in NameTokens(lo)) {
        if ([t isEqualToString:@"l"] || [t isEqualToString:@"r"]) continue;
        if ([t isEqualToString:@"lhand"] || [t isEqualToString:@"rhand"]) { [k addObject:@"hand"]; continue; }
        [k addObject:t];
    }
    return [k componentsJoinedByString:@" "];
}
static BOOL IsHandName(NSString *lo) {
    if (![lo containsString:@"hand"]) return NO;
    static NSString *bad[] = { @"finger", @"thumb", @"index", @"middle", @"ring", @"pinky", @"forearm" };
    for (size_t i = 0; i < sizeof bad / sizeof *bad; i++) if ([lo containsString:bad[i]]) return NO;
    return YES;
}
static BOOL GOActiveH(void *go) {
    if (!UAlive(go)) return NO;   // v21.5
    unsigned char b = 0; void *r = Inv(MethodOn("UnityEngine", "UnityEngine", "GameObject", "get_activeInHierarchy", 0), go, NULL);
    return r && SafeRead((char *)r + 0x10, &b, 1) && b;
}
// The weapon in your hand: the ACTIVE BaseWeapon component under your player (v20.3 - WeaponManager has no usable "current weapon" field on this build).
static void *HeldWeapon(void) {
    void *p = MyPlayer(); if (!p || !IL2Ready() || !UAlive(p)) return NULL;   // v21.9
    void *all[16]; int n; void *cw = CurWeapon(all, &n);
    void *arr = NULL; long long cn = CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "BaseWeapon", &arr); void *first = NULL;
    for (long long i = 0; i < cn && arr; i++) {
        void *w = ArrAt(arr, i); if (!UAlive(w)) continue;
        void *go = GOOf(w); if (!go || !GOActiveH(go)) continue;
        if (w == cw) return w;
        if (!first) first = w;
    }
    if (first) return first;
    if (cw) return cw;
    for (int i = 0; i < n; i++) { void *go = GOOf(all[i]); if (go && GOActiveH(go)) return all[i]; }
    void *wm = NULL;
    if (SafeRead((char *)p + L.pWM, &wm, 8) && wm && SafeObj(wm)) for (NSArray *f in FieldList(wm)) {
        if ([f[1] intValue] != 18) continue;
        const char *fn = [f[0] UTF8String]; if (!strcasestr(fn, "currentweapon") && !strcasestr(fn, "curweapon")) continue;
        void *o = NULL; if (SafeRead((char *)wm + [f[2] intValue], &o, 8) && SafeObj(o) && KindOf(o, "BaseWeapon")) return o;
    }
    return NULL;
}
static void *gHeldCache, *gHeldCacheK; static CFAbsoluteTime gHeldCacheAt;
static void *HeldWeaponCached(void) {
    if (gHeldCache) {
        void *k = NULL; BOOL ok = UAlive(gHeldCache) && SafeRead(gHeldCache, &k, 8) && k == gHeldCacheK;
        if (ok) { void *go = GOOf(gHeldCache); ok = go && GOActiveH(go); }
        if (!ok) gHeldCache = NULL;
    }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (!gHeldCache && now - gHeldCacheAt > 0.1) {
        gHeldCacheAt = now;
        void *w = HeldWeapon();
        if (w) { gHeldCache = w; SafeRead(w, &gHeldCacheK, 8); }
    }
    return gHeldCache;
}
static BOOL gInfRange;
static BOOL IsMeleeWeapon(void *w);
static BOOL RangeFieldName(const char *fn) {
    NSString *s = [NSString stringWithUTF8String:fn].lowercaseString;
    return [s containsString:@"range"] || [s containsString:@"distance"] || [s containsString:@"maxdist"];
}
static void InfRangeTick(void) {
    if (!gInfRange || gVer != 656 || !IL2Ready() || !MyPlayer()) return;
    void *all[16]; int n = 0; CurWeapon(all, &n);
    void *heldW = HeldWeaponCached();
    void *ws[17]; int c = 0;
    for (int i = 0; i < n; i++) ws[c++] = all[i];
    if (heldW) { BOOL dup = NO; for (int i = 0; i < c; i++) if (ws[i] == heldW) dup = YES; if (!dup && c < 17) ws[c++] = heldW; }
    for (int i = 0; i < c; i++) {
        void *wp = ws[i]; if (!UAlive(wp) || IsMeleeWeapon(wp)) continue;
        for (NSArray *f in FieldList(wp)) {
            int tt = [f[1] intValue]; if ((tt != 12 && tt != 8) || !RangeFieldName([f[0] UTF8String])) continue;
            int off = [f[2] intValue];
            if (tt == 12) { float t; if (SafeRead((char *)wp + off, &t, 4)) *(float *)((char *)wp + off) = 100000.f; }
            else WPutI(wp, off, 100000);
        }
    }
}
static BOOL IsMeleeWeapon(void *w) {
    if (!w) return NO;
    if (KindOf(w, "MeleeWeapon")) return YES;
    return [ObjClassName(w).lowercaseString containsString:@"melee"];
}
static void MeleeRangeTick(void) {
    if (gVer != 656 || !IL2Ready() || !MyPlayer()) return;
    if (!gMeleeAim && !gMeleeOrig.count) return;   // nothing on and nothing to restore
    if (!gMeleeOrig) gMeleeOrig = [NSMutableDictionary dictionary];
    void *all[16]; int n = 0; CurWeapon(all, &n);
    void *heldW = HeldWeaponCached(); void *ws[17]; int c = 0;
    for (int i = 0; i < n; i++) ws[c++] = all[i];
    if (heldW) { BOOL dup = NO; for (int i = 0; i < c; i++) if (ws[i] == heldW) dup = YES; if (!dup && c < 17) ws[c++] = heldW; }
    for (int i = 0; i < c; i++) {
        void *wp = ws[i]; if (!UAlive(wp) || !IsMeleeWeapon(wp)) continue;
        for (NSArray *f in FieldList(wp)) {
            int tt = [f[1] intValue]; if ((tt != 12 && tt != 8) || !RangeFieldName([f[0] UTF8String])) continue;
            int off = [f[2] intValue]; NSString *key = [NSString stringWithFormat:@"%p:%d", wp, off];
            if (gMeleeAim) {
                if (!gMeleeOrig[key]) {
                    if (tt == 12) { float cur = 0; if (SafeRead((char *)wp + off, &cur, 4)) gMeleeOrig[key] = @(cur); }
                    else { int cur = 0; if (SafeRead((char *)wp + off, &cur, 4)) gMeleeOrig[key] = @(cur); }
                }
                if (tt == 12) *(float *)((char *)wp + off) = gMeleeRange; else WPutI(wp, off, (int)gMeleeRange);
            } else if (gMeleeOrig[key]) {
                if (tt == 12) *(float *)((char *)wp + off) = [gMeleeOrig[key] floatValue]; else WPutI(wp, off, [gMeleeOrig[key] intValue]);
                [gMeleeOrig removeObjectForKey:key];
            }
        }
    }
}
static void SilentAimTick(void) {
    if (gVer != 656 || !IL2Ready() || !MyPlayer()) return;
    if (!gSilent && !gSilentOrig.count) return;   // nothing on and nothing to restore
    if (!gSilentOrig) gSilentOrig = [NSMutableDictionary dictionary];
    void *all[16]; int n = 0; CurWeapon(all, &n);
    void *heldW = HeldWeaponCached(); void *ws[17]; int c = 0;
    for (int i = 0; i < n; i++) ws[c++] = all[i];
    if (heldW) { BOOL dup = NO; for (int i = 0; i < c; i++) if (ws[i] == heldW) dup = YES; if (!dup && c < 17) ws[c++] = heldW; }
    for (int i = 0; i < c; i++) {
        void *wp = ws[i]; if (!UAlive(wp) || IsMeleeWeapon(wp)) continue;
        for (NSArray *f in FieldList(wp)) {
            int tt = [f[1] intValue]; if ((tt != 12 && tt != 8) || !RangeFieldName([f[0] UTF8String])) continue;
            int off = [f[2] intValue]; NSString *key = [NSString stringWithFormat:@"%p:%d", wp, off];
            if (gSilent) {
                if (!gSilentOrig[key]) {
                    if (tt == 12) { float cur = 0; if (SafeRead((char *)wp + off, &cur, 4)) gSilentOrig[key] = @(cur); }
                    else { int cur = 0; if (SafeRead((char *)wp + off, &cur, 4)) gSilentOrig[key] = @(cur); }
                }
                if (tt == 12) *(float *)((char *)wp + off) = gSilentR; else WPutI(wp, off, (int)gSilentR);
            } else if (gSilentOrig[key]) {
                if (tt == 12) *(float *)((char *)wp + off) = [gSilentOrig[key] floatValue]; else WPutI(wp, off, [gSilentOrig[key] intValue]);
                [gSilentOrig removeObjectForKey:key];
            }
        }
    }
}
__attribute__((unused)) static NSString *RangeDiag(void) {
    void *w = HeldWeaponCached(); if (!w) return @"No weapon held";
    NSMutableString *s = [NSMutableString string];
    for (NSArray *f in FieldList(w)) { int tt = [f[1] intValue]; if (tt != 12 && tt != 8) continue;
        NSString *lo = [f[0] lowercaseString];
        if ([lo containsString:@"range"] || [lo containsString:@"dist"]) [s appendFormat:@"%@(%@)=%@ ", f[0], tt == 12 ? @"f" : @"i", f[2]];
    }
    return s.length ? s : @"No range/distance-named fields found on this weapon";
}

static BOOL gHideControls;
static BOOL ControlNameMatch(NSString *lo) {
    static NSString *kw[] = { @"joystick", @"stick", @"fire", @"shoot", @"jump", @"scope", @"aim", @"reload", @"sprint", @"crouch", @"btn", @"nitro", @"drift", @"interact" };
    for (size_t i = 0; i < sizeof kw / sizeof *kw; i++) if ([lo containsString:kw[i]]) return YES;
    return NO;
}
static NSMutableArray *gHiddenControls; static CFAbsoluteTime gHideControlsAt;
static void HideControlsTick(void) {
    if (!gHideControls) {
        for (NSArray *e in gHiddenControls) { void *c = [e[0] pointerValue]; void *k2 = NULL; if (UAlive(c) && SafeRead(c, &k2, 8) && k2 == [e[1] pointerValue]) SpriteSetAlpha(c, [e[2] floatValue]); }
        gHiddenControls = nil; return;
    }
    if (gVer != 656 || !IL2Ready()) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gHideControlsAt < 0.5) return; gHideControlsAt = now;
    if (!gHiddenControls) gHiddenControls = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    for (NSArray *e in gHiddenControls) [seen addObject:e[0]];
    void *arr = NULL; long long n = LiveActive(&arr);
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o || !UAlive(o) || !KindOf(o, "UISprite")) continue;
        NSValue *key = [NSValue valueWithPointer:o]; if ([seen containsObject:key]) continue;
        if (!ControlNameMatch(NameOf(GOOf(o)).lowercaseString)) continue;
        void *k = NULL; SafeRead(o, &k, 8);
        float orig = SpriteGetAlpha(o);
        [gHiddenControls addObject:@[key, [NSValue valueWithPointer:k], @(orig)]];
        SpriteSetAlpha(o, 0.f);
    }
}
static NSString *HideControlsDiag(void) {
    if (!IL2Ready()) return @"needs il2cpp reflection";
    NSMutableString *s = [NSMutableString string]; int cnt = 0;
    void *arr = NULL; long long n = LiveActive(&arr);
    for (long long i = 0; i < n && arr && cnt < 50; i++) {
        void *o = ArrAt(arr, i); if (!o || !UAlive(o) || !KindOf(o, "UISprite")) continue;
        NSString *nm = NameOf(GOOf(o));
        [s appendFormat:@"%@%@, ", nm, ControlNameMatch(nm.lowercaseString) ? @"[MATCH]" : @""];
        cnt++;
    }
    return s.length ? s : @"No UISprite components found - is this game really NGUI-based? run once in a mission";
}
static BOOL CrosshairNameMatch(NSString *lo) {
    static NSString *kw[] = { @"crosshair", @"crosshairs", @"reticle", @"reticule", @"aimdot", @"aim_dot", @"cross_hair", @"crosshare", @"hair", @"aimpoint", @"sight" };
    for (size_t i = 0; i < sizeof kw / sizeof *kw; i++) if ([lo containsString:kw[i]]) return YES;
    return NO;
}
static BOOL gHideGameCrosshair; static NSMutableArray *gHiddenCrosshair; static CFAbsoluteTime gHideCrossAt;
static void HideGameCrosshairTick(void) {
    if (!gHideGameCrosshair) {
        for (NSArray *e in gHiddenCrosshair) { void *c = [e[0] pointerValue]; void *k2 = NULL; if (UAlive(c) && SafeRead(c, &k2, 8) && k2 == [e[1] pointerValue]) SpriteSetAlpha(c, [e[2] floatValue]); }
        gHiddenCrosshair = nil; return;
    }
    if (gVer != 656 || !IL2Ready()) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gHideCrossAt < 0.5) return; gHideCrossAt = now;
    if (!gHiddenCrosshair) gHiddenCrosshair = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    for (NSArray *e in gHiddenCrosshair) [seen addObject:e[0]];
    void *arr = NULL; long long n = LiveActive(&arr);
    for (long long i = 0; i < n && arr; i++) {
        void *o = ArrAt(arr, i); if (!o || !UAlive(o) || !KindOf(o, "UISprite")) continue;
        NSValue *key = [NSValue valueWithPointer:o]; if ([seen containsObject:key]) continue;
        if (!CrosshairNameMatch(NameOf(GOOf(o)).lowercaseString)) continue;
        void *k = NULL; SafeRead(o, &k, 8);
        float orig = SpriteGetAlpha(o);
        [gHiddenCrosshair addObject:@[key, [NSValue valueWithPointer:k], @(orig)]];
        SpriteSetAlpha(o, 0.f);
    }
}
// weaponHolderLeft / weaponHolderRight: a class-typed field with that name on your player or any script under it (Transform or GameObject), else a transform under you named like a holder with that side.
static void *HolderT(void *p, int side) {
    const char *fname = side < 0 ? "weaponHolderLeft" : "weaponHolderRight";
    void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "UnityEngine", "UnityEngine", "MonoBehaviour", &arr);
    for (long long i = -1; i < n && i < 80; i++) {
        void *o = i < 0 ? p : ArrAt(arr, i); if (!SafeObj(o)) continue;
        for (NSArray *f in FieldList(o)) {
            if ([f[1] intValue] != 18 || strcasecmp([f[0] UTF8String], fname)) continue;
            void *v = NULL; if (!SafeRead((char *)o + [f[2] intValue], &v, 8) || !SafeObj(v)) continue;
            if (KindOf(v, "Transform")) return v;
            if (KindOf(v, "GameObject")) { void *t = GOTransform(v); if (t) return t; }
        }
    }
    void *tarr = NULL; long long tn = CompsInChildren(GetTransform(p), "UnityEngine", "UnityEngine", "Transform", &tarr);
    for (long long i = 0; i < tn && tarr; i++) {
        void *x = ArrAt(tarr, i); if (!x) continue; NSString *lo = NameOf(GOOf(x)).lowercaseString;
        if ([lo containsString:@"holder"] && HandSide(lo) == side) return x;
    }
    return NULL;
}
static BOOL RtGet(void *obj, const char *cls, const char *mn, void *out, size_t sz) {
    void *r = Inv(MethodOn("UnityEngine", "UnityEngine", cls, mn, 0), obj, NULL);
    return r && SafeRead((char *)r + 0x10, out, sz);
}
static void RtSet(void *obj, const char *cls, const char *mn, void *val) { void *args[1] = { val }; Inv(MethodOn("UnityEngine", "UnityEngine", cls, mn, 1), obj, args); }
static void AkimboClear(void) {
    if (gAkClone && gAkPlayer && gAkPlayer == MyPlayer()) {   // same scene: destroy the clone (after a scene change it is already gone)
        void *k = NULL; if (SafeRead(gAkClone, &k, 8) && k == gAkCloneK) ObjDestroy(gAkClone);
    }
    gAkClone = gAkCloneK = gAkSrc = gAkSrcK = gAkPlayer = NULL;
}
static NSString *AkimboBuild(void *p, void *w) {
    void *wt = GetTransform(w), *wgo = GOOf(w), *pt = GetTransform(p);
    if (!wt || !wgo || !pt) return @"Akimbo: couldn't read your weapon";
    NSString *wn = NameOf(wgo), *wl = wn.lowercaseString;
    if ([wl containsString:@"dual"] || [wl containsString:@"akimbo"]) return [NSString stringWithFormat:@"Akimbo: %@ is already a dual weapon", wn];
    void *hl = HolderT(p, -1), *hr = HolderT(p, 1);
    void *target = NULL; NSString *how = nil;
    if (hl && hr) {   // which holder is the weapon under? the empty hand is the other one (weapon under neither: assume right hand, so copy goes left)
        int side = 0; void *t = TParent(wt);
        for (int d = 0; t && d < 12; d++, t = TParent(t)) { if (t == hr) { side = 1; break; } if (t == hl) { side = -1; break; } }
        target = side < 0 ? hr : hl; how = side < 0 ? @"right holder" : @"left holder";
    } else {   // fallback: opposite hand bone (Hand_L / Hand_R)
        int side = 0; void *hand = NULL; void *t = TParent(wt);
        for (int d = 0; t && d < 10; d++, t = TParent(t)) { int s = HandSide(NameOf(GOOf(t)).lowercaseString); if (s) { side = s; hand = t; break; } }
        if (!side) side = 1;
        NSString *key = hand ? HandKey(NameOf(GOOf(hand)).lowercaseString) : @"hand";
        void *tarr = NULL; long long tn = CompsInChildren(pt, "UnityEngine", "UnityEngine", "Transform", &tarr); void *fb = NULL;
        for (long long i = 0; i < tn && tarr; i++) {
            void *x = ArrAt(tarr, i); if (!x) continue; NSString *lo = NameOf(GOOf(x)).lowercaseString;
            if (HandSide(lo) != -side) continue;
            if ([HandKey(lo) isEqualToString:key]) { target = x; break; }
            if (!fb && IsHandName(lo)) fb = x;
        }
        if (!target) target = fb;
        how = side > 0 ? @"left hand bone" : @"right hand bone";
    }
    if (!target) return @"Akimbo: couldn't find the empty hand/holder - run Akimbo diagnostics";
    ICALL(sa, "UnityEngine.GameObject::SetActive"); ICALL(inst, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle");
    if (!sa || !inst) return @"Akimbo: needed icalls missing";
    V3 lp = {0}, ls = {1, 1, 1}; Q4 lr = {0, 0, 0, 1};   // the original's local pose inside its own parent
    RtGet(wt, "Transform", "get_localPosition", &lp, sizeof lp); RtGet(wt, "Transform", "get_localRotation", &lr, sizeof lr); RtGet(wt, "Transform", "get_localScale", &ls, sizeof ls);
    V3 wp = GetPos(wt); Q4 wq = GetRot(wt);
    V3 worldScale = ls; RtGet(wt, "Transform", "get_lossyScale", &worldScale, sizeof worldScale);   // v20.4 scale fix - see below
    ((void (*)(void *, BOOL))sa)(wgo, NO);   // original off for an instant so the clone is created inactive (no Awake/OnEnable on its scripts)
    void *clone = ((void *(*)(void *, V3 *, Q4 *))inst)(wgo, &wp, &wq);
    ((void (*)(void *, BOOL))sa)(wgo, YES);
    if (!clone || !SafeObj(clone)) return @"Akimbo: clone failed";
    void *cgt = GOTransform(clone);
    static const char *strip[3][2] = { { "UnityEngine", "MonoBehaviour" }, { "UnityEngine", "Collider" }, { "UnityEngine", "Rigidbody" } };
    for (int s = 0; s < 3 && cgt; s++) {
        void *arr = NULL; long long n = CompsInChildren(cgt, "UnityEngine", strip[s][0], strip[s][1], &arr);
        for (long long i = 0; i < n && arr; i++) { void *c = ArrAt(arr, i); if (c) ObjDestroyNow(c); }
    }
    if (cgt) {
        TSetParent(cgt, target, NO);
        RtSet(cgt, "Transform", "set_localPosition", &lp); RtSet(cgt, "Transform", "set_localRotation", &lr);
        // v20.4: copying the ORIGINAL's local scale broke when the empty hand's bone chain has a different cumulative scale than
        // the weapon's own holder chain. Instead, work out the local scale that gives the clone the SAME WORLD size under its NEW parent.
        V3 targetScale = {1, 1, 1}; RtGet(target, "Transform", "get_lossyScale", &targetScale, sizeof targetScale);
        V3 fixScale = {
            fabsf(targetScale.x) > 0.0001f ? worldScale.x / targetScale.x : ls.x,
            fabsf(targetScale.y) > 0.0001f ? worldScale.y / targetScale.y : ls.y,
            fabsf(targetScale.z) > 0.0001f ? worldScale.z / targetScale.z : ls.z,
        };
        RtSet(cgt, "Transform", "set_localScale", &fixScale);
    }
    ((void (*)(void *, BOOL))sa)(clone, YES);
    gAkClone = clone; SafeRead(clone, &gAkCloneK, 8); gAkSrc = w; SafeRead(w, &gAkSrcK, 8); gAkPlayer = p;
    return [NSString stringWithFormat:@"Akimbo ON - copied %@ into your %@", wn, how];
}
static void AkimboTick(void) {   // 0.1 s tick from Enforce
    if (!gAkimbo) { if (gAkClone) AkimboClear(); return; }
    if (gVer != 656 || !IL2Ready()) return;
    void *p = MyPlayer(); if (!p) { gAkClone = gAkCloneK = gAkSrc = gAkSrcK = gAkPlayer = NULL; return; }
    if (gAkPlayer && gAkPlayer != p) gAkClone = gAkCloneK = gAkSrc = gAkSrcK = gAkPlayer = NULL;   // new scene / respawn: old clone is gone
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gAkAt < 0.3) return; gAkAt = now;
    void *w = HeldWeapon();
    if (!w) { gAkMsg = @"Akimbo: no active weapon found under your player"; return; }
    void *wk = NULL; SafeRead(w, &wk, 8);
    if (gAkClone) {
        void *ck = NULL; BOOL alive = SafeRead(gAkClone, &ck, 8) && ck == gAkCloneK;
        if (alive && w == gAkSrc && wk == gAkSrcK) return;   // same weapon, clone still there
        AkimboClear();
    }
    gAkMsg = AkimboBuild(p, w);
}

// ---- WEAPON SIZE (v20.3): scales every BaseWeapon under your player (and the Akimbo copy) by gWScale, re-applied every 20 ms; the original size is restored at 1.0. 6.5.6 only. ----
static float gWScale = 1.f; static NSMutableDictionary *gWScOrig; static BOOL gWScApplied; static NSMutableArray *gWScList; static CFAbsoluteTime gWScAt;
static void WeaponScaleTick(void) {
    if (gVer != 656 || !IL2Ready()) return;
    BOOL on = gWScale != 1.f; if (!on && !gWScApplied) return;
    void *p = MyPlayer(); if (!p) { gWScList = nil; return; }
    if (!gWScOrig) gWScOrig = [NSMutableDictionary dictionary];
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (!gWScList || now - gWScAt > 0.4) {
        gWScAt = now; NSMutableArray *a = [NSMutableArray array]; NSMutableSet *seen = [NSMutableSet set];
        void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "BaseWeapon", &arr);
        for (long long i = 0; i < n && arr; i++) { void *w = ArrAt(arr, i); void *k = NULL; if (!w || !SafeRead(w, &k, 8)) continue;
            NSValue *key = [NSValue valueWithPointer:w]; if ([seen containsObject:key]) continue; [seen addObject:key]; [a addObject:@[key, [NSValue valueWithPointer:k]]]; }
        void *all[16]; int na; CurWeapon(all, &na);
        for (int i = 0; i < na; i++) { void *k = NULL; NSValue *key = [NSValue valueWithPointer:all[i]];
            if ([seen containsObject:key] || !SafeRead(all[i], &k, 8)) continue; [seen addObject:key]; [a addObject:@[key, [NSValue valueWithPointer:k]]]; }
        gWScList = a;
    }
    for (NSArray *e in gWScList) {
        void *w = [e[0] pointerValue], *k = [e[1] pointerValue], *k2 = NULL;
        if (!UAlive(w) || !SafeRead(w, &k2, 8) || k2 != k) continue;
        void *t = GetTransform(w); if (!t) continue;
        NSData *od = gWScOrig[e[0]]; V3 o;
        if (od) [od getBytes:&o length:sizeof o]; else { o = GetScale(t); gWScOrig[e[0]] = [NSData dataWithBytes:&o length:sizeof o]; }
        if (on) { V3 s = { o.x * gWScale, o.y * gWScale, o.z * gWScale }; SetScale(t, s); } else SetScale(t, o);
    }
    if (gAkClone && gAkSrc) {   // keep the Akimbo copy the same WORLD size as the original (v20.4 - see AkimboBuild for why)
        void *ck = NULL, *sk = NULL;
        if (SafeRead(gAkClone, &ck, 8) && ck == gAkCloneK && SafeRead(gAkSrc, &sk, 8) && sk == gAkSrcK) {
            void *ct = GOTransform(gAkClone), *st = GetTransform(gAkSrc);
            if (ct && st) {
                V3 srcWorld = GetScale(st); RtGet(st, "Transform", "get_lossyScale", &srcWorld, sizeof srcWorld);
                void *parentT = TParent(ct); V3 parentWorld = {1, 1, 1}; if (parentT) RtGet(parentT, "Transform", "get_lossyScale", &parentWorld, sizeof parentWorld);
                V3 want = {
                    fabsf(parentWorld.x) > 0.0001f ? srcWorld.x / parentWorld.x : srcWorld.x,
                    fabsf(parentWorld.y) > 0.0001f ? srcWorld.y / parentWorld.y : srcWorld.y,
                    fabsf(parentWorld.z) > 0.0001f ? srcWorld.z / parentWorld.z : srcWorld.z,
                };
                SetScale(ct, want);
            }
        }
    }
    if (!on) { gWScApplied = NO; [gWScOrig removeAllObjects]; } else gWScApplied = YES;
}
// ---- Player / enemy size sliders (General tab). Scale = x the object's real size; 1.0 puts everything back.
//   Player size now scales the actual mesh's own transform (via PlayerBehavior.playerMesh, the same field Invisibility uses),
//   not the root PlayerBehavior transform. On a rigged character the mesh's local scale is usually reset to (1,1,1) by the
//   animation/controller every frame, which was silently cancelling out any scale put on the root - this runs every tick
//   (like the other "fight the engine" mods here) so it keeps re-applying after that reset. Falls back to the root transform
//   on 4.4.1, where there's no mapped mesh field. ----
static float gPScale = 1.f;
static void *gPObj; static V3 gPOrig; static BOOL gPApplied;
static void *PlayerScaleTarget(void *p) {
    if (L.rendererField >= 0) {
        void *rend = NULL;
        if (SafeRead((char *)p + L.rendererField, &rend, 8) && rend && UAlive(rend) &&
            (ObjIs(rend, "SkinnedMeshRenderer") || ObjIs(rend, "MeshRenderer"))) {   // same type check InvisTick already uses
            void *t = GetTransform(rend);
            if (t && UAlive(t)) return t;
        }
    }
    return GetTransform(p);
}
static void PlayerScaleTick(void) {
    if (gPScale == 1.f && !gPApplied) return;
    void *p = MyPlayer(); if (!p) return;
    void *t = PlayerScaleTarget(p); if (!t || !UAlive(t)) { gPObj = NULL; return; }
    if (t != gPObj) { gPObj = t; gPOrig = GetScale(t); gPApplied = NO; }
    if (gPScale == 1.f) { SetScale(t, gPOrig); gPApplied = NO; return; }
    V3 s = { gPOrig.x * gPScale, gPOrig.y * gPScale, gPOrig.z * gPScale };
    SetScale(t, s); gPApplied = YES;
}

// ---- Real sky pictures (oe_sky.h): the sky dome material's picture is swapped. SkyTick() is called from Enforce() below. ----
#import "oe_photon.h"
#import "oe_photon_host.h"

// ===================== v22.3 DEV PANEL =====================
// WHY v22.2 FAILED (from your Log): PoolManager has only 8 entries (enemyDog, enemyHuman, enemyBunny_Mecanim, Smoke_fire/light/hard,
// explosion_car_Destroy, pixelmon_pick_up) - there are NO bonus pickup prefabs in it, so the v22.2 "instantiate the pickup prefab" path could never
// match. Pickups come from bonuseManager's own methods, whose signatures your Log confirmed:
//   InstantLocalBonuse(enum, Vector3)   InstantBonuse(enum,bool,Vector3,int,float,bool)   CreateBonuseType(enum,bool,Vector3,int,float,bool)
//   GenerateBonusesForKillingPlayer(Vector3,bool)
// The IPA does not tell us the enum's integer values, so v22.3 reads the enum's member NAMES from the live game (il2cpp) and converts name -> value
// with System.Enum.Parse. Every drop is then VERIFIED (count of live BonuseItem objects before/after) and any new pickup is moved to your feet.
static BOOL gDevRepeat; static int gDevCount = 1, gDevLastIdx = -99; static float gDevAmount = 100.f, gDevMobScale = 1.f; static CFAbsoluteTime gDevAt;
static NSMutableArray *gDevMobs;   // locally spawned NPCs: @[pointer, class]
static BOOL gDevNetDrops = YES;    // v22.5: prefer the non-local bonuseManager methods (other players can see those pickups)
static void *gDevGoodMp; static int gDevGoodMode; static BOOL gDevGoodLocal; static const char *gDevGoodName;   // the method that last produced a pickup
typedef struct { const char *label; const char *names[5]; } DevKind;
static const DevKind kDK[] = {
    { "cash",    { "money", "cash", "coin", "coins", NULL } },
    { "health",  { "health", "heal", "medkit", "hp", NULL } },
    { "ammo",    { "ammo", "bullet", "bullets", NULL } },
    { "jetpack", { "jetpack", "jet", NULL } },
    { "star",    { "star", "stars", NULL } },
    { "XP",      { "experience", "exp", "xp", NULL } },
    { "nitro",   { "boost", "nitro", "nos", "turbo", NULL } },
    { "armor",   { "armor", "armour", NULL } },
    { "respect", { "respect", NULL } },
    { "item",    { "item", "chest", "gift", "crate", NULL } },
};
#define NDK 10
#define DK_STAR 4
#define DK_XP 5

// First live (active, else any) script of a class, cached.
static void *DevFindLive(const char *cls, void **cache, void **cacheK, CFAbsoluteTime *at) {
    if (*cache) { void *k = NULL; if (UAlive(*cache) && SafeRead(*cache, &k, 8) && k == *cacheK) return *cache; *cache = NULL; }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - *at < 0.5) return NULL; *at = now;
    for (int pass = 0; pass < 2; pass++) {
        void *arr = NULL; long long n = pass == 0 ? LiveActive(&arr) : LiveAll(&arr);
        for (long long i = 0; i < n && arr; i++) {
            void *o = ArrAt(arr, i); if (!o || !UAlive(o) || !KindOf(o, cls)) continue;
            *cache = o; SafeRead(o, cacheK, 8); return o;
        }
    }
    return NULL;
}
static void *gBM, *gBMk; static CFAbsoluteTime gBMat;
static void *DevBonusMgr(void) { return DevFindLive("bonuseManager", &gBM, &gBMk, &gBMat); }
static void *gPM, *gPMk; static CFAbsoluteTime gPMat;
static void *DevPoolMgr(void) { return DevFindLive("PoolManager", &gPM, &gPMk, &gPMat); }

// il2cpp type -> class (needs il2cpp_class_from_type, or the older name for the same thing)
static void *DevClassFromType(void *ty) {
    static void *(*cft)(void *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&cft = dlsym(RTLD_DEFAULT, "il2cpp_class_from_type"); if (!cft) *(void **)&cft = dlsym(RTLD_DEFAULT, "il2cpp_type_get_class_or_element_class"); }
    return (cft && ty) ? cft(ty) : NULL;
}

// Calls an instance method by name + parameter count with values converted to the real parameter types
// (bool, int, float, enum = NSNumber; Vector3 = NSData of 12 bytes). Argument storage is ZEROED first (v22.2 left it uninitialised).
typedef union { int i; float f; unsigned char b; V3 v; } DevArg;
static BOOL DevCall(void *obj, const char *mname, int pc, NSArray *vals, NSString **why) {
    if (!obj || !IL2XReady()) { if (why) *why = @"reflection exports missing"; return NO; }
    void *k = gIL2.object_get_class(obj), *m = IL2MethodUp(k, mname, pc);
    if (!m) { if (why) *why = [NSString stringWithFormat:@"%s/%d not found", mname, pc]; return NO; }
    if ((int)vals.count != pc || pc > 16) { if (why) *why = @"bad argument count"; return NO; }
    void *args[16]; DevArg st[16]; memset(st, 0, sizeof st);
    for (int i = 0; i < pc; i++) {
        void *pt = gX.method_get_param(m, (unsigned)i); int tt = pt ? gIL2.type_get_type(pt) : 0; id v = vals[i];
        if (tt == 2) { st[i].b = [v boolValue] ? 1 : 0; args[i] = &st[i].b; }
        else if (tt == 8) { st[i].i = [v intValue]; args[i] = &st[i].i; }
        else if (tt == 12) { st[i].f = [v floatValue]; args[i] = &st[i].f; }
        else if (tt == 17) {
            if ([v isKindOfClass:NSData.class]) { [v getBytes:&st[i].v length:sizeof(V3)]; args[i] = &st[i].v; }
            else { st[i].i = [v intValue]; args[i] = &st[i].i; }   // enum (4 bytes, rest zero)
        }
        else { if (why) *why = [NSString stringWithFormat:@"%s param %d has unsupported type %d", mname, i, tt]; return NO; }
    }
    void *exc = NULL; gIL2.runtime_invoke(m, obj, args, &exc);
    if (exc) {
        void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL;
        NSString *msg = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : nil;
        if (why) *why = [NSString stringWithFormat:@"%s threw: %@", mname, msg ?: @"unknown"]; return NO;
    }
    return YES;
}

// ---- the bonus enum: member names read from the live game, values via System.Enum.Parse ----
static void *gDevEnumK;
static void *DevBonusEnum(void) {
    if (gDevEnumK) return gDevEnumK;
    void *bm = DevBonusMgr(); if (!bm || !IL2XReady()) return NULL;
    void *m = IL2MethodUp(gIL2.object_get_class(bm), "InstantLocalBonuse", 2); if (!m) return NULL;
    gDevEnumK = DevClassFromType(gX.method_get_param(m, 0));
    return gDevEnumK;
}
static NSArray *DevEnumNames(void *ek) {
    NSMutableArray *a = [NSMutableArray array]; void *it = NULL, *fi;
    while (ek && (fi = gIL2.class_get_fields(ek, &it))) {
        const char *n = gIL2.field_get_name(fi); if (!n || !strcmp(n, "value__")) continue;
        [a addObject:[NSString stringWithUTF8String:n]];
    }
    return a;
}
static BOOL DevEnumParse(void *ek, NSString *name, int *out) {
    static NSMutableDictionary *cache; if (!cache) cache = [NSMutableDictionary dictionary];
    NSNumber *c = cache[name]; if (c) { *out = c.intValue; return YES; }
    if (!IL2XReady()) return NO;
    void *enumK = gIL2.class_from_name(gX.get_corlib(), "System", "Enum");
    void *parse = enumK ? IL2FindMethod(enumK, "Parse", 2) : NULL;
    void *ty = gIL2.class_get_type(ek), *to = ty ? gIL2.type_get_object(ty) : NULL;
    if (!parse || !to) return NO;
    void *args[2] = { to, gIL2.string_new(name.UTF8String) };
    void *r = Inv(parse, NULL, args); int v = 0;
    if (!r || !SafeRead((char *)r + 0x10, &v, 4)) return NO;   // boxed enum: value starts at +0x10
    cache[name] = @(v); *out = v; return YES;
}
// kind index -> enum value, matched by member name (exact first, then "contains" for names of 4+ letters)
static BOOL DevKindValue(int idx, int *val, NSString **member) {
    void *ek = DevBonusEnum(); if (!ek || idx < 0 || idx >= NDK) return NO;
    NSArray *names = DevEnumNames(ek);
    for (int pass = 0; pass < 2; pass++) for (NSString *n in names) {
        NSString *lo = n.lowercaseString;
        for (int k = 0; k < 5 && kDK[idx].names[k]; k++) {
            NSString *w = @(kDK[idx].names[k]);
            BOOL hit = pass == 0 ? [lo isEqualToString:w] : (w.length >= 4 && [lo containsString:w]);
            if (hit && DevEnumParse(ek, n, val)) { if (member) *member = n; return YES; }
        }
    }
    return NO;
}

// ---- verification + placement: live BonuseItem objects ----
static NSSet *DevBonusItems(void) {
    NSMutableSet *s = [NSMutableSet set]; void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
    for (long long i = 0; i < n && arr; i++) { void *o = ArrAt(arr, i); if (o && UAlive(o) && KindOf(o, "BonuseItem")) [s addObject:[NSValue valueWithPointer:o]]; }
    return s;
}
static void DevSetV3Named(void *o, const char *fname, V3 p) {   // e.g. BonuseItem.endPos (its tween target), so the item doesn't glide away
    for (NSArray *f in V3FieldList(o)) if (!strcasecmp([f[0] UTF8String], fname)) *(V3 *)((char *)o + [f[1] intValue]) = p;
}
static int DevPlaceNew(NSSet *before, V3 pos) {
    NSSet *after = DevBonusItems(); int n = 0;
    for (NSValue *v in after) {
        if ([before containsObject:v]) continue;
        void *o = v.pointerValue, *t = GetTransform(o); if (!t) continue;
        SetPos(t, pos); DevSetV3Named(o, "endPos", pos); n++;
    }
    return n;
}
static V3 DevSpiral(V3 base, int i, int count) {   // golden-angle spiral around your feet
    float ang = (float)i * 2.399963f, rad = count > 1 ? 0.4f + 0.25f * sqrtf((float)i) : 0.f;
    V3 p = { base.x + cosf(ang) * rad, base.y + 0.3f, base.z + sinf(ang) * rad }; return p;
}
// v22.5: candidate drop methods are read from the live game: every overload of InstantBonuse / CreateBonuseType (network) and InstantLocalBonuse (local)
// that has exactly one enum + one Vector3 parameter (plus any bool/int/float). Arguments are filled by parameter TYPE, so no overload count is assumed.
typedef struct { void *m; int pc; BOOL local; const char *name; } DevBM;
static BOOL DevIsClassNamed(void *ty, const char *nm) { void *k = DevClassFromType(ty); const char *n = k ? gIL2.class_get_name(k) : NULL; return n && !strcmp(n, nm); }
static int DevBMCands(void *bm, BOOL networkFirst, DevBM *out, int max) {
    static const char *netN[] = { "InstantBonuse", "CreateBonuseType", NULL };
    static const char *locN[] = { "InstantLocalBonuse", NULL };
    int c = 0;
    for (int pass = 0; pass < 2; pass++) {
        if (!networkFirst && pass == 1) break;
        BOOL local = networkFirst ? pass == 1 : YES; const char **names = local ? locN : netN;
        for (int ni = 0; names[ni]; ni++) for (void *k = gIL2.object_get_class(bm); k; k = gIL2.class_get_parent(k)) {
            void *it = NULL, *m;
            while (c < max && (m = gIL2.class_get_methods(k, &it))) {
                const char *mn = gIL2.method_get_name(m); if (!mn || strcmp(mn, names[ni])) continue;
                int pc = gIL2.method_get_param_count(m); if (pc < 2 || pc > 10) continue;
                int nEnum = 0, nV3 = 0; BOOL ok = YES;
                for (int i = 0; i < pc; i++) {
                    void *pt = gX.method_get_param(m, (unsigned)i); int tt = pt ? gIL2.type_get_type(pt) : 0;
                    if (tt == 17) { if (DevIsClassNamed(pt, "Vector3")) nV3++; else nEnum++; }
                    else if (tt != 2 && tt != 8 && tt != 12) ok = NO;
                }
                if (!ok || nEnum != 1 || nV3 != 1) continue;
                out[c].m = m; out[c].pc = pc; out[c].local = local; out[c].name = names[ni]; c++;
            }
        }
    }
    return c;
}
// boolMode 0: first bool NO, later bools YES; boolMode 1: all bools NO. ints = 1, floats = 0.3
static BOOL DevCallM(void *obj, const DevBM *b, int ev, V3 pos, int boolMode, NSString **why) {
    void *args[16]; DevArg st[16]; memset(st, 0, sizeof st); int nb = 0;
    for (int i = 0; i < b->pc && i < 16; i++) {
        void *pt = gX.method_get_param(b->m, (unsigned)i); int tt = pt ? gIL2.type_get_type(pt) : 0;
        if (tt == 2) { st[i].b = (nb++ == 0) ? 0 : (boolMode == 0 ? 1 : 0); args[i] = &st[i].b; }
        else if (tt == 8) { st[i].i = 1; args[i] = &st[i].i; }
        else if (tt == 12) { st[i].f = 0.3f; args[i] = &st[i].f; }
        else if (DevIsClassNamed(pt, "Vector3")) { st[i].v = pos; args[i] = &st[i].v; }
        else { st[i].i = ev; args[i] = &st[i].i; }
    }
    void *exc = NULL; gIL2.runtime_invoke(b->m, obj, args, &exc);
    if (exc) {
        void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL;
        NSString *msg = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : nil;
        if (why) *why = [NSString stringWithFormat:@"%s threw: %@", b->name, msg ?: @"unknown"]; return NO;
    }
    return YES;
}
static int DevTryMethods(void *bm, int ev, V3 pos, NSString **why, int *ran) {
    DevBM c[24]; int nc = DevBMCands(bm, gDevNetDrops, c, 24);
    if (!nc) { *why = @"no usable bonuseManager drop method found - Dev diagnostics"; return 0; }
    for (int pass = 0; pass < 2; pass++) {
        for (int i = 0; i < nc; i++) for (int md = 0; md < 2; md++) {
            if (pass == 0 && gDevGoodMp && (c[i].m != gDevGoodMp || md != gDevGoodMode)) continue;
            NSSet *before = DevBonusItems(); NSString *w = nil;
            if (!DevCallM(bm, &c[i], ev, pos, md, &w)) { *why = w; continue; }
            (*ran)++;
            int n = DevPlaceNew(before, pos);
            if (n > 0) { gDevGoodMp = c[i].m; gDevGoodMode = md; gDevGoodLocal = c[i].local; gDevGoodName = c[i].name; return n; }
        }
        if (pass == 0 && !gDevGoodMp) break;   // nothing remembered: that pass already tried every candidate
        gDevGoodMp = NULL;                     // the remembered one stopped working: probe everything again
    }
    return 0;
}

// ---- Star / XP through the game's own reward methods (found by name in Assembly-CSharp) ----
typedef struct { void *m; char cls[40], name[48]; int pt; BOOL st; } DevRw;
static int DevRewardScan(int which, BOOL loose, DevRw *out, int max) {   // which 0 = XP, 1 = star
    static const char *xp[] = { "addexp", "giveexp", "addxp", "addexperience", "grantexp", NULL };
    static const char *sr[] = { "addstar", "givestar", "grantstar", "addstars", NULL };
    static const char *lz[] = { "exp", "xp", "star", "reward", NULL };
    static const char *bad[] = { "start", "expand", "expect", "explo", "export", "express", "expos", "expir", "context", "next", "text", "label", "show", "hud", "set_", "get_", "stage", "starg", NULL };
    const char **keys = loose ? lz : (which ? sr : xp);
    if (!IL2XReady() || !gX.image_get_class_count || !gX.image_get_class) return 0;
    void *img = IL2Image("Assembly-CSharp"); if (!img) return 0;
    static unsigned (*mflags)(void *, unsigned *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&mflags = dlsym(RTLD_DEFAULT, "il2cpp_method_get_flags"); }
    unsigned long cnt = gX.image_get_class_count(img); int c = 0;
    for (int pass = 0; pass < 2; pass++) for (unsigned long ci = 0; ci < cnt && c < max; ci++) {   // pass 0: Add*/Give* names first
        void *k = gX.image_get_class(img, ci); if (!k) continue;
        const char *cn = gIL2.class_get_name(k); if (!cn) continue;
        void *it = NULL, *m;
        while (c < max && (m = gIL2.class_get_methods(k, &it))) {
            const char *mn = gIL2.method_get_name(m); if (!mn || gIL2.method_get_param_count(m) != 1) continue;
            BOOL hit = NO; for (int i = 0; keys[i]; i++) if (strcasestr(mn, keys[i])) hit = YES;
            if (!hit) continue;
            BOOL skip = NO; for (int i = 0; bad[i]; i++) if (strcasestr(mn, bad[i])) skip = YES;
            if (skip) continue;
            BOOL pref = !strncasecmp(mn, "add", 3) || !strncasecmp(mn, "give", 4) || !strncasecmp(mn, "grant", 5);
            if ((pass == 0) != pref) continue;
            int pt = gIL2.type_get_type(gX.method_get_param(m, 0)); if (pt != 8 && pt != 12) continue;
            BOOL dup = NO; for (int i = 0; i < c; i++) if (out[i].m == m) dup = YES; if (dup) continue;
            unsigned ifl = 0; unsigned fl = mflags ? mflags(m, &ifl) : 0;
            out[c].m = m; strlcpy(out[c].cls, cn, sizeof out[c].cls); strlcpy(out[c].name, mn, sizeof out[c].name);
            out[c].pt = pt; out[c].st = (fl & 0x10) != 0; c++;
        }
    }
    return c;
}
static NSString *DevReward(int which) {
    if (gVer != 656 || !IL2XReady()) return @"Dev Panel needs the 6.5.6 build";
    if (!MyPlayer()) return @"No player yet - join a match first";
    DevRw rw[16]; int n = DevRewardScan(which, NO, rw, 16); const char *lab = which ? "stars" : "XP";
    if (!n) return [NSString stringWithFormat:@"No Add/Give %s method found - run 'Reward diagnostics' and send me the Log", lab];
    int v = (int)gDevAmount; float f = gDevAmount; int tried = 0;
    for (int i = 0; i < n; i++) {
        void *obj = NULL;
        if (!rw[i].st) {
            void *arr = NULL; long long cnt = LiveAll(&arr);
            for (long long j = 0; j < cnt && arr && !obj; j++) { void *o = ArrAt(arr, j); if (o && UAlive(o) && KindOf(o, rw[i].cls)) obj = o; }
            if (!obj) continue;
        }
        tried++;
        void *a[1] = { rw[i].pt == 8 ? (void *)&v : (void *)&f }, *exc = NULL;
        gIL2.runtime_invoke(rw[i].m, obj, a, &exc);
        if (!exc) return [NSString stringWithFormat:@"Gave %d %s via %s.%s (%s)", (int)gDevAmount, lab, rw[i].cls, rw[i].name, rw[i].st ? "static" : "live object"];
    }
    return [NSString stringWithFormat:@"Found %d candidate(s) for %s but none could run (%d had a live object) - Reward diagnostics", n, lab, tried];
}
static NSString *DevRewardDiag(void) {
    if (gVer != 656 || !IL2XReady()) return @"Reward diagnostics: 6.5.6 + reflection needed";
    NSMutableString *s = [NSMutableString string];
    for (int w = 0; w < 2; w++) {
        DevRw rw[16]; int n = DevRewardScan(w, NO, rw, 16);
        [s appendFormat:@"%s candidates (%d): ", w ? "STAR" : "XP", n];
        for (int i = 0; i < n; i++) [s appendFormat:@"%s.%s(%s)%s, ", rw[i].cls, rw[i].name, rw[i].pt == 8 ? "int" : "float", rw[i].st ? "[static]" : ""];
        [s appendString:@"| "];
    }
    DevRw lz[40]; int n = DevRewardScan(0, YES, lz, 40);
    [s appendFormat:@"loose exp/star/reward methods (%d): ", n];
    for (int i = 0; i < n; i++) [s appendFormat:@"%s.%s, ", lz[i].cls, lz[i].name];
    return s;
}

// kind idx 0..NDK-1 = a bonus type, -1 = everything a dying player leaves (the game's own GenerateBonusesForKillingPlayer)
static NSString *DevDropIdx(int idx, int count) {
    if (gVer != 656 || !IL2Ready()) return @"Dev Panel needs the 6.5.6 build";
    void *p = MyPlayer(); void *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    void *bm = DevBonusMgr(); if (!bm) return @"bonuseManager not found - is a match/map loaded? (Dev diagnostics)";
    count = MIN(MAX(count, 1), 50);
    int ev = 0; NSString *mem = nil;
    if (idx >= 0 && !DevKindValue(idx, &ev, &mem)) {
        if (idx == DK_STAR || idx == DK_XP) return DevReward(idx == DK_STAR ? 1 : 0);   // not a pickup type in this game: use the reward methods
        return [NSString stringWithFormat:@"The game's bonus list has no '%s' entry - Dev diagnostics shows the real member names", kDK[idx].label];
    }
    V3 base = GetPos(pt); int items = 0, ran = 0; NSString *why = nil;
    for (int i = 0; i < count; i++) {
        V3 pos = DevSpiral(base, i, count);
        if (idx < 0) {
            NSSet *b = DevBonusItems(); NSData *pd = [NSData dataWithBytes:&pos length:sizeof pos];
            if (!DevCall(bm, "GenerateBonusesForKillingPlayer", 2, @[pd, @NO], &why)) break;
            ran++; items += DevPlaceNew(b, pos);
        } else items += DevTryMethods(bm, ev, pos, &why, &ran);
    }
    const char *lab = idx < 0 ? "everything" : kDK[idx].label;
    if (items) return [NSString stringWithFormat:@"Dropped %d x %s at your feet (%@%@)", items, lab, idx < 0 ? @"death drop" : [NSString stringWithFormat:@"%s%s", gDevGoodName ?: "?", gDevGoodLocal ? " - LOCAL, other players cannot see it" : " - network method"], mem ? [@", enum " stringByAppendingString:mem] : @""];
    if ((idx == DK_STAR || idx == DK_XP)) return DevReward(idx == DK_STAR ? 1 : 0);   // no pickup appeared: give it directly instead
    if (ran) return [NSString stringWithFormat:@"Game accepted the %s call %d time(s) but no pickup object appeared (applied instantly, or the map's cap for it is full) - Dev diagnostics", lab, ran];
    return [NSString stringWithFormat:@"Drop failed: %@", why ?: @"unknown"];
}

// ---- NPC pool list ----
typedef struct { char name[48]; void *prefab; int isMob; } DevPoolE;
static int DevRefList(void *list, void **items, int max) {   // T[] or List<T> -> object pointers
    if (!SafeObj(list)) return 0;
    NSString *cn = ObjClassName(list); int c = 0;
    if ([cn hasSuffix:@"[]"]) {
        long long n = 0; if (!SafeRead((char *)list + 0x18, &n, 8) || n <= 0) return 0;
        for (long long i = 0; i < n && c < max; i++) { void *e = ArrAt(list, i); if (e) items[c++] = e; }
        return c;
    }
    void *arr = NULL; int size = 0;
    for (NSArray *f in FieldList(list)) {
        const char *fn = [f[0] UTF8String]; int off = [f[2] intValue];
        if (!strcmp(fn, "_items")) SafeRead((char *)list + off, &arr, 8); else if (!strcmp(fn, "_size")) SafeRead((char *)list + off, &size, 4);
    }
    if (!arr || size <= 0 || !SafeObj(arr)) return 0;
    for (int i = 0; i < size && c < max; i++) { void *e = ArrAt(arr, i); if (e) items[c++] = e; }
    return c;
}
static int DevPools(DevPoolE *out, int max) {
    void *pm = DevPoolMgr(); if (!pm) return 0;
    void *list = NULL;
    for (NSArray *f in FieldList(pm)) if (!strcmp([f[0] UTF8String], "objSettings")) SafeRead((char *)pm + [f[2] intValue], &list, 8);
    void *items[256]; int n = DevRefList(list, items, 256), c = 0;
    for (int i = 0; i < n && c < max; i++) {
        void *e = items[i]; if (!SafeObj(e)) continue;
        DevPoolE *o = &out[c]; memset(o, 0, sizeof *o);
        for (NSArray *f in FieldList(e)) {
            const char *fn = [f[0] UTF8String]; int off = [f[2] intValue], tt = [f[1] intValue];
            if (tt == 14 && !strcmp(fn, "poolName")) { void *s = NULL; if (SafeRead((char *)e + off, &s, 8) && s) { NSString *r = ReadMStr(s); if (r) strlcpy(o->name, r.UTF8String, sizeof o->name); } }
            else if (tt == 18 && !strcmp(fn, "prefab")) SafeRead((char *)e + off, &o->prefab, 8);
            else if (tt == 2 && !strcmp(fn, "isMob")) { unsigned char b = 0; SafeRead((char *)e + off, &b, 1); o->isMob = b; }
        }
        if (o->name[0]) c++;
    }
    return c;
}
static void *DevResLoad(const char *path) {
    void *args[1] = { gIL2.string_new(path) };
    return Inv(MethodOn("UnityEngine", "UnityEngine", "Resources", "Load", 1), NULL, args);
}
static BOOL DevHasPV(void *prefabGO) {
    void *t = GOTransform(prefabGO); void *arr = NULL; if (!t) return NO;
    if (CompsInChildren(t, "Assembly-CSharp", "", "PhotonView", &arr)) return YES;
    return CompsInChildren(t, "Assembly-CSharp-firstpass", "", "PhotonView", &arr) > 0;
}
// The obfuscated PhotonNetwork.Instantiate(string, Vector3, Quaternion, int).
// v22.3: v22.2 cached a FAILURE forever (static "tried") and only looked in two assemblies by name. Now: every assembly in the domain is scanned,
// a failure is retried every 3 s, and the reason is kept in gDevPunWhy for Dev diagnostics.
static void *gDevPun; static NSString *gDevPunWhy = @"not searched yet"; static CFAbsoluteTime gDevPunAt;
// v22.5: PhotonNetwork is obfuscated in this build and classes cannot be listed, so go through .NET reflection instead:
// PhotonView's System.Type -> Assembly -> GetTypes() -> the one type with an InstantiateInRoomOnly field and a static (string, Vector3, Quaternion, int) method.
static void *DevPunSigMethod(void *k) {
    static unsigned (*mflags)(void *, unsigned *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&mflags = dlsym(RTLD_DEFAULT, "il2cpp_method_get_flags"); }
    void *it = NULL, *mm;
    while ((mm = gIL2.class_get_methods(k, &it))) {
        if (gIL2.method_get_param_count(mm) != 4) continue;
        if (mflags) { unsigned ifl = 0; if (!(mflags(mm, &ifl) & 0x10)) continue; }   // static only
        if (gIL2.type_get_type(gX.method_get_param(mm, 0)) == 14 && gIL2.type_get_type(gX.method_get_param(mm, 1)) == 17 &&
            gIL2.type_get_type(gX.method_get_param(mm, 2)) == 17 && gIL2.type_get_type(gX.method_get_param(mm, 3)) == 8) return mm;
    }
    return NULL;
}
static void *DevPunByReflection(void *pv, NSString **why) {
    if (!pv || !SafeObj(pv)) { *why = @"no live PhotonView to start from"; return NULL; }
    void *k = gIL2.object_get_class(pv), *ty = gIL2.class_get_type(k), *to = ty ? gIL2.type_get_object(ty) : NULL;
    if (!to) { *why = @"no System.Type for PhotonView"; return NULL; }
    void *gA = IL2MethodUp(gIL2.object_get_class(to), "get_Assembly", 0), *asmO = gA ? Inv(gA, to, NULL) : NULL;
    if (!asmO) { *why = @"Type.Assembly unavailable"; return NULL; }
    void *gT = IL2MethodUp(gIL2.object_get_class(asmO), "GetTypes", 0), *arr = gT ? Inv(gT, asmO, NULL) : NULL;
    long long n = 0; if (!arr || !SafeObj(arr) || !SafeRead((char *)arr + 0x18, &n, 8) || n <= 0 || n > 200000) { *why = @"Assembly.GetTypes() unavailable"; return NULL; }
    for (long long i = 0; i < n; i++) {
        void *tobj = ArrAt(arr, i), *tp = NULL; if (!tobj || !SafeRead((char *)tobj + 0x10, &tp, 8) || !tp) continue;
        void *kk = DevClassFromType(tp); if (!kk) continue;
        void *it = NULL, *fi; BOOL has = NO;
        while ((fi = gIL2.class_get_fields(kk, &it))) { const char *fn = gIL2.field_get_name(fi); if (fn && !strcmp(fn, "InstantiateInRoomOnly")) { has = YES; break; } }
        if (!has) continue;
        void *mm = DevPunSigMethod(kk);
        if (mm) { *why = [NSString stringWithFormat:@"found via reflection: class %s.%s (of %lld types)", gIL2.class_get_name(kk), gIL2.method_get_name(mm), n]; return mm; }
    }
    *why = [NSString stringWithFormat:@"scanned %lld types - none has InstantiateInRoomOnly + a 4-arg Instantiate", n]; return NULL;
}
static void *DevPunInstantiate(void) {
    if (gDevPun) return gDevPun;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gDevPunAt < 3.0) return NULL; gDevPunAt = now;
    if (!IL2XReady()) { gDevPunWhy = @"reflection exports missing"; return NULL; }
    void *images[4]; int ni = 0; void *pvObj = NULL;
    void *p = MyPlayer();
    if (p && gX.class_get_image) {   // image that contains PhotonView = image that contains PhotonNetwork
        void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "PhotonView", &arr);
        if (!n) n = CompsInChildren(GetTransform(p), "Assembly-CSharp-firstpass", "", "PhotonView", &arr);
        void *pv = n ? ArrAt(arr, 0) : NULL; if (pv && SafeObj(pv)) pvObj = pv;
        if (pv && SafeObj(pv)) { void *im = gX.class_get_image(gIL2.object_get_class(pv)); if (im) images[ni++] = im; }
    }
    void *a = IL2Image("Assembly-CSharp-firstpass"); if (a) images[ni++] = a;
    void *b = IL2Image("Assembly-CSharp"); if (b) images[ni++] = b;
    if (!ni) { gDevPunWhy = @"no assembly image found"; return NULL; }
    static unsigned (*mflags)(void *, unsigned *); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&mflags = dlsym(RTLD_DEFAULT, "il2cpp_method_get_flags"); }
    static const char *names[] = { "PhotonNetwork", "PhotonNetworkClass", "PN", NULL };
    for (int i = 0; i < ni; i++) for (int j = 0; names[j]; j++) {
        void *k = gIL2.class_from_name(images[i], "", names[j]); if (!k) continue;
        void *it = NULL, *mm;
        while ((mm = gIL2.class_get_methods(k, &it))) {
            if (gIL2.method_get_param_count(mm) != 4) continue;
            if (mflags) { unsigned ifl = 0; if (!(mflags(mm, &ifl) & 0x10)) continue; }   // static only
            if (gIL2.type_get_type(gX.method_get_param(mm, 0)) == 14 && gIL2.type_get_type(gX.method_get_param(mm, 1)) == 17 &&
                gIL2.type_get_type(gX.method_get_param(mm, 2)) == 17 && gIL2.type_get_type(gX.method_get_param(mm, 3)) == 8) {
                gDevPun = mm; gDevPunWhy = [NSString stringWithFormat:@"found %s.%s (image %d)", names[j], gIL2.method_get_name(mm), i]; return mm;
            }
        }
    }
    if (!pvObj) { void *la = NULL; long long ln = LiveAll(&la); for (long long i = 0; i < ln && la && !pvObj; i++) { void *o = ArrAt(la, i); if (o && UAlive(o) && KindOf(o, "PhotonView")) pvObj = o; } }
    NSString *rw = nil; void *rm = DevPunByReflection(pvObj, &rw);
    if (rm) { gDevPun = rm; gDevPunWhy = rw; return rm; }
    gDevPunWhy = [NSString stringWithFormat:@"class 'PhotonNetwork' not found by name in %d image(s); reflection: %@", ni, rw];
    return NULL;
}
// Spawns `count` NPCs a few metres in front of you. The pool entry whose name contains `key` is used.
// Networked (visible to others) ONLY when the prefab carries a PhotonView - in your Log only enemyHuman has one ([PV]); enemyDog and
// enemyBunny_Mecanim do not, so PUN refuses them and they can only exist on your own screen.
static NSString *DevSpawnMob(const char *key, int count) {
    if (gVer != 656 || !IL2Ready()) return @"Dev Panel needs the 6.5.6 build";
    void *p = MyPlayer(); void *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    DevPoolE pools[64]; int np = DevPools(pools, 64); void *prefab = NULL; char pname[48] = {0};
    for (int pass = 0; pass < 2 && !prefab; pass++) for (int i = 0; i < np; i++) {
        if (!pools[i].prefab || !strcasestr(pools[i].name, key) || (pass == 0 && !pools[i].isMob)) continue;
        prefab = pools[i].prefab; strlcpy(pname, pools[i].name, sizeof pname); break;
    }
    if (!prefab) {
        char path[64]; snprintf(path, sizeof path, "enemies/enemy%s", key); void *o = DevResLoad(path);
        if (o && SafeObj(o)) { prefab = o; strlcpy(pname, path, sizeof pname); }
    }
    if (!prefab) return [NSString stringWithFormat:@"No '%s' NPC prefab found (pool list has %d entries) - Dev diagnostics", key, np];
    count = MIN(MAX(count, 1), 20);
    ICALL(inst, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (!inst) return @"Instantiate icall missing";
    V3 pp = GetPos(pt); Q4 rot = GetRot(pt);
    V3 f = { 2 * (rot.x * rot.z + rot.w * rot.y), 0, 1 - 2 * (rot.x * rot.x + rot.y * rot.y) };
    float fl = sqrtf(f.x * f.x + f.z * f.z); if (fl < 0.001f) { f.x = 0; f.z = 1; fl = 1; }
    f.x /= fl; f.z /= fl; V3 side = { f.z, 0, -f.x };
    BOOL pv = DevHasPV(prefab);
    if (!pv) {   // the pool copy has no PhotonView: the Resources copy (what PUN would load) may have one
        char rp[64]; snprintf(rp, sizeof rp, "enemies/enemy%s", key); void *ro = DevResLoad(rp);
        if (ro && SafeObj(ro) && DevHasPV(ro)) { prefab = ro; strlcpy(pname, rp, sizeof pname); pv = YES; }
    }
    void *pun = pv ? DevPunInstantiate() : NULL;
    // PUN loads by Resources path: use the first candidate name that Resources.Load can actually find
    NSString *resName = nil;
    if (pun) {
        NSString *pn = [NSString stringWithUTF8String:pname], *on = NameOf(prefab);
        NSArray *cands = @[pn, [@"enemies/" stringByAppendingString:pn], on, [@"enemies/" stringByAppendingString:on],
                           [@"enemies/" stringByAppendingString:pn.lowercaseString], [@"enemies/" stringByAppendingString:on.lowercaseString]];
        for (NSString *c in cands) { void *o = DevResLoad(c.UTF8String); if (o && SafeObj(o)) { resName = c; break; } }
    }
    if (!gDevMobs) gDevMobs = [NSMutableArray array];
    int net = 0, loc = 0; NSString *err = nil;
    for (int i = 0; i < count; i++) {
        float lat = (i - (count - 1) * 0.5f) * 1.6f;
        V3 pos = { pp.x + f.x * 3.f + side.x * lat, pp.y + 0.5f * MAX(gDevMobScale, 1.f), pp.z + f.z * 3.f + side.z * lat };
        void *go = NULL;
        if (pun && resName) {
            int grp = 0; void *args[4] = { gIL2.string_new(resName.UTF8String), &pos, &rot, &grp }, *exc = NULL;
            void *r = gIL2.runtime_invoke(pun, NULL, args, &exc);
            if (exc) { void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL; err = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : @"exception"; }
            else if (r && SafeObj(r)) { go = r; net++; }
        }
        if (!go) {
            go = ((void *(*)(void *, V3 *, Q4 *))inst)(prefab, &pos, &rot);
            if (go && SafeObj(go)) { loc++; void *k = NULL; SafeRead(go, &k, 8); [gDevMobs addObject:@[[NSValue valueWithPointer:go], [NSValue valueWithPointer:k]]]; }
        }
        if (go && SafeObj(go) && fabsf(gDevMobScale - 1.f) > 0.001f) {   // v22.6: size slider (networked objects keep it only if the game syncs scale)
            void *gt = GOTransform(go); if (gt) { V3 s0 = GetScale(gt); V3 s1 = { s0.x * gDevMobScale, s0.y * gDevMobScale, s0.z * gDevMobScale }; SetScale(gt, s1); }
        }
    }
    if (!net && !loc) return [NSString stringWithFormat:@"Spawn of '%s' failed (instantiate returned nothing)", pname];
    NSString *why = pv ? (!pun ? [@"PUN Instantiate not found: " stringByAppendingString:gDevPunWhy] : (!resName ? @"prefab not found in Resources under any name" : (err ? [@"PUN error: " stringByAppendingString:err] : @"")))
                       : @"this prefab has no PhotonView, so it cannot be networked";
    return [NSString stringWithFormat:@"Spawned %d x %s (size x%.2f): %d visible to others, %d local-only%@%@", net + loc, pname, gDevMobScale, net, loc, loc && why.length ? @" - " : @"", loc ? why : @""];
}
static NSString *DevClearMobs(void) {
    int n = 0;
    for (NSArray *e in gDevMobs) { void *o = [e[0] pointerValue], *k = [e[1] pointerValue], *k2 = NULL; if (UAlive(o) && SafeRead(o, &k2, 8) && k2 == k) { ObjDestroy(o); n++; } }
    [gDevMobs removeAllObjects];
    return [NSString stringWithFormat:@"Removed %d NPC(s) you spawned (networked ones are not touched)", n];
}
// ===== v22.9 NETWORKED PREFAB FINDER =====
static const char *kNetCand[] = {
    "mobtypes/dog", "mobtypes/bunny", "enemies/enemydog", "enemies/enemyhuman",
    "mobtypes/beachguysciv", "mobtypes/beachguysciv 1", "mobtypes/beachguyspas2", "mobtypes/casualciv", "mobtypes/casualciv1", "mobtypes/casualciv2",
    "mobtypes/chineeseciv", "mobtypes/chineeseciv 1", "mobtypes/chineeseciv 2", "mobtypes/citypas 1", "mobtypes/citypas 2", "mobtypes/citypas 3",
    "mobtypes/crazysanta 1", "mobtypes/crazysanta 2", "mobtypes/crazysanta 3", "mobtypes/crazysantazombie 1",
    "mobtypes/firemanpol 1", "mobtypes/firemanpol 2", "mobtypes/italianpas 1", "mobtypes/italianpas 2", "mobtypes/italianpas 3",
    "mobtypes/latinospas 1", "mobtypes/latinospas 2", "mobtypes/latinospas 3", "mobtypes/mexican 1", "mobtypes/mexican 2", "mobtypes/mexican 3",
    "mobtypes/militaryagr 2", "mobtypes/militaryagr 3", "mobtypes/militaryagr 4", "mobtypes/militaryagr 5", "mobtypes/militarypas 1",
    "mobtypes/nycasualciv 1", "mobtypes/nycasualciv 2", "mobtypes/nycasualciv 3", "mobtypes/piratsagr 3", "mobtypes/piratspas 1", "mobtypes/piratspol 2",
    "mobtypes/police 1", "mobtypes/police 2", "mobtypes/russianagr 1", "mobtypes/russianagr 2", "mobtypes/russianagr 3",
    "mobtypes/seamanciv", "mobtypes/seamanciv 1", "mobtypes/seamanciv 2", "mobtypes/sportsmenciv", "mobtypes/sportsmenpas 1", "mobtypes/sportsmenpas 2",
    "mobtypes/yakuzapas 1", "mobtypes/yakuzapas 2", "mobtypes/yakuzapas 3", "mobtypes/zombieagr 1", "mobtypes/zombieagr 2", "mobtypes/zombieagr 3",
    "mobtypes/zombieagr 4", "mobtypes/zombiemexicans", NULL };
static NSMutableArray *gNetFound; static int gNetNext;
static NSString *DevNetScan(void) {
    if (gVer != 656 || !IL2Ready()) return @"Scan needs the 6.5.6 build";
    if (!gNetFound) gNetFound = [NSMutableArray array];
    [gNetFound removeAllObjects]; gNetNext = 0;
    int total = 0, loaded = 0; NSMutableString *with = [NSMutableString string], *without = [NSMutableString string];
    for (int i = 0; kNetCand[i]; i++) {
        total++; void *o = DevResLoad(kNetCand[i]); if (!o || !SafeObj(o)) continue; loaded++;
        if (DevHasPV(o)) { [gNetFound addObject:@(kNetCand[i])]; [with appendFormat:@"%s, ", kNetCand[i]]; }
        else if (i < 4) [without appendFormat:@"%s, ", kNetCand[i]];
    }
    return [NSString stringWithFormat:@"Loaded %d of %d candidates | WITH PhotonView (can be shown to others): %@ | key prefabs WITHOUT: %@",
            loaded, total, with.length ? with : @"none", without.length ? without : @"-"];
}
static NSString *DevNetSpawn(const char *path, int count) {
    if (gVer != 656 || !IL2Ready()) return @"Needs the 6.5.6 build";
    void *p = MyPlayer(), *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    void *prefab = DevResLoad(path); if (!prefab || !SafeObj(prefab)) return [NSString stringWithFormat:@"'%s' not found in Resources", path];
    if (!DevHasPV(prefab)) return [NSString stringWithFormat:@"'%s' has no PhotonView - Photon cannot show it to other players", path];
    void *pun = DevPunInstantiate(); if (!pun) return [@"PUN Instantiate not found: " stringByAppendingString:gDevPunWhy];
    count = MIN(MAX(count, 1), 20);
    V3 pp = GetPos(pt); Q4 rot = GetRot(pt);
    V3 f = { 2 * (rot.x * rot.z + rot.w * rot.y), 0, 1 - 2 * (rot.x * rot.x + rot.y * rot.y) };
    float fl = sqrtf(f.x * f.x + f.z * f.z); if (fl < 0.001f) { f.x = 0; f.z = 1; fl = 1; }
    f.x /= fl; f.z /= fl; V3 side = { f.z, 0, -f.x };
    int net = 0; NSString *err = nil;
    for (int i = 0; i < count; i++) {
        float lat = (i - (count - 1) * 0.5f) * 1.6f;
        V3 pos = { pp.x + f.x * 3.f + side.x * lat, pp.y + 0.5f, pp.z + f.z * 3.f + side.z * lat };
        int grp = 0; void *args[4] = { gIL2.string_new(path), &pos, &rot, &grp }, *exc = NULL;
        void *r = gIL2.runtime_invoke(pun, NULL, args, &exc);
        if (exc) { void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL; err = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : @"exception"; continue; }
        if (r && SafeObj(r)) {
            net++;
            if (fabsf(gDevMobScale - 1.f) > 0.001f) { void *gt = GOTransform(r); if (gt) { V3 s0 = GetScale(gt); V3 s1 = { s0.x * gDevMobScale, s0.y * gDevMobScale, s0.z * gDevMobScale }; SetScale(gt, s1); } }
        }
    }
    if (!net) return [NSString stringWithFormat:@"Photon refused '%s'%@", path, err ? [@": " stringByAppendingString:err] : @""];
    return [NSString stringWithFormat:@"Spawned %d x %s over Photon - other players should see it (the size slider only changes your own view)", net, path];
}
static NSString *DevNetNext(void) {
    if (!gNetFound.count) { NSString *r = DevNetScan(); if (!gNetFound.count) return [@"Nothing to spawn. " stringByAppendingString:r]; }
    NSString *path = gNetFound[gNetNext % gNetFound.count]; gNetNext++;
    return DevNetSpawn(path.UTF8String, gDevCount);
}
// ===== v22.13 FOLDER SCAN: real Resources.LoadAll instead of guessed names =====
// Resources.LoadAll(folder, typeof(GameObject)) returns every GameObject Unity actually has in that Resources
// subfolder, with its REAL name - no guessing. Anything with a PhotonView is genuinely spawnable to other players.
static NSMutableArray *gFolderFound; static int gFolderNext; static NSString *gFolderLast;
static NSString *DevFolderScan(const char *folder) {
    if (gVer != 656 || !IL2Ready()) return @"Scan needs the 6.5.6 build";
    void *ty = TypeObj("UnityEngine", "UnityEngine", "GameObject");
    void *m = MethodOn("UnityEngine", "UnityEngine", "Resources", "LoadAll", 2);
    if (!ty || !m) return @"Resources.LoadAll(string,Type) not found";
    void *args[2] = { gIL2.string_new(folder), ty };
    void *arr = Inv(m, NULL, args); long long n = 0;
    if (!arr || !SafeRead((char *)arr + 0x18, &n, 8) || n <= 0)
        return [NSString stringWithFormat:@"'%s': nothing found (empty folder, or not a real Resources path in this build)", folder];
    if (!gFolderFound) gFolderFound = [NSMutableArray array];
    [gFolderFound removeAllObjects]; gFolderNext = 0; gFolderLast = @(folder);
    int pv = 0; NSMutableString *names = [NSMutableString string];
    for (long long i = 0; i < n; i++) {
        void *go = ArrAt(arr, i); if (!go || !SafeObj(go)) continue;
        NSString *nm = NameOf(go); BOOL has = DevHasPV(go);
        if (has) { pv++; [gFolderFound addObject:@[nm, [NSString stringWithFormat:@"%s/%@", folder, nm]]]; }
        if (names.length < 700) [names appendFormat:@"%@%s, ", nm, has ? "[PV]" : ""];
    }
    return [NSString stringWithFormat:@"'%s': %lld real object(s), %d with PhotonView (spawnable to others): %@", folder, n, pv, names.length ? names : @"(none)"];
}
static NSString *DevFolderNext(void) {
    if (!gFolderFound.count) return @"Run a folder scan above first (nothing found yet, or that folder has no networked objects)";
    NSArray *e = gFolderFound[gFolderNext % gFolderFound.count]; gFolderNext++;
    return DevNetSpawn([e[1] UTF8String], gDevCount);
}

// ===== v22.10 VEHICLES =====
static const char *kVeh[] = {
    "cars/carsedan", "cars/carpolice", "cars/carjeep", "cars/carbus", "cars/carbtr", "cars/carescaladecadillac", "cars/carfireengine", "cars/carhummer_zombie",
    "cars/carloader", "cars/carmoto1", "cars/carmoto2", "cars/carsnowmobilewhite", "cars/car_ambulator_new", "cars/car_buldozer", "cars/car_tank_leopard2", "cars/cartank",
    "cars/boat_razved_kater_millitary", "cars/boatkater", "cars/boatkater2", "cars/boatlittle", "cars/boatpolice",
    "cars/helicopter_g_amni", "cars/helicopter_g_psni", "cars/helicopter_military", "cars/quadcopter",
    "privatecars/car_bmwm3", "privatecars/car_buggi", "privatecars/car_cadillac_one", "privatecars/car_challengerhemi", "privatecars/car_countryman",
    "privatecars/car_deathcar", "privatecars/car_dodje_chelendjer", "privatecars/car_ferrary", "privatecars/car_gelendewagen", "privatecars/car_hearse",
    "privatecars/car_manta", "privatecars/car_monstertruck", "privatecars/car_nascar", "privatecars/car_policejeep", "privatecars/car_ram_pickup",
    "privatecars/car_schoolmonster", "privatecars/car_taxi", "privatecars/car_truk", "privatecars/car_vaz2104", "privatecars/carbentley", "privatecars/carbunny",
    "privatecars/carcamaro", "privatecars/carcube", "privatecars/carevergreen", "privatecars/carhotrod", "privatecars/carhummer", "privatecars/carhummer_ny",
    "privatecars/carmini", "privatecars/carmustang", "privatecars/carporshe_911", "privatecars/carsport", "privatecars/carsubaru", "privatecars/carveyron",
    "privatecars/carveyrontutor", "privatecars/santacar", "privatecars/santasleigh_ny", "privatecars/cartruck_ny", "privatecars/carwarrior_ny",
    "privatecars/carmoto_obey", "privatecars/carmoto_polise", "privatecars/carmoto_skullbike", "privatecars/carmoto_suzetti", "privatecars/carsnowmobileblue",
    "privatecars/armata", "privatecars/cartank_t_72", "privatecars/cartank_tos-1", "privatecars/cartankabrams", "privatecars/cartankleopardnew",
    "privatecars/cartankmammoth", "privatecars/cartankt34", "privatecars/cartankt70", "privatecars/cartankwarrior",
    "privatecars/_car_dodje_chelendjerrace", "privatecars/_car_tank_leopardfree", "privatecars/_carescaladecadillacrace", "privatecars/_carsedanrace",
    "privatecars/_cartankfree", "privatecars/_cartankt70free", "privatecars/_santacarrace",
    "privatecars/titanic_01", "privatecars/titanic_02", "privatecars/titanic_03", "privatecars/titanic_04", NULL };
static NSMutableArray *gVehList; static BOOL gVehBuilt;   // entries: @[path, @(hasPhotonView), usedLoadPath or NSNull]
static NSMutableDictionary *gVehIcons;                    // name -> UIImage or NSNull
static void OEVehMenuToggle(void);                         // defined after the OEPanel implementation
static void *DevVehLoad(const char *path, NSString **used) {
    NSString *p = @(path); NSArray *variants;
    if ([p hasPrefix:@"privatecars/"]) {
        NSString *n = [p substringFromIndex:12];
        variants = @[p, [@"PrivateCars/" stringByAppendingString:n], [@"Cars/PrivateCars/" stringByAppendingString:n], [@"cars/privatecars/" stringByAppendingString:n]];
    } else variants = @[p];
    for (NSString *v in variants) { void *o = DevResLoad(v.UTF8String); if (o && SafeObj(o)) { if (used) *used = v; return o; } }
    return NULL;
}
static void DevVehBuild(void) {
    if (gVehBuilt || !IL2Ready()) return;
    gVehBuilt = YES; gVehList = [NSMutableArray array];
    for (int i = 0; kVeh[i]; i++) {
        NSString *used = nil; void *o = DevVehLoad(kVeh[i], &used);
        [gVehList addObject:@[@(kVeh[i]), @(o ? DevHasPV(o) : NO), o ? (id)used : (id)NSNull.null]];
    }
}
static NSString *DevVehScan(void) {
    gVehBuilt = NO; gVehList = nil; DevVehBuild();
    int ok = 0, pv = 0; NSMutableString *no = [NSMutableString string], *via = [NSMutableString string];
    for (NSArray *e in gVehList) {
        if (e[2] == NSNull.null) { [no appendFormat:@"%@, ", e[0]]; continue; }
        ok++; if ([e[1] boolValue]) pv++;
        if (![e[2] isEqualToString:e[0]] && via.length < 120) [via appendFormat:@"%@, ", e[2]];
    }
    return [NSString stringWithFormat:@"Loadable: %d of %lu | networked (PhotonView): %d | loaded via other spelling: %@ | NOT loadable: %@",
            ok, (unsigned long)gVehList.count, pv, via.length ? via : @"none", no.length ? no : @"none"];
}
// ---- icon: draw the game's own picture into a 128x128 render texture, read it back, encode PNG ----
static void *DevBlitM(void) {
    static void *m; static BOOL tried; if (tried) return m; tried = YES;
    void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
    void *k = img ? gIL2.class_from_name(img, "UnityEngine", "Graphics") : NULL, *it = NULL, *mm;
    while (k && IL2XReady() && (mm = gIL2.class_get_methods(k, &it))) {
        const char *n = gIL2.method_get_name(mm); if (!n || strcmp(n, "Blit") || gIL2.method_get_param_count(mm) != 2) continue;
        void *pk = DevClassFromType(gX.method_get_param(mm, 1)); const char *pn = pk ? gIL2.class_get_name(pk) : NULL;
        if (pn && !strcmp(pn, "RenderTexture")) { m = mm; break; }
    }
    return m;
}
static UIImage *DevTexImageBlit(void *tex) {
    if (!tex || !IL2XReady()) return nil;
    NSString *cn = ObjClassName(tex);
    if ([cn isEqualToString:@"Sprite"]) { tex = Inv(MethodOn("UnityEngine", "UnityEngine", "Sprite", "get_texture", 0), tex, NULL); if (!tex) return nil; cn = ObjClassName(tex); }
    if (![cn isEqualToString:@"Texture2D"]) return nil;
    static void *(*objNew)(void *); static BOOL ld; if (!ld) { ld = YES; *(void **)&objNew = dlsym(RTLD_DEFAULT, "il2cpp_object_new"); }
    void *blit = DevBlitM(), *getTmp = MethodOn("UnityEngine", "UnityEngine", "RenderTexture", "GetTemporary", 3);
    void *relTmp = MethodOn("UnityEngine", "UnityEngine", "RenderTexture", "ReleaseTemporary", 1), *setAct = MethodOn("UnityEngine", "UnityEngine", "RenderTexture", "set_active", 1);
    void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
    void *t2k = img ? gIL2.class_from_name(img, "UnityEngine", "Texture2D") : NULL;
    void *ctor = t2k ? IL2FindMethod(t2k, ".ctor", 2) : NULL, *readM = t2k ? IL2FindMethod(t2k, "ReadPixels", 3) : NULL, *encM = t2k ? IL2FindMethod(t2k, "EncodeToPNG", 0) : NULL;
    if (!blit || !getTmp || !relTmp || !setAct || !objNew || !ctor || !readM || !encM) return nil;
    int W = 128, H = 128, depth = 0; void *ga[3] = { &W, &H, &depth };
    void *rt = Inv(getTmp, NULL, ga); if (!rt) return nil;
    void *ba[2] = { tex, rt }; Inv(blit, NULL, ba);
    void *sa[1] = { rt }; Inv(setAct, NULL, sa);
    UIImage *out = nil; void *t2 = objNew(t2k); int w2 = W, h2 = H; void *ca[2] = { &w2, &h2 }, *exc = NULL;
    if (t2) gIL2.runtime_invoke(ctor, t2, ca, &exc);
    if (t2 && !exc) {
        struct { float x, y, w, h; } rc = { 0, 0, (float)W, (float)H }; int z = 0; void *ra[3] = { &rc, &z, &z };
        Inv(readM, t2, ra);
        void *bytes = Inv(encM, t2, NULL); long long n = 0;
        if (bytes && SafeRead((char *)bytes + 0x18, &n, 8) && n > 16 && n < 4000000)
            out = [UIImage imageWithData:[NSData dataWithBytes:(char *)bytes + 0x20 length:(NSUInteger)n]];
    }
    void *na[1] = { NULL }; Inv(setAct, NULL, na);
    void *rr[1] = { rt }; Inv(relTmp, NULL, rr);
    if (t2) ObjDestroy(t2);
    return out;
}
static NSString *gTexWhy = @"";
static UIImage *DevRGBA(const unsigned char *src, int W, int H, BOOL bgra) {   // src rows are bottom-up (Unity) -> flipped; premultiplied for CoreGraphics
    if (W < 1 || H < 1 || W > 2048 || H > 2048) return nil;
    NSMutableData *d = [NSMutableData dataWithLength:(NSUInteger)W * H * 4]; unsigned char *o = (unsigned char *)d.mutableBytes;
    for (int y = 0; y < H; y++) {
        const unsigned char *s = src + (size_t)y * W * 4; unsigned char *t = o + (size_t)(H - 1 - y) * W * 4;
        for (int x = 0; x < W; x++, s += 4, t += 4) {
            unsigned r = bgra ? s[2] : s[0], g = s[1], b = bgra ? s[0] : s[2], a = s[3];
            t[0] = (unsigned char)(r * a / 255); t[1] = (unsigned char)(g * a / 255); t[2] = (unsigned char)(b * a / 255); t[3] = (unsigned char)a;
        }
    }
    CGDataProviderRef dp = CGDataProviderCreateWithCFData((__bridge CFDataRef)d); CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGImageRef ci = CGImageCreate(W, H, 8, 32, (size_t)W * 4, cs, kCGBitmapByteOrderDefault | kCGImageAlphaPremultipliedLast, dp, NULL, false, kCGRenderingIntentDefault);
    UIImage *im = ci ? [UIImage imageWithCGImage:ci] : nil;
    if (ci) CGImageRelease(ci); CGColorSpaceRelease(cs); CGDataProviderRelease(dp);
    return im;
}
// Route 1: Texture2D.GetPixels32() (Color32[], 4 bytes per pixel). Throws inside Unity for non-readable textures -> Inv returns NULL.
static UIImage *DevTexPixels(void *tex, NSMutableString *why) {
    void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
    void *tk = img ? gIL2.class_from_name(img, "UnityEngine", "Texture2D") : NULL, *m = tk ? IL2FindMethod(tk, "GetPixels32", 0) : NULL;
    if (!m) { [why appendString:@"GetPixels32 stripped; "]; return nil; }
    void *arr = Inv(m, tex, NULL); long long n = 0;
    if (!arr || !SafeRead((char *)arr + 0x18, &n, 8) || n < 4) { [why appendString:@"GetPixels32 refused (texture not readable); "]; return nil; }
    int side = (int)lround(sqrt((double)n));
    if ((long long)side * side != n) { [why appendFormat:@"GetPixels32 gave %lld pixels (not square); ", n]; return nil; }
    return DevRGBA((const unsigned char *)arr + 0x20, side, side, NO);
}
// Route 2: the GPU texture itself. On iOS Metal, GetNativeTexturePtr is the id<MTLTexture>; uncompressed RGBA8 can be copied out with getBytes.
static UIImage *DevTexMetal(void *tex, NSMutableString *why) {
    void *gn = MethodOn("UnityEngine", "UnityEngine", "Texture", "GetNativeTexturePtr", 0);
    if (!gn) { [why appendString:@"GetNativeTexturePtr stripped; "]; return nil; }
    void *r = Inv(gn, tex, NULL); uintptr_t p = 0;
    if (!r || !SafeRead((char *)r + 0x10, &p, 8)) { [why appendString:@"GetNativeTexturePtr failed; "]; return nil; }
    if (p < 0x100000000ULL) { [why appendFormat:@"native pointer %lu is a GL texture name, not Metal; ", (unsigned long)p]; return nil; }
    void *isa = NULL; if (!SafeRead((void *)p, &isa, 8) || !isa) { [why appendString:@"native pointer unreadable; "]; return nil; }
    UIImage *out = nil;
    @try {
        id obj = (__bridge id)(void *)p;
        if (![obj conformsToProtocol:@protocol(MTLTexture)]) { [why appendString:@"native object is not an MTLTexture; "]; return nil; }
        id<MTLTexture> mt = (id<MTLTexture>)obj; NSUInteger W = mt.width, H = mt.height;
        BOOL bgra = mt.pixelFormat == MTLPixelFormatBGRA8Unorm || mt.pixelFormat == MTLPixelFormatBGRA8Unorm_sRGB;
        BOOL rgba = mt.pixelFormat == MTLPixelFormatRGBA8Unorm || mt.pixelFormat == MTLPixelFormatRGBA8Unorm_sRGB;
        if (!bgra && !rgba) { [why appendFormat:@"Metal pixel format %lu is not 8-bit RGBA; ", (unsigned long)mt.pixelFormat]; return nil; }
        if (W < 1 || H < 1 || W > 1024 || H > 1024) { [why appendFormat:@"Metal texture size %lux%lu out of range; ", (unsigned long)W, (unsigned long)H]; return nil; }
        NSMutableData *buf = [NSMutableData dataWithLength:W * H * 4];
        [mt getBytes:buf.mutableBytes bytesPerRow:W * 4 fromRegion:MTLRegionMake2D(0, 0, W, H) mipmapLevel:0];
        out = DevRGBA((const unsigned char *)buf.bytes, (int)W, (int)H, bgra);
        if (!out) [why appendString:@"Metal bytes could not be turned into an image; "];
    } @catch (NSException *e) { [why appendFormat:@"Metal read threw (%@); ", e.reason ?: e.name]; return nil; }
    return out;
}
static UIImage *DevTexImage(void *tex) {
    if (!tex || !IL2XReady()) return nil;
    NSString *cn = ObjClassName(tex);
    if ([cn isEqualToString:@"Sprite"]) { tex = Inv(MethodOn("UnityEngine", "UnityEngine", "Sprite", "get_texture", 0), tex, NULL); if (!tex) return nil; cn = ObjClassName(tex); }
    if (![cn isEqualToString:@"Texture2D"]) { gTexWhy = [NSString stringWithFormat:@"object is a %@, not Texture2D", cn]; return nil; }
    NSMutableString *why = [NSMutableString string]; UIImage *im;
    if ((im = DevTexPixels(tex, why))) { gTexWhy = @"GetPixels32 worked"; return im; }
    if ((im = DevTexMetal(tex, why))) { gTexWhy = @"Metal read worked"; return im; }
    if ((im = DevTexImageBlit(tex))) { gTexWhy = @"render-texture route worked"; return im; }
    [why appendString:@"render-texture route unavailable (stripped)"]; gTexWhy = why; return nil;
}
static NSMutableArray *gOwnCars;   // spawned cars: @[CarBehavior pointer, its class]
static const char *kVehIcon[][2] = {
    { "car_tank_leopard2", "Tank_Leopard_2" }, { "helicopter_military", "Helicopter_Military" }, { "carsnowmobilewhite", "Snowmobile" },
    { "car_hearse", "Car_Hearse" }, { "car_cadillac_one", "Cadillac_one" }, { "car_challengerhemi", "Car_ChallengerHemi-red" },
    { "car_manta", "Car_Manta" }, { "car_monstertruck", "Car_MonsterTruck5" }, { "car_nascar", "car_Nascar" },
    { "car_policejeep", "car_policejeep" }, { "car_schoolmonster", "Car_SchoolMonster" }, { "car_taxi", "City_Taxi" },
    { "carbentley", "Car_Bentley-blue" }, { "carbunny", "Car_Bunny_Blue" }, { "carcamaro", "Car_Camaro6" },
    { "carcube", "Car_Cube-pink" }, { "carevergreen", "Evergreen" }, { "carhotrod", "car_HotrodCoupe" },
    { "carhummer", "Car_Hummer_Red" }, { "carhummer_ny", "HummerNY_180x180" }, { "carmini", "Car_Mini" },
    { "carmustang", "Car_Mustang" }, { "carporshe_911", "Car_Porshe_911_Red" }, { "carsport", "Sport_\u0421ar_New" },
    { "carsubaru", "Car_Subaru" }, { "carveyron", "Car_Veyron_Blue" }, { "santacar", "CarSanta" },
    { "santasleigh_ny", "SantaSleigh_NY" }, { "cartruck_ny", "car_truck" }, { "carwarrior_ny", "WarriorNY_180x180" },
    { "carmoto_skullbike", "Moto_Skullbike" }, { "carsnowmobileblue", "Snowmobile2" }, { "armata", "Tank_Armata" },
    { "cartank_t_72", "Tank_T72" }, { "cartankabrams", "Tank_Abrams" }, { "cartankleopardnew", "Tank_Leopard" },
    { "cartankmammoth", "Tank_Mammoth" }, { "cartankt34", "Tank_T34" }, { "cartankt70", "T70" },
    { "cartankwarrior", "Tank_Warrior" }, { "_cartankt70free", "T70_Free" },
    { "titanic_01", "Titanic_01" }, { "titanic_02", "Titanic_02" }, { "titanic_03", "Titanic_03" }, { "titanic_04", "Titanic_04" },
    { "car_bmwm3", "M3" },
    { "carhummer_zombie", "Car_Hummer_Red" }, { "car_buggi", "baggi" }, { "car_countryman", "Car_Countryman" },
    { "car_ferrary", "Car_Ferrari_Blue" }, { "car_gelendewagen", "Car_Gelendwagen_White" }, { "car_ram_pickup", "Car_Ram-grey" },
    { "car_truk", "car_truck" }, { "car_vaz2104", "VAZ_NEW_FINAL-dark" }, { "carveyrontutor", "Car_Veyron_Blue" },
    { "carmoto_obey", "moto_blue" }, { "carmoto_polise", "moto_police_bike" }, { "carmoto_suzetti", "moto_green" },
    { NULL, NULL } };
static UIView *OEVehGridIfShown(void);
static UIView *OENpcGridIfShown(void);
static void *DevCreatePrimitiveQuad(void) {
    void *m = MethodOn("UnityEngine", "UnityEngine", "GameObject", "CreatePrimitive", 1); if (!m) return NULL;
    int quad = 5; void *a[1] = { &quad }; return Inv(m, NULL, a);
}
static BOOL DevWorldToScreen(void *cam, V3 world, V3 *out) {
    void *m = MethodOn("UnityEngine", "UnityEngine", "Camera", "WorldToScreenPoint", 1); if (!m) return NO;
    void *a[1] = { &world }; void *r = Inv(m, cam, a);
    return r && SafeRead((char *)r + 0x10, out, sizeof(V3));
}
static UIImage *DevCropWindow(CGRect px) {
    UIWindow *w = gWin; if (!w || px.size.width < 4 || px.size.height < 4) return nil;
    CGFloat scale = UIScreen.mainScreen.scale;
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat preferredFormat]; fmt.scale = scale; fmt.opaque = YES;
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithBounds:w.bounds format:fmt];
    UIImage *full = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) { [w drawViewHierarchyInRect:w.bounds afterScreenUpdates:YES]; }];
    if (!full.CGImage) return nil;
    CGRect crop = CGRectMake(px.origin.x * scale, px.origin.y * scale, px.size.width * scale, px.size.height * scale);
    CGImageRef cg = CGImageCreateWithImageInRect(full.CGImage, crop);
    UIImage *out = cg ? [UIImage imageWithCGImage:cg scale:scale orientation:UIImageOrientationUp] : nil;
    if (cg) CGImageRelease(cg); return out;
}
// GPU screenshot route: Blit/GetPixels32/GetNativeTexturePtr are all stripped in this build (confirmed by your diagnostics),
// so this renders the REAL texture with the REAL GPU via a disposable quad instead of asking Unity's script API for bytes.
static void DevTexScreenshotAsync(void *tex, void (^done)(UIImage *)) {
    if (!tex || !IL2Ready() || !gWin) { done(nil); return; }
    void *cam = MainCam(); if (!cam) { done(nil); return; }
    void *quadGO = DevCreatePrimitiveQuad(); if (!quadGO || !SafeObj(quadGO)) { done(nil); return; }
    void *carr = NULL; long long cn = CompsInChildren(GOTransform(quadGO), "UnityEngine", "UnityEngine", "Collider", &carr);
    for (long long i = 0; i < cn && carr; i++) { void *c = ArrAt(carr, i); if (c) ObjDestroyNow(c); }
    void *rarr = NULL; long long rn = CompsInChildren(GOTransform(quadGO), "UnityEngine", "UnityEngine", "MeshRenderer", &rarr);
    void *rend = rn ? ArrAt(rarr, 0) : NULL;
    void *gmat = MethodOn("UnityEngine", "UnityEngine", "Renderer", "get_material", 0), *mat = (rend && gmat) ? Inv(gmat, rend, NULL) : NULL;
    void *smt = MethodOn("UnityEngine", "UnityEngine", "Material", "set_mainTexture", 1);
    if (!mat || !smt) { ObjDestroy(quadGO); done(nil); return; }
    void *shk = MethodOn("UnityEngine", "UnityEngine", "Shader", "Find", 1);   // v23.6: unlit shader so scene lighting/shadow can't hide the picture
    if (shk) {
        void *sa[1] = { gIL2.string_new("Unlit/Texture") }; void *sh = Inv(shk, NULL, sa);
        if (sh) { void *ssh = MethodOn("UnityEngine", "UnityEngine", "Material", "set_shader", 1); void *sha[1] = { sh }, *sexc = NULL; if (ssh) gIL2.runtime_invoke(ssh, mat, sha, &sexc); }
    }
    void *ta[1] = { tex }; Inv(smt, mat, ta);
    void *ct = GetTransform(cam); V3 cp = GetPos(ct); Q4 cq = GetRot(ct);
    V3 fwd = { 2 * (cq.x * cq.z + cq.w * cq.y), 2 * (cq.y * cq.z - cq.w * cq.x), 1 - 2 * (cq.x * cq.x + cq.y * cq.y) };
    V3 center = { cp.x + fwd.x * 3.f, cp.y + fwd.y * 3.f, cp.z + fwd.z * 3.f };
    void *qt = GOTransform(quadGO); SetPos(qt, center);
    SetRot(qt, QMul(QAxis(1, 180.f), cq));   // v23.6: flip 180 deg - a Quad's front face points the same way it's rotated, so copying the camera's own rotation aimed the back face at the camera
    SetScale(qt, (V3){1.2f, 1.2f, 1.2f});
    V3 c1, c2;
    BOOL okc = DevWorldToScreen(cam, (V3){center.x - 0.6f, center.y - 0.6f, center.z}, &c1) &&
               DevWorldToScreen(cam, (V3){center.x + 0.6f, center.y + 0.6f, center.z}, &c2);
    if (!okc) { ObjDestroy(quadGO); done(nil); return; }
    CGFloat sw = UIScreen.mainScreen.bounds.size.width, sh = UIScreen.mainScreen.bounds.size.height;
    CGFloat screenW = ScreenW() ?: sw, screenH = ScreenH() ?: sh;
    CGFloat x0 = MIN(c1.x, c2.x) / screenW * sw, x1 = MAX(c1.x, c2.x) / screenW * sw;
    CGFloat y0 = sh - MAX(c1.y, c2.y) / screenH * sh, y1 = sh - MIN(c1.y, c2.y) / screenH * sh;
    CGRect crop = CGRectMake(MAX(x0, 0), MAX(y0, 0), MIN(x1 - x0, sw), MIN(y1 - y0, sh));
    UIView *vg = OEVehGridIfShown(), *ng = OENpcGridIfShown();
    CGFloat vgA = vg.alpha, ngA = ng.alpha; vg.alpha = 0; ng.alpha = 0;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIImage *im = DevCropWindow(crop); vg.alpha = vgA; ng.alpha = ngA;
        if (SafeObj(quadGO)) ObjDestroy(quadGO);
        done(im);
    });
}
// Tries each Resources path in turn; the first texture that yields a screenshot wins. The block reaches itself through a holder array (not a direct capture),
// which keeps -Warc-retain-cycles quiet, and the holder is emptied at the end so nothing leaks.
static void DevIconChain(NSArray *tries, BOOL sprites, void (^done)(UIImage *)) {
    NSMutableArray *holder = [NSMutableArray arrayWithObject:NSNull.null]; __block int idx = 0;
    void (^step)(void) = ^{
        void (^again)(void) = holder.count ? holder[0] : nil; if (!again) return;
        if (idx >= (int)tries.count) { [holder removeAllObjects]; done(nil); return; }
        NSString *p = tries[idx++]; void *o = DevResLoad(p.UTF8String);
        if (!o || !SafeObj(o)) { again(); return; }
        NSString *cn = ObjClassName(o); void *tex = o;
        if (sprites && [cn isEqualToString:@"Sprite"]) tex = Inv(MethodOn("UnityEngine", "UnityEngine", "Sprite", "get_texture", 0), o, NULL);
        if (!tex || ![ObjClassName(tex) isEqualToString:@"Texture2D"]) { again(); return; }
        DevTexScreenshotAsync(tex, ^(UIImage *im) { if (im) { [holder removeAllObjects]; done(im); } else again(); });
    };
    holder[0] = step; step();
}

// oe_weapon.h  (v25)  - Anti-fire + Weapon Lab engine (weapon stat editor with per-weapon saved edits). 6.5.6 only.
// Field names come from the IPA's global-metadata (BaseWeapon / WeaponEffectWatcher); offsets are found at runtime through FieldList() like the rest of the mod.
// Cost model: while no weapon is edited and the Accessibility tab is closed, WkTick() returns on its first line. Otherwise it only reads the cached held weapon (0.1 s)
// and writes a field only when its value differs. Icons are captured once per sprite and cached on disk.

// ===================== ANTI-FIRE =====================
// WeaponEffectWatcher.fireImmun (bool). Set to 1 = fire effects can't be applied to you, so no burn damage. Original value is restored when switched off.
static __attribute__((unused)) BOOL gAntiFire;
static __attribute__((unused)) void AntiFireTick(void) {
    static void *wo; static unsigned char orig; static BOOL applied; static int off = -1;
    if (!gAntiFire && !applied) return;
    if (gVer != 656 || !IL2Ready()) return;
    void *p = MyPlayer(); if (!p) return;
    void *w = FindWatcher(p); if (!w || !UAlive(w)) return;
    if (w != wo) {
        wo = w; applied = NO; off = -1;
        for (NSArray *f in FieldList(w)) if ([f[1] intValue] == 2 && !strcmp([f[0] UTF8String], "fireImmun")) off = [f[2] intValue];
        if (off >= 0) { unsigned char c = 9; if (SafeRead((char *)w + off, &c, 1) && c <= 1) orig = c; else off = -1; }
    }
    if (off < 0) return;
    unsigned char *pv = (unsigned char *)w + off;
    if (gAntiFire) { if (*pv != 1) *pv = 1; applied = YES; }
    else if (applied) { *pv = orig; applied = NO; }
}

// ===================== WEAPON LAB ENGINE =====================
#define WK_N 7   // 0 clip, 1 reserve, 2 damage, 3 fire rate, 4 mobility, 5 range, 6 spread
static __attribute__((unused)) NSString *const kWkP[WK_N] = { @"clip", @"res", @"dmg", @"rate", @"mob", @"rng", @"spr" };
static __attribute__((unused)) NSString *const kWkTitle[WK_N] = { @"CLIP CAPACITY", @"RESERVE AMMO", @"DAMAGE", @"FIRE RATE", @"MOBILITY", @"RANGE", @"BULLET SPREAD" };
// every weapon icon sprite name found in the IPA (NGUI atlas "AG_" sprites; vehicles / armor / hair removed)
static __attribute__((unused)) const char *const kWkSprites[] = {
    "AG_AA24", "AG_Blaster", "AG_Blaster_up1", "AG_Bow_Explosion", "AG_Bow_Love", "AG_Candy",
    "AG_ChristmaKnife", "AG_Christmaszooka", "AG_CloverBatP", "AG_Combat_PWD", "AG_CompoundBow", "AG_CompoundBowmb",
    "AG_Crossbow", "AG_Crowbar", "AG_FamasP", "AG_FamasUP1", "AG_FamasUP2", "AG_Fist",
    "AG_FistZoombie", "AG_Flaregun", "AG_Freezer", "AG_FrostGrenade", "AG_Grinders", "AG_ICS",
    "AG_JudgeP", "AG_KelTec_up1", "AG_Lightsaber", "AG_MacheteHallowen", "AG_Maxigun_up0", "AG_P90",
    "AG_Petard", "AG_PlasmagunP", "AG_PumkinGun", "AG_Railrevolver", "AG_Railrevolver_up1", "AG_Railrevolver_up2",
    "AG_Remington_870P", "AG_Remington_870_up1P", "AG_Remington_870_up2P", "AG_Revolver_UP1", "AG_RockGuitar", "AG_SML37",
    "AG_Sledge_Hammer", "AG_Snowboll", "AG_Stinger", "AG_ToxicFlame", "AG_UnikaP", "AG_Unika_up1P",
    "AG_Wektor", "AG_Wektor_up1", "AG_Wektor_up2", "AG_ak47", "AG_ak47_up1", "AG_ak47_up2",
    "AG_ak_74_gold", "AG_ak_74_gold_up1", "AG_ak_74_gold_up2", "AG_axe_carbon", "AG_axe_fire", "AG_axe_golden",
    "AG_barrett", "AG_barrett_up1", "AG_barrett_up2", "AG_bat", "AG_bat_up1", "AG_bat_up2",
    "AG_beretta", "AG_beretta_arx_160", "AG_beretta_arx_160_up1", "AG_beretta_dual", "AG_beretta_up1", "AG_beretta_up2",
    "AG_berreta_dual_up1", "AG_bow", "AG_brass_knuckles", "AG_brass_knuckles_up1", "AG_brass_knuckles_up2", "AG_c4",
    "AG_chainsaw", "AG_chainsaw_up1", "AG_desert_eagle", "AG_desert_eagle_dualP", "AG_desert_eagle_goldP", "AG_desert_eagle_gold_dual",
    "AG_desert_eagle_gold_dual_up1", "AG_desert_eagle_gold_up1P", "AG_electroshock", "AG_electroshok_up1", "AG_ferrarri", "AG_flamethrower",
    "AG_glock18", "AG_glock18_dual", "AG_glock18_dual_up1", "AG_glock18_up1", "AG_golf_carbon", "AG_golf_clubP",
    "AG_golf_goldP", "AG_grenade", "AG_hunter", "AG_hunter_up1", "AG_isc190", "AG_isc190_up1",
    "AG_isc190_up2", "AG_katana", "AG_katana_up1", "AG_kel_tec", "AG_kel_tec_dual", "AG_kel_tec_dual_up1",
    "AG_kel_tex_sgk", "AG_kel_tex_sgk_up1", "AG_kel_tex_sgk_up2", "AG_knifeP", "AG_knife_up1P", "AG_lmg_249",
    "AG_m14", "AG_m14_up1", "AG_m14_up2", "AG_m16", "AG_m16_up1", "AG_m202",
    "AG_m202_up2", "AG_m249", "AG_m249_up1", "AG_m249_up2", "AG_m2_tactical", "AG_m3",
    "AG_machete", "AG_mine", "AG_minigun", "AG_minigun_up1", "AG_minigun_up2", "AG_molotov",
    "AG_mp5", "AG_obrezP", "AG_obrez_up1P", "AG_obrez_up2P", "AG_police_baton", "AG_police_baton_up1",
    "AG_railgun", "AG_railgun_up1", "AG_railgun_up2", "AG_revolver", "AG_revolver_dualP", "AG_revolver_dual_up1P",
    "AG_rpg", "AG_rpg_up2", "AG_shotgun", "AG_silence_deagle", "AG_silence_deagle_up1", "AG_smg",
    "AG_smg_dual", "AG_smg_dual_up1", "AG_smg_up1", "AG_smg_up2", "AG_sniper_rifle", "AG_sniper_rifle_up1",
    "AG_sniper_rifle_up2", "AG_spas12", "AG_spas12_up1", "AG_springfield", "AG_svd", "AG_tommyP",
    "AG_tommy_up1P", "AG_tommy_up2P", NULL
};
#define WK_NSPR ((int)(sizeof kWkSprites / sizeof *kWkSprites))

static __attribute__((unused)) NSMutableDictionary *gWkEdits;   // weapon key -> NSMutableDictionary( param -> NSNumber multiplier, "ic" -> sprite name )
static __attribute__((unused)) NSMutableDictionary *gWkOrig;    // weapon key -> NSDictionary( field name -> NSNumber / NSString ) = the game's own values
static __attribute__((unused)) NSMutableDictionary *gWkMaps;    // class pointer -> field map
static __attribute__((unused)) BOOL gWkLoaded, gWkSaveQ;
static __attribute__((unused)) void *gWkCur, *gWkCurK; static __attribute__((unused)) NSString *gWkCurKey;
static __attribute__((unused)) BOOL (^gWkWant)(void);           // UI: is the Accessibility tab on screen right now?
static __attribute__((unused)) void (^gWkOnChange)(void);       // UI: weapon changed / tab opened
static __attribute__((unused)) void (^gWkOnLive)(NSString *);   // UI: live ammo text
static __attribute__((unused)) CFAbsoluteTime gWkLiveAt;
// UI objects (built in oe_weapon_ui.inc)
static __attribute__((unused)) UIView *gWkHero, *gWkTile, *gWkPickBox, *gWkSavedBox; static __attribute__((unused)) CAGradientLayer *gWkHeroGrad;
static __attribute__((unused)) UIImageView *gWkIcon, *gWkRadar; static __attribute__((unused)) UILabel *gWkName, *gWkSub, *gWkPill, *gWkAmmo, *gWkSpriteLab;
static __attribute__((unused)) id gWkRows[WK_N]; static __attribute__((unused)) UITextField *gWkSearch; static __attribute__((unused)) NSMutableArray *gWkPills; static __attribute__((unused)) id gWkPrevB, gWkNextB, gWkPageLab, gWkStockB;
static __attribute__((unused)) NSMutableArray *gWkMatches; static __attribute__((unused)) int gWkPickPage; static __attribute__((unused)) NSString *gWkQuery = @""; static __attribute__((unused)) CGFloat gWkSavedTop;

static __attribute__((unused)) void WkLoad(void) {
    if (gWkLoaded) return; gWkLoaded = YES;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gWkEdits = [NSMutableDictionary dictionary]; gWkOrig = [NSMutableDictionary dictionary]; gWkMaps = [NSMutableDictionary dictionary];
    NSDictionary *e = [d dictionaryForKey:@"oe_wk_edits"];
    for (NSString *k in e) if ([e[k] isKindOfClass:NSDictionary.class]) gWkEdits[k] = [e[k] mutableCopy];
    NSDictionary *o = [d dictionaryForKey:@"oe_wk_orig"];
    for (NSString *k in o) if ([o[k] isKindOfClass:NSDictionary.class]) gWkOrig[k] = o[k];
}
static __attribute__((unused)) void WkSaveSoon(void) {
    if (gWkSaveQ) return; gWkSaveQ = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        gWkSaveQ = NO; NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
        [d setObject:[gWkEdits copy] forKey:@"oe_wk_edits"]; [d setObject:[gWkOrig copy] forKey:@"oe_wk_orig"];
    });
}
static __attribute__((unused)) NSDictionary *WkMap(void *w) {
    void *k = NULL; if (!w || !SafeRead(w, &k, 8) || !k) return nil;
    NSValue *key = [NSValue valueWithPointer:k]; NSDictionary *m = gWkMaps[key]; if (m) return m;
    NSMutableDictionary *d = [NSMutableDictionary dictionary]; NSMutableArray *rng = [NSMutableArray array];
    for (NSArray *f in FieldList(w)) {
        NSString *n = f[0]; if (d[n]) continue;
        d[n] = @[f[1], f[2]];
        int t = [f[1] intValue]; const char *cn = [n UTF8String];
        if ((t == 12 || t == 8) && RangeFieldName(cn) && !strcasestr(cn, "last") && !strcasestr(cn, "cur") && !strcasestr(cn, "time")) [rng addObject:n];
    }
    d[@"__rng"] = rng; gWkMaps[key] = d; return d;
}
static __attribute__((unused)) NSArray *WkParamNames(NSDictionary *m, int p) {
    static NSArray *tbl[WK_N];
    if (!tbl[0]) {
        tbl[0] = @[@"maxChargerAmmo"]; tbl[1] = @[@"maxAmmo"]; tbl[2] = @[@"_strength", @"minStrenght"]; tbl[3] = @[@"timeBetweenShots"];
        tbl[4] = @[@"mobility"]; tbl[5] = @[]; tbl[6] = @[@"minSpreadWeapon", @"maxSpreadWeapon", @"spreadGrowth", @"_spreadWeapon"];
    }
    NSArray *base = p == 5 ? m[@"__rng"] : tbl[p]; NSMutableArray *r = [NSMutableArray array];
    for (NSString *n in base) if ([m[n] isKindOfClass:NSArray.class]) [r addObject:n];
    return r;
}
static __attribute__((unused)) BOOL WkOff(NSDictionary *m, NSString *n, int *t, int *o) {
    NSArray *e = m[n]; if (![e isKindOfClass:NSArray.class]) return NO; *t = [e[0] intValue]; *o = [e[1] intValue]; return YES;
}
static __attribute__((unused)) BOOL WkReadNum(void *w, NSDictionary *m, NSString *n, double *out) {
    int t, o; if (!WkOff(m, n, &t, &o)) return NO;
    if (t == 12) { float v; if (!SafeRead((char *)w + o, &v, 4) || v != v || fabsf(v) > 1e12f) return NO; *out = v; return YES; }
    if (t == 8) { int v; if (!SafeRead((char *)w + o, &v, 4)) return NO; *out = v; return YES; }
    return NO;
}
static __attribute__((unused)) void WkWriteNum(void *w, NSDictionary *m, NSString *n, double v) {
    int t, o; if (!WkOff(m, n, &t, &o)) return;
    if (t == 12) { float nv = (float)v, cur; if (SafeRead((char *)w + o, &cur, 4) && cur != nv) *(float *)((char *)w + o) = nv; }
    else if (t == 8) { int nv = (int)llround(v), cur; if (SafeRead((char *)w + o, &cur, 4) && cur != nv) *(int *)((char *)w + o) = nv; }
}
static __attribute__((unused)) NSString *WkReadStr(void *w, NSDictionary *m, NSString *n) {
    int t, o; if (!WkOff(m, n, &t, &o) || t != 14) return nil;
    void *s = NULL; if (!SafeRead((char *)w + o, &s, 8) || !s) return nil;
    return ReadMStr(s);
}
static __attribute__((unused)) void WkWriteStr(void *w, NSDictionary *m, NSString *n, NSString *v) {
    int t, o; if (!v.length || !WkOff(m, n, &t, &o) || t != 14) return;
    NSString *cur = WkReadStr(w, m, n); if ([cur isEqualToString:v]) return;
    void *ns = gIL2.string_new(v.UTF8String); if (ns) *(void **)((char *)w + o) = ns;
}
static __attribute__((unused)) NSString *WkKeyOf(void *w) {
    NSString *n = NameOf(GOOf(w));
    if (!n.length || [n isEqualToString:@"?"]) n = ObjClassName(w);
    n = [n stringByReplacingOccurrencesOfString:@"(Clone)" withString:@""];
    return [n stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
}
// the game's own values for this weapon, captured the first time it is ever seen (and saved, so they survive restarts)
static __attribute__((unused)) NSDictionary *WkOrigFor(void *w, NSString *key) {
    NSDictionary *o = gWkOrig[key]; if (o) return o;
    NSDictionary *m = WkMap(w); if (!m) return nil;
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    for (int p = 0; p < WK_N; p++) for (NSString *n in WkParamNames(m, p)) { double v; if (WkReadNum(w, m, n, &v)) d[n] = @(v); }
    for (NSString *n in @[@"nameSpritePreview", @"nameSpriteShootBtn", @"defaultName"]) { NSString *s = WkReadStr(w, m, n); if ([s hasSuffix:@"_og"]) s = [s substringToIndex:s.length - 3]; if (s.length) d[n] = s; }
    gWkOrig[key] = d; WkSaveSoon(); return d;
}
// fill: bit0 = refill the clip to the new capacity, bit1 = refill the reserve. all = also write the stock value of every parameter that has no edit (used by reset).
static __attribute__((unused)) void WkApply(void *w, NSString *key, int fill, BOOL all) {
    NSDictionary *m = WkMap(w), *o = WkOrigFor(w, key); if (!m || !o) return;
    NSDictionary *ed = gWkEdits[key];
    for (int p = 0; p < WK_N; p++) {
        NSNumber *mn = ed[kWkP[p]]; if (!mn && !all) continue;
        double mult = mn ? mn.doubleValue : 1.0, newMax = -1;
        for (NSString *n in WkParamNames(m, p)) {
            NSNumber *ov = o[n]; if (![ov isKindOfClass:NSNumber.class]) continue;
            double v = ov.doubleValue;
            if ((p < 2 || p == 3) && v <= 0) continue;   // melee: no ammo / no repeat time
            v = (p == 3) ? v / MAX(mult, 0.01) : v * mult;
            if (p < 2) v = MAX(1.0, round(v)); else if (p == 3) v = MAX(v, 0.004);
            WkWriteNum(w, m, n, v); if (p < 2) newMax = v;
        }
        if (p < 2 && newMax > 0) {
            NSString *cn = p == 0 ? @"_chargerAmmo" : @"_ammo"; double cv;
            if (WkReadNum(w, m, cn, &cv)) { if (fill & (1 << p)) WkWriteNum(w, m, cn, newMax); else if (cv > newMax) WkWriteNum(w, m, cn, newMax); }
        }
    }
    NSString *ic = ed[@"ic"];
    if (ic.length) { WkWriteStr(w, m, @"nameSpritePreview", ic); WkWriteStr(w, m, @"nameSpriteShootBtn", ic); }
    else if (all) { WkWriteStr(w, m, @"nameSpritePreview", o[@"nameSpritePreview"]); WkWriteStr(w, m, @"nameSpriteShootBtn", o[@"nameSpriteShootBtn"]); }
}
static __attribute__((unused)) void WkTick(void) {   // 0.1 s, from Enforce
    if (gVer != 656 || !IL2Ready()) return;
    static BOOL wasUI;
    WkLoad();
    BOOL ui = gWkWant && gWkWant(), any = gWkEdits.count > 0;
    if (!any && !ui) { gWkCur = NULL; gWkCurKey = nil; wasUI = NO; return; }
    if (!MyPlayer()) { if (gWkCur) { gWkCur = NULL; gWkCurKey = nil; if (ui && gWkOnChange) gWkOnChange(); } wasUI = ui; return; }
    void *w = HeldWeaponCached(), *k = NULL; if (w) SafeRead(w, &k, 8);
    if (w != gWkCur || k != gWkCurK) {
        gWkCur = w; gWkCurK = k; gWkCurKey = w ? WkKeyOf(w) : nil;
        if (w && gWkCurKey.length) { WkOrigFor(w, gWkCurKey); if (gWkEdits[gWkCurKey]) WkApply(w, gWkCurKey, 3, NO); }
        if (ui && gWkOnChange) gWkOnChange();
    } else if (w && gWkCurKey && gWkEdits[gWkCurKey]) WkApply(w, gWkCurKey, 0, NO);
    if (ui && !wasUI && gWkOnChange) gWkOnChange();
    wasUI = ui;
    if (ui && w && gWkOnLive) {
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        if (now - gWkLiveAt > 0.25) {
            gWkLiveAt = now; NSDictionary *m = WkMap(w); double a = 0, b = 0, c = 0, d = 0;
            BOOL ha = WkReadNum(w, m, @"_chargerAmmo", &a), hb = WkReadNum(w, m, @"maxChargerAmmo", &b), hc = WkReadNum(w, m, @"_ammo", &c), hd = WkReadNum(w, m, @"maxAmmo", &d);
            gWkOnLive((ha && hb && b > 0) ? [NSString stringWithFormat:@"AMMO  %.0f / %.0f clip   \u2022   %.0f / %.0f reserve", a, b, hc ? c : 0, hd ? d : 0] : @"MELEE / NO AMMO");
        }
    }
}
static __attribute__((unused)) NSMutableDictionary *WkEd(BOOL create) {
    if (!gWkCurKey.length) return nil;
    NSMutableDictionary *d = gWkEdits[gWkCurKey];
    if (!d && create) { d = [NSMutableDictionary dictionary]; gWkEdits[gWkCurKey] = d; }
    return d;
}
static __attribute__((unused)) void WkAfterEdit(int fill) {
    NSMutableDictionary *d = WkEd(NO); if (d && !d.count) [gWkEdits removeObjectForKey:gWkCurKey];
    if (gWkCur && gWkCurKey && UAlive(gWkCur)) WkApply(gWkCur, gWkCurKey, fill, YES);
    WkSaveSoon();
}
static __attribute__((unused)) void WkSetMult(int p, double mult) {
    NSMutableDictionary *d = WkEd(YES); if (!d) return;
    if (fabs(mult - 1.0) < 0.0005) [d removeObjectForKey:kWkP[p]]; else d[kWkP[p]] = @(mult);
    WkAfterEdit(p < 2 ? (1 << p) : 0);
}
static __attribute__((unused)) void WkSetSprite(NSString *name) {
    NSMutableDictionary *d = WkEd(YES); if (!d) return;
    if (name.length) d[@"ic"] = name; else [d removeObjectForKey:@"ic"];
    WkAfterEdit(0);
}
// ===================== OG (4.4.1) WEAPONS =====================
// The patched IPA holds Resources "oeog/{m,t}/<name>" (OG mesh / texture, object renamed <name>__og), "oeorig/{m,t}/<name>" (current ones)
// and "AtlasGame|AtlasShopGuns/<sprite>_og" (OG AG / ASG). Everything is decided by name, so nothing has to be remembered per object.
static BOOL gOgAll, gOgNoHud, gOgTouched, gOgReady;
static NSMutableSet *gOgKeys, *gOgAsg, *gOgMiss;
static void OgLoad(void) {
    if (gOgReady) return; gOgReady = YES;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gOgAll = [d boolForKey:@"oe_og_all"]; gOgNoHud = [d boolForKey:@"oe_og_nohud"];
    gOgKeys = [NSMutableSet setWithArray:[d arrayForKey:@"oe_og_keys"] ?: @[]];
    gOgAsg = [NSMutableSet setWithArray:[d arrayForKey:@"oe_og_asg"] ?: @[]];
    gOgMiss = [NSMutableSet set];
}
static void OgSave(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setBool:gOgAll forKey:@"oe_og_all"]; [d setBool:gOgNoHud forKey:@"oe_og_nohud"];
    [d setObject:gOgKeys.allObjects forKey:@"oe_og_keys"]; [d setObject:gOgAsg.allObjects forKey:@"oe_og_asg"];
}
static BOOL OgWanted(NSString *key) { OgLoad(); return gOgAll || (key.length && [gOgKeys containsObject:key]); }
static NSString *OgStrip(NSString *s, NSString *suf) { return [s hasSuffix:suf] ? [s substringToIndex:s.length - suf.length] : s; }
static void *OgRes(NSString *path) {
    if ([gOgMiss containsObject:path]) return NULL;
    void *o = DevResLoad(path.UTF8String); if (!o) [gOgMiss addObject:path];
    return o;
}
// swap one mesh / texture property (get / set) of `obj` to the wanted version
static void OgSwap(void *obj, void *getM, void *setM, NSString *dir, BOOL og) {
    void *cur = Inv(getM, obj, NULL); if (!cur || !setM) return;
    NSString *n = NameOf(cur), *base = OgStrip(n, @"__og"); BOOL isOg = base.length != n.length;
    if (isOg == og || [n isEqualToString:@"?"]) return;
    void *o = OgRes([NSString stringWithFormat:@"%@/%@/%@", og ? @"oeog" : @"oeorig", dir, base.lowercaseString]);
    if (!o) return;
    void *a[1] = { o }; Inv(setM, obj, a);
}
static void OgRenderers(void *w, BOOL og) {
    for (int skin = 0; skin < 2; skin++) {
        const char *cn = skin ? "SkinnedMeshRenderer" : "MeshFilter"; void *arr = NULL;
        long long n = CompsInChildren(w, "UnityEngine", "UnityEngine", cn, &arr);
        for (long long i = 0; i < n && i < 64; i++) {
            void *c = NULL; if (!SafeRead((char *)arr + 0x20 + i * 8, &c, 8) || !c) continue;
            OgSwap(c, MethodOn("UnityEngine", "UnityEngine", cn, "get_sharedMesh", 0), MethodOn("UnityEngine", "UnityEngine", cn, "set_sharedMesh", 1), @"m", og);
        }
    }
    void *arr = NULL; long long n = CompsInChildren(w, "UnityEngine", "UnityEngine", "Renderer", &arr);
    for (long long i = 0; i < n && i < 64; i++) {
        void *r = NULL; if (!SafeRead((char *)arr + 0x20 + i * 8, &r, 8) || !r) continue;
        void *sm = Inv(MethodOn("UnityEngine", "UnityEngine", "Renderer", "get_sharedMaterial", 0), r, NULL); if (!sm) continue;
        void *gt = MethodOn("UnityEngine", "UnityEngine", "Material", "get_mainTexture", 0);
        void *tx = Inv(gt, sm, NULL); if (!tx) continue;
        NSString *tn = NameOf(tx); if (![tn hasPrefix:@"WT_"] || [tn hasSuffix:@"__og"] == og) continue;
        void *m = Inv(MethodOn("UnityEngine", "UnityEngine", "Renderer", "get_material", 0), r, NULL);   // own copy: only your gun changes
        OgSwap(m ?: sm, gt, MethodOn("UnityEngine", "UnityEngine", "Material", "set_mainTexture", 1), @"t", og);
    }
}
static void OgSprites(void *w, BOOL og) {
    NSDictionary *m = WkMap(w); if (!m) return;
    for (NSString *f in @[@"nameSpritePreview", @"nameSpriteShootBtn"]) {
        NSString *cur = WkReadStr(w, m, f); if (!cur.length) continue;
        NSString *base = OgStrip(cur, @"_og"), *want = base;
        if (og && !gOgNoHud && OgRes([@"AtlasGame/" stringByAppendingString:[base stringByAppendingString:@"_og"]])) want = [base stringByAppendingString:@"_og"];
        if ([base.uppercaseString hasPrefix:@"AG_"]) {
            NSString *asg = [@"ASG_" stringByAppendingString:[base substringFromIndex:3]].lowercaseString;
            if (og != [gOgAsg containsObject:asg]) { if (og) [gOgAsg addObject:asg]; else [gOgAsg removeObject:asg]; OgSave(); }
        }
        if (![cur isEqualToString:want]) WkWriteStr(w, m, f, want);
    }
}
// shop / list pictures (ASG) that are already on screen as NGUI UITexture
static void OgShopIcons(void) {
    static CFAbsoluteTime last; CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - last < 0.5) return; last = now;
    const char *img = "Assembly-CSharp";
    void *ty = TypeObj(img, "", "UITexture");
    if (!ty) { img = "Assembly-CSharp-firstpass"; ty = TypeObj(img, "", "UITexture"); }
    void *find = MethodOn("UnityEngine", "UnityEngine", "Object", "FindObjectsOfType", 1); if (!ty || !find) return;
    void *args[1] = { ty }; void *arr = Inv(find, NULL, args); long long n = 0;
    if (!arr || !SafeRead((char *)arr + 0x18, &n, 8) || n <= 0 || n > 2000) return;
    void *gt = MethodOn(img, "", "UITexture", "get_mainTexture", 0), *st = MethodOn(img, "", "UITexture", "set_mainTexture", 1);
    for (long long i = 0; i < n; i++) {
        void *u = NULL; if (!SafeRead((char *)arr + 0x20 + i * 8, &u, 8) || !u) continue;
        void *tx = Inv(gt, u, NULL); if (!tx) continue;
        NSString *tn = NameOf(tx); if (![tn.uppercaseString hasPrefix:@"ASG_"]) continue;
        NSString *base = OgStrip(tn, @"_og"); BOOL isOg = base.length != tn.length;
        BOOL want = !gOgNoHud && (gOgAll || [gOgAsg containsObject:base.lowercaseString]);
        if (want == isOg) continue;
        void *o = OgRes([NSString stringWithFormat:@"AtlasShopGuns/%@%@", base, want ? @"_og" : @""]);
        if (o && st) { void *a[1] = { o }; Inv(st, u, a); }
    }
}
static void OgTick(void) {   // 0.1 s, from Enforce
    if (gVer != 656 || !IL2Ready()) return;
    OgLoad();
    if (gOgAll || gOgKeys.count) gOgTouched = YES;
    if (!gOgTouched) return;
    OgShopIcons();
    if (!MyPlayer()) return;
    void *w = HeldWeaponCached(); if (!w || !UAlive(w)) return;
    BOOL og = OgWanted(WkKeyOf(w));
    OgRenderers(w, og); OgSprites(w, og);
}
// the OG AG picture shipped in the patched IPA (<app>/OGWeapons/<weapon id>.png)
static UIImage *OgPicture(const char *wid) {
    NSString *p = [NSString stringWithFormat:@"%@/OGWeapons/%s.png", NSBundle.mainBundle.bundlePath, wid];
    return [UIImage imageWithContentsOfFile:p];
}
static NSString *OgSetThis(NSString *key) {
    OgLoad(); if (!key.length) return @"Hold a weapon in a match first";
    [gOgKeys addObject:key]; OgSave(); gOgTouched = YES;
    return [NSString stringWithFormat:@"%@ is now the OG 4.4.1 version", key];
}
static NSString *OgSetAll(void) { OgLoad(); gOgAll = YES; gOgTouched = YES; OgSave(); return @"ALL weapons are now OG"; }
static NSString *OgResetAll(void) { OgLoad(); gOgAll = NO; [gOgKeys removeAllObjects]; [gOgAsg removeAllObjects]; OgSave(); return @"All weapons back to normal"; }

static __attribute__((unused)) NSString *WkResetCurrent(void) {
    if (!gWkCurKey.length) return @"Equip a weapon first";
    [gWkEdits removeObjectForKey:gWkCurKey];
    if (gWkCur && UAlive(gWkCur)) WkApply(gWkCur, gWkCurKey, 0, YES);
    WkSaveSoon(); return [NSString stringWithFormat:@"%@ back to the game's own values", gWkCurKey];
}
static __attribute__((unused)) NSString *WkResetKey(NSString *key) {
    [gWkEdits removeObjectForKey:key];
    if ([key isEqualToString:gWkCurKey] && gWkCur && UAlive(gWkCur)) WkApply(gWkCur, key, 0, YES);
    WkSaveSoon(); return [NSString stringWithFormat:@"%@ reset", key];
}
static __attribute__((unused)) NSString *WkResetAll(void) {
    NSUInteger n = gWkEdits.count; NSString *cur = gWkCurKey;
    [gWkEdits removeAllObjects];
    if (cur && gWkCur && UAlive(gWkCur)) WkApply(gWkCur, cur, 0, YES);
    WkSaveSoon(); return [NSString stringWithFormat:@"Reset %lu edited weapon(s)", (unsigned long)n];
}
// values for the UI: orig / current / has, for every parameter (fire rate in shots per second)
static __attribute__((unused)) NSDictionary *WkSnapshot(void) {
    if (!gWkCur || !gWkCurKey.length || !UAlive(gWkCur)) return nil;
    NSDictionary *m = WkMap(gWkCur), *o = gWkOrig[gWkCurKey]; if (!m || !o) return nil;
    NSMutableArray *ov = [NSMutableArray array], *cv = [NSMutableArray array], *hv = [NSMutableArray array];
    for (int p = 0; p < WK_N; p++) {
        NSString *n = WkParamNames(m, p).firstObject; double a = 0, b = 0;
        BOOL has = n && [o[n] isKindOfClass:NSNumber.class] && WkReadNum(gWkCur, m, n, &b);
        if (has && (p < 2 || p == 3) && [o[n] doubleValue] <= 0) has = NO;
        if (has) a = [o[n] doubleValue];
        if (has && p == 3) { a = a > 0 ? 1.0 / a : 0; b = b > 0 ? 1.0 / b : 0; }
        [ov addObject:@(a)]; [cv addObject:@(b)]; [hv addObject:@(has)];
    }
    return @{ @"o": ov, @"c": cv, @"h": hv, @"sp": WkReadStr(gWkCur, m, @"nameSpritePreview") ?: @"", @"sp0": o[@"nameSpritePreview"] ?: @"",
              @"dn": o[@"defaultName"] ?: @"", @"cls": ObjClassName(gWkCur) };
}
static __attribute__((unused)) NSString *WkDiag(void) {
    if (!gWkCur || !UAlive(gWkCur)) return @"Weapon diagnostics: hold a weapon in a match first";
    NSMutableString *s = [NSMutableString stringWithFormat:@"%@ [%@] fields: ", gWkCurKey, ObjClassName(gWkCur)];
    NSDictionary *m = WkMap(gWkCur);
    for (NSArray *f in FieldList(gWkCur)) {
        int t = [f[1] intValue]; NSString *n = f[0];
        if (t == 12 || t == 8) { double v; if (WkReadNum(gWkCur, m, n, &v)) [s appendFormat:@"%@=%.4g, ", n, v]; }
        else if (t == 14) { NSString *v = WkReadStr(gWkCur, m, n); if (v.length < 40) [s appendFormat:@"%@='%@', ", n, v ?: @""]; }
    }
    [s appendFormat:@"| range fields: %@", [m[@"__rng"] componentsJoinedByString:@","]];
    return s;
}
// ---- icons: captured once per sprite name with the existing GPU-quad screenshot, cached in memory + Library/Caches/oe_wicons ----
static __attribute__((unused)) NSMutableDictionary *gWkIcons; static __attribute__((unused)) BOOL gWkIconBusy;
static __attribute__((unused)) NSString *WkIconPath(NSString *sprite) {
    NSString *d = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"oe_wicons"];
    [NSFileManager.defaultManager createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
    return [d stringByAppendingPathComponent:[sprite stringByAppendingString:@".png"]];
}
static __attribute__((unused)) UIImage *WkIconGet(NSString *sprite) {
    if (!sprite.length) return nil; if (!gWkIcons) gWkIcons = [NSMutableDictionary dictionary];
    id c = gWkIcons[sprite]; if ([c isKindOfClass:UIImage.class]) return c; if (c) return nil;   // NSNull = tried this session, no picture
    UIImage *im = [UIImage imageWithContentsOfFile:WkIconPath(sprite)];
    if (im) gWkIcons[sprite] = im; return im;
}
static __attribute__((unused)) void WkIconFetch(NSString *sprite, void (^hide)(BOOL), void (^done)(UIImage *)) {
    if (!sprite.length || gWkIconBusy || gVer != 656 || !IL2Ready()) return;
    if (!gWkIcons) gWkIcons = [NSMutableDictionary dictionary];
    if (gWkIcons[sprite]) return;
    NSString *lo = sprite.lowercaseString, *b = [@"atlasgame/" stringByAppendingString:lo];
    NSMutableArray *t = [NSMutableArray arrayWithObjects:b, [b stringByAppendingString:@"_up0"], nil];
    if ([lo hasSuffix:@"p"] && lo.length > 4) { NSString *b2 = [b substringToIndex:b.length - 1]; [t addObject:b2]; [t addObject:[b2 stringByAppendingString:@"_up0"]]; }
    gWkIconBusy = YES; if (hide) hide(YES);
    DevIconChain(t, YES, ^(UIImage *im) {
        if (hide) hide(NO); gWkIconBusy = NO;
        if (im) { gWkIcons[sprite] = im; [UIImagePNGRepresentation(im) writeToFile:WkIconPath(sprite) atomically:YES]; }
        else gWkIcons[sprite] = NSNull.null;
        if (done) done(im);
    });
}
static void DevVehIconAsync(NSString *vpath, void (^done)(UIImage *)) {
    NSString *name = vpath.lastPathComponent; NSMutableArray *tries = [NSMutableArray array];
    static const char *pre[] = { "ASG_", "AG_", "SB_", NULL };
    for (int i = 0; kVehIcon[i][0]; i++) if (!strcmp(kVehIcon[i][0], name.UTF8String))
        for (int p = 0; pre[p]; p++) [tries addObject:[NSString stringWithFormat:@"atlasgame/%s%s", pre[p], kVehIcon[i][1]]];
    for (int p = 0; pre[p]; p++) [tries addObject:[NSString stringWithFormat:@"atlasgame/%s%@", pre[p], name]];
    [tries addObject:[@"atlasgame/shop_car_" stringByAppendingString:name.lowercaseString]];
    DevIconChain(tries, YES, done);
}
static void DevNpcIconAsync(NSString *path, void (^done)(UIImage *)) {
    NSString *clean = [[path.lastPathComponent stringByReplacingOccurrencesOfString:@" " withString:@""] lowercaseString];
    NSArray *tries = @[[@"atlasgame/ag_" stringByAppendingString:clean], [@"atlasgame/ag_npc_" stringByAppendingString:clean],
                       [@"atlasgame/ag_portrait_" stringByAppendingString:clean], [@"portraits/" stringByAppendingString:clean]];
    DevIconChain(tries, NO, done);
}
__attribute__((unused)) static UIImage *DevVehIcon(NSString *vpath) {
    NSString *name = vpath.lastPathComponent; NSMutableArray *tries = [NSMutableArray array];
    for (int i = 0; kVehIcon[i][0]; i++) if (!strcmp(kVehIcon[i][0], name.UTF8String)) [tries addObject:[@"atlasgame/ag_" stringByAppendingString:@(kVehIcon[i][1])]];
    [tries addObject:[@"atlasgame/ag_" stringByAppendingString:name]];
    for (NSString *p in tries) {
        void *o = DevResLoad(p.UTF8String); if (!o || !SafeObj(o)) continue;
        UIImage *im = DevTexImage(o); if (im) return im;
    }
    return nil;
}
// What the picture pipeline sees: asset class of an ag_ image and whether each Unity call it needs was found.
static NSString *DevIconDiag(void) {
    if (gVer != 656 || !IL2XReady()) return @"Icon diagnostics: 6.5.6 + reflection needed";
    NSMutableString *s = [NSMutableString string];
    const char *tests[] = { "atlasgame/ag_car_hearse", "atlasgame/ag_tank", "atlasgame/ag_titanic_01", NULL };
    for (int i = 0; tests[i]; i++) {
        void *o = DevResLoad(tests[i]);
        if (!o || !SafeObj(o)) { [s appendFormat:@"%s: not found | ", tests[i]]; continue; }
        gTexWhy = @""; UIImage *im = DevTexImage(o);
        [s appendFormat:@"%s: %@ -> %@ | ", tests[i], im ? [NSString stringWithFormat:@"PICTURE OK %.0fx%.0f", im.size.width, im.size.height] : @"NO PICTURE", gTexWhy];
    }
    return s;
}
// What the garage-car claim sees: PrivateCarManager fields and the nearest spawned car.
static NSString *gEnterMsg = @"no enter attempt yet";
static NSString *DevSig(void *m);
static NSString *DevOwnDiag(void) {
    if (gVer != 656 || !IL2Ready()) return @"6.5.6 only";
    NSMutableString *s = [NSMutableString string]; static void *pm, *pmk; static CFAbsoluteTime at; at = 0;
    void *mgr = DevFindLive("PrivateCarManager", &pm, &pmk, &at);
    [s appendFormat:@"PrivateCarManager: %s | spawned cars remembered: %lu | gGetInCarAddr: %s | last enter: %@", mgr ? "FOUND" : "not found", (unsigned long)gOwnCars.count, gGetInCarAddr ? "set" : "MISSING", gEnterMsg];
    void *p = MyPlayer(); void *nc = NULL, *wc = NULL;
    if (p) { SafeRead((char *)p + OFF_NEARCAR, &nc, 8); SafeRead((char *)p + OFF_WANTCAR, &wc, 8); }
    [s appendFormat:@" | player.nearestCar=%@ carIWantGet=%@", nc ? ObjClassName(nc) : @"null", wc ? ObjClassName(wc) : @"null"];
    void *car = NULL;
    if (gOwnCars.count) car = [gOwnCars.lastObject[0] pointerValue];
    if (!car) car = FindNearestCar();
    if (car && UAlive(car)) {
        [s appendFormat:@" | CAR %@ bool fields: ", ObjClassName(car)];
        for (NSArray *f in FieldList(car)) if ([f[1] intValue] == 2) { unsigned char v = 9; SafeRead((char *)car + [f[2] intValue], &v, 1); [s appendFormat:@"%@=%d, ", f[0], v]; }
        [s appendString:@" | CAR entry-style methods: "];
        for (void *k = gIL2.object_get_class(car); k; k = gIL2.class_get_parent(k)) {
            void *it = NULL, *m;
            while ((m = gIL2.class_get_methods(k, &it))) { const char *mn = gIL2.method_get_name(m);
                if (mn && (strcasestr(mn, "getin") || strcasestr(mn, "enter") || strcasestr(mn, "driver") || strcasestr(mn, "owner") || strcasestr(mn, "lock") || strcasestr(mn, "sit")))
                    [s appendFormat:@"%s%@, ", mn, DevSig(m)]; }
        }
    } else [s appendString:@" | no spawned car nearby to inspect - spawn one first, stand next to it, then run this again"];
    return s;
}
static void DevVehClaim(void *car, void *go) {   // best effort: point PrivateCarManager._tempCar at the new car when the field type fits
    static void *pm, *pmk; static CFAbsoluteTime at; at = 0;
    void *mgr = DevFindLive("PrivateCarManager", &pm, &pmk, &at); if (!mgr) return;
    for (void *k = gIL2.object_get_class(mgr); k; k = gIL2.class_get_parent(k)) {
        void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            const char *fn = gIL2.field_get_name(fi); if (!fn || strcmp(fn, "_tempCar")) continue;
            void *ty = gIL2.field_get_type(fi); if (!ty || gIL2.type_get_type(ty) != 18) continue;
            void *tk = DevClassFromType(ty); const char *tn = tk ? gIL2.class_get_name(tk) : NULL; if (!tn) continue;
            size_t off = gIL2.field_get_offset(fi);
            if (!strcmp(tn, "GameObject")) *(void **)((char *)mgr + off) = go;
            else if (KindOf(car, tn)) *(void **)((char *)mgr + off) = car;
            return;
        }
    }
}
static BOOL InCarNow(void) { void *p = MyPlayer(), *cur = NULL; return p && L.carJumpBase > 0 && SafeRead((char *)p + L.carJumpBase, &cur, 8) && cur; }
static void *DevHumanoidComp(void *p) {
    void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "Humanoid", &arr);
    if (n) return ArrAt(arr, 0);
    void *marr = NULL; long long mn = CompsInChildren(GetTransform(p), "UnityEngine", "UnityEngine", "MonoBehaviour", &marr);
    for (long long i = 0; i < mn && marr; i++) { void *c = ArrAt(marr, i); if (c && UAlive(c) && ![ObjClassName(c) compare:@"Humanoid"]) return c; }
    return NULL;
}
static void DevForceEnter(void *car) {
    void *pl = MyPlayer(); if (!pl || !car || gVer != 656 || !IL2Ready()) return;
    StealPrepCar(car);
    *(void **)((char *)pl + OFF_NEARCAR) = car; *(void **)((char *)pl + OFF_WANTCAR) = car;
    if (gGetInCarAddr) ((void (*)(void *, void *))G(gGetInCarAddr))(pl, NULL);   // layer a: the game's own GetInCar()
    void *carc = car;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        void *p2 = MyPlayer(); if (!p2 || !UAlive(carc)) return;
        if (InCarNow()) { StealPrepDriver(carc, p2); gEnterMsg = @"GetInCar worked - driver fields forced"; return; }
        void *hum = DevHumanoidComp(p2);
        if (hum) for (void *k = gIL2.object_get_class(carc); k; k = gIL2.class_get_parent(k)) {
            void *it = NULL, *m;
            while ((m = gIL2.class_get_methods(k, &it))) {
                const char *mn = gIL2.method_get_name(m); if (!mn || strcasecmp(mn, "GetIn") || gIL2.method_get_param_count(m) != 2) continue;
                void *pt0 = gX.method_get_param(m, 0); if (!pt0 || gIL2.type_get_type(pt0) != 18) continue;
                void *pk = DevClassFromType(pt0); const char *pn = pk ? gIL2.class_get_name(pk) : NULL;
                if (!pn || strcmp(pn, "Humanoid")) continue;
                int seat = 0;   // v23.6: driver seat first - entering as seat 1 (passenger) can't steer
                void *a[2] = { hum, &seat }, *exc = NULL; gIL2.runtime_invoke(m, carc, a, &exc);
                if (InCarNow()) {
                    StealPrepDriver(carc, p2);
                    gEnterMsg = @"GetIn(Humanoid, seat 0) worked - driver fields forced";
                    return;
                }
            }
        }
        NSMutableString *tried = [NSMutableString string];
        for (void *k = gIL2.object_get_class(carc); k; k = gIL2.class_get_parent(k)) {
            void *it = NULL, *m;
            while ((m = gIL2.class_get_methods(k, &it))) {
                const char *mn = gIL2.method_get_name(m); if (!mn) continue;
                if (!strcasestr(mn, "getin") || strcasestr(mn, "instance") || strcasestr(mn, "instantiate")) continue;
                if (strcasestr(mn, "exit") || strcasestr(mn, "getout")) continue;
                unsigned pc = gIL2.method_get_param_count(m); void *exc = NULL;
                if (pc == 0) gIL2.runtime_invoke(m, carc, NULL, &exc);
                else continue;
                [tried appendFormat:@"%s/%u%s, ", mn, pc, exc ? "(threw)" : ""];
                if (InCarNow()) { gEnterMsg = [NSString stringWithFormat:@"car method %s put you in the car", mn]; return; }
            }
        }
        gEnterMsg = hum ? [NSString stringWithFormat:@"GetIn(Humanoid,seat) ran but didn't work. Other tries: %@", tried]
                        : @"no Humanoid component found on your player - send the Log from 'Icon + garage diagnostics'";
    });
}
static NSString *DevVehSpawnEntry(NSArray *e, BOOL getIn) {
    if (gVer != 656 || !IL2Ready()) return @"Vehicles need the 6.5.6 build";
    void *p = MyPlayer(), *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    if (e[2] == NSNull.null) return [NSString stringWithFormat:@"%@ is not in the game's loadable files (it is probably download-only)", e[0]];
    const char *path = [e[2] UTF8String]; BOOL hasPV = [e[1] boolValue];
    void *prefab = DevResLoad(path); if (!prefab || !SafeObj(prefab)) return [NSString stringWithFormat:@"'%s' could not be loaded", path];
    V3 pp = GetPos(pt); Q4 rot = GetRot(pt);
    V3 f = { 2 * (rot.x * rot.z + rot.w * rot.y), 0, 1 - 2 * (rot.x * rot.x + rot.y * rot.y) };
    float fl = sqrtf(f.x * f.x + f.z * f.z); if (fl < 0.001f) { f.x = 0; f.z = 1; fl = 1; }
    f.x /= fl; f.z /= fl;
    V3 pos = { pp.x + f.x * 7.f, pp.y + 1.5f, pp.z + f.z * 7.f };
    void *go = NULL; BOOL net = NO; NSString *why = @"";
    if (hasPV) {
        void *pun = DevPunInstantiate();
        if (pun) {
            int grp = 0; void *args[4] = { gIL2.string_new(path), &pos, &rot, &grp }, *exc = NULL;
            void *r = gIL2.runtime_invoke(pun, NULL, args, &exc);
            if (!exc && r && SafeObj(r)) { go = r; net = YES; } else why = @"Photon refused it";
        } else why = [@"PUN Instantiate not found: " stringByAppendingString:gDevPunWhy];
    } else why = @"no PhotonView";
    if (!go) {
        ICALL(inst, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (!inst) return @"Instantiate icall missing";
        go = ((void *(*)(void *, V3 *, Q4 *))inst)(prefab, &pos, &rot);
        if (!go || !SafeObj(go)) return [NSString stringWithFormat:@"Spawn of '%s' failed (%@)", path, why];
    }
    void *goc = go; BOOL gi = getIn;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{   // after the car's own scripts have started
        void *pl = MyPlayer(); if (!pl || !UAlive(goc)) return;
        void *arr = NULL; long long n = CompsInChildren(GOTransform(goc), "Assembly-CSharp", "", "CarBehavior", &arr);
        void *car = n ? ArrAt(arr, 0) : NULL; if (!car) { gEnterMsg = @"spawned object has no CarBehavior (it is not a car script)"; return; }
        void *k = NULL; SafeRead(car, &k, 8);
        if (!gOwnCars) gOwnCars = [NSMutableArray array];
        [gOwnCars addObject:@[[NSValue valueWithPointer:car], [NSValue valueWithPointer:k]]];
        DevVehClaim(car, goc);
        StealPrepCar(car);
        if (gi) DevForceEnter(car);
    });
    return net ? [NSString stringWithFormat:@"Spawned %@ - networked, treated as yours: walk up and use the door button%@", e[0], getIn ? @" (getting in...)" : @""]
               : [NSString stringWithFormat:@"Spawned %@ LOCAL ONLY (%@), treated as yours%@", e[0], why, getIn ? @" (getting in...)" : @""];
}

static void OwnCarsTick(void) {
    static CFAbsoluteTime last;
    if (!gOwnCars.count || gVer != 656 || !IL2Ready()) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - last < 0.25) return; last = now;
    void *p = MyPlayer(); if (!p || L.carJumpBase < 0) return;
    void *cur = NULL; if (!SafeRead((char *)p + L.carJumpBase, &cur, 8) || cur) return;   // already driving
    void *pt = GetTransform(p); if (!pt) return; V3 pp = GetPos(pt);
    void *best = NULL; float bd = 144.f;
    for (int i = (int)gOwnCars.count - 1; i >= 0; i--) {
        NSArray *en = gOwnCars[i]; void *c = [en[0] pointerValue], *k = [en[1] pointerValue], *k2 = NULL;
        if (!SafeRead(c, &k2, 8) || k2 != k || !UAlive(c)) { [gOwnCars removeObjectAtIndex:i]; continue; }
        void *t = GetTransform(c); if (!t) continue;
        V3 q = GetPos(t); float dx = q.x - pp.x, dy = q.y - pp.y, dz = q.z - pp.z, d = dx*dx + dy*dy + dz*dz;
        if (d < bd) { bd = d; best = c; }
    }
    if (!best) return;
    *(void **)((char *)p + OFF_NEARCAR) = best; *(void **)((char *)p + OFF_WANTCAR) = best;
    StealPrepCar(best); ShowGetInCarButtonNear(best);   // v23.5
}
// ===== v22.7 PIXELMON =====
static const char *kPx[] = { "busalbaur", "butaz", "buttlyfer", "chadenmarr", "eve", "pachiku", "pedige", "squitrel", "swokpole", "tarata" };
#define NPX 10
static NSSet *DevPxLive(void) {
    NSMutableSet *s = [NSMutableSet set]; void *arr = NULL; long long n = IL2LiveBehavioursEx(&arr, YES);
    for (long long i = 0; i < n && arr; i++) { void *o = ArrAt(arr, i); if (o && UAlive(o) && KindOf(o, "PixelmonBehaviour")) [s addObject:[NSValue valueWithPointer:o]]; }
    return s;
}
static void *gPxC, *gPxCk; static CFAbsoluteTime gPxCat;
static void *DevPxCtl(void) { return DevFindLive("PixelmonController", &gPxC, &gPxCk, &gPxCat); }
static BOOL DevPxHas(void *prefabGO) {   // does this prefab carry a PixelmonBehaviour?
    void *t = GOTransform(prefabGO), *arr = NULL; return t && CompsInChildren(t, "Assembly-CSharp", "", "PixelmonBehaviour", &arr) > 0;
}
static void *DevPxPrefab(const char *nm, NSString **path) {   // prefers whichever twin really has the PixelmonBehaviour
    char a[80], b[80]; snprintf(a, sizeof a, "pixelmon/%sobject", nm); snprintf(b, sizeof b, "pixelmon/%s", nm);
    const char *tries[2] = { a, b }; void *any = NULL; NSString *anyP = nil;
    for (int i = 0; i < 2; i++) {
        void *o = DevResLoad(tries[i]); if (!o || !SafeObj(o)) continue;
        if (DevPxHas(o)) { if (path) *path = @(tries[i]); return o; }
        if (!any) { any = o; anyP = @(tries[i]); }
    }
    if (path) *path = anyP; return any;
}
static int DevPxMove(NSSet *before, V3 base, int slot, int count) {   // new PixelmonBehaviour objects -> a spiral at your feet
    NSSet *after = DevPxLive(); int n = 0;
    for (NSValue *v in after) {
        if ([before containsObject:v]) continue;
        void *o = v.pointerValue, *t = GetTransform(o); if (!t) continue;
        SetPos(t, DevSpiral(base, slot + n, MAX(count, 2))); n++;
    }
    return n;
}
// The game's own spawn step: the two parameter-less PixelmonController methods that pick a random spawn point and publish it in the room properties.
static NSString *DevPxTrigger(int count) {
    if (gVer != 656 || !IL2XReady()) return @"Pixelmon needs the 6.5.6 build";
    void *p = MyPlayer(), *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    void *ctl = DevPxCtl(); if (!ctl) return @"No PixelmonController - join a Pixelmon match first";
    void *ms[160]; int nms = 0, it2 = 0; void *itp = NULL, *m;
    for (void *k = gIL2.object_get_class(ctl); k && nms == 0; k = gIL2.class_get_parent(k)) {   // the class that really owns the methods
        const char *cn = gIL2.class_get_name(k); if (!cn || strcmp(cn, "PixelmonController")) continue;
        itp = NULL; while ((m = gIL2.class_get_methods(k, &itp)) && nms < 160) ms[nms++] = m; (void)it2;
    }
    static const int ord[2] = { 47, 53 };
    V3 base = GetPos(pt); count = MIN(MAX(count, 1), 10); int moved = 0, ran = 0;
    for (NSArray *f in FieldList(ctl)) {   // v22.8: lift the game's own "max Pixelmon on scene" cap so its spawn step is not refused
        if (![f[0] isEqualToString:@"maxCountPixelmonOnScene"] || [f[1] intValue] != 8) continue;
        int cur = 0, off = [f[2] intValue];
        if (SafeRead((char *)ctl + off, &cur, 4) && cur > 0 && cur < 200) *(int *)((char *)ctl + off) = 200;
    }
    for (int c = 0; c < count; c++) for (int j = 0; j < 2; j++) {
        if (ord[j] >= nms) continue;
        void *mm = ms[ord[j]];
        if (gIL2.method_get_param_count(mm) != 0) continue;
        NSSet *before = DevPxLive(); void *exc = NULL; gIL2.runtime_invoke(mm, ctl, NULL, &exc);
        if (exc) continue; ran++;
        int n = DevPxMove(before, base, moved, count); moved += n; if (n) break;   // this one worked: stop after it for this round
    }
    if (moved) return [NSString stringWithFormat:@"Game spawn trigger ran %d time(s): %d Pixelmon moved to your feet", ran, moved];
    return ran ? @"Game spawn trigger ran but no new Pixelmon appeared (only the MASTER client publishes spawns, or the scene is at its max count) - use the direct species buttons"
               : @"Spawn trigger could not run (method layout differs in this build) - Pixelmon diagnostics";
}
// Direct: instantiate the species prefab at your feet (idx -1 = random species).
static NSString *DevPxDirect(int idx, int count) {
    if (gVer != 656 || !IL2Ready()) return @"Pixelmon needs the 6.5.6 build";
    void *p = MyPlayer(), *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    ICALL(inst, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (!inst) return @"Instantiate icall missing";
    count = MIN(MAX(count, 1), 20); V3 base = GetPos(pt); Q4 rot = GetRot(pt); int ok = 0, hasPx = 0; NSString *last = nil;
    if (!gDevMobs) gDevMobs = [NSMutableArray array];
    for (int i = 0; i < count; i++) {
        int s = idx >= 0 ? idx : (int)(arc4random_uniform(NPX)); NSString *path = nil; void *prefab = DevPxPrefab(kPx[s], &path);
        if (!prefab) { last = [NSString stringWithFormat:@"prefab '%s' not found", kPx[s]]; continue; }
        V3 pos = DevSpiral(base, i, count);
        void *go = ((void *(*)(void *, V3 *, Q4 *))inst)(prefab, &pos, &rot);
        if (!go || !SafeObj(go)) continue;
        ok++; if (DevPxHas(go)) hasPx++; last = path;
        void *k = NULL; SafeRead(go, &k, 8); [gDevMobs addObject:@[[NSValue valueWithPointer:go], [NSValue valueWithPointer:k]]];
        if (fabsf(gDevMobScale - 1.f) > 0.001f) { void *gt = GOTransform(go); if (gt) { V3 s0 = GetScale(gt); V3 s1 = { s0.x * gDevMobScale, s0.y * gDevMobScale, s0.z * gDevMobScale }; SetScale(gt, s1); } }
    }
    if (!ok) return [NSString stringWithFormat:@"Pixelmon spawn failed: %@", last ?: @"instantiate returned nothing"];
    return [NSString stringWithFormat:@"Spawned %d Pixelmon (%@) at your feet - local to you%@", ok, last ?: @"?", hasPx ? @"" : @" - WARNING: that prefab has no PixelmonBehaviour, it may be just a model"];
}
static NSString *DevPxDiag(void) {
    if (gVer != 656 || !IL2XReady()) return @"Pixelmon diagnostics: 6.5.6 + reflection needed";
    NSMutableString *s = [NSMutableString string]; void *ctl = DevPxCtl();
    [s appendFormat:@"PixelmonController: %s | live PixelmonBehaviour: %lu | species prefabs: ", ctl ? "FOUND" : "NOT FOUND (join a Pixelmon match)", (unsigned long)DevPxLive().count];
    for (int i = 0; i < NPX; i++) { NSString *pa = nil; void *o = DevPxPrefab(kPx[i], &pa); [s appendFormat:@"%s=%@%s, ", kPx[i], o ? pa : @"MISSING", (o && DevPxHas(o)) ? "[PB]" : (o ? "[no PB]" : "")]; }
    if (ctl) {
        void *itp = NULL, *m; int i = 0; [s appendString:@"| controller methods (ordinal:params): "];
        for (void *k = gIL2.object_get_class(ctl); k; k = gIL2.class_get_parent(k)) {
            const char *cn = gIL2.class_get_name(k); if (!cn || strcmp(cn, "PixelmonController")) continue;
            while ((m = gIL2.class_get_methods(k, &itp))) { if (i == 47 || i == 53) [s appendFormat:@"%d:%u* ", i, gIL2.method_get_param_count(m)]; i++; }
            [s appendFormat:@"(total %d) ", i]; break;
        }
        for (NSArray *f in FieldList(ctl)) {   // plain numeric fields: spawn timing / caps
            NSString *n = f[0]; if (!([n hasPrefix:@"time"] || [n hasPrefix:@"max"] || [n hasPrefix:@"actual"])) continue;
            int raw = 0; SafeRead((char *)ctl + [f[2] intValue], &raw, 4);
            int ft = [f[1] intValue];
            if (ft == 12) { float fv; memcpy(&fv, &raw, 4); [s appendFormat:@"%@=%.3g, ", n, fv]; }
            else if (ft == 8) [s appendFormat:@"%@=%d, ", n, raw];
            else [s appendFormat:@"%@=(list/object), ", n];
        }
    }
    return s;
}
// ===== v22.14 PIXELMON NETWORKED SPAWN =====
// v22.13's folder scan found a PhotonView-carrying prefab per species under the CAPITALIZED name with no 'object' suffix
// (e.g. 'pixelmon/Busalbaur') - distinct from the lowercase '...object' prefab DevPxDirect spawns locally. This sends that
// one through the same Photon Instantiate path DevNetSpawn already uses for mobs/cars, so other players can see it.
static NSString *DevPxDirectNet(int idx, int count) {
    if (idx < 0 || idx >= NPX) return @"Pick one specific species (not Random) for a networked spawn";
    NSString *lo = @(kPx[idx]);
    NSString *cap = [[lo substringToIndex:1].uppercaseString stringByAppendingString:[lo substringFromIndex:1]];
    return DevNetSpawn([@"pixelmon/" stringByAppendingString:cap].UTF8String, count);
}
// Moves every Pixelmon that already exists in the match to a spiral at your feet. Local to your screen.
static NSString *DevPxBringAll(void) {
    if (gVer != 656 || !IL2XReady()) return @"Pixelmon needs the 6.5.6 build";
    void *p = MyPlayer(), *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    NSSet *all = DevPxLive(); if (!all.count) return @"No Pixelmon in this match (join a Pixelmon game)";
    V3 base = GetPos(pt); int i = 0, n = (int)all.count;
    for (NSValue *v in all) { void *t = GetTransform(v.pointerValue); if (!t) continue; SetPos(t, DevSpiral(base, i++, MAX(n, 2))); }
    return [NSString stringWithFormat:@"Moved %d Pixelmon to your feet", i];
}
// Can the dog / bunny be shown to other players?
static NSString *DevNetCheck(void) {
    if (gVer != 656 || !IL2Ready()) return @"Network check: 6.5.6 + reflection needed";
    NSMutableString *s = [NSMutableString string]; DevPoolE pools[64]; int np = DevPools(pools, 64);
    static const char *keys[2] = { "dog", "bunny" };
    for (int k = 0; k < 2; k++) {
        void *pp = NULL; char pn[48] = {0};
        for (int i = 0; i < np; i++) if (pools[i].prefab && strcasestr(pools[i].name, keys[k])) { pp = pools[i].prefab; strlcpy(pn, pools[i].name, sizeof pn); break; }
        [s appendFormat:@"%s: pool '%s' %s; ", keys[k], pp ? pn : "-", pp ? (DevHasPV(pp) ? "HAS PhotonView" : "no PhotonView") : "not found"];
        const char *suf[4] = { "", "_mecanim", "_Mecanim", "mecanim" };
        BOOL found = NO;
        for (int j = 0; j < 4 && !found; j++) {
            char path[80]; snprintf(path, sizeof path, "enemies/enemy%s%s", keys[k], suf[j]); void *o = DevResLoad(path);
            if (o && SafeObj(o)) { found = YES; [s appendFormat:@"Resources '%s' %s; ", path, DevHasPV(o) ? "HAS PhotonView -> can be networked" : "no PhotonView"]; }
        }
        if (!found) [s appendString:@"not in Resources -> PUN cannot spawn it; "];
    }
    [s appendFormat:@"| PUN Instantiate: %s (%@)", DevPunInstantiate() ? "found" : "NOT found", gDevPunWhy];
    return s;
}

static NSString *DevSig(void *m) {   // value-type / class params show their class name, the rest their il2cpp type code (2 bool, 8 int, 12 float)
    NSMutableString *s = [NSMutableString stringWithString:@"("];
    for (unsigned i = 0; i < gIL2.method_get_param_count(m); i++) {
        void *pt = gX.method_get_param(m, i); int tt = gIL2.type_get_type(pt);
        if (tt == 17 || tt == 18) { void *k = DevClassFromType(pt); const char *n = k ? gIL2.class_get_name(k) : NULL; [s appendFormat:@"%s ", n ?: "?"]; }
        else [s appendFormat:@"%d ", tt];
    }
    return [s stringByAppendingString:@")"];
}
// v22.6: which methods on your player's scripts look like animation / emote / RPC entry points (to find a way to show emotes to other players)
static NSString *DevEmoteDiag(void) {
    if (gVer != 656 || !IL2Ready() || !IL2XReady()) return @"Emote diagnostics: 6.5.6 + reflection needed";
    void *p = MyPlayer(); if (!p) return @"Emote diagnostics: join a match first";
    static const char *keys[] = { "emote", "anim", "dance", "gest", "taunt", "trigger", "rpc", "play", NULL };
    NSMutableString *s = [NSMutableString string]; NSMutableSet *seen = [NSMutableSet set];
    void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "UnityEngine", "UnityEngine", "MonoBehaviour", &arr);
    for (long long i = 0; i < n && arr && s.length < 3500; i++) {
        void *o = ArrAt(arr, i); if (!o || !UAlive(o)) continue;
        for (void *k = gIL2.object_get_class(o); k && s.length < 3500; k = gIL2.class_get_parent(k)) {
            NSValue *kv = [NSValue valueWithPointer:k]; if ([seen containsObject:kv]) break; [seen addObject:kv];
            const char *cn = gIL2.class_get_name(k); if (!cn || !strcmp(cn, "MonoBehaviour") || !strcmp(cn, "Behaviour") || !strcmp(cn, "Component") || !strcmp(cn, "Object")) break;
            void *it = NULL, *m; NSMutableString *ms = [NSMutableString string];
            while ((m = gIL2.class_get_methods(k, &it))) {
                const char *mn = gIL2.method_get_name(m); if (!mn) continue;
                BOOL hit = NO; for (int j = 0; keys[j]; j++) if (strcasestr(mn, keys[j])) hit = YES;
                if (hit) [ms appendFormat:@"%s%@, ", mn, DevSig(m)];
            }
            if (ms.length) [s appendFormat:@"%s: %@| ", cn, ms];
        }
    }
    return s.length ? s : @"Emote diagnostics: no animation/emote/RPC-like methods found on your player's scripts";
}
static NSString *DevDiag(void) {
    if (gVer != 656 || !IL2Ready() || !IL2XReady()) return @"Dev diagnostics: 6.5.6 + reflection needed";
    NSMutableString *s = [NSMutableString string];
    void *bm = DevBonusMgr();
    [s appendFormat:@"bonuseManager: %s", bm ? "FOUND" : "NOT FOUND"];
    void *ek = DevBonusEnum();
    [s appendFormat:@" | bonus enum: %s", ek ? gIL2.class_get_name(ek) : "NOT RESOLVED"];
    if (ek) { [s appendString:@" members: "]; for (NSString *n in DevEnumNames(ek)) { int v = 0; if (DevEnumParse(ek, n, &v)) [s appendFormat:@"%@=%d, ", n, v]; else [s appendFormat:@"%@=?, ", n]; } }
    [s appendFormat:@"| working drop method: %s | live BonuseItems: %lu", gDevGoodMp ? gDevGoodName : "none yet", (unsigned long)DevBonusItems().count];
    if (bm) {
        void *k = gIL2.object_get_class(bm), *it = NULL, *m;
        [s appendString:@" | methods: "];
        while ((m = gIL2.class_get_methods(k, &it))) {
            const char *n = gIL2.method_get_name(m);
            if (n && (strcasestr(n, "CreateBonuse") || strcasestr(n, "DropBonuse") || strcasestr(n, "GenerateBonuses") || strcasestr(n, "InstantBonuse") || strcasestr(n, "InstantLocal")))
                [s appendFormat:@"%s%@, ", n, DevSig(m)];
        }
    }
    DevPoolE pools[64]; int np = DevPools(pools, 64);
    [s appendFormat:@"| PoolManager: %s, %d entries: ", DevPoolMgr() ? "FOUND" : "NOT FOUND", np];
    for (int i = 0; i < np && i < 40; i++) [s appendFormat:@"%s%s%s, ", pools[i].name, pools[i].isMob ? "[mob]" : "", pools[i].prefab ? (DevHasPV(pools[i].prefab) ? "[PV]" : "") : "[no prefab]"];
    gDevPunAt = 0; BOOL pun = DevPunInstantiate() != NULL;
    [s appendFormat:@"| network Instantiate: %s (%@)", pun ? "found" : "NOT found", gDevPunWhy];
    return s;
}
static void DevTick(void) {   // 0.1 s tick from Enforce: "keep dropping" toggle
    if (!gDevRepeat || gDevLastIdx == -99 || gVer != 656) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); if (now - gDevAt < 1.0) return; gDevAt = now;
    if (!MyPlayer()) return;
    DevDropIdx(gDevLastIdx, gDevCount);
}

// ===== v22.16 NPC SKINS (from your mobtypes/ and enemies/ folder scans - real names, not guessed) =====
static const char *kNpc[] = {
    "mobtypes/BeachguysCiv", "mobtypes/BeachguysCiv 1", "mobtypes/BeachguysPas2",
    "mobtypes/CasualCiv", "mobtypes/CasualCiv1", "mobtypes/CasualCiv2",
    "mobtypes/ChineeseCiv", "mobtypes/ChineeseCiv 1", "mobtypes/ChineeseCiv 2",
    "mobtypes/CityPas 1", "mobtypes/CityPas 2", "mobtypes/CityPas 3",
    "mobtypes/CrazySanta 1", "mobtypes/CrazySanta 2", "mobtypes/CrazySanta 3", "mobtypes/CrazySantaZombie 1",
    "mobtypes/FiremanPol 1", "mobtypes/FiremanPol 2",
    "mobtypes/ItalianPas 1", "mobtypes/ItalianPas 2", "mobtypes/ItalianPas 3",
    "mobtypes/LatinosPas 1", "mobtypes/LatinosPas 2", "mobtypes/LatinosPas 3",
    "mobtypes/Mexican 1", "mobtypes/Mexican 2", "mobtypes/Mexican 3",
    "mobtypes/MilitaryAgr 2", "mobtypes/MilitaryAgr 3", "mobtypes/MilitaryAgr 4", "mobtypes/MilitaryAgr 5", "mobtypes/MilitaryPas 1",
    "mobtypes/NyCasualCiv 1", "mobtypes/NyCasualCiv 2", "mobtypes/NyCasualCiv 3",
    "mobtypes/PiratsAgr 3", "mobtypes/PiratsPas 1", "mobtypes/PiratsPol 2",
    "mobtypes/Police 1", "mobtypes/Police 2",
    "mobtypes/RussianAgr 1", "mobtypes/RussianAgr 2", "mobtypes/RussianAgr 3",
    "mobtypes/SeamanCiv", "mobtypes/SeamanCiv 1", "mobtypes/SeamanCiv 2",
    "mobtypes/SportsmenCiv", "mobtypes/SportsmenPas 1", "mobtypes/SportsmenPas 2",
    "mobtypes/dog", "mobtypes/bunny",
    "enemies/enemyHuman", "enemies/enemyDog",
    NULL
};
static NSMutableArray *gNpcList; static BOOL gNpcBuilt;   // entries: @[path, @(hasPhotonView)]
static NSMutableDictionary *gNpcIcons;                     // display name -> UIImage or NSNull
static void OENpcMenuToggle(void);

static void DevNpcBuild(void) {
    if (gNpcBuilt || !IL2Ready()) return;
    gNpcBuilt = YES; gNpcList = [NSMutableArray array];
    for (int i = 0; kNpc[i]; i++) {
        void *o = DevResLoad(kNpc[i]);
        [gNpcList addObject:@[@(kNpc[i]), @(o && SafeObj(o) ? DevHasPV(o) : NO), @(o && SafeObj(o))]];
    }
}
// Tries several real naming conventions for an NPC portrait, since (unlike the vehicles) no icon name has been confirmed from the IPA strings yet.
// Whichever one Resources.Load actually finds wins; a tile with none found shows its file name instead.
static UIImage *DevNpcIcon(NSString *path) {
    NSString *name = path.lastPathComponent;
    NSString *clean = [[name stringByReplacingOccurrencesOfString:@" " withString:@""] lowercaseString];
    NSArray *tries = @[
        [@"atlasgame/ag_" stringByAppendingString:clean],
        [@"atlasgame/ag_npc_" stringByAppendingString:clean],
        [@"atlasgame/ag_portrait_" stringByAppendingString:clean],
        [@"atlasgame/ag_mob_" stringByAppendingString:clean],
        [@"atlasnpc/ag_" stringByAppendingString:clean],
        [@"atlasnpc/" stringByAppendingString:clean],
        [@"portraits/" stringByAppendingString:clean],
    ];
    for (NSString *p in tries) {
        void *o = DevResLoad(p.UTF8String); if (!o || !SafeObj(o)) continue;
        UIImage *im = DevTexImage(o); if (im) return im;
    }
    return nil;
}
static NSString *DevNpcIconDiag(void) {
    if (gVer != 656 || !IL2XReady()) return @"NPC icon diagnostics: 6.5.6 + reflection needed";
    DevNpcBuild(); NSMutableString *s = [NSMutableString string]; int found = 0, tried = 0;
    for (NSArray *e in gNpcList) {
        tried++; UIImage *im = DevNpcIcon(e[0]);
        if (im) { found++; if (s.length < 1500) [s appendFormat:@"%@ OK, ", [e[0] lastPathComponent]]; }
    }
    return [NSString stringWithFormat:@"%d of %d NPC portraits resolved: %@", found, tried, s.length ? s : @"none"];
}
static NSString *DevNpcSpawnEntry(NSArray *e, int count) {
    if (gVer != 656 || !IL2Ready()) return @"NPCs need the 6.5.6 build";
    void *p = MyPlayer(), *pt = p ? GetTransform(p) : NULL; if (!pt) return @"No player yet - join a match first";
    const char *path = [e[0] UTF8String]; BOOL hasPV = [e[1] boolValue];
    void *prefab = DevResLoad(path); if (!prefab || !SafeObj(prefab)) return [NSString stringWithFormat:@"'%s' could not be loaded", path];
    count = MIN(MAX(count, 1), 20);
    V3 pp = GetPos(pt); Q4 rot = GetRot(pt);
    V3 f = { 2 * (rot.x * rot.z + rot.w * rot.y), 0, 1 - 2 * (rot.x * rot.x + rot.y * rot.y) };
    float fl = sqrtf(f.x * f.x + f.z * f.z); if (fl < 0.001f) { f.x = 0; f.z = 1; fl = 1; }
    f.x /= fl; f.z /= fl; V3 side = { f.z, 0, -f.x };
    void *pun = hasPV ? DevPunInstantiate() : NULL;
    ICALL(inst, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (!inst) return @"Instantiate icall missing";
    if (!gDevMobs) gDevMobs = [NSMutableArray array];
    int net = 0, loc = 0; NSString *err = nil;
    for (int i = 0; i < count; i++) {
        float lat = (i - (count - 1) * 0.5f) * 1.6f;
        V3 pos = { pp.x + f.x * 3.f + side.x * lat, pp.y + 0.5f, pp.z + f.z * 3.f + side.z * lat };
        void *go = NULL;
        if (pun) {
            int grp = 0; void *args[4] = { gIL2.string_new(path), &pos, &rot, &grp }, *exc = NULL;
            void *r = gIL2.runtime_invoke(pun, NULL, args, &exc);
            if (exc) { void *gm = IL2MethodUp(gIL2.object_get_class(exc), "get_Message", 0), *e2 = NULL; err = gm ? ReadMStr(gIL2.runtime_invoke(gm, exc, NULL, &e2)) : @"exception"; }
            else if (r && SafeObj(r)) { go = r; net++; }
        }
        if (!go) {
            go = ((void *(*)(void *, V3 *, Q4 *))inst)(prefab, &pos, &rot);
            if (go && SafeObj(go)) { loc++; void *k = NULL; SafeRead(go, &k, 8); [gDevMobs addObject:@[[NSValue valueWithPointer:go], [NSValue valueWithPointer:k]]]; }
        }
    }
    if (!net && !loc) return [NSString stringWithFormat:@"Spawn of '%s' failed", path];
    NSString *name = [e[0] lastPathComponent];
    if (net) return [NSString stringWithFormat:@"Spawned %d x %@ over Photon - other players should see it", net, name];
    return [NSString stringWithFormat:@"Spawned %d x %@ LOCAL ONLY (this skin has no PhotonView, so it can't be shown to others)%@",
            loc, name, err ? [@" - " stringByAppendingString:err] : @""];
}

// ===================== v23.5 SKY TAB ENGINE =====================
// Present in this game build: RenderSettings fogColor/fogDensity/fogStartDistance/fogEndDistance/ambientLight setters, Light.intensity, Texture2D.LoadImage/SetPixels/SetPixel/Apply/GetPixels32,
// Material.mainTexture. STRIPPED: RenderSettings.fog/fogMode, ambientMode + sky/equator/ground ambient, halo/flare, reflections, Texture2D.SetPixels32, Application.loadedLevel.
// Each group has a master switch. While ON its values are written every 0.1 s (reflection), EVERY DISPLAY FRAME (colour / density / ambient through the direct icalls) and into the game's own
// fog script fields (startFog* / previousFog* / previousAmbientLight), which otherwise rewrite them. No scene-wide scans run while it is on (the v23.3 scans were the 1.5 s lag).
static BOOL gSkFog, gSkFogOn = YES, gSkFogAuto, gSkAmb, gSkSun, gSkBox, gSkStars = YES, gSkBoxDirty = YES, gSkScanReq;
static float gSkDens = 0.002f, gSkStart = 50.f, gSkEnd = 190.f, gSkSunMul = 1.f, gSkAmbMul = 1.f;
static Col gSkFogC = {0.502f, 0.620f, 0.671f, 1}, gSkSky = {0.f, 0.541f, 0.937f, 1}, gSkEq = {0.678f, 0.886f, 0.988f, 1},
           gSkGnd = {0.431f, 0.549f, 0.627f, 1}, gSkAmbC = {0.490f, 0.620f, 0.670f, 1};
static UIImageView *gSkHero, *gSkCustomIV; static UILabel *gSkHeroLab;
static NSString *gSkBoxMsg = @"Skybox rebuild: not started";
static NSMutableDictionary *gSkHexSet;   // key -> block(unsigned hex): lets the engine move the Sky tab's colour boxes
static NSMutableArray *gSkTiles, *gSkTplTiles;   // Sky tab tile views (restyled by the UI)
static void (^gSkUIRefresh)(void);

// ---- skybox templates: 24 colour stops, index 0 = bottom (horizon / ground), index 23 = top (zenith). Read from the game's own textures. ----
#define SK_NS 24
#define SK_NT 5
static const char *kSkTplName[SK_NT] = { "Day", "Morning", "Route 66", "Night", "Night horizon" };
static const float kSkFogT[SK_NT] = { 0.06f, 0.24f, 0.27f, 0.10f, 0.10f };   // gradient height that sits at eye level (where the fog should match the sky)
static const unsigned kSkTpl[SK_NT][SK_NS] = {
    { 0xADE2FC, 0xADE2FC, 0xAAE1FD, 0xA4DEFE, 0x9DDAFC, 0x94D7FC, 0x89D3FB, 0x7ECEF8, 0x73C9F9, 0x68C5FA, 0x5DC1FA, 0x53BDFC, 0x48B9FD, 0x3CB4FC, 0x32AFFD, 0x25ABFD, 0x1AA4FC, 0x109DFA, 0x0696F5, 0x0190F3, 0x008CF1, 0x008AEF, 0x008AEF, 0x008AEF },
    { 0xC7AFAA, 0xC7AFAA, 0xC7B1AA, 0xC7B1AA, 0xC8B1AA, 0xEAC187, 0xE7B48A, 0xC3A3A5, 0xA8A1B5, 0x92A9BE, 0x75AFBF, 0x65AFBE, 0x5DA7B9, 0x599DB2, 0x5592AA, 0x4D849F, 0x497896, 0x457292, 0x456C8E, 0x41668A, 0x41648A, 0x41648A, 0x41648A, 0x41648A },
    { 0x926A5D, 0x926A5D, 0x926A5D, 0x9F776D, 0xB38777, 0xCF9981, 0xE8A986, 0xEBA783, 0xE29B75, 0xD18B69, 0xBE7F66, 0xB57B69, 0xA7776D, 0x997272, 0x896F79, 0x826C7D, 0x7C6B7D, 0x756A82, 0x716982, 0x6D6886, 0x696686, 0x696686, 0x696686, 0x696686 },
    { 0x2C467F, 0x2B447D, 0x2A437B, 0x274077, 0x243D72, 0x22396D, 0x203667, 0x1D3163, 0x1A2D5E, 0x182A59, 0x152654, 0x10224F, 0x0F1F4A, 0x0D1C47, 0x091B45, 0x091A45, 0x081A44, 0x091A43, 0x091A44, 0x091A44, 0x081A43, 0x081A43, 0x081A44, 0x071943 },
    { 0x2D487F, 0x2C477E, 0x2C477E, 0x2B457C, 0x2B447C, 0x2A437B, 0x29427A, 0x2A4079, 0x294077, 0x294074, 0x283F73, 0x273E72, 0x263D71, 0x243B6E, 0x23396D, 0x22376C, 0x21366B, 0x203768, 0x1F3666, 0x1D3465, 0x1C3263, 0x1B3162, 0x1A3060, 0x182E5F },
};
static int gSkTpl = -1;   // -1 = your own Sky / Equator / Ground colours, 0..4 = a template
static BOOL SkStarsNow(void) { return gSkStars; }   // v23.6: any template
static int gSkStarN = 350; static float gSkStarSize = 1.f;   // per QUARTER of the sky: the game's dome repeats the texture 4x around you
// The game's sky dome: u wraps 4x around, v = elevation (linear to v 0.69, top band stretched). kh / kv = how much one texel covers sideways / upward, relative to the equator.
static void SkMap(float v, float *kh, float *kv) {
    float t = v <= 0.69f ? v * 1.5708f : 1.0838f + (v - 0.69f) / 0.30f * 0.2618f;
    float dtdv = v <= 0.69f ? 1.f : 0.5556f;
    t = fminf(t, 1.50f);
    float tn = tanf(t), e = atanf(0.714f * tn), de = 0.714f * (1.f + tn * tn) / (1.f + 0.51f * tn * tn);
    *kh = cosf(e); *kv = de * dtdv;
}
static unsigned SkHash(unsigned x) { x ^= x >> 16; x *= 0x7feb352dU; x ^= x >> 15; x *= 0x846ca68bU; x ^= x >> 16; return x; }
static float SkRnd(unsigned s) { return (float)(SkHash(s) & 0xFFFFFF) / 16777216.f; }
// Star i: u = 0..1 (one quarter of the sky), v = height. Density is even per area of real sky.
static void SkStar(int i, float *u, float *v, float *br, float *sz) {
    unsigned b = (unsigned)i * 2654435761u; float vv = 0.3f;
    for (int k = 0; k < 14; k++) {
        vv = 0.012f + 0.973f * SkRnd(b + (unsigned)k * 977u + 1u);
        float kh, kv; SkMap(vv, &kh, &kv);
        if (SkRnd(b + (unsigned)k * 613u + 2u) < fminf(kh * kv / 0.8f, 1.f)) break;
    }
    *v = vv; *u = SkRnd(b + 3u); *br = 0.55f + 0.45f * SkRnd(b + 4u); *sz = SkRnd(b + 5u) > 0.86f ? 1.7f : 1.f;
}
static void SkSample(float t, float c[3]) {   // colour of the sky gradient at height t (0 = horizon/ground row, 1 = zenith)
    t = fminf(fmaxf(t, 0.f), 1.f);
    if (gSkTpl >= 0 && gSkTpl < SK_NT) {
        float x = t * (SK_NS - 1); int i = (int)x; if (i > SK_NS - 2) i = SK_NS - 2; float f = x - (float)i;
        unsigned a = kSkTpl[gSkTpl][i], b = kSkTpl[gSkTpl][i + 1];
        for (int k = 0; k < 3; k++) { int sh = 16 - 8 * k; float A = (float)((a >> sh) & 255), B = (float)((b >> sh) & 255); c[k] = (A + (B - A) * f) / 255.f; }
        return;
    }
    float s = fminf(fmaxf((t - 0.06f) / 0.82f, 0.f), 1.f); s = s * s * (3.f - 2.f * s);
    float g = fminf(fmaxf((0.035f - t) / 0.035f, 0.f), 1.f);
    c[0] = gSkEq.r + (gSkSky.r - gSkEq.r) * s; c[1] = gSkEq.g + (gSkSky.g - gSkEq.g) * s; c[2] = gSkEq.b + (gSkSky.b - gSkEq.b) * s;
    c[0] += (gSkGnd.r - c[0]) * g; c[1] += (gSkGnd.g - c[1]) * g; c[2] += (gSkGnd.b - c[2]) * g;
}
// The colour the sky has AT EYE LEVEL (the band you actually see touching the distant buildings) - what "fog follows the skybox" uses.
static Col SkHorizonCol(void) {
    float t = (gSkTpl >= 0 && gSkTpl < SK_NT) ? kSkFogT[gSkTpl] : 0.06f, c[3]; SkSample(t, c);
    Col o = { c[0], c[1], c[2], 1 }; return o;
}
static void SkFogColorNow(Col *c) { *c = gSkFogAuto ? SkHorizonCol() : gSkFogC; }
static void SkSetHexCol(NSString *key, Col c) {
    void (^b)(unsigned) = gSkHexSet[key]; if (!b) return;
    unsigned v = ((unsigned)(fminf(fmaxf(c.r, 0), 1) * 255.f + .5f) << 16) | ((unsigned)(fminf(fmaxf(c.g, 0), 1) * 255.f + .5f) << 8) | (unsigned)(fminf(fmaxf(c.b, 0), 1) * 255.f + .5f);
    b(v);
}
static void SkTplSelect(int idx) {   // idx -1 = own colours. A template also fills the Sky / Equator / Ground boxes with its own top / horizon / bottom colours.
    gSkTpl = idx; gSkBoxDirty = YES;
    [NSUserDefaults.standardUserDefaults setInteger:idx + 1 forKey:@"oe_sk_tpl"];
    if (idx < 0 || idx >= SK_NT) return;
    float t[3], h[3], b[3]; SkSample(1.f, t); SkSample(kSkFogT[idx], h); SkSample(0.f, b);
    Col top = { t[0], t[1], t[2], 1 }, hor = { h[0], h[1], h[2], 1 }, bot = { b[0], b[1], b[2], 1 };
    gSkSky = top; gSkEq = hor; gSkGnd = bot;
    SkSetHexCol(@"sky", top); SkSetHexCol(@"eq", hor); SkSetHexCol(@"gnd", bot);
}

static void *SkM(const char *n, int pc) { return MethodOn("UnityEngine", "UnityEngine", "RenderSettings", n, pc); }
static BOOL SkInv(void *m, void *obj, void **args) {
    if (!m || !IL2Ready()) return NO;
    void *exc = NULL; gIL2.runtime_invoke(m, obj, args, &exc); return exc == NULL;
}
static BOOL SkSetF(const char *n, float v) { void *a[1] = { &v }; return SkInv(SkM(n, 1), NULL, a); }
static BOOL SkSetC(const char *n, Col c) { void *a[1] = { &c }; return SkInv(SkM(n, 1), NULL, a); }
// boxed return value: the data starts at +0x10
static BOOL SkGetRaw(const char *cls, const char *n, void *out, size_t sz) {
    void *m = MethodOn("UnityEngine", "UnityEngine", cls, n, 0); if (!m || !IL2Ready()) return NO;
    void *exc = NULL; void *r = gIL2.runtime_invoke(m, NULL, NULL, &exc);
    return !exc && r && SafeRead((char *)r + 0x10, out, sz);
}
static void SkFogCol(Col c) {   // reflection first, the old icall as fallback
    if (SkSetC("set_fogColor", c)) return;
    ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_fogColor"); if (f) ((void (*)(Col *))f)(&c);
}
static void SkFogDens(float v) {
    if (SkSetF("set_fogDensity", v)) return;
    ICALL(f, "UnityEngine.RenderSettings::set_fogDensity"); if (f) ((void (*)(float))f)(v);
}
static void SkAmbFlat(Col c) {
    if (SkSetC("set_ambientLight", c)) return;
    ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); if (f) ((void (*)(Col *))f)(&c);
}

// ---- the game's OWN fog script. It keeps the scene's fog / ambient in fields named startFogColor / startFogDensity / startFogStartDistance / startFogEndDistance /
//   previousFogColor / previousAmbientLight and writes them back into the scene settings. v23.5: the classes that own those fields are found ONCE by walking the
//   game's class list in small slices (400 classes per tick, no hitch); after that only objects of THOSE classes are looked up (a handful), on a scene change and every 4 s.
//   The old version scanned every script in the game every 1.5 s - that was the lag. ----
typedef struct { void *o, *k; int off, kind, group; } SkHW;
static SkHW gSkHW[96]; static int gSkHWn;
static NSMutableDictionary *gSkHOrig;   // "ptr:offset" -> @[object, class, offset, original bytes, group]
static NSMutableArray *gSkHCls;         // @[ @[NSValue class, @[ @[kind, offset, group] ... ]] ... ]
static unsigned long gSkEnumI, gSkEnumN; static int gSkEnumImgI; static void *gSkEnumImg; static BOOL gSkEnumDone;
static CFAbsoluteTime gSkHAt;
static unsigned gSkApplied; static Col gSkFC, gSkAC; static float gSkFD, gSkFS = 50.f, gSkFE = 190.f; static BOOL gSkFVals;   // what the per-frame tick writes
static int SkHGroup(const char *n, int *kind) {   // kinds: 0 fog colour, 1 density, 2 start, 3 end, 4 ambient colour; groups: 1 fog, 2 ambient
    if (!strcasecmp(n, "startFogColor") || !strcasecmp(n, "previousFogColor")) { *kind = 0; return 1; }
    if (!strcasecmp(n, "startFogDensity")) { *kind = 1; return 1; }
    if (!strcasecmp(n, "startFogStartDistance")) { *kind = 2; return 1; }
    if (!strcasecmp(n, "startFogEndDistance")) { *kind = 3; return 1; }
    if (!strcasecmp(n, "previousAmbientLight")) { *kind = 4; return 2; }
    return 0;
}
// LodCamera = the far-city camera: its OnPreRender sets fog colour / start / end / ambient from these fields for the distant buildings.
static int SkHGroupFor(const char *cls, const char *n, int *kind) {
    if (cls && !strcmp(cls, "LodCamera")) {
        if (!strcmp(n, "fogColor")) { *kind = 0; return 1; }
        if (!strcmp(n, "Start")) { *kind = 2; return 1; }
        if (!strcmp(n, "End")) { *kind = 3; return 1; }
        if (!strcmp(n, "ambientLight")) { *kind = 4; return 2; }
    }
    return SkHGroup(n, kind);
}
static void SkHEnumStep(void) {
    if (gSkEnumDone) return;
    if (!IL2XReady() || !gX.image_get_class_count || !gX.image_get_class) { gSkEnumDone = YES; return; }
    static const char *imgs[2] = { "Assembly-CSharp", "Assembly-CSharp-firstpass" };
    if (!gSkHCls) gSkHCls = [NSMutableArray array];
    if (!gSkEnumImg) {
        if (gSkEnumImgI >= 2) { gSkEnumDone = YES; gSkHAt = 0; return; }
        gSkEnumImg = IL2Image(imgs[gSkEnumImgI]);
        if (!gSkEnumImg) { gSkEnumImgI++; return; }
        gSkEnumN = gX.image_get_class_count(gSkEnumImg); gSkEnumI = 0;
    }
    for (int c = 0; c < 400 && gSkEnumI < gSkEnumN; c++, gSkEnumI++) {
        void *k = gX.image_get_class(gSkEnumImg, gSkEnumI); if (!k) continue;
        const char *cn = gIL2.class_get_name(k);
        NSMutableArray *specs = nil; void *it = NULL, *fi;
        while ((fi = gIL2.class_get_fields(k, &it))) {
            if (gIL2.field_get_flags(fi) & 0x10) continue;
            const char *fn = gIL2.field_get_name(fi); if (!fn) continue;
            int kind = 0, g = SkHGroupFor(cn, fn, &kind); if (!g) continue;
            void *ty = gIL2.field_get_type(fi); int tt = ty ? gIL2.type_get_type(ty) : 0;
            if ((kind == 0 || kind == 4) ? tt != 17 : tt != 12) continue;
            size_t off = gIL2.field_get_offset(fi); if (!off || off > 8192) continue;
            if (!specs) specs = [NSMutableArray array];
            [specs addObject:@[@(kind), @(off), @(g)]];
        }
        if (specs) [gSkHCls addObject:@[[NSValue valueWithPointer:k], specs]];
    }
    if (gSkEnumI >= gSkEnumN) { gSkEnumImg = NULL; gSkEnumImgI++; }
}
static void SkHRebuild(void) {
    gSkHAt = CFAbsoluteTimeGetCurrent();
    void *fm = MethodOn("UnityEngine", "UnityEngine", "Resources", "FindObjectsOfTypeAll", 1);
    SkHW tmp[96]; int n = 0;
    for (NSArray *ce in gSkHCls) {
        if (!fm || n >= 96) break;
        void *k = [ce[0] pointerValue], *ty = gIL2.class_get_type(k), *to = ty ? gIL2.type_get_object(ty) : NULL; if (!to) continue;
        void *a[1] = { to }; void *arr = Inv(fm, NULL, a); long long len = 0;
        if (!arr || !SafeRead((char *)arr + 0x18, &len, 8) || len <= 0 || len > 400) continue;
        for (long long i = 0; i < len && n < 96; i++) {
            void *o = ArrAt(arr, i); if (!o || !UAlive(o)) continue;
            void *k2 = NULL; if (!SafeRead(o, &k2, 8) || !k2) continue;
            for (NSArray *sp in ce[1]) { if (n >= 96) break; tmp[n].o = o; tmp[n].k = k2; tmp[n].off = [sp[1] intValue]; tmp[n].kind = [sp[0] intValue]; tmp[n].group = [sp[2] intValue]; n++; }
        }
    }
    if (!gSkHOrig) gSkHOrig = [NSMutableDictionary dictionary];
    for (int i = 0; i < n; i++) {   // remember each field's ORIGINAL bytes the first time we see it, before any write
        NSString *key = [NSString stringWithFormat:@"%p:%d", tmp[i].o, tmp[i].off]; if (gSkHOrig[key]) continue;
        size_t sz = (tmp[i].kind == 0 || tmp[i].kind == 4) ? sizeof(Col) : 4; unsigned char b[16];
        if (SafeRead((char *)tmp[i].o + tmp[i].off, b, sz))
            gSkHOrig[key] = @[[NSValue valueWithPointer:tmp[i].o], [NSValue valueWithPointer:tmp[i].k], @(tmp[i].off), [NSData dataWithBytes:b length:sz], @(tmp[i].group)];
    }
    memcpy(gSkHW, tmp, sizeof(SkHW) * (size_t)n); gSkHWn = n;
}
static void SkHFrame(void) {   // every display frame: a few memcpy's into the game's own fields
    for (int i = 0; i < gSkHWn; i++) {
        SkHW *h = &gSkHW[i]; if (!(gSkApplied & h->group)) continue;
        void *k = NULL; if (!SafeRead(h->o, &k, 8) || k != h->k || !UAlive(h->o)) continue;
        char *p = (char *)h->o + h->off;
        if (h->kind == 0) memcpy(p, &gSkFC, sizeof(Col));
        else if (h->kind == 4) memcpy(p, &gSkAC, sizeof(Col));
        else if (gSkFVals) { float v = h->kind == 1 ? gSkFD : (h->kind == 2 ? gSkFS : gSkFE); memcpy(p, &v, 4); }
    }
}
static void SkGameRestore(int group) {
    for (NSString *key in [gSkHOrig allKeys]) {
        NSArray *e = gSkHOrig[key]; if ([e[4] intValue] != group) continue;
        void *o = [e[0] pointerValue], *k = [e[1] pointerValue], *k2 = NULL; NSData *d = e[3];
        if (UAlive(o) && SafeRead(o, &k2, 8) && k2 == k) memcpy((char *)o + [e[2] intValue], d.bytes, d.length);
        [gSkHOrig removeObjectForKey:key];
    }
    for (int i = 0; i < gSkHWn; i++) if (gSkHW[i].group == group) gSkHW[i].group = 0;
}

// ---- scene originals (captured per group after every scene load, before we write) ----
enum { SK_FOGC = 1, SK_DEN = 2, SK_ST = 4, SK_EN = 8, SK_AMB = 16 };
typedef struct { unsigned ok; Col fogC, amb; float dens, st, en; } SkO;
static SkO gSkO; static unsigned gSkCap; static void *gSkCam;
static void SkCapture(unsigned g) {
    SkO *o = &gSkO;
    if (g == 1) {
        o->ok &= ~(unsigned)(SK_FOGC | SK_DEN | SK_ST | SK_EN);
        if (SkGetRaw("RenderSettings", "get_fogColor", &o->fogC, sizeof(Col))) o->ok |= SK_FOGC;
        else { ICALL(f, "UnityEngine.RenderSettings::INTERNAL_get_fogColor"); if (f) { ((void (*)(Col *))f)(&o->fogC); o->ok |= SK_FOGC; } }
        if (SkGetRaw("RenderSettings", "get_fogDensity", &o->dens, 4)) o->ok |= SK_DEN;
        if (SkGetRaw("RenderSettings", "get_fogStartDistance", &o->st, 4)) o->ok |= SK_ST;
        if (SkGetRaw("RenderSettings", "get_fogEndDistance", &o->en, 4)) o->ok |= SK_EN;
    }
    if (g == 2) {
        o->ok &= ~(unsigned)SK_AMB;
        if (SkGetRaw("RenderSettings", "get_ambientLight", &o->amb, sizeof(Col))) o->ok |= SK_AMB;
    }
}
static void SkRestore(unsigned g) {
    SkO *o = &gSkO;
    if (g == 1) { if (o->ok & SK_FOGC) SkFogCol(o->fogC); if (o->ok & SK_DEN) SkFogDens(o->dens);
                  if (o->ok & SK_ST) SkSetF("set_fogStartDistance", o->st); if (o->ok & SK_EN) SkSetF("set_fogEndDistance", o->en); SkGameRestore(1); }
    if (g == 2) { if (o->ok & SK_AMB) SkAmbFlat(o->amb); SkGameRestore(2); }
}
static void SkApply(unsigned g) {
    if (g == 1) {
        Col c; SkFogColorNow(&c); float d = gSkDens, s = gSkStart, e = gSkEnd;
        if (gSkFog && !gSkFogOn) { d = 0.f; s = 1e7f; e = 1.0001e7f; }   // "fog off": no fog switch exists in this build, so push the fog out of sight
        gSkFC = c; gSkFD = d; gSkFS = s; gSkFE = e; gSkFVals = gSkFog;
        SkFogCol(c);
        if (gSkFog) { SkFogDens(d); SkSetF("set_fogStartDistance", s); SkSetF("set_fogEndDistance", e); }
    }
    if (g == 2) {
        Col a = { gSkAmbC.r * gSkAmbMul, gSkAmbC.g * gSkAmbMul, gSkAmbC.b * gSkAmbMul, 1.f };
        gSkAC = a; SkAmbFlat(a);
    }
}
// What the scene's fog / ambient is right now (or was before we touched it) - used by the 'load this scene's values' button.
static BOOL SkReadScene(float *d, float *st, float *en, Col *fc, Col *amb) {
    if (gVer != 656 || !IL2Ready()) return NO;
    BOOL c1 = (gSkApplied & 1) && (gSkCap & 1), c2 = (gSkApplied & 2) && (gSkCap & 2);
    BOOL ok = YES;
    if (c1 && (gSkO.ok & SK_DEN)) *d = gSkO.dens; else ok &= SkGetRaw("RenderSettings", "get_fogDensity", d, 4);
    if (c1 && (gSkO.ok & SK_ST)) *st = gSkO.st; else ok &= SkGetRaw("RenderSettings", "get_fogStartDistance", st, 4);
    if (c1 && (gSkO.ok & SK_EN)) *en = gSkO.en; else ok &= SkGetRaw("RenderSettings", "get_fogEndDistance", en, 4);
    if (c1 && (gSkO.ok & SK_FOGC)) *fc = gSkO.fogC; else ok &= SkGetRaw("RenderSettings", "get_fogColor", fc, sizeof(Col));
    if (c2 && (gSkO.ok & SK_AMB)) *amb = gSkO.amb; else SkGetRaw("RenderSettings", "get_ambientLight", amb, sizeof(Col));
    return ok;
}

// ---- Sun strength: scales Light.intensity of every DIRECTIONAL light (the sun). Originals are kept and restored. ----
static NSMutableArray *gSkLights; static CFAbsoluteTime gSkLightAt;   // @[light, original intensity]
static void SkSunTick(BOOL scene) {
    void *gi = MethodOn("UnityEngine", "UnityEngine", "Light", "get_intensity", 0), *si = MethodOn("UnityEngine", "UnityEngine", "Light", "set_intensity", 1);
    void *gt = MethodOn("UnityEngine", "UnityEngine", "Light", "get_type", 0);
    if (!gi || !si) return;
    if (!gSkSun) {
        for (NSArray *e in gSkLights) { void *l = [e[0] pointerValue]; if (UAlive(l)) { float v = [e[1] floatValue]; void *a[1] = { &v }; SkInv(si, l, a); } }
        [gSkLights removeAllObjects]; return;
    }
    if (!gSkLights) gSkLights = [NSMutableArray array];
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (scene || now - gSkLightAt > 3.0) {   // look for the sun of a newly loaded scene (rare: every 3 s)
        gSkLightAt = now; void *arr = NULL; long long n = FindAll("Light", &arr);
        NSMutableSet *have = [NSMutableSet set]; for (NSArray *e in gSkLights) [have addObject:e[0]];
        for (long long i = 0; i < n && arr; i++) {
            void *l = ArrAt(arr, i); if (!l || !UAlive(l) || [have containsObject:[NSValue valueWithPointer:l]]) continue;
            if (gt) { int ty = -1; void *r = Inv(gt, l, NULL); if (!r || !SafeRead((char *)r + 0x10, &ty, 4) || ty != 1) continue; }   // 1 = Directional
            float v = 0; void *r2 = Inv(gi, l, NULL); if (!r2 || !SafeRead((char *)r2 + 0x10, &v, 4) || v != v) continue;
            [gSkLights addObject:@[[NSValue valueWithPointer:l], @(v)]];
        }
    }
    for (NSArray *e in [gSkLights copy]) {
        void *l = [e[0] pointerValue]; if (!UAlive(l)) { [gSkLights removeObject:e]; continue; }
        float v = [e[1] floatValue] * gSkSunMul; void *a[1] = { &v }; SkInv(si, l, a);
    }
}

// ---- skybox texture. Unity rows run bottom -> top, so row 0 = ground/horizon. The Night template also gets the game's own 283 stars (only on big textures). ----
static void SkGradient(unsigned char *px, int W, int H) {
    for (int y = 0; y < H; y++) {
        float c[3]; SkSample((float)y / (float)(H - 1), c);
        unsigned char *row = px + (size_t)y * W * 4;
        for (int i = 0; i < 3; i++) row[i] = (unsigned char)(fminf(fmaxf(c[i], 0.f), 1.f) * 255.f + 0.5f);
        row[3] = 255;
        for (int x = 1; x < W; x++) memcpy(row + x * 4, row, 4);
    }
    if (W >= 256 && H >= 256 && SkStarsNow()) {
        float sc = (float)W / 1024.f;
        for (int i = 0; i < gSkStarN; i++) {
            float u, v, br, sz; SkStar(i, &u, &v, &br, &sz);
            int cx = (int)(u * W), cy = (int)(v * (H - 1));
            float kh, kv; SkMap(v, &kh, &kv);
            float r0 = fmaxf(1.f, 1.05f * sz * gSkStarSize * sc);
            float ry = fminf(fmaxf(1.f, r0 / kv), r0 * 3.f), rx = fminf(fmaxf(1.f, r0 / kh), r0 * 5.f);   // round on screen at every height
            unsigned char *rc = px + (size_t)cy * W * 4; float lum = (0.3f * rc[0] + 0.59f * rc[1] + 0.11f * rc[2]) / 255.f; BOOL bright = lum > 0.42f;
            int ex = (int)(rx * 1.7f) + 1, ey = (int)(ry * 1.7f) + 1;
            for (int dy = -ey; dy <= ey; dy++) {
                int y = cy + dy; if (y < 2 || y >= H - 2) continue;
                for (int dx = -ex; dx <= ex; dx++) {
                    float d2 = ((float)dx / rx) * ((float)dx / rx) + ((float)dy / ry) * ((float)dy / ry); int x = ((cx + dx) % W + W) % W;
                    unsigned char *p = px + ((size_t)y * W + x) * 4;
                    if (d2 <= 1.15f) { float a = br * (1.f - 0.35f * d2); for (int k = 0; k < 3; k++) p[k] = (unsigned char)(p[k] + (255 - p[k]) * a); }
                    else if (bright && d2 <= 2.9f) { for (int k = 0; k < 3; k++) p[k] = (unsigned char)(p[k] * 0.62f); }
                }
            }
        }
    }
}
// The image generator: same pixels as the in-game texture, as a UIImage (top row first).
static UIImage *SkImage(int W, int H) {
    unsigned char *px = (unsigned char *)calloc((size_t)W * H, 4), *fl = (unsigned char *)calloc((size_t)W * H, 4);
    if (!px || !fl) { free(px); free(fl); return nil; }
    SkGradient(px, W, H);
    for (int y = 0; y < H; y++) memcpy(fl + (size_t)(H - 1 - y) * W * 4, px + (size_t)y * W * 4, (size_t)W * 4);
    NSData *d = [NSData dataWithBytes:fl length:(NSUInteger)W * H * 4]; free(px); free(fl);
    CGDataProviderRef dp = CGDataProviderCreateWithCFData((__bridge CFDataRef)d); CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGImageRef ci = CGImageCreate(W, H, 8, 32, (size_t)W * 4, cs, kCGBitmapByteOrderDefault | kCGImageAlphaNoneSkipLast, dp, NULL, false, kCGRenderingIntentDefault);
    UIImage *im = ci ? [UIImage imageWithCGImage:ci] : nil;
    if (ci) CGImageRelease(ci); CGColorSpaceRelease(cs); CGDataProviderRelease(dp);
    return im;
}
static UIImage *SkTplImage(int tpl, int W, int H) { int sv = gSkTpl; gSkTpl = tpl; UIImage *im = SkImage(W, H); gSkTpl = sv; return im; }
// A little scene (sky -> distant skyline -> foreground) drawn with the CURRENT settings: sky template / colours, stars, sun strength, ambient tint and the real linear-fog start/end.
static UIImage *SkScenePreview(CGSize sz) {
    if (sz.width < 20 || sz.height < 20) return nil;
    UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat preferredFormat]; fmt.opaque = YES; fmt.scale = 2;
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:sz format:fmt];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef g = ctx.CGContext; CGFloat W = sz.width, H = sz.height, hy = floor(H * 0.58);
        float ft = (gSkTpl >= 0 && gSkTpl < SK_NT) ? kSkFogT[gSkTpl] : 0.06f, span = 0.62f;
        for (int y = 0; y < (int)hy; y++) {
            float u = 1.f - (float)y / (float)hy, c[3]; SkSample(ft + span * u, c);
            CGContextSetRGBFillColor(g, c[0], c[1], c[2], 1); CGContextFillRect(g, CGRectMake(0, y, W, 1.6));
        }
        if (gSkTpl != 3 && gSkTpl != 4) {
            float k = gSkSun ? gSkSunMul : 1.f, a = fminf(0.85f, 0.42f * k), rad = 44.f + 14.f * fminf(k, 2.5f);
            CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB(); CGFloat comps[8] = { 1, .94f, .78f, a, 1, .94f, .78f, 0 }, locs[2] = { 0, 1 };
            CGGradientRef gr = CGGradientCreateWithColorComponents(cs, comps, locs, 2); CGPoint pt = CGPointMake(W * 0.74, hy - 8);
            CGContextDrawRadialGradient(g, gr, pt, 0, pt, rad, 0); CGGradientRelease(gr); CGColorSpaceRelease(cs);
        }
        if (SkStarsNow()) {
            int cap = MIN(gSkStarN, 700);
            for (int i = 0; i < cap; i++) {
                float u, v, br, sz; SkStar(i, &u, &v, &br, &sz); float uy = (v - ft) / span; if (uy < 0.03f || uy > 1.f) continue;
                CGFloat s = 1.4 * sz * gSkStarSize, x = u * W, y = (1.f - uy) * hy;
                CGContextSetRGBFillColor(g, 0, 0, 0, 0.22); CGContextFillRect(g, CGRectMake(x - 0.6, y - 0.6, s + 1.2, s + 1.2));
                CGContextSetRGBFillColor(g, 1, 1, 1, br); CGContextFillRect(g, CGRectMake(x, y, s, s));
            }
        }
        float fs = 50.f, fe = 190.f; Col fcol = { 0.68f, 0.89f, 0.99f, 1 };   // the game's own scene fog when we don't touch it
        if (gSkFog) { if (gSkFogOn) { fs = gSkStart; fe = gSkEnd; } else { fs = 1e7f; fe = 1.0001e7f; } }
        if (gSkFog || gSkFogAuto) SkFogColorNow(&fcol);
        float ar = 0.49f, ag = 0.62f, ab = 0.67f, am = 1.f;
        if (gSkAmb) { ar = gSkAmbC.r; ag = gSkAmbC.g; ab = gSkAmbC.b; am = gSkAmbMul; }
        float tint[3] = { fminf(ar * am * 1.7f, 1.4f), fminf(ag * am * 1.7f, 1.4f), fminf(ab * am * 1.7f, 1.4f) };
        static const float dist[3] = { 55.f, 150.f, 430.f }, frac[3] = { 0.12f, 0.19f, 0.26f };
        for (int L = 2; L >= 0; L--) {
            float f = fminf(fmaxf((dist[L] - fs) / fmaxf(fe - fs, 1.f), 0.f), 1.f);
            float base[3] = { 0.16f * tint[0], 0.30f * tint[1], 0.28f * tint[2] }, col[3];
            for (int k = 0; k < 3; k++) { float b = fminf(fmaxf(base[k], 0.f), 1.f); col[k] = b * (1.f - f) + ((float *)&fcol)[k] * f; }
            CGContextSetRGBFillColor(g, col[0], col[1], col[2], 1);
            CGFloat step = 9 + L * 3, x = 0; int n = 0;
            while (x < W) {
                unsigned hsh = (unsigned)(n * 7919 + L * 104729 + 13); hsh ^= hsh >> 5; hsh *= 2654435761u;
                CGFloat bh = H * frac[L] * (0.45 + 0.55 * (double)((hsh >> 8) % 100) / 100.0), bw = step * (0.8 + 0.6 * (double)((hsh >> 16) % 100) / 100.0);
                CGContextFillRect(g, CGRectMake(x, hy - bh + 2, bw + 0.5, bh + (H - hy))); x += bw; n++;
            }
        }
        float fg[3] = { 0.13f * tint[0], 0.24f * tint[1], 0.22f * tint[2] };
        CGContextSetRGBFillColor(g, fminf(fg[0], 1), fminf(fg[1], 1), fminf(fg[2], 1), 1); CGContextFillRect(g, CGRectMake(0, hy + H * 0.1, W, H));
    }];
}
static void SkRefreshAll(void) {
    if (gSkHero) {
        gSkHero.image = SkScenePreview(gSkHero.bounds.size);
        if (gSkHeroLab) {
            NSMutableString *s = [NSMutableString stringWithFormat:@"  %@", (gSkTpl >= 0 && gSkTpl < SK_NT) ? @(kSkTplName[gSkTpl]) : @"Custom sky"];
            if (gSkBox) [s appendString:@" \u2022 skybox ON"];
            if (gSkFog) [s appendFormat:@" \u2022 fog %.0f\u2192%.0f", gSkFogOn ? gSkStart : 0.f, gSkFogOn ? gSkEnd : 0.f];
            if (gSkFogAuto) [s appendString:@" \u2022 fog = sky"];
            if (gSkAmb) [s appendFormat:@" \u2022 ambient \u00D7%.2g", gSkAmbMul];
            if (gSkSun) [s appendFormat:@" \u2022 sun \u00D7%.2g", gSkSunMul];
            gSkHeroLab.text = s;
        }
    }
    if (gSkUIRefresh) gSkUIRefresh();
}
static NSString *SkGenerate(void) {
    int S = SkStarsNow() ? 1024 : 512;
    UIImage *im = SkImage(S, S); if (!im) return @"Skybox image: couldn't render";
    NSData *png = UIImagePNGRepresentation(im); if (!png) return @"Skybox image: PNG encode failed";
    NSString *dir = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject, *path = [dir stringByAppendingPathComponent:@"SoftwareX_skybox.png"];
    BOOL saved = [png writeToFile:path atomically:YES];
    UIPasteboard.generalPasteboard.image = im;
    return [NSString stringWithFormat:@"Skybox %dx%d rendered, copied to the clipboard%@", S, S, saved ? @" and saved as Documents/SoftwareX_skybox.png" : @" (file save failed)"];
}
static void *SkTexK(void) {
    void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
    return img ? gIL2.class_from_name(img, "UnityEngine", "Texture2D") : NULL;
}
static void *gSkTex; static NSMutableArray *gSkMats; static BOOL gSkTexOK;   // gSkMats: @[material, original texture]
static NSMutableSet *gSkSeen; static CFAbsoluteTime gSkSceneT; static int gSkSchedI = 4;
static void *SkNewTex(void) {
    if (!IL2XReady()) return NULL;
    static void *(*objNew)(void *); static uint32_t (*gcNew)(void *, int); static BOOL ld;
    if (!ld) { ld = YES; *(void **)&objNew = dlsym(RTLD_DEFAULT, "il2cpp_object_new"); *(void **)&gcNew = dlsym(RTLD_DEFAULT, "il2cpp_gchandle_new"); }
    void *k = SkTexK(), *ctor = k ? IL2FindMethod(k, ".ctor", 2) : NULL;
    if (!k || !ctor || !objNew) return NULL;
    void *t = objNew(k); int w = 16, h = 256; void *ca[2] = { &w, &h };
    if (!t || !SkInv(ctor, t, ca)) return NULL;
    if (gcNew) gcNew(t, 1);   // pinned handle: the garbage collector must never move or free it
    void *nm[1] = { gIL2.string_new("SXsky") }; SkInv(MethodOn("UnityEngine", "UnityEngine", "Object", "set_name", 1), t, nm);
    int hf = 32; void *ha[1] = { &hf }; SkInv(MethodOn("UnityEngine", "UnityEngine", "Object", "set_hideFlags", 1), t, ha);
    return t;
}
static void SkWrapClamp(void *t) { int wrap = 0; void *wa[1] = { &wrap }; SkInv(MethodOn("UnityEngine", "UnityEngine", "Texture", "set_wrapMode", 1), t, wa); }
// 1 = the texture holds what we wrote, 0 = it does not, -1 = can't read it back (first + last pixel are compared with the gradient; stars never touch those rows)
static int SkVerify(void *tex) {
    void *tk = SkTexK(); if (!tk) return -1;
    void *gp = IL2FindMethod(tk, "GetPixels32", 0); int mip = 0; void *a1[1] = { &mip }; void **args = NULL;
    if (!gp) { gp = IL2FindMethod(tk, "GetPixels32", 1); args = a1; }
    if (!gp) return -1;
    void *exc = NULL; void *arr = gIL2.runtime_invoke(gp, tex, args, &exc); long long n = 0;
    if (exc || !arr || !SafeRead((char *)arr + 0x18, &n, 8) || n < 2) return 0;
    unsigned char first[4], last[4], want[16 * 256 * 4];
    if (!SafeRead((char *)arr + 0x20, first, 4) || !SafeRead((char *)arr + 0x20 + (n - 1) * 4, last, 4)) return 0;
    SkGradient(want, 16, 256);
    const unsigned char *w0 = want, *w1 = want + (size_t)255 * 16 * 4;
    for (int i = 0; i < 3; i++) if (abs((int)first[i] - (int)w0[i]) > 10 || abs((int)last[i] - (int)w1[i]) > 10) return 0;
    return 1;
}
static BOOL SkApplyTex(void *tk, void *tex) {
    BOOL b1 = YES, b2 = NO; void *a2[2] = { &b1, &b2 }, *a1[1] = { &b1 }, *m;
    if ((m = IL2FindMethod(tk, "Apply", 2))) return SkInv(m, tex, a2);
    if ((m = IL2FindMethod(tk, "Apply", 1))) return SkInv(m, tex, a1);
    if ((m = IL2FindMethod(tk, "Apply", 0))) return SkInv(m, tex, NULL);
    return NO;
}
// Fills the texture with the gradient. Returns nil on success, otherwise the reason. Order: LoadImage(PNG) -> SetPixels(Color[]) -> SetPixel per pixel; every step is read back.
static NSString *SkFillTex(void *tex) {
    void *tk = SkTexK(); if (!tk || !IL2XReady()) return @"Texture2D class not found";
    NSMutableString *why = [NSMutableString string];
    void *li = IL2FindMethod(tk, "LoadImage", 1), *li2 = li ? NULL : IL2FindMethod(tk, "LoadImage", 2);
    int pw = SkStarsNow() ? 1024 : 16, ph = SkStarsNow() ? 1024 : 256;   // the starry night sky is a full 1024x1024 picture, the others a thin gradient strip
    UIImage *im = SkImage(pw, ph); NSData *png = im ? UIImagePNGRepresentation(im) : nil;
    if (!(li || li2)) [why appendString:@"LoadImage missing; "];
    else if (!png.length) [why appendString:@"PNG encode failed; "];
    else {
        void *bk = gIL2.class_from_name(gX.get_corlib(), "System", "Byte"), *arr = bk ? gX.array_new(bk, (unsigned long)png.length) : NULL;
        if (!arr) [why appendString:@"byte[] not created; "];
        else {
            memcpy((char *)arr + 0x20, png.bytes, png.length);
            void *exc = NULL, *r = NULL; BOOL nr = NO; void *a2[2] = { arr, &nr }, *a1[1] = { arr };
            r = gIL2.runtime_invoke(li ? li : li2, tex, li ? a1 : a2, &exc);
            unsigned char ok = 0; BOOL ran = !exc && r && SafeRead((char *)r + 0x10, &ok, 1) && ok;
            int v = ran ? SkVerify(tex) : 0;
            if (ran && v != 0) { SkWrapClamp(tex); return nil; }
            [why appendFormat:@"LoadImage %@; ", exc ? @"threw" : (ran ? @"read-back mismatch" : @"returned false")];
        }
    }
    int w = 16, h = 256; SkGetRaw("Texture", "get_width", &w, 4); SkGetRaw("Texture", "get_height", &h, 4);
    if (w < 1 || h < 2 || w > 1024 || h > 1024) { w = 16; h = 256; }
    void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
    void *ck = img ? gIL2.class_from_name(img, "UnityEngine", "Color") : NULL;
    unsigned char *px = (unsigned char *)malloc((size_t)w * h * 4);
    void *sp = IL2FindMethod(tk, "SetPixels", 1), *sp2 = sp ? NULL : IL2FindMethod(tk, "SetPixels", 2);
    if (px && ck && (sp || sp2)) {
        SkGradient(px, w, h);
        void *carr = gX.array_new(ck, (unsigned long)w * h);
        if (carr) {
            float *f = (float *)((char *)carr + 0x20);
            for (long i = 0; i < (long)w * h; i++) { f[i * 4] = px[i * 4] / 255.f; f[i * 4 + 1] = px[i * 4 + 1] / 255.f; f[i * 4 + 2] = px[i * 4 + 2] / 255.f; f[i * 4 + 3] = 1.f; }
            int mip = 0; void *a1[1] = { carr }, *a2[2] = { carr, &mip };
            BOOL ok = SkInv(sp ? sp : sp2, tex, sp ? a1 : a2) && SkApplyTex(tk, tex);
            if (ok && SkVerify(tex) != 0) { free(px); SkWrapClamp(tex); return nil; }
            [why appendString:@"SetPixels failed; "];
        }
    } else [why appendString:@"SetPixels missing; "];
    void *spx = IL2FindMethod(tk, "SetPixel", 3);
    if (px && spx) {
        SkGradient(px, w, h); BOOL all = YES;
        for (int y = 0; y < h && all; y++) for (int x = 0; x < w; x++) {
            const unsigned char *p = px + ((size_t)y * w + x) * 4; Col c = { p[0] / 255.f, p[1] / 255.f, p[2] / 255.f, 1.f };
            void *a[3] = { &x, &y, &c }; if (!SkInv(spx, tex, a)) { all = NO; break; }
        }
        if (all && SkApplyTex(tk, tex) && SkVerify(tex) != 0) { free(px); SkWrapClamp(tex); return nil; }
        [why appendString:@"SetPixel failed; "];
    } else [why appendString:@"SetPixel missing; "];
    free(px);
    return why.length ? why : @"unknown";
}
static void SkBoxRestore(void) {
    void *mst = MethodOn("UnityEngine", "UnityEngine", "Material", "set_mainTexture", 1);
    for (NSArray *e in gSkMats) { void *m = [e[0] pointerValue], *o = [e[1] pointerValue]; if (mst && UAlive(m) && UAlive(o)) { void *a[1] = { o }; SkInv(mst, m, a); } }
    [gSkMats removeAllObjects];
}
// the game's sky textures: skybox (day), skybox_morning, skybox_route66, sky_night_up (night). sky_night_down is the separate night ground dome and is left alone.
static BOOL SkIsSkyName(NSString *n) {
    NSString *l = n.lowercaseString;
    return [l isEqualToString:@"skybox"] || [l isEqualToString:@"skybox_morning"] || [l isEqualToString:@"skybox_route66"] || [l isEqualToString:@"sky_night_up"];
}
static void SkBoxTick(void) {
    void *mgt = MethodOn("UnityEngine", "UnityEngine", "Material", "get_mainTexture", 0), *mst = MethodOn("UnityEngine", "UnityEngine", "Material", "set_mainTexture", 1);
    if (!mgt || !mst) { if (gSkBox) gSkBoxMsg = @"Skybox rebuild: Material.mainTexture missing in this build"; return; }
    if (!gSkBox) { SkBoxRestore(); return; }   // OFF: put the game's own skybox texture back
    if (gSkTex && !UAlive(gSkTex)) { gSkTex = NULL; gSkBoxDirty = YES; gSkTexOK = NO; }
    if (!gSkTex) { gSkTex = SkNewTex(); gSkBoxDirty = YES; gSkTexOK = NO; }
    if (!gSkTex) { gSkBoxMsg = @"Skybox rebuild FAILED: couldn't create a texture"; return; }
    static CFAbsoluteTime lastBuild;
    if (gSkBoxDirty && SkStarsNow() && CFAbsoluteTimeGetCurrent() - lastBuild < 0.7) { /* big starry texture: at most one rebuild per 0.7 s while a slider is dragged */ }
    else if (gSkBoxDirty) {
        gSkBoxDirty = NO; lastBuild = CFAbsoluteTimeGetCurrent();
        NSString *why = SkFillTex(gSkTex);
        gSkTexOK = (why == nil);
        if (why) { gSkBoxMsg = [@"Skybox rebuild FAILED, game sky kept: " stringByAppendingString:why]; SkBoxRestore(); return; }
        gSkScanReq = YES;
    }
    if (!gSkTexOK) return;   // never put an unverified texture on the sky
    if (!gSkMats) gSkMats = [NSMutableArray array];
    for (NSArray *e in [gSkMats copy]) {   // every tick: keep the texture on the materials we already took over (a handful of calls)
        void *m = [e[0] pointerValue]; if (!UAlive(m)) { [gSkMats removeObject:e]; continue; }
        void *cur = Inv(mgt, m, NULL); if (cur != gSkTex) { void *a[1] = { gSkTex }; SkInv(mst, m, a); }
    }
    // Looking for the sky material is the expensive part, so it only runs on request, and 0.3 / 2 / 5 / 10 s after a scene change - never in a loop.
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); static const double kSched[4] = { 0.3, 2.0, 5.0, 10.0 };
    BOOL due = gSkScanReq;
    if (!due && gSkSchedI < 4 && now - gSkSceneT >= kSched[gSkSchedI]) { due = YES; gSkSchedI++; }
    if (!due) return; gSkScanReq = NO;
    if (!gSkSeen) gSkSeen = [NSMutableSet set];
    void *ty = TypeObj("UnityEngine", "UnityEngine", "Material"), *fm = MethodOn("UnityEngine", "UnityEngine", "Resources", "FindObjectsOfTypeAll", 1);
    void *hp = MethodOn("UnityEngine", "UnityEngine", "Material", "HasProperty", 1), *gn = MethodOn("UnityEngine", "UnityEngine", "Object", "get_name", 0);
    if (!ty || !fm || !hp || !gn) return;
    void *fa[1] = { ty }; void *arr = Inv(fm, NULL, fa); long long n = 0;
    if (arr && SafeRead((char *)arr + 0x18, &n, 8) && n > 0 && n <= 20000) {
        void *prop = gIL2.string_new("_MainTex");
        NSMutableSet *have = [NSMutableSet set]; for (NSArray *e in gSkMats) [have addObject:e[0]];
        for (long long i = 0; i < n; i++) {
            void *m = ArrAt(arr, i); if (!m || !UAlive(m)) continue;
            NSValue *mv = [NSValue valueWithPointer:m]; if ([have containsObject:mv] || [gSkSeen containsObject:mv]) continue;
            void *pa[1] = { prop }; void *hb = Inv(hp, m, pa); unsigned char has = 0;
            if (!hb || !SafeRead((char *)hb + 0x10, &has, 1) || !has) { [gSkSeen addObject:mv]; continue; }
            void *t = Inv(mgt, m, NULL); if (!t || t == gSkTex || !UAlive(t)) { [gSkSeen addObject:mv]; continue; }
            NSString *nm = ReadMStr(Inv(gn, t, NULL));
            if (!nm || !SkIsSkyName(nm)) { [gSkSeen addObject:mv]; continue; }
            [gSkMats addObject:@[mv, [NSValue valueWithPointer:t]]];
            void *a[1] = { gSkTex }; SkInv(mst, m, a);
        }
    }
    gSkBoxMsg = gSkMats.count ? [NSString stringWithFormat:@"Skybox applied and verified - on %lu sky material(s)", (unsigned long)gSkMats.count]
                              : @"Skybox texture built and verified, but nothing in this scene uses one of the game's sky textures (this map has a different sky)";
}
static void SkyTick(void) {   // called every 0.1 s from Enforce
    if (gVer != 656 || !IL2Ready()) return;
    if (!(gSkFog || gSkFogAuto || gSkAmb || gSkSun || gSkBox || gSkApplied || gSkMats.count || gSkLights.count)) return;
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent(); BOOL scene = NO;
    void *cam = MainCam();
    if (cam && cam != gSkCam) {   // new scene = new main camera: its own values are on screen now, capture them before writing
        gSkCam = cam; gSkCap = 0; scene = YES; gSkSceneT = now; gSkSchedI = 0; gSkHAt = 0; [gSkSeen removeAllObjects];
    }
    unsigned want = ((gSkFog || gSkFogAuto) ? 1u : 0u) | (gSkAmb ? 2u : 0u);
    if (want) {
        SkHEnumStep();
        if (scene || now - gSkHAt > 4.0) { if (gSkHCls.count) SkHRebuild(); else gSkHAt = now; }
    }
    for (unsigned g = 1; g <= 2; g <<= 1) {
        if (want & g) { if (!(gSkCap & g)) { SkCapture(g); gSkCap |= g; } SkApply(g); gSkApplied |= g; }
        else if (gSkApplied & g) { if (gSkCap & g) SkRestore(g); else SkGameRestore((int)g); gSkApplied &= ~g; }
    }
    SkSunTick(scene);
    SkBoxTick();
}
// Every display frame (from the CADisplayLink in OEOpener): colour / density / ambient through the direct icalls + the game's own script fields. Waits for SkyTick to
// have noticed a scene change first, so the new scene's own values are captured before we overwrite them.
static void SkFrameTick(void) {
    if (!gSkApplied || gVer != 656) return;
    void *cam = MainCam(); if (!cam || cam != gSkCam) return;
    if (gSkApplied & 1) {
        ICALL(fc, "UnityEngine.RenderSettings::INTERNAL_set_fogColor"); if (fc) ((void (*)(Col *))fc)(&gSkFC);
        if (gSkFVals) { ICALL(fd, "UnityEngine.RenderSettings::set_fogDensity"); if (fd) ((void (*)(float))fd)(gSkFD); }
    }
    if (gSkApplied & 2) { ICALL(fa, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); if (fa) ((void (*)(Col *))fa)(&gSkAC); }
    SkHFrame();
}
static NSString *SkyDiag(void) {
    if (gVer != 656 || !IL2Ready()) return @"Sky diagnostics: 6.5.6 + reflection needed";
    static const char *rs[] = { "set_fogColor", "set_fogDensity", "set_fogStartDistance", "set_fogEndDistance", "set_ambientLight", "set_fog", "set_fogMode", "set_ambientMode",
        "set_ambientSkyColor", "set_haloStrength", "set_flareStrength", "set_reflectionIntensity", NULL };
    NSMutableString *s = [NSMutableString stringWithString:@"RenderSettings: "];
    for (int i = 0; rs[i]; i++) [s appendFormat:@"%s %s, ", rs[i] + 4, SkM(rs[i], 1) ? "yes" : "NO"];
    void *tk = SkTexK();
    [s appendFormat:@"| Texture2D: LoadImage %s, SetPixels %s, SetPixels32 %s, GetPixels32 %s | Light.intensity %s",
        (tk && (IL2FindMethod(tk, "LoadImage", 1) || IL2FindMethod(tk, "LoadImage", 2))) ? "yes" : "NO", (tk && (IL2FindMethod(tk, "SetPixels", 1) || IL2FindMethod(tk, "SetPixels", 2))) ? "yes" : "NO",
        (tk && (IL2FindMethod(tk, "SetPixels32", 1) || IL2FindMethod(tk, "SetPixels32", 2))) ? "yes" : "NO",
        (tk && (IL2FindMethod(tk, "GetPixels32", 0) || IL2FindMethod(tk, "GetPixels32", 1))) ? "yes" : "NO",
        MethodOn("UnityEngine", "UnityEngine", "Light", "set_intensity", 1) ? "yes" : "NO"];
    float fv = 0; Col c;
    if (SkGetRaw("RenderSettings", "get_fogDensity", &fv, 4)) [s appendFormat:@"| fog density now %.4g ", fv];
    if (SkGetRaw("RenderSettings", "get_fogStartDistance", &fv, 4)) [s appendFormat:@"start %.4g ", fv];
    if (SkGetRaw("RenderSettings", "get_fogEndDistance", &fv, 4)) [s appendFormat:@"end %.4g ", fv];
    if (SkGetRaw("RenderSettings", "get_fogColor", &c, sizeof(Col))) [s appendFormat:@"colour %.2f/%.2f/%.2f (we want %.2f/%.2f/%.2f) ", c.r, c.g, c.b, gSkFC.r, gSkFC.g, gSkFC.b];
    if (SkGetRaw("RenderSettings", "get_ambientLight", &c, sizeof(Col))) [s appendFormat:@"| ambient now %.2f/%.2f/%.2f (we want %.2f/%.2f/%.2f) ", c.r, c.g, c.b, gSkAC.r, gSkAC.g, gSkAC.b];
    [s appendFormat:@"| game fog-script classes found: %lu%@", (unsigned long)gSkHCls.count, gSkEnumDone ? @"" : @" (still scanning)"];
    for (NSArray *ce in gSkHCls) { void *k = [ce[0] pointerValue]; const char *cn = k ? gIL2.class_get_name(k) : NULL; [s appendFormat:@" [%s: %lu field(s)]", cn ?: "?", (unsigned long)[ce[1] count]]; }
    [s appendFormat:@" | live holder fields: %d", gSkHWn];
    [s appendFormat:@" | template %d | stars %@ | sun lights held: %lu | skybox materials taken over: %lu | texture %s | %@", gSkTpl, SkStarsNow() ? @"on" : @"off", (unsigned long)gSkLights.count, (unsigned long)gSkMats.count, gSkTexOK ? "verified" : "not ready", gSkBoxMsg];
    return s;
}

static void OEEmoteTick(void);
static void AxTick(void);   // v24: defined with the Accessibility engine further down
static void AntiFireTick(void); static void WkTick(void); static void OgTick(void);   // v25: defined with the Weapon Lab engine further down
static void Enforce(void) {
    static int tick;
    for (int m = 0; m < 3; m++) if (gMod[m].on) FApply(&gMod[m], gMod[m].val);
    if (gGod) GodTick();
    NoFallTick();
    ImmunTick();
    BulldozeTick();
    IceWaterTick();
    InvisTick();
    FOVTick();
    AxTick();   // v24: aspect ratio / stretched look
    AntiFireTick(); WkTick(); OgTick();   // v25: anti-fire + Weapon Lab
    StealTick();
    tick++;
    if (tick % 3 == 0) EnemyScaleTick();
    InfRangeTick();   // v21.5
    TelekillScan();
    AkimboTick();       // v20.2
    HideControlsTick(); HideGameCrosshairTick();
    BroadcastTick();
    PhotonHostTick(); PhChatTick();   // v21.9
    OEEmoteTick();
    DevTick();   // v22.0
    OwnCarsTick();   // v22.12
    SkyTick();   // v22.15
}

static NSString *NewMsg(NSString *n, BOOL on) {
    if (!on) return [n stringByAppendingString:@" OFF"];
    if ([n hasPrefix:@"No fall"] && L.fallMin < 0) return @"No fall damage: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Anti-water"] && L.waterWalk <= 0) return @"Anti-water: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Invisibility"] && gInvisBad) return @"Invisibility: playerMesh isn't a renderer on this build";
    if ([n hasPrefix:@"Invisibility"] && L.rendererField < 0) return @"Invisibility: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Car jump"] && (L.carJumpBase < 0 || L.carJumpOff < 0)) return @"Car jump height: not mapped for 4.4.1 yet";
    if ([n hasPrefix:@"Vehicle speed"] && (L.carJumpBase < 0 || L.carSpeedOff < 0)) return @"Vehicle speed: not mapped for 4.4.1 yet";
    if (([n hasPrefix:@"Titan"] || [n hasPrefix:@"Lock respawn"]) && gVer != 656 && ![n hasPrefix:@"Lock"]) return [n stringByAppendingString:@": 6.5.6 only"];
    if ([n hasPrefix:@"Titan"] && !CurTitan()) return [n stringByAppendingString:@" ON - applies while you are driving a Titan"];
    if ([n hasPrefix:@"Vehicle speed"] && !CurCar()) return @"Vehicle speed ON - applies while you are driving a car";
    if ([n hasPrefix:@"Vehicle speed"] && !PhysOK()) return @"Vehicle speed ON - limits lifted, but the gas push needs the newer build";
    if ([n hasPrefix:@"FOV"] && gFOV >= 0 && !IcallAddr("UnityEngine.Camera::set_fieldOfView")) return @"FOV: not mapped for 4.4.1 yet";
    if (!MyPlayer()) return [n stringByAppendingString:@" ON - no player yet, start a mission"];
    if (gImmunBad && ([n hasPrefix:@"Anti-freeze"] || [n hasPrefix:@"Anti-snow"])) return [n stringByAppendingString:@" ON - but the watcher layout check failed"];
    return [n stringByAppendingString:@" ON"];
}

static void *gCollider; static BOOL gColOn = YES;
static NSMutableArray *gUndo, *gHidden;
typedef struct { void *t; V3 p, s; Q4 r; } Snap;
static void Push(void *t) {
    if (!gUndo) gUndo = [NSMutableArray array];
    Snap s = { t, GetPos(t), GetScale(t), GetRot(t) };
    [gUndo addObject:[NSData dataWithBytes:&s length:sizeof s]];
    if (gUndo.count > 40) [gUndo removeObjectAtIndex:0];
}
static BOOL Pick(CGPoint p, void **outT) {
    void *cam = MainCam(); if (!cam) return NO;
    ICALL(s2r, "UnityEngine.Camera::INTERNAL_CALL_ScreenPointToRay");
    ICALL(rc, "UnityEngine.Physics::INTERNAL_CALL_Internal_Raycast");
    if (!s2r || !rc) return NO;
    float sx = (float)ScreenW() / UIScreen.mainScreen.bounds.size.width;
    float sy = (float)ScreenH() / UIScreen.mainScreen.bounds.size.height;
    V3 sp = { (float)(p.x * sx), (float)(ScreenH() - p.y * sy), 0 };
    Ray ray; RaycastHit hit; memset(&hit, 0, sizeof hit);
    ((void (*)(void *, V3 *, Ray *))s2r)(cam, &sp, &ray);
    BOOL ok = ((BOOL (*)(V3 *, V3 *, RaycastHit *, float, int, int))rc)(&ray.origin, &ray.dir, &hit, 1000.f, -1, 2);
    if (!ok || !hit.collider) return NO;
    gCollider = hit.collider; gColOn = YES;
    *outT = GetTransform(hit.collider);
    return *outT != NULL;
}

static UIColor *RGB(int h) { return [UIColor colorWithRed:((h >> 16) & 255) / 255.0 green:((h >> 8) & 255) / 255.0 blue:(h & 255) / 255.0 alpha:1]; }

// ===================== v20.2: PLAYER + POI TELEPORTS (Edit tab) =====================
// Player teleport: you are put 1.5 m above that player's position (Undo on the Edit tab brings you back).
// POI teleport: the scene's active Transforms are searched for object NAMES that belong to the landmark (kPOI keywords, matched on word boundaries,
//   UI/texture-like names skipped). Then every live spawn point (SpawnPoint* script objects, objects named *spawn*, and the children of containers called
//   *spawnpoints* / respawnPointsPlayer) is ranked by its distance to the nearest landmark object, and you are put on the nearest one.
//   If the landmark exists but no spawn point is known you are put on the landmark itself; if the landmark isn't in the loaded map you are told so.
#define NPOI 12
static const struct { const char *label; const char *kw[8]; } kPOI[NPOI] = {   // a leading '=' means the whole word must match
    { "Port",                   { "=port", "harbor", "harbour", "=dock", "docks", "=pier", "seaport", NULL } },
    { "Statue",                 { "statue", "liberty", NULL } },
    { "Hospital",               { "hospital", NULL } },
    { "China Town",             { "chinatown", "china", "chinese", NULL } },
    { "Beach",                  { "beach", NULL } },
    { "Police Station",         { "policestation", "police_station", "police station", "=police", NULL } },
    { "Fire Station",           { "firestation", "fire_station", "fire station", "firehouse", "firedep", "fire_dep", NULL } },
    { "Base",                   { "=base", "militarybase", "military_base", "army", NULL } },
    { "Carrier",                { "carrier", "aircraft", NULL } },
    { "Construction Site",      { "construction", "construct", "building_site", NULL } },
    { "Stadium",                { "stadium", NULL } },
    { "Zombie Land (Old City)", { "zombieland", "zombie_land", "zombie land", "oldcity", "old_city", "old city", "oldtown", NULL } },
};
static BOOL POIExcluded(NSString *lo) {
    static NSString *bad[] = { @"texture", @"material", @"label", @"stats", @"marker", @"result", @"icon", @"minimap", @"button", @"text", @"panel", @"window",
        @"canvas", @"kills", @"sprite", @"audio", @"sound", @"music", @"particle", @"effect", @"gui", @"hud" };
    for (size_t i = 0; i < sizeof bad / sizeof *bad; i++) if ([lo containsString:bad[i]]) return YES;
    return NO;
}
static BOOL POIWordAt(NSString *lo, NSString *kw, BOOL strict) {
    NSUInteger from = 0;
    while (from < lo.length) {
        NSRange r = [lo rangeOfString:kw options:0 range:NSMakeRange(from, lo.length - from)];
        if (r.location == NSNotFound) return NO;
        unichar lc = r.location ? [lo characterAtIndex:r.location - 1] : 0;
        BOOL lok = r.location == 0 || !(lc >= 'a' && lc <= 'z');
        unichar rc = NSMaxRange(r) < lo.length ? [lo characterAtIndex:NSMaxRange(r)] : 0;
        BOOL rok = !strict || NSMaxRange(r) >= lo.length || !(rc >= 'a' && rc <= 'z');
        if (lok && rok) return YES;
        from = r.location + 1;
    }
    return NO;
}
static BOOL POIMatch(NSString *lo, int poi) {
    for (int k = 0; k < 8 && kPOI[poi].kw[k]; k++) {
        const char *w = kPOI[poi].kw[k]; BOOL strict = (w[0] == '='); if (strict) w++;
        if (POIWordAt(lo, [NSString stringWithUTF8String:w], strict)) return YES;
    }
    return NO;
}
static BOOL PosOK(V3 p) { return p.x == p.x && p.y == p.y && p.z == p.z && fabsf(p.x) < 1e5f && fabsf(p.y) < 1e5f && fabsf(p.z) < 1e5f; }
// spawn list entries: @[name, x, y, z]
static NSArray *SpawnEntry(NSString *n, V3 p) { return @[n, @(p.x), @(p.y), @(p.z)]; }
static void GatherSpawns(NSMutableArray *out, void *tarr, long long tn) {
    void *arr = NULL; long long n = LiveActive(&arr);
    for (long long i = 0; i < n && arr; i++) {   // 1) live SpawnPoint* script objects
        void *o = ArrAt(arr, i); if (!o || !SafeObj(o) || !KindOfPrefix(o, "SpawnPoint")) continue;
        void *t = GetTransform(o); if (!t) continue; V3 p = GetPos(t); if (!PosOK(p)) continue;
        [out addObject:SpawnEntry(NameOf(GOOf(o)), p)];
    }
    static NSString *skip[] = { @"titan", @"texture", @"car", @"bonus", @"mob", @"ball", @"pickup", @"item", @"gun", @"chase", @"zombiezone", @"text", @"bot", @"npc",
        @"sample", @"particle", @"effect", @"label", @"icon", @"stars", @"coin", @"cash", @"money", @"ui" };
    for (long long i = 0; i < tn && tarr; i++) {   // 2) objects named like a spawn point, or the children of a spawn-point container
        void *t = ArrAt(tarr, i); if (!t) continue;
        NSString *lo = NameOf(GOOf(t)).lowercaseString;
        if (![lo containsString:@"spawn"]) continue;
        BOOL bad = NO; for (size_t k = 0; k < sizeof skip / sizeof *skip; k++) if ([lo containsString:skip[k]]) { bad = YES; break; }
        if (bad) continue;
        if ([lo containsString:@"points"]) {   // container: use its children
            void *carr = NULL; long long cn = CompsInChildren(t, "UnityEngine", "UnityEngine", "Transform", &carr);
            for (long long j = 0; j < cn && j < 400 && carr; j++) {
                void *c = ArrAt(carr, j); if (!c || c == t) continue;
                V3 p = GetPos(c); if (PosOK(p)) [out addObject:SpawnEntry(NameOf(GOOf(c)), p)];
            }
        } else { V3 p = GetPos(t); if (PosOK(p)) [out addObject:SpawnEntry(NameOf(GOOf(t)), p)]; }
    }
}
// anchors[poi] = array of @[name, x, y, z]
static void GatherAnchors(NSMutableArray *anchors, void *tarr, long long tn) {
    for (int i = 0; i < NPOI; i++) [anchors addObject:[NSMutableArray array]];
    for (long long i = 0; i < tn && tarr; i++) {
        void *t = ArrAt(tarr, i); if (!t) continue;
        NSString *lo = NameOf(GOOf(t)).lowercaseString;
        if ([lo isEqualToString:@"?"] || POIExcluded(lo)) continue;
        for (int poi = 0; poi < NPOI; poi++) {
            if (!POIMatch(lo, poi)) continue;
            V3 p = GetPos(t); if (PosOK(p)) [anchors[poi] addObject:SpawnEntry(lo, p)];
        }
    }
}
static NSString *POITeleport(int poi) {
    if (gVer != 656 || !IL2Ready()) return @"POI teleports are 6.5.6 only";
    void *me = MyPlayer(); void *mt = me ? GetTransform(me) : NULL;
    if (!mt) return @"No player yet - join a match first";
    void *tarr = NULL; long long tn = FindAll("Transform", &tarr);
    if (tn <= 0) return @"Couldn't read the scene objects";
    NSMutableArray *anchors = [NSMutableArray array]; GatherAnchors(anchors, tarr, tn);
    NSArray *an = anchors[poi]; const char *label = kPOI[poi].label;
    if (!an.count) return [NSString stringWithFormat:@"%s: no object with that name in the loaded map - are you in the right map? (POI diagnostics)", label];
    // v20.4: teleport to the landmark NEAREST TO YOU. The old "nearest generic spawn point" match was unreliable - this map only
    // has 2-3 generic test spawn markers scene-wide (see POI diagnostics), not one per landmark.
    V3 mp = GetPos(mt); float best = 1e30f; NSArray *ba = nil;
    for (NSArray *a in an) {
        float dx = [a[1] floatValue] - mp.x, dy = [a[2] floatValue] - mp.y, dz = [a[3] floatValue] - mp.z, d = dx*dx + dy*dy + dz*dz;
        if (d < best) { best = d; ba = a; }
    }
    V3 dest = { [ba[1] floatValue], [ba[2] floatValue] + 2.f, [ba[3] floatValue] };
    Push(mt); SetPos(mt, dest);
    return [NSString stringWithFormat:@"Teleported to %s (%lu landmark object(s) found - nearest one picked)", label, (unsigned long)an.count];
}
static NSString *POIDiag(void) {
    if (gVer != 656 || !IL2Ready()) return @"POI diagnostics: 6.5.6 only";
    void *tarr = NULL; long long tn = FindAll("Transform", &tarr);
    if (tn <= 0) return @"POI diagnostics: couldn't read the scene objects";
    NSMutableArray *anchors = [NSMutableArray array]; GatherAnchors(anchors, tarr, tn);
    NSMutableArray *sp = [NSMutableArray array]; GatherSpawns(sp, tarr, tn);
    NSMutableString *s = [NSMutableString stringWithFormat:@"scene transforms: %lld | spawn points: %lu", tn, (unsigned long)sp.count];
    for (int i = 0; i < 3 && i < (int)sp.count; i++) [s appendFormat:@" (%@ @ %.0f,%.0f,%.0f)", sp[i][0], [sp[i][1] floatValue], [sp[i][2] floatValue], [sp[i][3] floatValue]];
    [s appendString:@" | landmarks: "];
    for (int i = 0; i < NPOI; i++) {
        NSArray *a = anchors[i]; [s appendFormat:@"%s=%lu", kPOI[i].label, (unsigned long)a.count];
        if (a.count) [s appendFormat:@" (e.g. %@)", a[0][0]];
        [s appendString:@", "];
    }
    return s;
}
static NSString *TeleportToPlayer(void *pb, void *k) {
    void *k2 = NULL;
    if (!pb || !SafeRead(pb, &k2, 8) || k2 != k) return @"That player left - tap Refresh";
    void *me = MyPlayer(); void *mt = me ? GetTransform(me) : NULL; void *pt = GetTransform(pb);
    if (!mt || !pt) return @"No player yet - join a match first";
    V3 p = GetPos(pt); if (!PosOK(p)) return @"Couldn't read that player's position";
    Push(mt); p.y += 1.5f; SetPos(mt, p);
    return [NSString stringWithFormat:@"Teleported to %@", PlayerLabel(pb)];
}

// ===================== THEME SYSTEM (6 named themes + custom hex) =====================
// 0 = Dark (default), 1 = Light, 2 = Navy, 3 = Red, 4 = Purple, 5 = Green, 6 = Custom (typed hex code)
#define TH_DARK 0
#define TH_LIGHT 1
#define TH_NAVY 2
#define TH_RED 3
#define TH_PURPLE 4
#define TH_GREEN 5
#define TH_CUSTOM 6
static int gTheme = 0;
static unsigned int gCustomHex = 0x2B4A8B;   // last-applied custom hex color, persisted
#define TH_RGBOUT 7
#define TH_CAMO 8
#define TH_RAINSHIFT 9
#define TH_AURORA 10
#define TH_INFERNO 11
#define TH_MATRIX 12
#define TH_CYBER 13
#define NTHEMES 14
static NSString *const kThemeNames[NTHEMES] = { @"Dark", @"Light", @"Navy", @"Red", @"Purple", @"Green", @"Custom (hex)",
    @"RGB Outline", @"Woodland Camo", @"Rainbow Shift", @"Aurora", @"Inferno", @"Matrix", @"Cyber Neon" };
static UIColor *HexColor(unsigned int h) { return RGB((int)h); }
// Blends a custom hex color toward near-black by `amt` (0..1) so menu surfaces stay dark and readable regardless of the hex chosen.
static UIColor *BlendDark(unsigned int hex, CGFloat amt) {
    int r = (hex >> 16) & 255, g = (hex >> 8) & 255, b = hex & 255;
    CGFloat base = 10.0; // near-black floor so text stays readable even with amt small
    CGFloat rr = MIN(255.0, base + r * amt * 0.30);
    CGFloat gg = MIN(255.0, base + g * amt * 0.30);
    CGFloat bb = MIN(255.0, base + b * amt * 0.30);
    return [UIColor colorWithRed:rr / 255.0 green:gg / 255.0 blue:bb / 255.0 alpha:1];
}
static CGFloat Luma(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0; [c getRed:&r green:&g blue:&b alpha:&a];
    return 0.299 * r + 0.587 * g + 0.114 * b;
}
// Always-readable text/icon color for whatever sits on top of `bg` (used for the top bar, which is always the theme's accent color).
static UIColor *ContrastOn(UIColor *bg) { return Luma(bg) > 0.6 ? RGB(0x14151A) : UIColor.whiteColor; }
static CGFloat gPhase;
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
static UIColor *cBg(void) {
    { UIColor *e = ThemeExt(0); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xF2F3F7);
        case TH_NAVY: return RGB(0x0A1220);
        case TH_RED: return RGB(0x1A0E0E);
        case TH_PURPLE: return RGB(0x160E1F);
        case TH_GREEN: return RGB(0x0E1A12);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.22);
        default: return RGB(0x101312);
    }
}
static UIColor *cSide(void) {
    { UIColor *e = ThemeExt(1); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xE7E9F0);
        case TH_NAVY: return RGB(0x0F1A2E);
        case TH_RED: return RGB(0x241212);
        case TH_PURPLE: return RGB(0x1F1429);
        case TH_GREEN: return RGB(0x14241A);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.32);
        default: return RGB(0x181B1A);
    }
}
static UIColor *cBox(void) {
    { UIColor *e = ThemeExt(2); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xFFFFFF);
        case TH_NAVY: return RGB(0x16233C);
        case TH_RED: return RGB(0x331818);
        case TH_PURPLE: return RGB(0x2A1B3A);
        case TH_GREEN: return RGB(0x1C3224);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.42);
        default: return RGB(0x1F2024);
    }
}
static UIColor *cTxt(void) {
    { UIColor *e = ThemeExt(3); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0x53586A);
        case TH_NAVY: return RGB(0x7C8FAE);
        case TH_RED: return RGB(0xB58A8A);
        case TH_PURPLE: return RGB(0xAE9AC2);
        case TH_GREEN: return RGB(0x9AC2A8);
        case TH_CUSTOM: return RGB(0x9AA3B5);
        default: return RGB(0x8A8F9C);
    }
}
static __attribute__((unused)) UIColor *cSel(void) {
    { UIColor *e = ThemeExt(4); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xDDE1EE);
        case TH_NAVY: return RGB(0x1C2C4A);
        case TH_RED: return RGB(0x3A1A1A);
        case TH_PURPLE: return RGB(0x33224A);
        case TH_GREEN: return RGB(0x223A2C);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.55);
        default: return RGB(0x25262B);
    }
}
static UIColor *cThumb(void) {
    { UIColor *e = ThemeExt(5); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0xC3C8D6);
        case TH_NAVY: return RGB(0x2E4468);
        case TH_RED: return RGB(0x5C2424);
        case TH_PURPLE: return RGB(0x4A3268);
        case TH_GREEN: return RGB(0x32573E);
        case TH_CUSTOM: return BlendDark(gCustomHex, 0.75);
        default: return RGB(0x3A3C45);
    }
}
static UIColor *cAccent(void) {
    { UIColor *e = ThemeExt(6); if (e) return e; }
    switch (gTheme) {
        case TH_LIGHT: return RGB(0x2F6BFF);
        case TH_NAVY: return RGB(0x2F6BFF);
        case TH_RED: return RGB(0xC0392B);
        case TH_PURPLE: return RGB(0x8E44AD);
        case TH_GREEN: return RGB(0x27AE60);
        case TH_CUSTOM: return HexColor(gCustomHex);
        default: return RGB(0x2B4A8B);
    }
}
static __attribute__((unused)) UIColor *cTitle(void) { UIColor *e = ThemeExt(7); return e ?: cAccent(); }
// v21.1: blend two real (non-pattern) colours; falls back to `a`.
static UIColor *OEMix(UIColor *a, UIColor *b, CGFloat t) {
    CGFloat r1 = 0, g1 = 0, b1 = 0, a1 = 0, r2 = 0, g2 = 0, b2 = 0, a2 = 0;
    if (![a getRed:&r1 green:&g1 blue:&b1 alpha:&a1] || ![b getRed:&r2 green:&g2 blue:&b2 alpha:&a2]) return a;
    return [UIColor colorWithRed:r1 + (r2 - r1) * t green:g1 + (g2 - g1) * t blue:b1 + (b2 - b1) * t alpha:1];
}
static UIImage *ThumbImg(void) {
    static UIImage *im;
    if (!im) {
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(12, 24), NO, 0); [RGB(0x3A3C45) setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 12, 24) cornerRadius:6] fill];
        im = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
    }
    return im;
}

@interface OEBorder : UIView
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
@interface OECrosshair : UIView
@property (nonatomic) int style; @property (nonatomic, strong) UIColor *color;
- (void)redraw;
@end
#define XH_COUNT 26
@implementation OECrosshair
- (void)redraw {
    for (CALayer *l in [self.layer.sublayers copy]) [l removeFromSuperlayer];
    CGFloat c = self.bounds.size.width / 2;
    UIBezierPath *p = [UIBezierPath bezierPath];   // stroked lines / rings
    UIBezierPath *d = [UIBezierPath bezierPath];   // filled dots / solid shapes
#define XL(x1, y1, x2, y2) do { [p moveToPoint:CGPointMake(c + (x1), c + (y1))]; [p addLineToPoint:CGPointMake(c + (x2), c + (y2))]; } while (0)
#define XR(r) [p appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(c - (r), c - (r), 2 * (r), 2 * (r))]]
#define XD(r) [d appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(c - (r), c - (r), 2 * (r), 2 * (r))]]
#define XDAT(x, y, r) [d appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(c + (x) - (r), c + (y) - (r), 2 * (r), 2 * (r))]]
    switch (self.style) {
        case 0: XD(2); break;   // Dot
        case 1: XL(-10,0,-3,0); XL(3,0,10,0); XL(0,-10,0,-3); XL(0,3,0,10); break;   // Cross (gap)
        case 2: XR(8); break;   // Circle
        case 3: XR(8); XD(1.5); break;   // Circle + dot
        case 4: XL(-10,0,10,0); XL(0,0,0,10); break;   // T-shape
        case 5: XL(-6,0,6,0); XL(0,-6,0,6); break;   // Tight cross
        case 6: XL(-16,0,-6,0); XL(6,0,16,0); XL(0,-16,0,-6); XL(0,6,0,16); break;   // Wide cross
        case 7: XL(-7,-7,-2,-2); XL(2,2,7,7); XL(7,-7,2,-2); XL(-2,2,-7,7); break;   // X mark
        case 8:   // 4 corner brackets
            [p moveToPoint:CGPointMake(c-10,c-10)]; [p addLineToPoint:CGPointMake(c-4,c-10)]; [p addLineToPoint:CGPointMake(c-10,c-4)]; [p closePath];
            [p moveToPoint:CGPointMake(c+10,c-10)]; [p addLineToPoint:CGPointMake(c+4,c-10)]; [p addLineToPoint:CGPointMake(c+10,c-4)]; [p closePath];
            [p moveToPoint:CGPointMake(c-10,c+10)]; [p addLineToPoint:CGPointMake(c-4,c+10)]; [p addLineToPoint:CGPointMake(c-10,c+4)]; [p closePath];
            [p moveToPoint:CGPointMake(c+10,c+10)]; [p addLineToPoint:CGPointMake(c+4,c+10)]; [p addLineToPoint:CGPointMake(c+10,c+4)]; [p closePath]; break;
        case 9: XD(1); break;   // Micro dot
        // ---- v23.7 tryhard set ----
        case 10: XL(-12,0,-4,0); XL(4,0,12,0); XL(0,-12,0,-4); XL(0,4,0,12); XD(1.5); break;   // Dot + ticks
        case 11: XL(-10,-10,-4,-4); XL(4,4,10,10); XL(10,-10,4,-4); XL(-4,4,-10,10); XD(1.5); break;   // X + dot
        case 12:   // Sniper scope: long cross, ring, mil ticks, dot
            XL(-26,0,-5,0); XL(5,0,26,0); XL(0,-26,0,-5); XL(0,5,0,26); XR(15); XD(1);
            XL(-10,-3,-10,3); XL(10,-3,10,3); XL(-19,-3,-19,3); XL(19,-3,19,3); XL(-3,-10,3,-10); XL(-3,10,3,10); XL(-3,-19,3,-19); XL(-3,19,3,19); break;
        case 13: XR(5); XR(11); XD(1); break;   // Double ring
        case 14:   // Diamond
            [p moveToPoint:CGPointMake(c,c-11)]; [p addLineToPoint:CGPointMake(c+11,c)]; [p addLineToPoint:CGPointMake(c,c+11)]; [p addLineToPoint:CGPointMake(c-11,c)]; [p closePath]; XD(1.3); break;
        case 15:   // Chevron
            [p moveToPoint:CGPointMake(c-9,c+2)]; [p addLineToPoint:CGPointMake(c,c-8)]; [p addLineToPoint:CGPointMake(c+9,c+2)];
            [p moveToPoint:CGPointMake(c-9,c+9)]; [p addLineToPoint:CGPointMake(c,c-1)]; [p addLineToPoint:CGPointMake(c+9,c+9)]; XD(1.2); break;
        case 16: XDAT(-9,0,1.8); XDAT(9,0,1.8); XDAT(0,-9,1.8); XDAT(0,9,1.8); XD(1); break;   // Four dots
        case 17:   // Hex ring + dot
            for (int i = 0; i < 6; i++) { CGFloat a = (CGFloat)i * (CGFloat)M_PI / 3.f + (CGFloat)M_PI / 6.f; CGPoint q = CGPointMake(c + 12 * cosf((float)a), c + 12 * sinf((float)a)); if (i == 0) [p moveToPoint:q]; else [p addLineToPoint:q]; }
            [p closePath]; XD(1.5); break;
        case 18:   // Tactical ring with 8 outer ticks
            XR(9); for (int i = 0; i < 8; i++) { CGFloat a = (CGFloat)i * (CGFloat)M_PI / 4.f; XL(12 * cosf((float)a), 12 * sinf((float)a), 18 * cosf((float)a), 18 * sinf((float)a)); } XD(1.2); break;
        case 19:   // Triangle + dot
            [p moveToPoint:CGPointMake(c,c-10)]; [p addLineToPoint:CGPointMake(c+9,c+6)]; [p addLineToPoint:CGPointMake(c-9,c+6)]; [p closePath]; XD(1.3); break;
        case 20:   // Arrows pointing in (solid)
            [d moveToPoint:CGPointMake(c-5,c-17)]; [d addLineToPoint:CGPointMake(c+5,c-17)]; [d addLineToPoint:CGPointMake(c,c-8)]; [d closePath];
            [d moveToPoint:CGPointMake(c-5,c+17)]; [d addLineToPoint:CGPointMake(c+5,c+17)]; [d addLineToPoint:CGPointMake(c,c+8)]; [d closePath];
            [d moveToPoint:CGPointMake(c-17,c-5)]; [d addLineToPoint:CGPointMake(c-17,c+5)]; [d addLineToPoint:CGPointMake(c-8,c)]; [d closePath];
            [d moveToPoint:CGPointMake(c+17,c-5)]; [d addLineToPoint:CGPointMake(c+17,c+5)]; [d addLineToPoint:CGPointMake(c+8,c)]; [d closePath]; break;
        case 21: XR(12); XL(-12,0,-5,0); XL(5,0,12,0); XL(0,-12,0,-5); XL(0,5,0,12); XD(1.2); break;   // Ring + cross
        case 22: XR(7); XL(-20,0,-10,0); XL(10,0,20,0); XL(0,-20,0,-10); XL(0,10,0,20); break;   // Ring + long cross
        case 23:   // Star (8 points)
            for (int i = 0; i < 8; i++) { CGFloat a = (CGFloat)i * (CGFloat)M_PI / 4.f, r2 = (i % 2 == 0) ? 15.f : 9.f; XL(3 * cosf((float)a), 3 * sinf((float)a), r2 * cosf((float)a), r2 * sinf((float)a)); } break;
        case 24:   // Square brackets + dot
            [p moveToPoint:CGPointMake(c-6,c-11)]; [p addLineToPoint:CGPointMake(c-12,c-11)]; [p addLineToPoint:CGPointMake(c-12,c+11)]; [p addLineToPoint:CGPointMake(c-6,c+11)];
            [p moveToPoint:CGPointMake(c+6,c-11)]; [p addLineToPoint:CGPointMake(c+12,c-11)]; [p addLineToPoint:CGPointMake(c+12,c+11)]; [p addLineToPoint:CGPointMake(c+6,c+11)]; XD(1.5); break;
        case 25: XR(4); XR(9); XR(15); XL(-20,0,-15,0); XL(15,0,20,0); XL(0,-20,0,-15); XL(0,15,0,20); XD(1); break;   // Radar
    }
#undef XL
#undef XR
#undef XD
#undef XDAT
    // dark outline under everything so it stays readable on any background
    CAShapeLayer *ol = [CAShapeLayer layer]; ol.path = p.CGPath; ol.fillColor = nil; ol.strokeColor = [UIColor colorWithWhite:0 alpha:0.6].CGColor; ol.lineWidth = 4; ol.lineCap = kCALineCapRound; ol.lineJoin = kCALineJoinRound;
    CAShapeLayer *od = [CAShapeLayer layer]; od.path = d.CGPath; od.fillColor = [UIColor colorWithWhite:0 alpha:0.6].CGColor; od.strokeColor = od.fillColor; od.lineWidth = 2;
    CAShapeLayer *sh = [CAShapeLayer layer]; sh.path = p.CGPath; sh.fillColor = nil; sh.strokeColor = self.color.CGColor; sh.lineWidth = 2; sh.lineCap = kCALineCapRound; sh.lineJoin = kCALineJoinRound;
    CAShapeLayer *sd = [CAShapeLayer layer]; sd.path = d.CGPath; sd.fillColor = self.color.CGColor; sd.strokeColor = nil;
    for (CAShapeLayer *l in @[ol, od, sh, sd]) [self.layer addSublayer:l];
}
@end
static OECrosshair *gCrosshair, *gXhPrev;   // gXhPrev = the live preview on the Crosshair tab (v24)
static BOOL gCustomCrosshair; static int gCrossStyle; static unsigned gCrossHex = 0xFF2D55;   // v23.7: default is hot red-pink, not green; saved in NSUserDefaults (oe_xh_hex)
// v23.7: the crosshair always sits on the exact centre of the window, re-checked every display frame, so rotating the phone or changing the aspect ratio can't leave it off-centre.
static void CrosshairRecenter(void) {
    if (!gCrosshair || !gWin) return;
    if (gCrosshair.superview != gWin) [gWin addSubview:gCrosshair];
    CGPoint ctr = CGPointMake(CGRectGetMidX(gWin.bounds), CGRectGetMidY(gWin.bounds));
    if (fabs(gCrosshair.center.x - ctr.x) > 0.25 || fabs(gCrosshair.center.y - ctr.y) > 0.25) gCrosshair.center = ctr;
}
static void UpdateCrosshair(void) {
    if (gXhPrev) { gXhPrev.style = gCrossStyle; gXhPrev.color = RGB((int)gCrossHex); [gXhPrev redraw]; }
    if (!gCustomCrosshair) { [gCrosshair removeFromSuperview]; gCrosshair = nil; return; }
    if (!gWin) return;
    if (!gCrosshair) {
        gCrosshair = [[OECrosshair alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
        gCrosshair.userInteractionEnabled = NO; gCrosshair.backgroundColor = UIColor.clearColor;
        gCrosshair.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin;
        [gWin addSubview:gCrosshair];
    }
    CrosshairRecenter();
    gCrosshair.style = gCrossStyle; gCrosshair.color = RGB((int)gCrossHex); [gCrosshair redraw];
}
static OEBorder *gBd; static CADisplayLink *gAnim;

// ===================== v21 UI PRIMITIVES =====================
static void OETap(void) { static UIImpactFeedbackGenerator *g; if (!g) g = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight]; [g impactOccurred]; }
static void OETick(void) { static UISelectionFeedbackGenerator *g; if (!g) g = [UISelectionFeedbackGenerator new]; [g selectionChanged]; }
// Removes "(...)" explanations from labels so the menu only shows feature names.
static NSString *OEClean(NSString *t) {
    NSMutableString *s = [t mutableCopy];
    NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:@"\\s*\\([^)]*\\)" options:0 error:nil];
    [re replaceMatchesInString:s options:0 range:NSMakeRange(0, s.length) withTemplate:@""];
    NSString *r = [s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    return r.length ? r : t;
}

@interface OEScroll : UIScrollView @end
@implementation OEScroll
- (BOOL)touchesShouldCancelInContentView:(UIView *)v { return YES; }   // buttons react instantly but scrolling still wins when you drag
@end

// ===== v21.1 UI PRIMITIVES (redesign) =====
// Gradient-backed view (the selected-tab pill uses it).
@interface OEGrad : UIView @end
@implementation OEGrad
+ (Class)layerClass { return CAGradientLayer.class; }
@end

// Button used for every row / tab / small button. Press = spring squish + accent flash overlay (no alpha dip).
@interface OEBtn : UIButton
@property (nonatomic, copy) void (^act)(void);
@property (nonatomic, copy) void (^onSet)(BOOL);        // v21.1: re-applies a saved toggle state at launch
@property (nonatomic, strong) UIView *box, *knob, *bar, *hl;
@property (nonatomic, strong) UILabel *mark, *lab;
@property (nonatomic, copy) NSString *pkey;             // v21.1: persistence key (nil = not saved)
@property (nonatomic) int kind;   // 0 = switch row, 1 = action row, 2 = toggle tile, 3 = momentary tile (v24)
@end
@implementation OEBtn
- (void)fire { OETap(); if (self.act) self.act(); }
- (UIView *)hlv {
    if (!_hl) { _hl = [UIView new]; _hl.userInteractionEnabled = NO; _hl.alpha = 0; [self insertSubview:_hl atIndex:0]; [self setNeedsLayout]; }
    return _hl;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    if (_hl) { _hl.frame = self.bounds; _hl.layer.cornerRadius = self.layer.cornerRadius; }
}
- (void)setHighlighted:(BOOL)h {
    [super setHighlighted:h];
    UIView *v = [self hlv]; v.backgroundColor = [cAccent() colorWithAlphaComponent:0.22];
    [UIView animateWithDuration:h ? 0.12 : 0.45 delay:0 usingSpringWithDamping:h ? 1.0 : 0.55 initialSpringVelocity:0
        options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{
        self.transform = h ? CGAffineTransformMakeScale(0.97, 0.97) : CGAffineTransformIdentity;
        v.alpha = h ? 1 : 0; } completion:nil];
}
@end

// Slider track: tap anywhere to jump, drag to scrub, knob grows while held, soft detent ticks while dragging. Locks the parent scroll views while touched.
#define TRK_K 22.0
@interface OETrack : UIView
@property (nonatomic) CGFloat pos;
@property (nonatomic, copy) void (^onChange)(CGFloat);
@property (nonatomic, strong) UIView *rail, *fill, *knob;
- (void)setPos:(CGFloat)p animated:(BOOL)a;
- (void)restyle;
- (void)tint:(UIColor *)c;
@end
@implementation OETrack { int _lastStep; }
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    _rail = [UIView new]; _fill = [UIView new]; _knob = [[UIView alloc] initWithFrame:CGRectMake(0, 0, TRK_K, TRK_K)];
    _rail.layer.cornerRadius = 3; _fill.layer.cornerRadius = 3;
    _fill.layer.shadowOpacity = 0.55; _fill.layer.shadowRadius = 5; _fill.layer.shadowOffset = CGSizeZero;
    _knob.layer.cornerRadius = TRK_K / 2; _knob.backgroundColor = UIColor.whiteColor; _knob.layer.borderWidth = 3.5;
    _knob.layer.shadowColor = UIColor.blackColor.CGColor; _knob.layer.shadowOpacity = 0.4; _knob.layer.shadowRadius = 4; _knob.layer.shadowOffset = CGSizeMake(0, 2);
    _knob.layer.shadowPath = [UIBezierPath bezierPathWithOvalInRect:_knob.bounds].CGPath;
    [self addSubview:_rail]; [self addSubview:_fill]; [self addSubview:_knob];
    return self;
}
- (void)place {
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height, x = _pos * MAX(w - TRK_K, 0);
    _knob.center = CGPointMake(TRK_K / 2 + x, h / 2); _fill.frame = CGRectMake(0, h / 2 - 3, TRK_K / 2 + x, 6);
    _fill.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:_fill.bounds cornerRadius:3].CGPath;
}
- (void)layoutSubviews { [super layoutSubviews]; _rail.frame = CGRectMake(0, self.bounds.size.height / 2 - 3, self.bounds.size.width, 6); [self place]; }
- (void)setPos:(CGFloat)p animated:(BOOL)a {
    _pos = MIN(MAX(p, 0), 1);
    if (a) [UIView animateWithDuration:0.22 delay:0 options:UIViewAnimationOptionCurveEaseOut | UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{ [self place]; } completion:nil];
    else [self place];
}
- (void)tint:(UIColor *)c { _fill.backgroundColor = c; _fill.layer.shadowColor = c.CGColor; _knob.layer.borderColor = c.CGColor; }
- (void)restyle { _rail.backgroundColor = cThumb(); [self tint:cAccent()]; }
- (BOOL)pointInside:(CGPoint)p withEvent:(UIEvent *)e { return CGRectContainsPoint(CGRectInset(self.bounds, -6, -10), p); }
- (CGFloat)posFor:(UITouch *)t { CGFloat w = self.bounds.size.width - TRK_K; return w > 0 ? MIN(MAX(([t locationInView:self].x - TRK_K / 2) / w, 0), 1) : 0; }
- (void)lock:(BOOL)l { for (UIView *v = self.superview; v; v = v.superview) if ([v isKindOfClass:UIScrollView.class]) ((UIScrollView *)v).scrollEnabled = !l; }
- (void)grow:(BOOL)g {
    [UIView animateWithDuration:0.32 delay:0 usingSpringWithDamping:0.55 initialSpringVelocity:0 options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
        animations:^{ self->_knob.transform = g ? CGAffineTransformMakeScale(1.28, 1.28) : CGAffineTransformIdentity; } completion:nil];
}
- (void)touchesBegan:(NSSet *)ts withEvent:(UIEvent *)e {
    [self lock:YES]; OETick(); [self grow:YES];
    CGFloat p = [self posFor:ts.anyObject]; _lastStep = (int)(p * 24);
    [self setPos:p animated:YES]; if (self.onChange) self.onChange(_pos);
}
- (void)touchesMoved:(NSSet *)ts withEvent:(UIEvent *)e {
    [self setPos:[self posFor:ts.anyObject] animated:NO];
    int st = (int)(_pos * 24); if (st != _lastStep) { _lastStep = st; OETick(); }
    if (self.onChange) self.onChange(_pos);
}
- (void)touchesEnded:(NSSet *)ts withEvent:(UIEvent *)e { [self lock:NO]; [self grow:NO]; }
- (void)touchesCancelled:(NSSet *)ts withEvent:(UIEvent *)e { [self lock:NO]; [self grow:NO]; }
@end

@interface OESldRow : UIView <UITextFieldDelegate>
@property (nonatomic, strong) UISlider *s;   // legacy handle, not shown
@property (nonatomic, strong) OETrack *trk;
@property (nonatomic, strong) UILabel *titleLab;
@property (nonatomic, strong) UITextField *tf; @property (nonatomic, strong) OEBtn *rs;
@property (nonatomic) float def, tmax, lo, hi, cur; @property (nonatomic) BOOL logm; @property (nonatomic, copy) void (^act)(float);
@property (nonatomic, copy) void (^persist)(float);   // v21.1: saves the value for next launch
- (void)setV:(float)v fire:(BOOL)f;
- (void)restyle;
- (void)makeGauge;                                      // v24: big-number card (74 pt)
- (void)makeCompact:(NSString *)chip color:(UIColor *)col;   // v24: slim axis row (40 pt)
@end
@implementation OESldRow
- (float)valOf:(float)pos { return self.logm ? self.lo * powf(self.hi / self.lo, pos) : self.lo + (self.hi - self.lo) * pos; }
- (float)posOf:(float)v {
    v = MIN(MAX(v, self.lo), self.hi);
    if (self.logm) return logf(v / self.lo) / logf(self.hi / self.lo);
    return self.hi > self.lo ? (v - self.lo) / (self.hi - self.lo) : 0;
}
- (instancetype)initWithFrame:(CGRect)f min:(float)mn max:(float)mx def:(float)d tmax:(float)tm log:(BOOL)lg act:(void (^)(float))a {
    if (!(self = [super initWithFrame:f])) return nil;
    self.def = d; self.tmax = tm; self.act = a; self.lo = mn; self.hi = mx; self.logm = lg;
    self.layer.cornerRadius = 14; self.layer.cornerCurve = kCACornerCurveContinuous; self.layer.borderWidth = 1;
    CGFloat w = f.size.width;
    self.s = [UISlider new]; [self.s setThumbImage:ThumbImg() forState:UIControlStateNormal];
    self.titleLab = [[UILabel alloc] initWithFrame:CGRectMake(18, 9, w - 130, 18)];
    self.titleLab.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold]; self.titleLab.adjustsFontSizeToFitWidth = YES; self.titleLab.minimumScaleFactor = 0.7;
    self.tf = [[UITextField alloc] initWithFrame:CGRectMake(w - 106, 7, 60, 24)];
    self.tf.textAlignment = NSTextAlignmentCenter; self.tf.font = [UIFont monospacedDigitSystemFontOfSize:11.5 weight:UIFontWeightSemibold];
    self.tf.layer.cornerRadius = 9; self.tf.layer.borderWidth = 1; self.tf.keyboardType = UIKeyboardTypeNumbersAndPunctuation; self.tf.returnKeyType = UIReturnKeyDone; self.tf.delegate = self;
    self.rs = [OEBtn buttonWithType:UIButtonTypeCustom]; self.rs.frame = CGRectMake(w - 38, 8, 22, 22); self.rs.layer.cornerRadius = 11;
    [self.rs setTitle:@"↺" forState:UIControlStateNormal]; self.rs.titleLabel.font = [UIFont systemFontOfSize:13];
    __unsafe_unretained OESldRow *me = self;
    self.rs.act = ^{ [me setV:me.def fire:YES]; };
    [self.rs addTarget:self.rs action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    self.trk = [[OETrack alloc] initWithFrame:CGRectMake(16, 36, w - 32, 24)];
    self.trk.onChange = ^(CGFloat pos) { float v = [me valOf:pos]; me.cur = v; me.tf.text = [NSString stringWithFormat:@"%.3g", v]; if (me.act) me.act(v); if (me.persist) me.persist(v); };
    [self addSubview:self.titleLab]; [self addSubview:self.tf]; [self addSubview:self.rs]; [self addSubview:self.trk];
    [self setV:d fire:NO]; [self restyle];
    return self;
}
- (void)restyle {
    self.backgroundColor = cBox(); self.titleLab.textColor = cTxt();
    self.layer.borderColor = [cTxt() colorWithAlphaComponent:0.10].CGColor;
    self.tf.backgroundColor = cSide(); self.tf.textColor = cTxt(); self.tf.layer.borderColor = [cAccent() colorWithAlphaComponent:0.35].CGColor;
    self.rs.backgroundColor = cSide(); [self.rs setTitleColor:cTxt() forState:UIControlStateNormal];
    [self.trk restyle];
}
- (void)setV:(float)v fire:(BOOL)f {
    self.cur = v; [self.trk setPos:[self posOf:v] animated:f]; self.tf.text = [NSString stringWithFormat:@"%.3g", v];
    if (f && self.act) self.act(v);
    if (self.persist) self.persist(v);
}
- (BOOL)textFieldShouldReturn:(UITextField *)t {
    float v = [t.text floatValue]; v = MIN(MAX(v, self.lo), self.tmax);
    [t resignFirstResponder]; [self setV:v fire:YES]; return YES;
}
// v24: re-lays the row out as a big-number "gauge" card (frame height 74 is set by the caller)
- (void)makeGauge {
    CGFloat w = self.bounds.size.width;
    self.titleLab.frame = CGRectMake(16, 8, w - 138, 32); self.titleLab.numberOfLines = 2; self.titleLab.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; self.titleLab.minimumScaleFactor = 0.75;
    self.tf.frame = CGRectMake(w - 118, 7, 86, 32); self.tf.font = [UIFont monospacedDigitSystemFontOfSize:18 weight:UIFontWeightBold];
    self.tf.adjustsFontSizeToFitWidth = YES; self.tf.minimumFontSize = 9; self.tf.layer.cornerRadius = 11;
    self.rs.frame = CGRectMake(w - 28, 12, 22, 22);
    self.trk.frame = CGRectMake(16, 46, w - 32, 24);
}
// v24: slim row for X / Y / Z style axes: coloured letter chip + track + small value box (frame height 40 is set by the caller)
- (void)makeCompact:(NSString *)chip color:(UIColor *)col {
    CGFloat w = self.bounds.size.width;
    self.titleLab.hidden = YES;
    UILabel *c = [[UILabel alloc] initWithFrame:CGRectMake(10, 9, 22, 22)]; c.text = chip; c.textAlignment = NSTextAlignmentCenter;
    c.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightHeavy]; c.textColor = UIColor.whiteColor; c.backgroundColor = col;
    c.layer.cornerRadius = 7; c.clipsToBounds = YES; [self addSubview:c];
    self.trk.frame = CGRectMake(40, 8, w - 40 - 100, 24);
    self.tf.frame = CGRectMake(w - 94, 8, 58, 24);
    self.rs.frame = CGRectMake(w - 28, 9, 22, 22);
}
@end


// ---- On-screen JUMP / DRIFT buttons (v19.7: the NITRO button was removed). Images + positions come from oe_btn.h (cut from the Rocket Ball screenshot). ----
@interface OEFl : NSObject
+ (void)jumpDown; + (void)driftDown; + (void)driftUp;
+ (void)vDown:(UIButton *)b; + (void)vUp:(UIButton *)b;
@end
@implementation OEFl
+ (void)jumpDown { DoCarJump(); }
+ (void)driftDown { gDriftHeld = YES; }
+ (void)driftUp { gDriftHeld = NO; }
+ (void)vDown:(UIButton *)b { b.alpha = 0.6; b.layer.shadowColor = [UIColor yellowColor].CGColor; b.layer.shadowOpacity = 1; b.layer.shadowRadius = 10; b.layer.shadowOffset = CGSizeZero; }
+ (void)vUp:(UIButton *)b { b.alpha = 1; b.layer.shadowOpacity = 0; }
@end
static UIButton *gJumpBtn, *gDriftBtn;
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
// which: 1 = JUMP, 2 = DRIFT (0 = the old NITRO button, removed in v19.7)
static __attribute__((unused)) void FloatBtn(int which, BOOL on) {
    if (!on) {
        if (which == 1) { [gJumpBtn removeFromSuperview]; gJumpBtn = nil; }
        else if (which == 2) { [gDriftBtn removeFromSuperview]; gDriftBtn = nil; gDriftHeld = NO; }
        return;
    }
    if (!gWin) return;
    if (which == 1 && !gJumpBtn) gJumpBtn = MakeFloat(kImgJump, BTN_JUMP_FX, BTN_JUMP_FY, BTN_JUMP_FR, @selector(jumpDown), nil);
    if (which == 2 && !gDriftBtn) gDriftBtn = MakeFloat(kImgDrift, BTN_DRIFT_FX, BTN_DRIFT_FY, BTN_DRIFT_FR, @selector(driftDown), @selector(driftUp));
}

// oe_emotes.h - emotes (local) + fire / toxic / ice on YOUR player (others see them through the game's AddWeaponEffectRPC). 6.5.6 only.
// ---- Emotes v2: the player is a Mecanim Animator ("player_mecanim"), not legacy Animation. Prison emotes borrow the prison's Inmate_Controller; the rest are states of the player's own controller. ----
static const char *kEmotes[] = { "Pushups", "Sleep", "Aggro", "Knock", "Drop roll", "Drop down", "Hard drop", "Falling", "Jump", "Respawn", "Downed death", "Swim dead", "Death", "Swim", "Ladder", "Demo", "Pull" };
static const char *kEmState[] = { "Pushups", "Sleep", "Aggro", "Knock", "DropRoll", "DropDown", "DropDownMajor", "Falling", "Jump", "Respawn", "Downed Death", "Swim Dead", "Death", "Swim", "Ladder", "Demo", "Pull" };
#define NEMOTE ((int)(sizeof kEmotes / sizeof *kEmotes))
#define EM_PRISON 4   // the first 4 emotes come from the prison's Inmate_Controller
static int gEmote = -1;
static void *AnimM(const char *cls, const char *m, int n) { return MethodOn("UnityEngine", "UnityEngine", cls, m, n); }
static void *FindByName(const char *cls, const char *name) {
    void *ty = TypeObj("UnityEngine", "UnityEngine", cls), *a[1] = { ty };
    void *arr = ty ? Inv(AnimM("Resources", "FindObjectsOfTypeAll", 1), NULL, a) : NULL; long long n = 0;
    if (!arr || !SafeRead((char *)arr + 0x18, &n, 8) || n <= 0 || n > 20000) return NULL;
    for (long long i = 0; i < n; i++) { void *c = ArrAt(arr, i); if (c && [NameOf(c) isEqualToString:@(name)]) return c; }
    return NULL;
}
static void *AnimatorOf(void *p) {
    void *arr = NULL, *first = NULL; long long n = CompsInChildren(GetTransform(p), "UnityEngine", "UnityEngine", "Animator", &arr);
    for (long long i = 0; i < n && arr; i++) {
        void *c = ArrAt(arr, i); if (!SafeObj(c)) continue;
        if (!first) first = c;
        if ([NameOf(GOOf(c)).lowercaseString containsString:@"mecanim"]) return c;
    }
    return first;
}
static void *AnimPlayStr(void) {   // Animator.Play(string, int, float) - found by its parameter types because Play(int,int,float) also exists
    static void *m; if (m) return m;
    if (!IL2XReady()) return NULL;
    void *img = IL2Image("UnityEngine"); if (!img) img = IL2Image("UnityEngine.CoreModule");
    void *k = img ? gIL2.class_from_name(img, "UnityEngine", "Animator") : NULL, *it = NULL, *mm;
    while (k && (mm = gIL2.class_get_methods(k, &it))) {
        const char *n = gIL2.method_get_name(mm);
        if (n && !strcmp(n, "Play") && gIL2.method_get_param_count(mm) == 3 && gIL2.type_get_type(gX.method_get_param(mm, 0)) == 14) { m = mm; break; }
    }
    return m;
}
// play = YES keeps the emote's state running (re-entered if the game's own controller leaves it); NO gives the player back to the game.
static int EmoteApplyTo(void *p, int e, BOOL play) {
    static NSMutableDictionary *swapped; if (!swapped) swapped = [NSMutableDictionary dictionary];
    if (!p || !IL2Ready() || e < 0 || e >= NEMOTE) return 0;
    void *an = AnimatorOf(p); if (!an) return 0;
    NSValue *key = [NSValue valueWithPointer:an], *orig = swapped[key]; BOOL prison = e < EM_PRISON;
    int layer = 0; float t0 = 0;
    if ((!play || !prison) && orig) {   // put the player's own controller back
        void *a1[1] = { orig.pointerValue }; Inv(AnimM("Animator", "set_runtimeAnimatorController", 1), an, a1);
        [swapped removeObjectForKey:key]; orig = nil;
    }
    void *str = gIL2.string_new(kEmState[play ? e : 0]);
    if (!play) {
        if (!prison) { void *pa[3] = { gIL2.string_new("Idle"), &layer, &t0 }; Inv(AnimPlayStr(), an, pa); }
        return 1;
    }
    if (prison && !orig) {   // needs the prison map loaded once (it is kept loaded afterwards)
        void *ctl = FindByName("RuntimeAnimatorController", "Inmate_Controller"); if (!ctl) return 0;
        void *cur = Inv(AnimM("Animator", "get_runtimeAnimatorController", 0), an, NULL); if (!cur) return 0;
        void *a1[1] = { ctl }; Inv(AnimM("Animator", "set_runtimeAnimatorController", 1), an, a1);
        swapped[key] = [NSValue valueWithPointer:cur];
    }
    void *ha[1] = { str }, *la[1] = { &layer };
    void *hb = Inv(AnimM("Animator", "StringToHash", 1), NULL, ha), *info = Inv(AnimM("Animator", "GetCurrentAnimatorStateInfo", 1), an, la);
    int hash = 0, cur = 0; if (hb) SafeRead((char *)hb + 0x10, &hash, 4); if (info) SafeRead((char *)info + 0x10, &cur, 4);
    if (!(hb && info && cur == hash)) { void *pa[3] = { str, &layer, &t0 }; Inv(AnimPlayStr(), an, pa); }
    return 1;
}
static int EmoteApply(int e, BOOL play) { return EmoteApplyTo(MyPlayer(), e, play); }

// ---- Effects. EffectType: Freeze 1, Fire 3, Toxic 5 ----
static const struct { const char *label, *field; int type; } kFx[3] = {
  { "On fire", "fireEffectPrefab", 3 }, { "Green toxic", "toxicEffectPrefab", 5 }, { "Frozen in ice", "freezeEffectPrefab", 1 } };
static BOOL gFx[3]; static void *gFxGO[3], *gFxK[3], *gFxOwner; static CFAbsoluteTime gFxSent[3];
static int gRpcPick; static NSString *gRpcMsg = @"not sent yet";

static void *BoxNum(const char *cls, const char *txt) {   // Int32.Parse / Single.Parse return an already boxed value
    void *k = gIL2.class_from_name(gX.get_corlib(), "System", cls), *a[1] = { gIL2.string_new(txt) };
    return k ? Inv(IL2FindMethod(k, "Parse", 1), NULL, a) : NULL;
}
// Sends AddWeaponEffectRPC(type, damageType 0, duration 3 s, POWER 0 = no damage, killer -1) to OTHERS only.
static void FxSend(int type) {
    if (!IL2XReady()) { gRpcMsg = @"reflection exports missing"; return; }
    void *p = MyPlayer(); if (!p) return;
    void *arr = NULL; long long n = CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "PhotonView", &arr);
    if (!n) n = CompsInChildren(GetTransform(p), "Assembly-CSharp-firstpass", "", "PhotonView", &arr);
    if (!n) { gRpcMsg = @"no PhotonView on your player"; return; }
    void *pv = ArrAt(arr, 0), *it = NULL, *m, *found[8]; int c = 0;
    void *k = gIL2.object_get_class(pv);
    while ((m = gIL2.class_get_methods(k, &it)) && c < 8) {   // RPC's name is scrambled: match (string, enum, object[])
        if (gIL2.method_get_param_count(m) != 3) continue;
        if (gIL2.type_get_type(gX.method_get_param(m, 0)) == 14 && gIL2.type_get_type(gX.method_get_param(m, 1)) == 17 &&
            gIL2.type_get_type(gX.method_get_param(m, 2)) == 29) found[c++] = m;
    }
    if (!c) { gRpcMsg = @"RPC method not found"; return; }
    void *objK = gIL2.class_from_name(gX.get_corlib(), "System", "Object");
    void *args = gX.array_new(objK, 5); if (!args) return;
    char t[8]; snprintf(t, sizeof t, "%d", type);
    void **el = (void **)((char *)args + 0x20);
    el[0] = BoxNum("Int32", t); el[1] = BoxNum("Int32", "0"); el[2] = BoxNum("Single", "3");
    el[3] = BoxNum("Single", "0"); el[4] = BoxNum("Int32", "-1");
    int others = 1; void *a[3] = { gIL2.string_new("AddWeaponEffectRPC"), &others, args }, *exc = NULL;
    gIL2.runtime_invoke(found[gRpcPick % c], pv, a, &exc);
    gRpcMsg = [NSString stringWithFormat:@"method %d of %d %@", gRpcPick % c + 1, c, exc ? @"threw an error" : @"called"];
}
static void FxClear(int i) {
    void *k = NULL;
    if (gFxGO[i] && gFxOwner == MyPlayer() && SafeRead(gFxGO[i], &k, 8) && k == gFxK[i]) ObjDestroy(gFxGO[i]);
    gFxGO[i] = NULL;
}
// Your own screen: spawn only the particle prefab and strip its scripts, so no damage and no control lock.
static void FxSpawn(int i, void *p) {
    void *arr = NULL, *w = NULL, *prefab = NULL;
    if (CompsInChildren(GetTransform(p), "Assembly-CSharp", "", "WeaponEffectWatcher", &arr)) w = ArrAt(arr, 0);
    if (!w) w = FindWatcher(p);
    if (!w) return;
    for (NSArray *f in FieldList(w)) if (!strcmp([f[0] UTF8String], kFx[i].field)) SafeRead((char *)w + [f[2] intValue], &prefab, 8);
    ICALL(inst, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle");
    if (!prefab || !inst) return;
    void *pt = GetTransform(p); V3 pos = GetPos(pt); Q4 q = GetRot(pt);
    void *go = ((void *(*)(void *, V3 *, Q4 *))inst)(prefab, &pos, &q); if (!go) return;
    void *t = GOTransform(go), *sc = NULL;
    long long n = CompsInChildren(t, "UnityEngine", "UnityEngine", "MonoBehaviour", &sc);
    for (long long j = 0; j < n && sc; j++) ObjDestroyNow(ArrAt(sc, j));
    TSetParent(t, pt, YES);
    gFxGO[i] = go; SafeRead(go, &gFxK[i], 8);
}
// ---- Keep the prison's animator controller loaded after you leave the prison map (until the game restarts) ----
static void KeepClips(void) {
    static CFAbsoluteTime last; CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - last < 10) return; last = now;
    void *c = FindByName("RuntimeAnimatorController", "Inmate_Controller"); int keep = 32; void *a[1] = { &keep };   // DontUnloadUnusedAsset
    if (c) Inv(AnimM("Object", "set_hideFlags", 1), c, a);
}
// ---- Friends with this mod: the emote number travels in your name as an invisible tag [FE00nn][-] ----
static BOOL gShare;
// Every nickname string on a player: on the player, its PlayerNick, and its props object.
static void EachNick(void *pb, void (^fn)(void **slot, NSString *val)) {
    if (!SafeObj(pb)) return;
    NSMutableArray *objs = [NSMutableArray arrayWithObject:[NSValue valueWithPointer:pb]];
    void *arr = NULL; long long n = CompsInChildren(GetTransform(pb), "Assembly-CSharp", "", "PlayerNick", &arr);
    for (long long i = 0; i < n && arr; i++) [objs addObject:[NSValue valueWithPointer:ArrAt(arr, i)]];
    for (NSArray *f in FieldList(pb)) {
        void *o = NULL;
        if (strcasestr([f[0] UTF8String], "props") && SafeRead((char *)pb + [f[2] intValue], &o, 8) && SafeObj(o)) [objs addObject:[NSValue valueWithPointer:o]];
    }
    for (NSValue *v in objs) {
        void *o = v.pointerValue; if (!SafeObj(o)) continue;
        for (NSArray *f in FieldList(o)) {
            if ([f[1] intValue] != 14 || !strcasestr([f[0] UTF8String], "nick")) continue;
            void **slot = (void **)((char *)o + [f[2] intValue]), *s = NULL;
            if (!SafeRead(slot, &s, 8)) continue;
            NSString *val = ReadMStr(s); if (val.length) fn(slot, val);
        }
    }
}
static NSRegularExpression *TagRe(void) {
    return [NSRegularExpression regularExpressionWithPattern:@"\\[FE00([0-9A-F]{2})\\]\\[-\\]" options:0 error:nil];
}
static void SendTag(int e) {
    EachNick(MyPlayer(), ^(void **slot, NSString *val) {
        NSString *base = [TagRe() stringByReplacingMatchesInString:val options:0 range:NSMakeRange(0, val.length) withTemplate:@""];
        NSString *want = e >= 0 ? [base stringByAppendingFormat:@"[FE00%02X][-]", e] : base;
        if (![want isEqualToString:val]) *slot = gIL2.string_new(want.UTF8String);
    });
    IL2BroadcastName();
}
static void WatchFriends(void) {
    static NSMutableDictionary *playing; if (!playing) playing = [NSMutableDictionary dictionary];
    void *live[TK_MAX]; int n = gShare ? LivePlayers(live, TK_MAX) : 0;
    for (int i = 0; i < n; i++) {
        __block int e = -1;
        EachNick(live[i], ^(void **slot, NSString *val) {
            NSTextCheckingResult *m = [TagRe() firstMatchInString:val options:0 range:NSMakeRange(0, val.length)];
            unsigned x = 0;
            if (m && [[NSScanner scannerWithString:[val substringWithRange:[m rangeAtIndex:1]]] scanHexInt:&x] && (int)x < NEMOTE) e = (int)x;
        });
        NSValue *key = [NSValue valueWithPointer:live[i]]; NSNumber *old = playing[key];
        if (old && old.intValue != e) { EmoteApplyTo(live[i], old.intValue, NO); [playing removeObjectForKey:key]; }
        if (e >= 0) { EmoteApplyTo(live[i], e, YES); playing[key] = @(e); }
    }
}
// ---- Movement emotes: everyone sees these, because position and rotation sync ----
static const char *kMoves[] = { "Spin", "Hop", "Dance" };
static int gMove = -1; static float gMoveT, gMoveY; static Q4 gMoveQ; static void *gMoveP;
static void OEMoveTick(void) {   // 20 ms
    if (gMove < 0) { gMoveP = NULL; return; }
    void *p = MyPlayer(); void *t = p ? GetTransform(p) : NULL; if (!t) return;
    if (p != gMoveP) { gMoveP = p; gMoveT = 0; gMoveY = GetPos(t).y; gMoveQ = GetRot(t); }
    gMoveT += 0.02f;
    if (gMove != 1) SetRot(t, QMul(QAxis(1, gMove == 0 ? gMoveT * 540.f : 60.f * sinf(gMoveT * 6.f)), gMoveQ));
    if (gMove != 0) { V3 v = GetPos(t); v.y = gMoveY + 0.6f * fabsf(sinf(gMoveT * 6.f)); SetPos(t, v); }
}

static void OEEmoteTick(void) {   // 0.1 s
    if (gVer != 656 || !IL2Ready()) return;
    void *p = MyPlayer(); if (!p) return;
    if (p != gFxOwner) { memset(gFxGO, 0, sizeof gFxGO); gFxOwner = p; }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    for (int i = 0; i < 3; i++) {
        if (!gFx[i]) { if (gFxGO[i]) FxClear(i); continue; }
        if (!gFxGO[i]) FxSpawn(i, p);
        if (now - gFxSent[i] > 3.1) { gFxSent[i] = now; FxSend(kFx[i].type); }
    }
    static CFAbsoluteTime last;
    KeepClips();
    static CFAbsoluteTime sent;
    if (gShare && gEmote >= 0 && now - sent > 3) { sent = now; SendTag(gEmote); }
    if (gEmote >= 0) EmoteApply(gEmote, YES);   // every 0.1 s so the game cannot pull you out of the emote
    if (now - last > 0.5) { last = now; WatchFriends(); }
}

// ===================== v24 ACCESSIBILITY ENGINE: aspect ratio / stretched look / stretched resolution =====================
// Three independent tools, all local (only your screen changes):
//  1) BLACK BARS: every full-screen camera gets a centred viewport (Camera.rect) with the chosen width:height, black UIKit bars cover the rest.
//  2) STRETCHED LOOK: every perspective camera gets Camera.aspect = screen aspect x (stretch height / stretch width). The picture still fills the whole screen,
//     but it is drawn as if the screen were e.g. 4:3 and then stretched - the classic "stretched res" look. The HUD (orthographic camera) is left alone.
//  3) STRETCHED RESOLUTION: Screen.SetResolution(w, h) with a different shape than the display; iOS stretches that render size over the whole screen.
#define AX_NAT_DEFAULT (448.f / 207.f)
typedef struct { float x, y, w, h; } AxRect;
static int gAxMode, gAxApplied;                    // 0 = off, 1 = black bars, 2 = stretched look
static float gAxBars = 16.f / 9.f, gAxSX = 1.f, gAxSY = 1.f;
static NSMutableDictionary *gAxCams;               // NSValue(camera) -> @[NSData original rect, @(orthographic)]
static CFAbsoluteTime gAxScanAt; static BOOL gAxDirty;
static UIView *gAxBarA, *gAxBarB;
static int gAxOrigW, gAxOrigH, gAxResGen; static float gAxResAspect, gAxResScale = 1.f; static BOOL gAxResOn;
static NSString *gAxMsg = @"";
static OESldRow *gAxRowX, *gAxRowY, *gAxRowR;
static NSMutableArray *gAxBTiles, *gAxSTiles, *gAxRTiles; static UILabel *gAxInfoLab;
static void *AxM(const char *c, const char *m, int n) { return MethodOn("UnityEngine", "UnityEngine", c, m, n); }
static float AxScreenAsp(void) { int w = ScreenW(), h = ScreenH(); return (w > 0 && h > 0) ? (float)w / (float)h : AX_NAT_DEFAULT; }
static void AxSave(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setInteger:gAxMode forKey:@"oe_ax_mode"]; [d setFloat:gAxBars forKey:@"oe_ax_bars"]; [d setFloat:gAxSX forKey:@"oe_ax_sx"]; [d setFloat:gAxSY forKey:@"oe_ax_sy"];
}
static void AxLoad(void) {
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    gAxMode = (int)[d integerForKey:@"oe_ax_mode"]; if (gAxMode < 0 || gAxMode > 2) gAxMode = 0;
    float b = [d floatForKey:@"oe_ax_bars"]; if (b > 0.2f && b < 10.f) gAxBars = b;
    float x = [d floatForKey:@"oe_ax_sx"], y = [d floatForKey:@"oe_ax_sy"];
    if (x >= 1.f && x <= 5.f) gAxSX = x;
    if (y >= 1.f && y <= 5.f) gAxSY = y;
}
static void AxSetRect(void *c, AxRect r) { void *a[1] = { &r }; Inv(AxM("Camera", "set_rect", 1), c, a); }
static void AxHideBars(void) { gAxBarA.hidden = YES; gAxBarB.hidden = YES; }
static void AxShowBars(AxRect rc) {
    if (!gWin) return;
    if (!gAxBarA) {
        for (int i = 0; i < 2; i++) {
            UIView *v = [UIView new]; v.backgroundColor = UIColor.blackColor; v.userInteractionEnabled = NO; v.layer.zPosition = 500; [gWin addSubview:v];
            if (i) gAxBarB = v; else gAxBarA = v;
        }
    }
    CGFloat W = gWin.bounds.size.width, H = gWin.bounds.size.height; BOOL bars = rc.w < 0.999f || rc.h < 0.999f;
    gAxBarA.hidden = !bars; gAxBarB.hidden = !bars; if (!bars) return;
    if (rc.w < 0.999f) { CGFloat bw = rc.x * W; gAxBarA.frame = CGRectMake(0, 0, bw + 1, H); gAxBarB.frame = CGRectMake(W - bw - 1, 0, bw + 1, H); }
    else { CGFloat bh = rc.y * H; gAxBarA.frame = CGRectMake(0, 0, W, bh + 1); gAxBarB.frame = CGRectMake(0, H - bh - 1, W, bh + 1); }
    if (gAxBarA.superview != gWin) { [gWin addSubview:gAxBarA]; [gWin addSubview:gAxBarB]; }
}
static AxRect AxBarsRect(void) {
    float s = AxScreenAsp(), r = gAxBars; AxRect o = { 0, 0, 1, 1 };
    if (r < s) { o.w = r / s; o.x = (1.f - o.w) / 2.f; } else { o.h = s / r; o.y = (1.f - o.h) / 2.f; }
    return o;
}
static void AxTrackCams(void) {
    if (!gAxCams) gAxCams = [NSMutableDictionary dictionary];
    for (NSValue *k in [gAxCams allKeys]) if (!UAlive(k.pointerValue)) [gAxCams removeObjectForKey:k];   // destroyed cameras
    void *arr = NULL; long long n = FindAll("Camera", &arr);
    for (long long i = 0; i < n && arr; i++) {
        void *c = ArrAt(arr, i); if (!c || !UAlive(c)) continue;
        NSValue *k = [NSValue valueWithPointer:c]; if (gAxCams[k]) continue;
        if (Inv(AxM("Camera", "get_targetTexture", 0), c, NULL)) continue;   // render-to-texture cameras (minimap etc.) are left alone
        void *r = Inv(AxM("Camera", "get_rect", 0), c, NULL); AxRect rc;
        if (!r || !SafeRead((char *)r + 0x10, &rc, sizeof rc)) continue;
        if (rc.x > 0.001f || rc.y > 0.001f || rc.w < 0.999f || rc.h < 0.999f) continue;   // only full-screen cameras
        void *ob = Inv(AxM("Camera", "get_orthographic", 0), c, NULL); unsigned char o = 0; if (ob) SafeRead((char *)ob + 0x10, &o, 1);
        gAxCams[k] = @[[NSData dataWithBytes:&rc length:sizeof rc], @(o)];
    }
}
static void AxRestoreAll(BOOL forget) {
    for (NSValue *k in [gAxCams allKeys]) {
        void *c = k.pointerValue; if (!UAlive(c)) continue;
        NSArray *e = gAxCams[k]; AxRect rc; [e[0] getBytes:&rc length:sizeof rc]; AxSetRect(c, rc);
        if (![e[1] boolValue]) Inv(AxM("Camera", "ResetAspect", 0), c, NULL);
    }
    if (forget) [gAxCams removeAllObjects];
}
static void AxApply(void) {
    if (gVer != 656 || !IL2Ready()) return;
    if (gAxApplied != gAxMode) { AxRestoreAll(gAxMode == 0); gAxApplied = gAxMode; gAxDirty = YES; }
    if (gAxMode == 0) { AxHideBars(); return; }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (gAxDirty || now - gAxScanAt > 0.5) { AxTrackCams(); gAxScanAt = now; gAxDirty = NO; }
    if (gAxMode == 1) {
        AxRect rc = AxBarsRect();
        for (NSValue *k in gAxCams) { void *c = k.pointerValue; if (UAlive(c)) AxSetRect(c, rc); }
        AxShowBars(rc);
    } else {
        AxHideBars();
        float asp = AxScreenAsp() * gAxSY / gAxSX; void *m = AxM("Camera", "set_aspect", 1);
        for (NSValue *k in gAxCams) { NSArray *e = gAxCams[k]; void *c = k.pointerValue; if ([e[1] boolValue] || !UAlive(c)) continue; void *a[1] = { &asp }; Inv(m, c, a); }
    }
}
static void AxTick(void) {
    static BOOL ld; if (!ld) { ld = YES; AxLoad(); }   // saved ratio / stretch applies at launch even before the menu is opened
    if (gAxMode == 0 && gAxApplied == 0) return; AxApply(); }   // 0.1 s, from Enforce
static void AxFrame(void) {   // every display frame: the game must not be able to put its own aspect back
    if (gAxMode != 2 || gVer != 656 || !gAxCams.count) return;
    float asp = AxScreenAsp() * gAxSY / gAxSX; void *m = AxM("Camera", "set_aspect", 1);
    for (NSValue *k in gAxCams) { NSArray *e = gAxCams[k]; void *c = k.pointerValue; if ([e[1] boolValue] || !UAlive(c)) continue; void *a[1] = { &asp }; Inv(m, c, a); }
}
// ---- stretched resolution ----
static BOOL AxSetRes(int w, int h) {
    void *m = AxM("Screen", "SetResolution", 3); int pc = 3;
    if (!m) { m = AxM("Screen", "SetResolution", 4); pc = 4; }
    if (!m) return NO;
    BOOL fs = YES; int rr = 0; void *a3[3] = { &w, &h, &fs }, *a4[4] = { &w, &h, &fs, &rr }, *exc = NULL;
    gIL2.runtime_invoke(m, NULL, pc == 3 ? a3 : a4, &exc);
    return exc == NULL;
}
// aspect 0 = the display's own shape. The render size is the biggest size of that shape that fits the native pixels, times scale.
static void AxApplyRes(float aspect, float scale) {
    if (gVer != 656 || !IL2Ready()) { gAxMsg = @"Stretched resolution: 6.5.6 only"; return; }
    if (!gAxOrigW) { gAxOrigW = ScreenW(); gAxOrigH = ScreenH(); }
    if (gAxOrigW <= 0 || gAxOrigH <= 0) { gAxMsg = @"Stretched resolution: screen size unknown"; return; }
    float nat = (float)gAxOrigW / (float)gAxOrigH, a = aspect > 0 ? aspect : nat, fw, fh;
    if (a <= nat) { fh = (float)gAxOrigH; fw = fh * a; } else { fw = (float)gAxOrigW; fh = fw / a; }
    int w = (int)(fw * scale) & ~1, h = (int)(fh * scale) & ~1; if (w < 160) w = 160; if (h < 160) h = 160;
    gAxResAspect = aspect; gAxResScale = scale; gAxResOn = !(aspect <= 0 && scale >= 0.999f);
    gAxMsg = AxSetRes(w, h) ? [NSString stringWithFormat:@"Render resolution %dx%d stretched over the screen", w, h] : @"Screen.SetResolution isn't available in this build";
}
static void AxResetRes(void) {
    if (!gAxResOn || gAxOrigW <= 0) return;
    AxSetRes(gAxOrigW, gAxOrigH); gAxResAspect = 0; gAxResScale = 1.f; gAxResOn = NO; gAxMsg = @"Render resolution back to native";
}
static void AxQueueRes(void) {   // slider drags: apply 0.4 s after the last change (changing the size is heavy)
    int gen = ++gAxResGen;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ if (gen == gAxResGen) AxApplyRes(gAxResAspect, gAxResScale); });
}
static const struct { const char *l; float w, h; } kAxBars[] = {
    { "Native", 448, 207 }, { "16:9", 16, 9 }, { "16:10", 16, 10 }, { "18:9", 18, 9 }, { "19.5:9", 39, 18 }, { "20:9", 20, 9 }, { "21:9", 21, 9 }, { "2.39:1", 239, 100 },
    { "2.35:1", 235, 100 }, { "32:9", 32, 9 }, { "3:2", 3, 2 }, { "4:3", 4, 3 }, { "5:4", 5, 4 }, { "5:3", 5, 3 }, { "14:9", 14, 9 }, { "1:1", 1, 1 },
    { "4:5", 4, 5 }, { "3:4", 3, 4 }, { "2:3", 2, 3 }, { "9:16", 9, 16 }, { "9:19.5", 18, 39 }, { "12:5", 12, 5 }, { "7:3", 7, 3 }, { "1.85:1", 185, 100 } };
#define NAXB 24
static const struct { const char *l; float w, h; } kAxStr[] = {
    { "4:3", 4, 3 }, { "5:4", 5, 4 }, { "16:10", 16, 10 }, { "3:2", 3, 2 }, { "1:1", 1, 1 }, { "16:9", 16, 9 },
    { "21:9", 21, 9 }, { "32:9", 32, 9 }, { "4:5", 4, 5 }, { "3:4", 3, 4 }, { "2:3", 2, 3 }, { "9:16", 9, 16 } };
#define NAXS 12
static const struct { const char *l; float w, h; } kAxRes[] = {
    { "4:3", 4, 3 }, { "5:4", 5, 4 }, { "16:10", 16, 10 }, { "3:2", 3, 2 }, { "1:1", 1, 1 }, { "16:9", 16, 9 }, { "21:9", 21, 9 }, { "9:16", 9, 16 } };
#define NAXR 8
// custom tab icon: a screen with a left-right arrow in it
static UIImage *OEAccessIcon(void) {
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(16, 16)];
    UIImage *im = [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        [UIColor.blackColor setStroke];
        UIBezierPath *f = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(1.2, 3, 13.6, 10) cornerRadius:2.2]; f.lineWidth = 1.5; [f stroke];
        UIBezierPath *a = [UIBezierPath bezierPath]; a.lineWidth = 1.5; a.lineCapStyle = kCGLineCapRound; a.lineJoinStyle = kCGLineJoinRound;
        [a moveToPoint:CGPointMake(4.4, 8)]; [a addLineToPoint:CGPointMake(11.6, 8)];
        [a moveToPoint:CGPointMake(6.2, 6.2)]; [a addLineToPoint:CGPointMake(4.4, 8)]; [a addLineToPoint:CGPointMake(6.2, 9.8)];
        [a moveToPoint:CGPointMake(9.8, 6.2)]; [a addLineToPoint:CGPointMake(11.6, 8)]; [a addLineToPoint:CGPointMake(9.8, 9.8)];
        [a stroke];
    }];
    return [im imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}
// Voxel tab preview: head box on top of body box, drawn at the current hitbox sizes
static UIImage *VoxPreview(CGSize sz) {
    UIGraphicsImageRendererFormat *f = [UIGraphicsImageRendererFormat preferredFormat]; f.opaque = NO;
    return [[[UIGraphicsImageRenderer alloc] initWithSize:sz format:f] imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        UIColor *ac = cAccent();
        float bw = gSz[1][0] * 26.f, bh = gSz[1][1] * 26.f, hw = gSz[0][0] * 26.f, hh = gSz[0][1] * 26.f;
        float sc = MIN(1.f, ((float)sz.height - 14.f) / (bh + hh + 4.f)), sx = MIN(1.f, (float)sz.width * 0.4f / MAX(bw, hw)); sc = MIN(sc, sx);
        CGFloat cx = sz.width * 0.68, base = sz.height - 7;
        CGRect body = CGRectMake(cx - bw * sc / 2, base - bh * sc, bw * sc, bh * sc);
        CGRect head = CGRectMake(cx - hw * sc / 2, body.origin.y - hh * sc - 3, hw * sc, hh * sc);
        for (int i = 0; i < 2; i++) {
            UIBezierPath *p = [UIBezierPath bezierPathWithRoundedRect:i ? body : head cornerRadius:3];
            [[ac colorWithAlphaComponent:0.22] setFill]; [p fill]; [ac setStroke]; p.lineWidth = 1.5; [p stroke];
        }
        NSDictionary *at = @{ NSFontAttributeName: [UIFont monospacedDigitSystemFontOfSize:10 weight:UIFontWeightSemibold], NSForegroundColorAttributeName: cTxt() };
        [[NSString stringWithFormat:@"HEAD  %.2f x %.2f x %.2f", gSz[0][0], gSz[0][1], gSz[0][2]] drawAtPoint:CGPointMake(12, 14) withAttributes:at];
        [[NSString stringWithFormat:@"BODY  %.2f x %.2f x %.2f", gSz[1][0], gSz[1][1], gSz[1][2]] drawAtPoint:CGPointMake(12, 32) withAttributes:at];
    }];
}

#define NPAGES 13
#define HDR_H 42
#define TAB_H 46
#define PILL_Y 7
#define PILL_H 32
static const int kOrd[NPAGES]  = { 0, 1, 12, 2, 3, 7, 4, 10, 8, 11, 9, 5, 6 };   // tab slot -> page (Sky (10) sits right after Emotes (4))
static const int kSlot[NPAGES] = { 0, 1, 3, 4, 6, 11, 12, 5, 8, 10, 7, 9, 2 };   // page -> tab slot
// ===== v26 Weapon Lab UI state =====
static CAGradientLayer *gWkScan; static CAShapeLayer *gWkBr; static UIView *gWkAmmoTrack, *gWkAmmoFill; static UILabel *gWkLegend;
static int gWkPickIdx; static UIImageView *gWkPickIV; static double gWkMul[WK_N]; static BOOL gWkHas[WK_N]; static NSString *gWkSavedSig = @"";
static NSString *WkFmt(double v) { return [NSString stringWithFormat:@"%.4g", v]; }
// the AG_ sprite name of the held weapon: its own preview sprite when the game gives one, else matched from the weapon's object name
static NSString *WkAGName(NSString *sp, NSString *key) {
    if (sp.length) return [sp.lowercaseString hasPrefix:@"ag_"] ? sp : [@"AG_" stringByAppendingString:sp];
    for (int i = 0; kWkSprites[i]; i++) { NSString *c = @(kWkSprites[i]); if ([[c substringFromIndex:3].lowercaseString isEqualToString:key.lowercaseString]) return c; }
    return nil;
}
// ---- v27: built-in weapon pictures. A held weapon is matched by (1) its AG_ sprite name, (2) its object name = the weapon id (KelTec_UP1, AK47_UP0 ...), (3) its display name ----
static NSString *WkN(NSString *t) {
    NSMutableString *o = [NSMutableString string];
    for (NSUInteger i = 0; i < t.length; i++) { unichar c = [t characterAtIndex:i]; if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) [o appendFormat:@"%C", c]; else if (c >= 'A' && c <= 'Z') [o appendFormat:@"%C", (unichar)(c + 32)]; }
    return o;
}
static NSString *WkN0(NSString *t) { NSString *n = WkN(t); return [n hasSuffix:@"up0"] ? [n substringToIndex:n.length - 3] : n; }   // "_UP0" is the base weapon
static int WkIcoFind(NSString *sp, NSString *key, NSString *dn) {
    static NSMutableArray *idN, *nmN;
    if (!idN) { idN = [NSMutableArray array]; nmN = [NSMutableArray array]; for (int i = 0; i < WK_NICO; i++) { [idN addObject:WkN0(@(kWkIco[i].wid))]; [nmN addObject:WkN(@(kWkIco[i].name))]; } }
    if (sp.length) for (int i = 0; i < WK_NICO; i++) if (kWkIco[i].sprite[0] && [sp caseInsensitiveCompare:@(kWkIco[i].sprite)] == NSOrderedSame) return i;
    NSString *k = WkN0(key ?: @"");
    if (k.length) {
        for (int i = 0; i < WK_NICO; i++) if ([k isEqualToString:idN[i]]) return i;
        int best = -1; NSUInteger bl = 0;
        for (int i = 0; i < WK_NICO; i++) { NSString *c = idN[i]; if (c.length >= 5 && c.length > bl && [k containsString:c]) { best = i; bl = c.length; } }
        if (best >= 0) return best;
    }
    NSString *d = WkN(dn ?: @""); if (d.length) for (int i = 0; i < WK_NICO; i++) if ([d isEqualToString:nmN[i]]) return i;
    return -1;
}
static int WkIcoBySprite(NSString *sp) { return sp.length ? WkIcoFind(sp, nil, nil) : -1; }
static UIImage *WkIcoImage(int i) {
    static NSMutableDictionary *cache; if (i < 0 || i >= WK_NICO) return nil;
    if (!cache) cache = [NSMutableDictionary dictionary];
    UIImage *im = cache[@(i)]; if (im) return im;
    NSData *d = [[NSData alloc] initWithBase64EncodedString:@(kWkIco[i].b64) options:0];
    im = d ? [UIImage imageWithData:d scale:1.0] : nil; if (im) cache[@(i)] = im; return im;
}
static const double kWkPre[6][WK_N] = { {1,1,1,1,1,1,1}, {3,5,2,2,1.3,1.5,0.5}, {1,2,10,0.6,1,5,0}, {5,5,1,4,1.2,1,1}, {2,3,3,3,1,20,0}, {1,1,50,1,1,2,1} };
static NSString *const kWkPreName[6] = { @"Stock", @"Beast", @"Sniper", @"Spray", @"Laser", @"Boom" };
static NSString *const kWkPreIcon[6] = { @"arrow.counterclockwise", @"flame.fill", @"scope", @"bolt.horizontal.fill", @"rays", @"burst.fill" };
@interface OEPickLayer : UIView @end
@interface OEPanel : UIView <UIScrollViewDelegate, UITextFieldDelegate> {
    UILabel *_phLobby, *_phRoom, *_phFeed; CGFloat _phTop;
    UIView *_plView, *_poiView; CGFloat _plTop, _poiH; NSArray *_plData;
    void *_sel; float _step; int _page; CGFloat _cy[NPAGES], _cw, _logStart;
    NSMutableArray *_scrolls, *_tracks, *_thumbs, *_tabs, *_boxes, *_texts, *_checks, *_sliders, *_stepBtns, *_colRows, *_hRows, *_hTf, *_typed, *_mRows, *_logLabels, *_themeChecks;
    UIView *_side, *_title; UILabel *_ttl, *_hud, *_editInfo; UIButton *_closeBtn; UITextField *_nameTf, *_hexTf, *_crossHexTf, *_startTf, *_endTf; UILabel *_preview; BOOL _soft; OEBtn *_noSpreadB, *_superB; CADisplayLink *_dl; int _frames; CFTimeInterval _last;
    // v21
    OEScroll *_pager, *_tabStrip; UIView *_ind; UILabel *_brand; CGFloat _pw, _tx[NPAGES], _tw[NPAGES];
    // v21.1
    NSMutableArray *_heads, *_lines, *_pending, *_pendingS; NSMutableDictionary *_pt, *_ps; BOOL _saveQueued;
    UIView *_dot; CAGradientLayer *_sheen, *_glow;
    // v24 layout kit
    int _gc[NPAGES], _gi[NPAGES]; CGFloat _gh[NPAGES]; UIImageView *_voxIV;
}
+ (instancetype)shared;
- (void)selectTransform:(void *)t;
- (void)dismiss;
- (void)restoreSaved;
@end

@implementation OEPickLayer
- (void)touchesEnded:(NSSet *)t withEvent:(UIEvent *)e {
    void *tr = NULL;
    if (Pick([t.anyObject locationInView:self], &tr)) [[OEPanel shared] selectTransform:tr];
    [self removeFromSuperview];
}
@end

@implementation OEPanel
+ (instancetype)shared {
    static OEPanel *m; static dispatch_once_t o;
    dispatch_once(&o, ^{
        CGRect b = UIApplication.sharedApplication.windows.firstObject.bounds;
        CGFloat W = MAX(b.size.width, b.size.height), H = MIN(b.size.width, b.size.height);
        CGFloat pw = MAX(MIN(W * 0.46, 430), 340), ph = MIN(H * 0.84, 380);
        m = [[OEPanel alloc] initWithFrame:CGRectMake((W - pw) / 2, (H - ph) / 2, pw, ph)];
        NSArray *pp = [NSUserDefaults.standardUserDefaults arrayForKey:@"oe_pos"];   // v21.1: remembered panel position
        if (pp.count == 2) { CGFloat fx = [pp[0] doubleValue], fy = [pp[1] doubleValue]; if (fx > 0.05 && fx < 0.95 && fy > 0.05 && fy < 0.95) m.center = CGPointMake(fx * W, fy * H); }
    });
    return m;
}
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    _step = 0.5f; _scrolls = [NSMutableArray array]; _tracks = [NSMutableArray array]; _thumbs = [NSMutableArray array]; _tabs = [NSMutableArray array];
    _boxes = [NSMutableArray array]; _texts = [NSMutableArray array]; _checks = [NSMutableArray array]; _sliders = [NSMutableArray array];
    _stepBtns = [NSMutableArray array]; _colRows = [NSMutableArray array]; _hRows = [NSMutableArray array]; _hTf = [NSMutableArray array];
    _typed = [NSMutableArray array]; _mRows = [NSMutableArray array]; _logLabels = [NSMutableArray array];
    _themeChecks = [NSMutableArray array];
    // v21.1: section headers + saved settings (toggles / slider values are re-applied by -restoreSaved once the mod has started)
    _heads = [NSMutableArray array]; _lines = [NSMutableArray array]; _pending = [NSMutableArray array]; _pendingS = [NSMutableArray array];
    {
        NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
        NSDictionary *da = [ud dictionaryForKey:@"oe_toggles"], *db = [ud dictionaryForKey:@"oe_sliders"];
        _pt = da ? [da mutableCopy] : [NSMutableDictionary dictionary]; _ps = db ? [db mutableCopy] : [NSMutableDictionary dictionary];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(flushSave) name:UIApplicationWillResignActiveNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(flushSave) name:UIApplicationDidEnterBackgroundNotification object:nil];
    }
    self.layer.cornerRadius = 22; self.layer.cornerCurve = kCACornerCurveContinuous; self.layer.borderWidth = 1; self.clipsToBounds = YES; self.layer.zPosition = 1000;
    CGFloat W = f.size.width, H = f.size.height, hh = HDR_H, th = TAB_H, ch = H - hh - th - 4;
    _pw = W; _cw = W - 24;
    __unsafe_unretained OEPanel *me = self;
    // ---- header (drag handle): glowing dot + brand, live status, round close button, accent glow line ----
    _title = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, hh)]; [self addSubview:_title];
    _sheen = [CAGradientLayer layer]; _sheen.frame = _title.bounds; _sheen.startPoint = CGPointMake(0.5, 0); _sheen.endPoint = CGPointMake(0.5, 1); [_title.layer addSublayer:_sheen];
    _glow = [CAGradientLayer layer]; _glow.frame = CGRectMake(0, hh - 1.5, W, 1.5); _glow.startPoint = CGPointMake(0, 0.5); _glow.endPoint = CGPointMake(1, 0.5); [_title.layer addSublayer:_glow];
    _dot = [[UIView alloc] initWithFrame:CGRectMake(17, hh / 2 - 4, 8, 8)]; _dot.layer.cornerRadius = 4;
    _dot.layer.shadowOpacity = 0.9; _dot.layer.shadowRadius = 5; _dot.layer.shadowOffset = CGSizeZero; [_title addSubview:_dot];
    _brand = [[UILabel alloc] initWithFrame:CGRectMake(32, 0, 104, hh)];
    _brand.attributedText = [[NSAttributedString alloc] initWithString:@"SOFTWAREX" attributes:@{ NSKernAttributeName: @1.8, NSFontAttributeName: [UIFont systemFontOfSize:12 weight:UIFontWeightHeavy] }];
    [_title addSubview:_brand];
    _ttl = [[UILabel alloc] initWithFrame:CGRectMake(138, 0, W - 138 - 50, hh)]; _ttl.text = @"Ready"; _ttl.textAlignment = NSTextAlignmentRight;
    _ttl.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightMedium]; _ttl.adjustsFontSizeToFitWidth = YES; _ttl.minimumScaleFactor = 0.6; [_title addSubview:_ttl];
    _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom]; _closeBtn.frame = CGRectMake(W - 40, (hh - 28) / 2, 28, 28); _closeBtn.layer.cornerRadius = 14;
    UIImage *xi = [[UIImage systemImageNamed:@"xmark" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:10.5 weight:UIImageSymbolWeightBold]] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    if (xi) [_closeBtn setImage:xi forState:UIControlStateNormal]; else [_closeBtn setTitle:@"×" forState:UIControlStateNormal];
    [_closeBtn addTarget:self action:@selector(closeMenu) forControlEvents:UIControlEventTouchUpInside]; [_title addSubview:_closeBtn];
    [_title addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    // ---- tab slider: swipe it, tap a tab, or swipe the pages below; the gradient pill glides between tabs ----
    _tabStrip = [[OEScroll alloc] initWithFrame:CGRectMake(0, hh, W, th)];
    _tabStrip.showsHorizontalScrollIndicator = NO; _tabStrip.alwaysBounceHorizontal = YES; _tabStrip.delaysContentTouches = NO; [self addSubview:_tabStrip];
    OEGrad *pill = [[OEGrad alloc] initWithFrame:CGRectMake(10, PILL_Y, 80, PILL_H)]; pill.layer.cornerRadius = PILL_H / 2; pill.layer.cornerCurve = kCACornerCurveContinuous;
    ((CAGradientLayer *)pill.layer).startPoint = CGPointMake(0, 0); ((CAGradientLayer *)pill.layer).endPoint = CGPointMake(1, 1);
    pill.layer.shadowOpacity = 0.5; pill.layer.shadowRadius = 6; pill.layer.shadowOffset = CGSizeMake(0, 2);
    _ind = pill; [_tabStrip addSubview:_ind];
    NSArray *sym = @[@"person.fill", @"car.fill", @"lock.fill", @"cube.fill", @"face.smiling", @"gear", @"list.bullet.rectangle", @"antenna.radiowaves.left.and.right", @"scope", @"wrench.and.screwdriver.fill", @"cloud.fill", @"arrow.left.and.right", @"hammer.fill"];
    NSArray *names = @[@"General", @"Vehicles", @"Edit", @"Voxel", @"Emotes", @"Settings", @"Log", @"Photon", @"Crosshair", @"Dev Panel", @"Sky", @"Accessibility", @"Weapon Lab"];
    UIFont *tfont = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:12 weight:UIImageSymbolWeightSemibold];
    CGFloat tx = 10; OEBtn *byPage[NPAGES];
    for (int s = 0; s < NPAGES; s++) {
        int i = kOrd[s];
        CGFloat tw = ceil([names[i] sizeWithAttributes:@{NSFontAttributeName: tfont}].width), bw = tw + 14 + 32;
        OEBtn *t = [OEBtn buttonWithType:UIButtonTypeCustom]; t.frame = CGRectMake(tx, PILL_Y, bw, PILL_H); t.layer.cornerRadius = PILL_H / 2;
        UIImage *im = (i == 11) ? OEAccessIcon() : [[UIImage systemImageNamed:sym[i] withConfiguration:cfg] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        if (im) [t setImage:im forState:UIControlStateNormal];
        [t setTitle:names[i] forState:UIControlStateNormal]; t.titleLabel.font = tfont;
        t.imageEdgeInsets = UIEdgeInsetsMake(0, -3, 0, 3); t.titleEdgeInsets = UIEdgeInsetsMake(0, 3, 0, -3);
        t.act = ^{ [me showPage:i]; }; [t addTarget:t action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [_tabStrip addSubview:t]; byPage[i] = t; _tx[s] = tx; _tw[s] = bw; tx += bw + 4;
    }
    for (int i = 0; i < NPAGES; i++) [_tabs addObject:byPage[i]];
    _tabStrip.contentSize = CGSizeMake(tx + 6, th);
    // ---- pages: horizontally paged, each page scrolls vertically; soft fade at top/bottom edges ----
    UIView *clip = [[UIView alloc] initWithFrame:CGRectMake(0, hh + th, W, ch)]; [self addSubview:clip];
    CAGradientLayer *mk = [CAGradientLayer layer]; mk.frame = clip.bounds;
    mk.colors = @[(id)UIColor.clearColor.CGColor, (id)UIColor.blackColor.CGColor, (id)UIColor.blackColor.CGColor, (id)UIColor.clearColor.CGColor];
    mk.locations = @[@0, @(8.0 / ch), @(1 - 14.0 / ch), @1]; clip.layer.mask = mk;
    _pager = [[OEScroll alloc] initWithFrame:clip.bounds]; _pager.pagingEnabled = YES; _pager.showsHorizontalScrollIndicator = NO; _pager.showsVerticalScrollIndicator = NO;
    _pager.directionalLockEnabled = YES; _pager.delaysContentTouches = NO; _pager.delegate = self; _pager.contentSize = CGSizeMake(W * NPAGES, ch); [clip addSubview:_pager];
    for (int i = 0; i < NPAGES; i++) {
        OEScroll *sv = [[OEScroll alloc] initWithFrame:CGRectMake(kSlot[i] * W + 10, 0, W - 20, ch)];
        sv.showsVerticalScrollIndicator = YES; sv.alwaysBounceVertical = YES; sv.delaysContentTouches = NO; sv.delegate = self;
        [_pager addSubview:sv]; [_scrolls addObject:sv];
        [_tracks addObject:[UIView new]]; [_thumbs addObject:[UIView new]];   // legacy slots (custom scrollbars were removed)
        _cy[i] = 8;
    }
    // v24: General + Vehicles are built by their own tab builders (tile grids)
    [self buildGeneralTab];
    [self buildVehiclesTab];
    // ==== Edit tab (pg:2) ====
    {
        UIScrollView *sv = _scrolls[2];
        _editInfo = [[UILabel alloc] initWithFrame:CGRectMake(4, _cy[2], _cw - 4, 32)]; _editInfo.numberOfLines = 2;
        _editInfo.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium]; _editInfo.text = @"No object selected";
        [sv addSubview:_editInfo]; [_texts addObject:_editInfo]; _cy[2] += 38; sv.contentSize = CGSizeMake(_cw, _cy[2] + 8);
    }
    [self gbtn:@"Select" pg:2 col:0 span:2 act:^{ [me startPick]; }];
    [self gbtn:@"Undo" pg:2 col:2 span:1 act:^{ [me undo]; }];
    [self gbtn:@"Duplicate" pg:2 col:3 span:1 act:^{ [me dup]; }]; [self endRow:2];
    [self gbtn:@"X-" pg:2 col:0 span:1 act:^{ [me move:0 d:-1]; }]; [self gbtn:@"X+" pg:2 col:1 span:1 act:^{ [me move:0 d:1]; }];
    [self gbtn:@"Y-" pg:2 col:2 span:1 act:^{ [me move:1 d:-1]; }]; [self gbtn:@"Y+" pg:2 col:3 span:1 act:^{ [me move:1 d:1]; }]; [self endRow:2];
    [self gbtn:@"Z-" pg:2 col:0 span:1 act:^{ [me move:2 d:-1]; }]; [self gbtn:@"Z+" pg:2 col:1 span:1 act:^{ [me move:2 d:1]; }];
    [self gbtn:@"Size -" pg:2 col:2 span:1 act:^{ [me scale:0.9f]; }]; [self gbtn:@"Size +" pg:2 col:3 span:1 act:^{ [me scale:1.1f]; }]; [self endRow:2];
    [self gbtn:@"Rot X-" pg:2 col:0 span:1 act:^{ [me rot:0 d:-1]; }]; [self gbtn:@"Rot X+" pg:2 col:1 span:1 act:^{ [me rot:0 d:1]; }];
    [self gbtn:@"Rot Y-" pg:2 col:2 span:1 act:^{ [me rot:1 d:-1]; }]; [self gbtn:@"Rot Y+" pg:2 col:3 span:1 act:^{ [me rot:1 d:1]; }]; [self endRow:2];
    [self gbtn:@"Rot Z-" pg:2 col:0 span:1 act:^{ [me rot:2 d:-1]; }]; [self gbtn:@"Rot Z+" pg:2 col:1 span:1 act:^{ [me rot:2 d:1]; }];
    [self gbtn:@"Step x2" pg:2 col:2 span:1 act:^{ [me setStep:me->_step * 2]; }]; [self gbtn:@"Step /2" pg:2 col:3 span:1 act:^{ [me setStep:me->_step / 2]; }]; [self endRow:2];
    [self gbtn:@"Hide" pg:2 col:0 span:1 act:^{ [me hide]; }]; [self gbtn:@"Unhide" pg:2 col:1 span:1 act:^{ [me unhide]; }];
    [self gbtn:@"Delete" pg:2 col:2 span:1 act:^{ [me del]; }];
    [self gbtn:@"Col on/off" pg:2 col:3 span:1 act:^{
        ICALL(f, "UnityEngine.Collider::set_enabled");
        if (f && gCollider) { gColOn = !gColOn; ((void (*)(void *, BOOL))f)(gCollider, gColOn);
            [me setInfo:(gColOn ? @"Collider ON (collides again)" : @"Collider OFF (you can walk through it)")]; }
        else [me setInfo:@"Select an object first"];
    }]; [self endRow:2];
    [self gbtn:@"Tp to enemy" pg:2 col:0 span:2 act:^{ [me tpEnemy]; }];
    [self gbtn:@"Tp to selected" pg:2 col:2 span:2 act:^{ [me tpSel]; }]; [self endRow:2];
    [self teleportSectionPg:2];   // v20.2: players in this match + POI teleports
    [self buildVoxelTab];
    [self buildEmotesTab];
    [self buildCrosshairTab];
    [self buildDevPanel];   // v22.0
    [self buildSkyPanel];   // v22.15
    [self buildSettingsTab];
    [self buildLogTab];
    [self buildAccessibilityTab];   // v24 (page 11)
    [self buildWeaponLab];          // v25 (page 12, its own "Weapons" tab)
    [self buildPhotonPage];
    [self applyTheme];
    { int sp = (int)[NSUserDefaults.standardUserDefaults integerForKey:@"oe_page"]; [self showPage:(sp == 1 || sp == 3 || sp == 4 || sp == 5 || sp == 6 || sp == 8 || sp == 9 || sp == 10 || sp == 11 || sp == 12) ? sp : 0]; }
    return self;
}
#import "oe_photon_ui.inc"
// ===================== v24 LAYOUT KIT (grid cells, tiles, gauges, compact axis rows) =====================
- (void)gridBegin:(int)pg cols:(int)c h:(CGFloat)h { _gc[pg] = c; _gi[pg] = 0; _gh[pg] = h; }
- (CGRect)gridCell:(int)pg span:(int)sp {
    int c = _gc[pg]; CGFloat gap = 8, h = _gh[pg], w = (_cw - gap * (c - 1)) / c;
    if (sp > c) sp = c;
    if (_gi[pg] % c + sp > c) { _cy[pg] += h + gap; _gi[pg] += c - _gi[pg] % c; }   // does not fit in this row: next row
    int col = _gi[pg] % c; CGFloat y = _cy[pg];
    CGRect fr = CGRectMake(col * (w + gap), y, w * sp + gap * (sp - 1), h);
    _gi[pg] += sp;
    if (_gi[pg] % c == 0) _cy[pg] += h + gap;
    ((UIScrollView *)_scrolls[pg]).contentSize = CGSizeMake(_cw, MAX(_cy[pg], y + h + gap) + 8);
    return fr;
}
- (void)gridEnd:(int)pg {
    if (_gc[pg] && _gi[pg] % _gc[pg]) { _cy[pg] += _gh[pg] + 8; _gi[pg] = 0; }
    ((UIScrollView *)_scrolls[pg]).contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
// kind 2 = toggle tile, kind 3 = momentary tile. knob holds the icon view, box the glow dot.
- (OEBtn *)tileIn:(CGRect)fr title:(NSString *)lab icon:(NSString *)sym toggle:(BOOL)tog on:(BOOL)on pg:(int)pg {
    UIScrollView *sv = _scrolls[pg];
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = fr; b.layer.cornerRadius = 14; b.layer.cornerCurve = kCACornerCurveContinuous; b.layer.borderWidth = 1;
    b.kind = tog ? 2 : 3;
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightSemibold];
    UIImage *ic = sym.length ? [[UIImage systemImageNamed:sym withConfiguration:cfg] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] : nil;
    UIImageView *iv = [[UIImageView alloc] initWithImage:ic]; iv.contentMode = UIViewContentModeScaleAspectFit; iv.frame = CGRectMake(11, 9, 24, 24); iv.userInteractionEnabled = NO;
    [b addSubview:iv]; b.knob = iv;
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(10, fr.size.height - 28, fr.size.width - 16, 20)]; l.text = lab;
    l.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold]; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.6; l.userInteractionEnabled = NO;
    if (!ic && fr.size.height < 56) { l.frame = CGRectMake(6, 0, fr.size.width - 12, fr.size.height); l.textAlignment = NSTextAlignmentCenter; }
    [b addSubview:l]; b.lab = l;
    if (tog) {
        UIView *d = [[UIView alloc] initWithFrame:CGRectMake(fr.size.width - 19, 11, 8, 8)]; d.layer.cornerRadius = 4; d.userInteractionEnabled = NO;
        d.layer.shadowRadius = 5; d.layer.shadowOffset = CGSizeZero; [b addSubview:d]; b.box = d;
    }
    b.selected = on;
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:b]; [_checks addObject:b];
    return b;
}
// toggle tile. `key` is the ORIGINAL long title, so saved toggle states from older versions still load.
- (OEBtn *)tile:(NSString *)key label:(NSString *)lab icon:(NSString *)sym pg:(int)pg on:(BOOL)on span:(int)sp act:(void (^)(BOOL))a {
    BOOL persist = (pg != 5); NSNumber *saved = persist ? _pt[key] : nil; BOOL start = saved ? saved.boolValue : on;
    OEBtn *b = [self tileIn:[self gridCell:pg span:sp] title:lab icon:sym toggle:YES on:start pg:pg];
    __unsafe_unretained OEBtn *wb = b; __unsafe_unretained OEPanel *me = self; NSString *title = OEClean(key);
    if (persist) { b.pkey = key; b.onSet = a; if (start != on) [_pending addObject:b]; }
    b.act = ^{ wb.selected = !wb.selected; [me styleCheck:wb]; if (a) a(wb.selected); [me addLog:title on:wb.selected]; if (wb.pkey) [me sweepToggles]; };
    return b;
}
// momentary tile (flashes, runs a block)
- (OEBtn *)tact:(NSString *)lab icon:(NSString *)sym pg:(int)pg span:(int)sp act:(void (^)(void))a {
    OEBtn *b = [self tileIn:[self gridCell:pg span:sp] title:lab icon:sym toggle:NO on:NO pg:pg];
    __unsafe_unretained OEBtn *wb = b; __unsafe_unretained OEPanel *me = self;
    b.act = ^{ wb.selected = YES; [me styleCheck:wb]; if (a) a();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ wb.selected = NO; [me styleCheck:wb]; }); };
    return b;
}
- (void)styleTile:(OEBtn *)b {
    BOOL lit = b.selected; UIColor *ac = cAccent(), *hi = ContrastOn(cBg());
    b.backgroundColor = lit ? [ac colorWithAlphaComponent:0.20] : cBox();
    b.layer.borderColor = (lit ? ac : [cTxt() colorWithAlphaComponent:0.10]).CGColor; b.layer.borderWidth = lit ? 1.5 : 1;
    if ([b.knob isKindOfClass:UIImageView.class]) ((UIImageView *)b.knob).tintColor = lit ? ac : cTxt();
    b.lab.textColor = lit ? hi : cTxt();
    if (b.box) { b.box.backgroundColor = lit ? ac : cThumb(); b.box.layer.shadowColor = ac.CGColor; b.box.layer.shadowOpacity = lit ? 0.9 : 0; }
}
// a row of preset chips that jump a slider to a value
- (void)chips:(NSArray *)labels values:(NSArray *)vals slider:(OESldRow *)r pg:(int)pg {
    int n = (int)labels.count; [self gridBegin:pg cols:n h:34];
    for (int i = 0; i < n; i++) {
        float v = [vals[i] floatValue]; __unsafe_unretained OESldRow *rr = r;
        [self tact:labels[i] icon:nil pg:pg span:1 act:^{ [rr setV:v fire:YES]; }];
    }
    [self gridEnd:pg];
}
// big-readout slider card
- (OESldRow *)gauge:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm log:(BOOL)lg act:(void (^)(float))a {
    CGFloat y = _cy[pg];
    OESldRow *r = [self slider:t pg:pg min:mn max:mx def:d tmax:tm log:lg act:a];
    r.frame = CGRectMake(0, y, _cw, 74); [r makeGauge];
    _cy[pg] = y + 80; ((UIScrollView *)_scrolls[pg]).contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return r;
}
// slim X/Y/Z-style row with a coloured letter chip
- (OESldRow *)compactSlider:(NSString *)t pg:(int)pg chip:(NSString *)chip color:(UIColor *)col min:(float)mn max:(float)mx def:(float)d tmax:(float)tm act:(void (^)(float))a {
    CGFloat y = _cy[pg];
    OESldRow *r = [self slider:t pg:pg min:mn max:mx def:d tmax:tm act:a];
    r.frame = CGRectMake(0, y, _cw, 40); [r makeCompact:chip color:col];
    _cy[pg] = y + 46; ((UIScrollView *)_scrolls[pg]).contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return r;
}
// three side-by-side - / + steppers for the free camera
- (void)camPadPg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg], h = 78, cw3 = _cw / 3; __unsafe_unretained OEPanel *me = self;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, h)]; card.layer.cornerRadius = 14; card.layer.cornerCurve = kCACornerCurveContinuous; card.layer.borderWidth = 1;
    [sv addSubview:card]; [_boxes addObject:card];
    NSArray *ax = @[@"X", @"Y", @"Z"];
    for (int i = 0; i < 3; i++) {
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(i * cw3, 7, cw3, 16)]; l.text = [@"CAMERA " stringByAppendingString:ax[i]]; l.textAlignment = NSTextAlignmentCenter;
        l.font = [UIFont systemFontOfSize:10 weight:UIFontWeightHeavy]; [card addSubview:l]; [_texts addObject:l];
        for (int j = 0; j < 2; j++) {
            CGFloat bw = (cw3 - 20) / 2;
            OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(i * cw3 + 8 + j * (bw + 4), 28, bw, 40); b.layer.cornerRadius = 11; b.tag = 77;
            [b setTitle:j ? @"+" : @"\u2212" forState:UIControlStateNormal]; b.titleLabel.font = [UIFont boldSystemFontOfSize:20];
            b.act = ^{ [me cam:i d:j ? 1 : -1]; }; [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
            [card addSubview:b]; [_boxes addObject:b]; [_stepBtns addObject:b];
        }
    }
    _cy[pg] = y + h + 8; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (void)refreshVoxPreview { if (_voxIV) _voxIV.image = VoxPreview(_voxIV.bounds.size); }
- (void)copyLog {
    NSMutableString *s = [NSMutableString string]; for (UILabel *l in _logLabels) [s appendFormat:@"%@\n", l.text];
    UIPasteboard.generalPasteboard.string = s; [self setInfo:[NSString stringWithFormat:@"Copied %lu log line(s)", (unsigned long)_logLabels.count]];
}
- (void)logToEnd {
    UIScrollView *sv = _scrolls[6]; CGFloat over = sv.contentSize.height - sv.bounds.size.height;
    if (over > 0) [sv setContentOffset:CGPointMake(0, over) animated:YES];
}
- (void)axRefresh {
    float scr = AxScreenAsp(); NSString *l1;
    if (gAxMode == 1) l1 = [NSString stringWithFormat:@"BLACK BARS   %.3f : 1   (screen %.3f : 1)", gAxBars, scr];
    else if (gAxMode == 2) l1 = [NSString stringWithFormat:@"STRETCHED LOOK   camera aspect %.3f   (x%.2f wider, x%.2f taller)", scr * gAxSY / gAxSX, gAxSX, gAxSY];
    else l1 = [NSString stringWithFormat:@"NATIVE   %.3f : 1   (448:207, %dx%d)", scr, ScreenW(), ScreenH()];
    NSString *l2 = gAxResOn ? [NSString stringWithFormat:@"Render resolution stretched: %dx%d (%.0f%%)", ScreenW(), ScreenH(), gAxResScale * 100.f] : @"Render resolution: native";
    gAxInfoLab.text = [NSString stringWithFormat:@"%@\n%@", l1, l2];
    for (NSArray *e in gAxBTiles) { OEBtn *b = e[0]; b.selected = (gAxMode == 1 && fabsf(gAxBars - [e[1] floatValue]) < 0.004f); [self styleCheck:b]; }
    float cam = scr * gAxSY / gAxSX;
    for (NSArray *e in gAxSTiles) { OEBtn *b = e[0]; b.selected = (gAxMode == 2 && fabsf(cam - [e[1] floatValue]) < 0.01f); [self styleCheck:b]; }
    for (NSArray *e in gAxRTiles) { OEBtn *b = e[0]; b.selected = (gAxResOn && gAxResAspect > 0 && fabsf(gAxResAspect - [e[1] floatValue]) < 0.004f); [self styleCheck:b]; }
}
// small ratio-shaped outline drawn on a tile (so every ratio button shows its own shape)
- (void)addRatioIcon:(float)r to:(OEBtn *)b {
    CGFloat iw, ih; if (r >= 30.f / 18.f) { iw = 30; ih = 30 / r; } else { ih = 18; iw = 18 * r; }
    iw = MAX(iw, 5); ih = MAX(ih, 5);
    UIView *ri = [[UIView alloc] initWithFrame:CGRectMake((b.bounds.size.width - iw) / 2, 8 + (20 - ih) / 2, iw, ih)];
    ri.layer.borderWidth = 1.5; ri.layer.cornerRadius = 2.5; ri.layer.borderColor = [UIColor colorWithWhite:0.55 alpha:1].CGColor; ri.userInteractionEnabled = NO; [b addSubview:ri];
}
// ===================== v24 TAB BUILDERS =====================
// ---------- GENERAL: "command deck" - 3-column glow tiles + preset chips under the sliders ----------
- (void)buildGeneralTab {
    __unsafe_unretained OEPanel *me = self;
    [self nameRowPg:0];
    [self header:@"NAME TAGS" pg:0];
    [self gridBegin:0 cols:3 h:62];
    [self tile:@"Rainbow name (overrides the two colour codes)" label:@"Rainbow name" icon:@"paintpalette.fill" pg:0 on:NO span:1 act:^(BOOL on) { gRainbow = on; [me updatePreview]; }];
    [self tile:@"Add SoftwareX to the end of the name" label:@"SoftwareX tag" icon:@"tag.fill" pg:0 on:NO span:1 act:^(BOOL on) { me->_soft = on; [me updatePreview]; }];
    [self tile:@"Broadcast name to others (repeats every 3 s in a match)" label:@"Broadcast name" icon:@"dot.radiowaves.left.and.right" pg:0 on:NO span:1 act:^(BOOL on) {
        gBroadcast = on; gBroadcastAt = CFAbsoluteTimeGetCurrent();
        [me setInfo:on ? IL2BroadcastName() : @"Broadcast OFF"]; }];
    [self gridEnd:0];

    [self header:@"PLAYER" pg:0];
    OESldRow *rs = [self slider:@"Player speed (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:0 value:v]; }];
    [_mRows addObject:rs];
    [self chips:@[@"1x", @"2x", @"5x", @"10x", @"25x"] values:@[@1, @2, @5, @10, @25] slider:rs pg:0];
    OESldRow *rj = [self slider:@"Player jump height (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:1 value:v]; }];
    [_mRows addObject:rj];
    [self chips:@[@"1x", @"2x", @"5x", @"10x", @"25x"] values:@[@1, @2, @5, @10, @25] slider:rj pg:0];
    OESldRow *rp = [self slider:@"Player size (x scale, 0.1 - 100)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) {
        gPScale = v; PlayerScaleTick();
        [me setInfo:MyPlayer() ? [NSString stringWithFormat:@"Player size x%.3g", v] : @"Player size set - applies once a mission is running"]; }];
    [self chips:@[@"0.5x", @"1x", @"2x", @"5x"] values:@[@0.5f, @1, @2, @5] slider:rp pg:0];
    OESldRow *re = [self slider:@"Enemy size (x scale, 0.1 - 100)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) {
        gEScale = v; EnemyScaleTick();
        [me setInfo:[NSString stringWithFormat:@"Enemy size x%.3g (%d enemy object(s) found)", v, gEN]]; }];
    [self chips:@[@"0.5x", @"1x", @"2x", @"5x"] values:@[@0.5f, @1, @2, @5] slider:re pg:0];

    [self header:@"ABILITIES" pg:0];
    [self gridBegin:0 cols:3 h:62];
    [self tile:@"Fly (floats you in the air where you are now - walk around smoothly)" label:@"Fly" icon:@"airplane" pg:0 on:NO span:1 act:^(BOOL on) {
        gFly = on; if (on) FlyCapture();
        [me setInfo:on ? (MyPlayer() ? @"Fly ON - gravity off, height kept (use Fly height +/- to move up/down)" : @"Fly ON - no player yet, turn it off and on in a mission") : @"Fly OFF"]; }];
    [self tile:@"Auto shoot (holds the shoot button down + fires your current weapon)" label:@"Auto shoot" icon:@"scope" pg:0 on:NO span:1 act:^(BOOL on) {
        gAutoShoot = on;
        if (on) [me setInfo:AutoShootProbe()];
        else { AutoShootObjs(0); [me setInfo:@"Auto shoot OFF"]; } }];
    [self tile:@"Akimbo (copies the weapon in your hand into your empty hand)" label:@"Akimbo" icon:@"square.on.square" pg:0 on:NO span:1 act:^(BOOL on) {
        gAkimbo = on; gAkAt = 0; gAkMsg = @"";
        if (!on) { AkimboClear(); [me setInfo:@"Akimbo OFF"]; return; }
        if (gVer != 656) { [me setInfo:@"Akimbo is 6.5.6 only"]; return; }
        if (!MyPlayer()) { [me setInfo:@"Akimbo ON - starts once a mission is running"]; return; }
        AkimboTick(); [me setInfo:gAkMsg.length ? gAkMsg : @"Akimbo ON - hold a weapon"]; }];
    [self tile:@"Infinite jetpack (fuel never runs out)" label:@"Infinite jetpack" icon:@"arrow.up.circle.fill" pg:0 on:NO span:1 act:^(BOOL on) { [me setJet:on]; }];
    [self gridEnd:0];
    [self stepper:@"Fly height - / +" pg:0 minus:^{ gFlyY -= 1.f; } plus:^{ gFlyY += 1.f; }];
    OESldRow *rw = [self slider:@"Weapon size (x scale, 0.1 - 20 - your weapons + the Akimbo copy)" pg:0 min:0.1f max:20.f def:1.f tmax:20.f log:YES act:^(float v) {
        gWScale = v; WeaponScaleTick();
        [me setInfo:MyPlayer() ? [NSString stringWithFormat:@"Weapon size x%.3g", v] : @"Weapon size set - applies once a mission is running"]; }];
    [self chips:@[@"0.5x", @"1x", @"2x", @"4x"] values:@[@0.5f, @1, @2, @4] slider:rw pg:0];
    [self header:@"JETPACK" pg:0];
    OESldRow *rjp = [self slider:@"Jetpack speed (x multiplier)" pg:0 min:0.1f max:100.f def:1.f tmax:100.f log:YES act:^(float v) { [me setMod:2 value:v]; }];
    [_mRows addObject:rjp];
    [self chips:@[@"1x", @"2x", @"5x", @"10x"] values:@[@1, @2, @5, @10] slider:rjp pg:0];

    [self header:@"COMBAT" pg:0];
    [self gridBegin:0 cols:3 h:62];
    [self tile:@"Silent aim (treats your gun like a melee weapon, auto-aiming it at the nearest player in the radius below)" label:@"Silent aim" icon:@"target" pg:0 on:NO span:1 act:^(BOOL on) {
        gSilent = on; [me setInfo:on ? @"Silent aim ON" : @"Silent aim OFF"]; }];
    [self tile:@"God mode (immortal + full health/armor)" label:@"God mode" icon:@"shield.lefthalf.filled" pg:0 on:NO span:1 act:^(BOOL on) { [me setGod:on]; }];
    [self tile:@"Rapid fire (fast fire + 300 bullets per shot)" label:@"Rapid fire" icon:@"bolt.fill" pg:0 on:NO span:1 act:^(BOOL on) { [me setRapid:on]; }];
    _noSpreadB = [self tile:@"No spread (bullets straight, reticle still)" label:@"No spread" icon:@"scope" pg:0 on:NO span:1 act:^(BOOL on) { [me setNoSpread:on]; }];
    _superB = [self tile:@"Super spread (bullets go every direction)" label:@"Super spread" icon:@"burst.fill" pg:0 on:NO span:1 act:^(BOOL on) { [me setSuperSpread:on]; }];
    [self tile:@"Infinite range (every gun hits from any distance)" label:@"Infinite range" icon:@"arrow.up.left.and.arrow.down.right" pg:0 on:NO span:1 act:^(BOOL on) {
        gInfRange = on; [me setInfo:on ? @"Infinite range ON (guns only - melee uses the toggle below)" : @"Infinite range OFF"]; }];
    [self tile:@"Melee soft aim (auto-faces the nearest player when they're in range)" label:@"Melee soft aim" icon:@"hand.point.right.fill" pg:0 on:NO span:1 act:^(BOOL on) {
        gMeleeAim = on; [me setInfo:on ? @"Melee soft aim ON" : @"Melee soft aim OFF"]; }];
    [self tile:@"One shot (99999999 damage on every weapon)" label:@"One shot" icon:@"1.circle.fill" pg:0 on:NO span:1 act:^(BOOL on) { [me setOneShot:on]; }];
    [self gridEnd:0];
    [self gauge:@"Silent aim radius (metres, from you - slide or type up to 2000)" pg:0 min:1.f max:500.f def:50.f tmax:2000.f log:YES act:^(float v) {
        gSilentR = v; [me setInfo:[NSString stringWithFormat:@"Silent aim radius = %.3g m%@", v, gSilent ? [NSString stringWithFormat:@"  (%d killed so far)", gSilentKills] : @""]]; }];
    [self gauge:@"Melee aim range (metres)" pg:0 min:1.f max:500.f def:50.f tmax:2000.f log:YES act:^(float v) {
        gMeleeRange = v; [me setInfo:[NSString stringWithFormat:@"Melee aim range = %.3g m", v]]; }];

    [self header:@"IMMUNITY & SAFETY" pg:0];
    [self gridBegin:0 cols:3 h:62];
    [self tile:@"Anti-freeze (freeze weapons can't stop you)" label:@"Anti-freeze" icon:@"snowflake" pg:0 on:NO span:1 act:^(BOOL on) { [me setAntiFreeze:on]; }];
    [self tile:@"Anti-snow (snow weapons can't trip you)" label:@"Anti-snow" icon:@"cloud.snow.fill" pg:0 on:NO span:1 act:^(BOOL on) { [me setAntiSnow:on]; }];
    [self tile:@"Anti-fire (fire effects can't be applied to you, so no burn damage)" label:@"Anti-fire" icon:@"flame" pg:0 on:NO span:1 act:^(BOOL on) {
        gAntiFire = on; [me setInfo:on ? (gVer == 656 ? @"Anti-fire ON - fire weapons can't burn you" : @"Anti-fire is 6.5.6 only") : @"Anti-fire OFF"]; }];
    [self tile:@"No fall damage (off = fall damage is back)" label:@"No fall damage" icon:@"arrow.down.to.line" pg:0 on:NO span:1 act:^(BOOL on) { [me setNoFall:on]; }];
    [self tile:@"Anti-water (water effects can't slow you)" label:@"Anti-water" icon:@"drop.fill" pg:0 on:NO span:1 act:^(BOOL on) { gAntiWater = on; IceWaterTick(); [me setInfo:NewMsg(@"Anti-water", on)]; }];
    [self tile:@"Invisibility (hide your own model - local only)" label:@"Invisibility" icon:@"eye.slash.fill" pg:0 on:NO span:1 act:^(BOOL on) { gInvis = on; InvisTick(); [me setInfo:NewMsg(@"Invisibility", on)]; }];
    [self tile:@"Lock respawn position (saves where you stand now)" label:@"Lock respawn" icon:@"mappin.and.ellipse" pg:0 on:NO span:1 act:^(BOOL on) {
        gLockRespawn = on; if (on) LockRespawnCapture();
        [me setInfo:on ? (gHaveLockedRespawn ? @"Lock respawn ON - after you die you are put back at this spot" : @"Lock respawn ON - but no player yet, turn it off and on again in a mission") : @"Lock respawn OFF"]; }];
    [self gridEnd:0];

    [self header:@"WORLD" pg:0];
    [self gauge:@"FOV (-1 = game default)" pg:0 min:-1.f max:120.f def:-1.f tmax:170.f log:NO act:^(float v) { gFOV = v; FOVTick(); [me setInfo:NewMsg(@"FOV", v >= 0)]; }];
    OESldRow *rt = [self slider:@"Time Scale (0.1x - 10x)" pg:0 min:0.1f max:10.f def:1.f tmax:10.f log:YES act:^(float v) { ICALL(f, "UnityEngine.Time::set_timeScale"); if (f) ((void (*)(float))f)(v); }];
    [self chips:@[@"0.25x", @"0.5x", @"1x", @"2x", @"4x"] values:@[@0.25f, @0.5f, @1, @2, @4] slider:rt pg:0];
    [self slider:@"Fog Density" pg:0 min:0.f max:0.1f def:0.f tmax:1.f act:^(float v) { ICALL(f, "UnityEngine.RenderSettings::set_fogDensity"); if (f) ((void (*)(float))f)(v); }];
    [self slider:@"Ambient Light" pg:0 min:0.f max:2.f def:1.f tmax:4.f act:^(float v) {
        ICALL(f, "UnityEngine.RenderSettings::INTERNAL_set_ambientLight"); Col c = {v, v, v, 1}; if (f) ((void (*)(Col *))f)(&c); }];
    [self gridBegin:0 cols:3 h:62];
    [self tile:@"FPS / position overlay" label:@"FPS overlay" icon:@"speedometer" pg:0 on:NO span:1 act:^(BOOL on) { [me setHud:on]; }];
    [self tile:@"Hide gameplay controls (stay tappable, just invisible)" label:@"Hide controls" icon:@"rectangle.dashed" pg:0 on:NO span:1 act:^(BOOL on) { gHideControls = on; [me setInfo:@"Best effort - toggle off/on after a respawn if some reappear"]; }];
    [self tile:@"Auto-sync hitboxes" label:@"Auto-sync hitboxes" icon:@"viewfinder" pg:0 on:YES span:1 act:^(BOOL on) { gAuto = on; }];
    [self gridEnd:0];

    [self header:@"FREE CAMERA" pg:0];
    [self camPadPg:0];

    [self header:@"TOOLS" pg:0];
    [self gridBegin:0 cols:3 h:44];
    [self tact:@"Reset speed" icon:nil pg:0 span:1 act:^{ [me resetMod:0]; }];
    [self tact:@"Reset jump" icon:nil pg:0 span:1 act:^{ [me resetMod:1]; }];
    [self tact:@"Reset jetpack" icon:nil pg:0 span:1 act:^{ [me resetMod:2]; }];
    [self tact:@"Reset camera" icon:nil pg:0 span:1 act:^{ gCamOff[0] = gCamOff[1] = gCamOff[2] = 0; [me setInfo:@"Free camera reset to the game's own position"]; }];
    [self tact:@"Controls diag" icon:nil pg:0 span:1 act:^{ [me logStr:HideControlsDiag()]; [me setInfo:@"Image names - see Log tab, [MATCH] = would be hidden"]; }];
    [self tact:@"Photon scan" icon:nil pg:0 span:1 act:^{ [me logStr:OERoomAPIScan(NO)]; [me setInfo:@"Photon scan complete - see Log tab"]; }];
    [self tact:@"Match scan" icon:nil pg:0 span:1 act:^{ [me logStr:OERoomAPIScan(YES)]; [me setInfo:@"Match scan complete - see Log tab"]; }];
    [self tact:@"End session" icon:nil pg:0 span:1 act:^{
        [me addLog:@"NOT RUN: exact room close/leave signatures and callback flow are not yet verified." on:NO];
        [me setInfo:@"Not wired - run both API scans and share the Log output"]; }];
    [self gridEnd:0];
}

// ---------- VEHICLES: "garage dash" - 2-column big tiles, big-number gauge cards, 3-column diagnostics ----------
- (void)buildVehiclesTab {
    __unsafe_unretained OEPanel *me = self;
    [self header:@"GARAGE CONTROLS" pg:1];
    [self gridBegin:1 cols:2 h:72];
    [self tile:@"Anti-bulldoze (immune to being run over by cars)" label:@"Anti-bulldoze" icon:@"shield.fill" pg:1 on:NO span:1 act:^(BOOL on) { [me setAntiBulldoze:on]; }];
    [self tile:@"Steal cars (door button targets the nearest car within 12 m, even other players')" label:@"Steal cars" icon:@"key.fill" pg:1 on:NO span:1 act:^(BOOL on) {
        gSteal = on; [me setInfo:on ? (gVer == 656 ? @"Steal cars ON - walk up to a car and press the door button. If it refuses, use 'Enter nearest car'" : @"Steal cars is 6.5.6 only") : @"Steal cars OFF"]; }];
    [self tile:@"Remove car spawn cooldown (instant respawn of your car)" label:@"No car cooldown" icon:@"timer" pg:1 on:NO span:1 act:^(BOOL on) {
        gNoCarCD = on; [me setInfo:on ? (gVer == 656 ? @"Car cooldown removal ON - run 'Cooldown diag' if the wait is still there" : @"Car cooldown removal is 6.5.6 only") : @"Car cooldown removal OFF (original timers restored)"]; }];
    [self tile:@"Infinite nitro (nitro fuel locked at full while boosting)" label:@"Infinite nitro" icon:@"flame.fill" pg:1 on:NO span:1 act:^(BOOL on) {
        gInfNitro = on; [me setInfo:on ? (CurCar() ? @"Infinite nitro ON" : @"Infinite nitro ON - applies while you are driving a car") : @"Infinite nitro OFF"]; }];
    [self tile:@"Vehicle speed boost (while driving)" label:@"Speed boost" icon:@"speedometer" pg:1 on:NO span:1 act:^(BOOL on) { gCarSpeedOn = on; [me setInfo:NewMsg(@"Vehicle speed", on)]; }];
    [self tact:@"Enter nearest car" icon:@"arrow.right.circle.fill" pg:1 span:1 act:^{ [me setInfo:EnterNearestCar()]; }];
    [self gridEnd:1];
    [self header:@"POWER" pg:1];
    [self gauge:@"Car jump height (x multiplier - game's own jump button)" pg:1 min:0.1f max:50.f def:1.f tmax:1000.f log:YES act:^(float v) {
        gCarJumpMult = v; gCarJumpOn = (v != 1.f); [me setInfo:NewMsg(@"Car jump", gCarJumpOn)]; }];
    [self gauge:@"Nitro boost power (x multiplier, CarBoostButton - up to 1000)" pg:1 min:0.1f max:1000.f def:1.f tmax:1000.f log:YES act:^(float v) {
        gNitroMult = v; gNitroOn = (v > 1.001f); [me setInfo:[NSString stringWithFormat:@"Nitro boost power x%.3g (applies while CarBoostButton is held)", v]]; }];
    [self gauge:@"Vehicle speed (x multiplier - top speed + gas push)" pg:1 min:0.1f max:20.f def:1.f tmax:100.f log:YES act:^(float v) { gCarSpeedMult = v; [me setInfo:NewMsg(@"Vehicle speed", gCarSpeedOn)]; }];
    [self header:@"TITAN" pg:1];
    [self gridBegin:1 cols:2 h:64];
    [self tile:@"Titan: unlimited ammo (no reload wait)" label:@"Unlimited ammo" icon:@"infinity" pg:1 on:NO span:1 act:^(BOOL on) { gTitanAmmo = on; [me setInfo:NewMsg(@"Titan ammo", on)]; }];
    [self tile:@"Titan: rapid fire (reload + repeat-shot times x0.1)" label:@"Rapid fire" icon:@"bolt.fill" pg:1 on:NO span:1 act:^(BOOL on) { gTitanRapid = on; [me setInfo:NewMsg(@"Titan rapid fire", on)]; }];
    [self gridEnd:1];
    [self gauge:@"Titan speed (x multiplier, while driving a Titan)" pg:1 min:0.1f max:20.f def:1.f tmax:20.f log:YES act:^(float v) {
        gTitanSpeedMod.on = (v != 1.f); gTitanSpeedMod.val = v; [me setInfo:NewMsg(@"Titan speed", gTitanSpeedMod.on)]; }];
    [self header:@"DIAGNOSTICS" pg:1];
    [self gridBegin:1 cols:3 h:44];
    [self tact:@"Steal diag" icon:nil pg:1 span:1 act:^{ [me logStr:StealDiag()]; [me setInfo:@"Steal diagnostics done - see Log tab"]; }];
    [self tact:@"Cooldown diag" icon:nil pg:1 span:1 act:^{ [me logStr:CooldownDiag()]; [me setInfo:@"Cooldown scan done - see Log tab"]; }];
    [self tact:@"Scan offsets" icon:nil pg:1 span:1 act:^{ [me logStr:CarScan()]; [me setInfo:@"Car scan done - see Log tab"]; }];
    [self tact:@"CHECK ALL" icon:nil pg:1 span:1 act:^{ [me logStr:CarVerify()]; [me setInfo:@"Check done - see Log tab"]; }];
    [self tact:@"RCC floats" icon:nil pg:1 span:1 act:^{ [me logStr:CarFloatDump(0)]; [me setInfo:@"RCC dump done - see Log tab"]; }];
    [self tact:@"Car floats" icon:nil pg:1 span:1 act:^{ [me logStr:CarFloatDump(1)]; [me setInfo:@"Car dump done - see Log tab"]; }];
    [self gridEnd:1];
}

// ---------- VOXEL: live hitbox preview + X/Y/Z colour-coded slim sliders ----------
- (void)buildVoxelTab {
    __unsafe_unretained OEPanel *me = self;
    NSArray *ax = @[@"X", @"Y", @"Z"];
    UIColor *axc[3] = { RGB(0xFF5A5F), RGB(0x3DDC84), RGB(0x4DA3FF) };
    [self header:@"PREVIEW" pg:3];
    { UIScrollView *sv = _scrolls[3]; CGFloat y = _cy[3];
      UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 92)]; card.layer.cornerRadius = 14; card.layer.cornerCurve = kCACornerCurveContinuous; card.layer.borderWidth = 1;
      [sv addSubview:card]; [_boxes addObject:card];
      _voxIV = [[UIImageView alloc] initWithFrame:card.bounds]; [card addSubview:_voxIV];
      _cy[3] = y + 100; sv.contentSize = CGSizeMake(_cw, _cy[3] + 8); }
    for (int g = 0; g < 2; g++) {
        [self header:g ? @"BODY HITBOX" : @"HEAD HITBOX" pg:3];
        NSMutableArray *rows = [NSMutableArray array];
        for (int i = 0; i < 3; i++) {
            NSString *nm = [NSString stringWithFormat:@"%@ hitbox %@", g ? @"Body" : @"Head", ax[i]];
            OESldRow *r = [self compactSlider:nm pg:3 chip:ax[i] color:axc[i] min:0.1f max:55.f def:gDef[g][i] tmax:200.f act:^(float v) { gSz[g][i] = v; [me applyGroup:g]; }];
            [rows addObject:r];
        }
        [_hRows addObject:rows];
        [self gridBegin:3 cols:1 h:40];
        [self tact:g ? @"Reset body hitbox" : @"Reset head hitbox" icon:nil pg:3 span:1 act:^{ [me resetGroup:g]; }];
        [self gridEnd:3];
    }
    [self header:@"PICKED COLLIDER" pg:3];
    [self gridBegin:3 cols:1 h:44];
    [self tact:@"Load picked box collider values (pick one on the Edit tab)" icon:@"square.and.arrow.down" pg:3 span:1 act:^{ [me loadCol]; }];
    [self gridEnd:3];
    NSArray *cn = @[@"Box Size X", @"Box Size Y", @"Box Size Z", @"Box Center X", @"Box Center Y", @"Box Center Z"];
    for (int i = 0; i < 6; i++) {
        OESldRow *r = [self compactSlider:cn[i] pg:3 chip:ax[i % 3] color:axc[i % 3] min:(i < 3 ? 0.05f : -10.f) max:(i < 3 ? 20.f : 10.f) def:(i < 3 ? 1.f : 0.f) tmax:100.f act:^(float v) { [me colChanged]; }];
        [_colRows addObject:r];
    }
    [self refreshVoxPreview];
}
// ---------- EMOTES: glow effect tiles, 3 move tiles, a pill grid of emotes, 4x2 save/load strip ----------
- (void)buildEmotesTab {
    __unsafe_unretained OEPanel *me = self;
    [self header:@"EFFECTS" pg:4];
    static const char *fxIcon[3] = { "flame.fill", "leaf.fill", "snowflake" };
    [self gridBegin:4 cols:3 h:74];
    for (int i = 0; i < 3; i++)
        [self tile:@(kFx[i].label) label:@(kFx[i].label) icon:@(fxIcon[i]) pg:4 on:NO span:1 act:^(BOOL on) {
            gFx[i] = on; gFxSent[i] = 0; if (!on) FxClear(i);
            [me setInfo:[NSString stringWithFormat:@"%s %@", kFx[i].label, on ? @"ON" : @"OFF (gone for others within 3 s)"]]; }];
    [self gridEnd:4];
    [self gridBegin:4 cols:2 h:42];
    [self tact:@"Try next RPC method" icon:nil pg:4 span:1 act:^{
        gRpcPick++; memset(gFxSent, 0, sizeof gFxSent); [me setInfo:[NSString stringWithFormat:@"Now using RPC choice %d (last: %@)", gRpcPick + 1, gRpcMsg]]; }];
    [self tact:@"Effect send status" icon:nil pg:4 span:1 act:^{ [me logStr:gRpcMsg]; [me setInfo:gRpcMsg]; }];
    [self gridEnd:4];

    [self header:@"MOVES (EVERYONE SEES)" pg:4];
    static const char *mvIcon[3] = { "arrow.triangle.2.circlepath", "arrow.up.and.down", "music.note" };
    NSMutableArray *moveBtns = [NSMutableArray array];
    [self gridBegin:4 cols:3 h:64];
    for (int i = 0; i < 3; i++)
        [moveBtns addObject:[self tile:[@"Move (everyone sees): " stringByAppendingString:@(kMoves[i])] label:@(kMoves[i]) icon:@(mvIcon[i]) pg:4 on:NO span:1 act:^(BOOL on) {
            for (int j = 0; j < 3; j++) if (j != i) { OEBtn *o = moveBtns[j]; o.selected = NO; [me styleCheck:o]; }
            gMove = on ? i : -1; gMoveP = NULL; }]];
    [self gridEnd:4];

    [self header:@"EMOTES" pg:4];
    [self gridBegin:4 cols:1 h:50];
    [self tile:@"Share emotes with mod friends (adds a hidden tag to your name)" label:@"Share emotes with mod friends" icon:@"person.2.fill" pg:4 on:NO span:1 act:^(BOOL on) {
        gShare = on; SendTag(on ? gEmote : -1); [me setInfo:on ? @"Sharing ON (friends need it on too)" : @"Sharing OFF"]; }];
    [self gridEnd:4];
    NSMutableArray *emoteBtns = [NSMutableArray array];
    [self gridBegin:4 cols:3 h:40];
    for (int i = 0; i < NEMOTE; i++) {
        OEBtn *b = [self tile:[@"Emote: " stringByAppendingString:@(kEmotes[i])] label:@(kEmotes[i]) icon:nil pg:4 on:NO span:1 act:^(BOOL on) {
            if (gEmote >= 0) EmoteApply(gEmote, NO);
            for (int j = 0; j < (int)emoteBtns.count; j++) if (j != i) { OEBtn *o = emoteBtns[j]; o.selected = NO; [me styleCheck:o]; }
            gEmote = on ? i : -1;
            if (gShare) SendTag(gEmote);
            int n = on ? EmoteApply(i, YES) : 0;
            [me setInfo:!on ? @"Emote OFF" : (n ? [NSString stringWithFormat:@"Playing %s", kEmotes[i]] : @"Clip not loaded here or not compatible with your model")]; }];
        [emoteBtns addObject:b];
    }
    [self gridEnd:4];

    [self header:@"SAVE SLOTS" pg:4];
    [self gridBegin:4 cols:4 h:38];
    for (int i = 0; i < 4; i++) [self tact:[NSString stringWithFormat:@"Save %d", i + 1] icon:nil pg:4 span:1 act:^{ [me saveSlot:i]; }];
    for (int i = 0; i < 4; i++) [self tact:[NSString stringWithFormat:@"Load %d", i + 1] icon:nil pg:4 span:1 act:^{ [me loadSlot:i]; }];
    [self gridEnd:4];
}

// ---------- CROSSHAIR: live preview card, a picture grid of every style, round colour chips ----------
- (void)buildCrosshairTab {
    __unsafe_unretained OEPanel *me = self;
    { NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;
      NSString *sh = [ud stringForKey:@"oe_xh_hex"]; unsigned hv = 0; if (sh.length && HexParse(sh, &hv)) gCrossHex = hv;
      NSInteger ss = [ud integerForKey:@"oe_xh_style"]; gCrossStyle = (ss >= 0 && ss < XH_COUNT) ? (int)ss : 0; }
    [self header:@"PREVIEW" pg:8];
    { UIScrollView *sv = _scrolls[8]; CGFloat y = _cy[8];
      UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 108)]; card.layer.cornerRadius = 16; card.layer.cornerCurve = kCACornerCurveContinuous; card.clipsToBounds = YES;
      card.layer.borderWidth = 1; card.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.14].CGColor;
      CAGradientLayer *gl = [CAGradientLayer layer]; gl.frame = card.bounds; gl.colors = @[(id)RGB(0x2A3B2C).CGColor, (id)RGB(0x1A2430).CGColor]; [card.layer addSublayer:gl];
      gXhPrev = [[OECrosshair alloc] initWithFrame:CGRectMake(0, 0, 80, 80)]; gXhPrev.center = CGPointMake(_cw / 2, 54); gXhPrev.userInteractionEnabled = NO; gXhPrev.backgroundColor = UIColor.clearColor;
      gXhPrev.style = gCrossStyle; gXhPrev.color = RGB((int)gCrossHex); [gXhPrev redraw]; [card addSubview:gXhPrev];
      [sv addSubview:card]; _cy[8] = y + 116; sv.contentSize = CGSizeMake(_cw, _cy[8] + 8); }
    [self gridBegin:8 cols:2 h:52];
    [self tile:@"Disable game crosshair" label:@"Hide game crosshair" icon:@"eye.slash" pg:8 on:NO span:1 act:^(BOOL on) {
        gHideGameCrosshair = on; [me setInfo:on ? @"Game crosshair hidden (best effort)" : @"Game crosshair restored"]; }];
    [self tile:@"Show custom crosshair" label:@"Custom crosshair" icon:@"plus.viewfinder" pg:8 on:NO span:1 act:^(BOOL on) { gCustomCrosshair = on; UpdateCrosshair(); [me setInfo:on ? @"Custom crosshair ON" : @"Custom crosshair OFF"]; }];
    [self gridEnd:8];
    [self header:@"STYLE" pg:8];
    NSArray *styleNames = @[@"Dot", @"Cross", @"Circle", @"Circle + dot", @"T-shape", @"Tight cross", @"Wide cross", @"X mark", @"Corner brackets", @"Micro dot",
        @"Dot + ticks", @"X + dot", @"Sniper scope", @"Double ring", @"Diamond", @"Chevron", @"Four dots", @"Hex ring", @"Tactical ring", @"Triangle",
        @"Arrows in", @"Ring + cross", @"Ring + long cross", @"Star", @"Square brackets", @"Radar"];
    NSMutableArray *styleBtns = [NSMutableArray array];
    [self gridBegin:8 cols:4 h:70];
    for (int i = 0; i < XH_COUNT; i++) {
        int idx = i;
        OEBtn *b = [self tile:styleNames[i] label:styleNames[i] icon:nil pg:8 on:(i == gCrossStyle) span:1 act:^(BOOL on) {
            OEBtn *self_ = styleBtns[idx];
            if (!on) { self_.selected = YES; [me styleCheck:self_]; }   // one style is always selected
            for (int j = 0; j < XH_COUNT; j++) if (j != idx) { OEBtn *o = styleBtns[j]; o.selected = NO; [me styleCheck:o]; }
            gCrossStyle = idx; [NSUserDefaults.standardUserDefaults setInteger:idx forKey:@"oe_xh_style"]; UpdateCrosshair();
        }];
        OECrosshair *m = [[OECrosshair alloc] initWithFrame:CGRectMake(0, 0, 80, 80)]; m.style = i; m.color = UIColor.whiteColor; m.userInteractionEnabled = NO; m.backgroundColor = UIColor.clearColor;
        [m redraw]; m.transform = CGAffineTransformMakeScale(0.46, 0.46); m.center = CGPointMake(b.bounds.size.width / 2, 24); [b addSubview:m];
        b.lab.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightSemibold];
        [styleBtns addObject:b];
    }
    [self gridEnd:8];
    [self header:@"COLOR" pg:8];
    static const struct { const char *n; unsigned v; } pre[8] = { {"Red", 0xFF2D55}, {"Cyan", 0x00E5FF}, {"Yellow", 0xFFE600}, {"White", 0xFFFFFF},
                                                               {"Orange", 0xFF8A00}, {"Purple", 0xB14CFF}, {"Blue", 0x3D8BFF}, {"Magenta", 0xFF00E5} };
    [self gridBegin:8 cols:4 h:42];
    for (int i = 0; i < 8; i++) {
        unsigned v = pre[i].v; UIScrollView *sv = _scrolls[8];
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = [self gridCell:8 span:1]; b.layer.cornerRadius = 14; b.layer.cornerCurve = kCACornerCurveContinuous;
        b.backgroundColor = RGB((int)v); b.layer.borderWidth = 2; b.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.35].CGColor;
        [b setTitle:@(pre[i].n) forState:UIControlStateNormal]; b.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightHeavy];
        [b setTitleColor:ContrastOn(RGB((int)v)) forState:UIControlStateNormal];
        b.act = ^{ [me setCrossHexValue:v]; }; [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside]; [sv addSubview:b];
    }
    [self gridEnd:8];
    { UIScrollView *sv8 = _scrolls[8]; CGFloat y = _cy[8];
      UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = @"Crosshair hex";
      l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv8 addSubview:l]; [_texts addObject:l]; y += 18;
      _crossHexTf = [[UITextField alloc] initWithFrame:CGRectMake(0, y, _cw - 90, 34)];
      _crossHexTf.layer.cornerRadius = 8; _crossHexTf.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium]; _crossHexTf.textAlignment = NSTextAlignmentCenter;
      _crossHexTf.placeholder = @"Hex, e.g. FF2D55"; _crossHexTf.text = [NSString stringWithFormat:@"%06X", gCrossHex]; _crossHexTf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
      _crossHexTf.autocorrectionType = UITextAutocorrectionTypeNo; _crossHexTf.returnKeyType = UIReturnKeyDone; _crossHexTf.delegate = self; _crossHexTf.tag = 310;
      [sv8 addSubview:_crossHexTf]; [_typed addObject:_crossHexTf];
      OEBtn *applyBtn = [OEBtn buttonWithType:UIButtonTypeCustom]; applyBtn.frame = CGRectMake(_cw - 84, y, 84, 34); applyBtn.layer.cornerRadius = 8;
      [applyBtn setTitle:@"Apply" forState:UIControlStateNormal]; applyBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
      applyBtn.act = ^{ [me applyCrossHex]; }; [applyBtn addTarget:applyBtn action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
      [sv8 addSubview:applyBtn]; [_boxes addObject:applyBtn]; [_stepBtns addObject:applyBtn];
      _cy[8] = y + 40; sv8.contentSize = CGSizeMake(_cw, _cy[8] + 8); }
}

// ---------- SETTINGS: theme swatch grid ----------
- (void)buildSettingsTab {
    __unsafe_unretained OEPanel *me = self;
    [self header:@"THEME" pg:5];
    [self gridBegin:5 cols:3 h:80];
    for (int i = 0; i < NTHEMES; i++) {
        int idx = i;
        OEBtn *b = [self tile:kThemeNames[i] label:kThemeNames[i] icon:nil pg:5 on:(i == gTheme) span:1 act:^(BOOL on) {
            if (on) [me setThemeIndex:idx]; else { [(OEBtn *)me->_themeChecks[idx] setSelected:YES]; [me styleCheck:me->_themeChecks[idx]]; } }];
        [_themeChecks addObject:b];
        int savedTh = gTheme; gTheme = i; UIColor *swA = cAccent(), *swB = cBg(); gTheme = savedTh;
        UIView *sw = [[UIView alloc] initWithFrame:CGRectMake((b.bounds.size.width - 44) / 2, 9, 44, 28)]; sw.layer.cornerRadius = 9; sw.backgroundColor = swB;
        sw.layer.borderWidth = 2; sw.layer.borderColor = swA.CGColor; sw.userInteractionEnabled = NO;
        UIView *dotv = [[UIView alloc] initWithFrame:CGRectMake(14, 7, 14, 14)]; dotv.layer.cornerRadius = 7; dotv.backgroundColor = swA; [sw addSubview:dotv]; [b addSubview:sw];
    }
    [self gridEnd:5];
    { UIScrollView *sv5 = _scrolls[5]; CGFloat y = _cy[5];
      UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = @"Custom hex";
      l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv5 addSubview:l]; [_texts addObject:l]; y += 18;
      _hexTf = [[UITextField alloc] initWithFrame:CGRectMake(0, y, _cw - 90, 34)];
      _hexTf.layer.cornerRadius = 8; _hexTf.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium]; _hexTf.textAlignment = NSTextAlignmentCenter;
      _hexTf.placeholder = @"Hex, e.g. FF8800"; _hexTf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
      _hexTf.autocorrectionType = UITextAutocorrectionTypeNo; _hexTf.returnKeyType = UIReturnKeyDone; _hexTf.delegate = self; _hexTf.tag = 300;
      [sv5 addSubview:_hexTf]; [_typed addObject:_hexTf];
      OEBtn *applyHexBtn = [OEBtn buttonWithType:UIButtonTypeCustom]; applyHexBtn.frame = CGRectMake(_cw - 84, y, 84, 34); applyHexBtn.layer.cornerRadius = 8;
      [applyHexBtn setTitle:@"Apply" forState:UIControlStateNormal]; applyHexBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
      applyHexBtn.act = ^{ [me applyHex]; }; [applyHexBtn addTarget:applyHexBtn action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
      [sv5 addSubview:applyHexBtn]; [_boxes addObject:applyHexBtn]; [_stepBtns addObject:applyHexBtn];
      _cy[5] = y + 40; sv5.contentSize = CGSizeMake(_cw, _cy[5] + 8); }
    [self header:@"MENU" pg:5];
    [self gridBegin:5 cols:1 h:48];
    [self tact:@"Close menu" icon:@"xmark.circle.fill" pg:5 span:1 act:^{ [me closeMenu]; }];
    [self gridEnd:5];
}

// ---------- LOG: toolbar + monospaced lines ----------
- (void)buildLogTab {
    __unsafe_unretained OEPanel *me = self;
    [self gridBegin:6 cols:3 h:44];
    [self tact:@"Clear log" icon:@"trash" pg:6 span:1 act:^{ [me clearLog]; }];
    [self tact:@"Copy all" icon:@"doc.on.doc" pg:6 span:1 act:^{ [me copyLog]; }];
    [self tact:@"Jump to end" icon:@"arrow.down.to.line" pg:6 span:1 act:^{ [me logToEnd]; }];
    [self gridEnd:6];
    _logStart = _cy[6];
}
// ---------- DEV PANEL: "spawn board" - drop icons, NPC tiles, species chips ----------
- (void)buildDevPanel {
    __unsafe_unretained OEPanel *me = self;
    [self header:@"DROPS AT YOUR FEET" pg:9];
    [self gauge:@"Amount per tap (x items)" pg:9 min:1.f max:25.f def:1.f tmax:50.f log:NO act:^(float v) {
        gDevCount = MIN(MAX((int)lroundf(v), 1), 50); [me setInfo:[NSString stringWithFormat:@"Each tap drops %d, spread around you", gDevCount]]; }];
    static const char *dkIcon[NDK] = { "dollarsign.circle.fill", "heart.fill", "capsule.fill", "airplane", "star.fill", "sparkles", "bolt.fill", "shield.fill", "hand.thumbsup.fill", "gift.fill" };
    [self gridBegin:9 cols:3 h:64];
    for (int i = 0; i < NDK; i++) {
        int idx = i;
        [self tact:@(kDK[i].label).capitalizedString icon:@(dkIcon[i]) pg:9 span:1 act:^{ gDevLastIdx = idx; [me setInfo:DevDropIdx(idx, gDevCount)]; }];
    }
    [self tact:@"Drop everything (like dying)" icon:@"xmark.octagon.fill" pg:9 span:3 act:^{ gDevLastIdx = -1; [me setInfo:DevDropIdx(-1, gDevCount)]; }];
    [self gridEnd:9];
    [self gridBegin:9 cols:2 h:58];
    [self tile:@"Keep dropping the last choice every second" label:@"Repeat last drop" icon:@"repeat" pg:9 on:NO span:1 act:^(BOOL on) {
        gDevRepeat = on; gDevAt = 0;
        [me setInfo:on ? (gDevLastIdx != -99 ? @"Repeating the last drop" : @"Tap one of the drop buttons first") : @"Repeat OFF"]; }];
    [self tile:@"Drops visible to other players (network methods first)" label:@"Visible to others" icon:@"antenna.radiowaves.left.and.right" pg:9 on:YES span:1 act:^(BOOL on) {
        gDevNetDrops = on; gDevGoodMp = NULL; [me setInfo:on ? @"Network drop methods first (falls back to local if they do nothing)" : @"Local-only drops (only you see them)"]; }];
    [self gridEnd:9];
    [self header:@"REWARDS (DIRECT)" pg:9];
    [self gauge:@"Reward amount (XP / stars)" pg:9 min:1.f max:100000.f def:100.f tmax:10000000.f log:YES act:^(float v) {
        gDevAmount = v; [me setInfo:[NSString stringWithFormat:@"Reward amount = %d", (int)v]]; }];
    [self gridBegin:9 cols:3 h:44];
    [self tact:@"Give XP" icon:nil pg:9 span:1 act:^{ [me setInfo:DevReward(0)]; }];
    [self tact:@"Give stars" icon:nil pg:9 span:1 act:^{ [me setInfo:DevReward(1)]; }];
    [self tact:@"Reward diag" icon:nil pg:9 span:1 act:^{ [me logStr:DevRewardDiag()]; [me setInfo:@"Reward diagnostics - see Log tab"]; }];
    [self gridEnd:9];

    [self header:@"NPCS" pg:9];
    [self gauge:@"Spawned NPC size (x)" pg:9 min:0.1f max:10.f def:1.f tmax:20.f log:YES act:^(float v) {
        gDevMobScale = v; [me setInfo:[NSString stringWithFormat:@"NPCs spawn at x%.2f size", v]]; }];
    NSString *(^netOrLocal)(const char *, const char *) = ^NSString *(const char *path, const char *key) {
        NSString *r = DevNetSpawn(path, gDevCount);
        if ([r hasPrefix:@"'"] || [r hasPrefix:@"Photon refused"] || [r hasPrefix:@"PUN"]) return [[r stringByAppendingString:@" | local copy: "] stringByAppendingString:DevSpawnMob(key, gDevCount)];
        return r; };
    [self gridBegin:9 cols:2 h:62];
    [self tact:@"Human (visible to others)" icon:@"person.fill" pg:9 span:1 act:^{ [me setInfo:DevSpawnMob("human", gDevCount)]; }];
    [self tact:@"Dog (tries network)" icon:@"pawprint.fill" pg:9 span:1 act:^{ [me setInfo:netOrLocal("mobtypes/dog", "dog")]; }];
    [self tact:@"Bunny (tries network)" icon:@"hare.fill" pg:9 span:1 act:^{ [me setInfo:netOrLocal("mobtypes/bunny", "bunny")]; }];
    [self tact:@"Bear (only you see it)" icon:@"tortoise.fill" pg:9 span:1 act:^{ [me setInfo:DevSpawnMob("bear", gDevCount)]; }];
    [self tact:@"Next networked mob" icon:@"forward.fill" pg:9 span:1 act:^{ [me setInfo:DevNetNext()]; }];
    [self tact:@"Scan networkable mobs" icon:@"magnifyingglass" pg:9 span:1 act:^{ [me logStr:DevNetScan()]; [me setInfo:@"Network scan - see Log tab"]; }];
    [self tact:@"Remove NPCs I spawned" icon:@"trash.fill" pg:9 span:2 act:^{ [me setInfo:DevClearMobs()]; }];
    [self gridEnd:9];
    [self header:@"NPC SKINS & VEHICLES" pg:9];
    [self gridBegin:9 cols:2 h:62];
    [self tact:@"NPC spawner menu" icon:@"person.crop.square.fill" pg:9 span:1 act:^{ OENpcMenuToggle(); [me setInfo:@"NPC spawner opened - close the SoftwareX menu if it covers the grid"]; }];
    [self tact:@"Vehicle spawner menu" icon:@"car.fill" pg:9 span:1 act:^{ OEVehMenuToggle(); [me setInfo:@"Vehicle spawner opened - close the SoftwareX menu if it covers the grid"]; }];
    [self gridEnd:9];
    [self gridBegin:9 cols:3 h:44];
    [self tact:@"NPC icon diag" icon:nil pg:9 span:1 act:^{ [me logStr:DevNpcIconDiag()]; [me setInfo:@"NPC icon diagnostics - see Log tab"]; }];
    [self tact:@"Vehicle scan" icon:nil pg:9 span:1 act:^{ [me logStr:DevVehScan()]; [me setInfo:@"Vehicle scan - see Log tab"]; }];
    [self tact:@"Garage diag" icon:nil pg:9 span:1 act:^{ [me logStr:DevIconDiag()]; [me logStr:DevOwnDiag()]; [me setInfo:@"Icon + garage diagnostics - see Log tab"]; }];
    [self tact:@"Test icon shot" icon:nil pg:9 span:3 act:^{
        DevVehIconAsync(@"privatecars/car_hearse", ^(UIImage *im) { [me setInfo:im ? @"Screenshot icon worked - open the vehicle menu" : @"Screenshot icon failed too - send the Log"]; }); }];
    [self gridEnd:9];

    [self header:@"PIXELMON" pg:9];
    [self gridBegin:9 cols:3 h:44];
    [self tact:@"Game trigger" icon:nil pg:9 span:1 act:^{ [me setInfo:DevPxTrigger(gDevCount)]; }];
    [self tact:@"Bring all here" icon:nil pg:9 span:1 act:^{ [me setInfo:DevPxBringAll()]; }];
    [self tact:@"Random" icon:nil pg:9 span:1 act:^{ [me setInfo:DevPxDirect(-1, gDevCount)]; }];
    for (int i = 0; i < NPX; i++) { int idx = i; [self tact:[@(kPx[i]) capitalizedString] icon:nil pg:9 span:1 act:^{ [me setInfo:DevPxDirect(idx, gDevCount)]; }]; }
    [self gridEnd:9];
    [self header:@"PIXELMON NETWORKED (OTHERS SEE)" pg:9];
    [self gridBegin:9 cols:3 h:44];
    for (int i = 0; i < NPX; i++) { int idx = i; [self tact:[@(kPx[i]) capitalizedString] icon:nil pg:9 span:1 act:^{ [me setInfo:DevPxDirectNet(idx, gDevCount)]; }]; }
    [self gridEnd:9];

    [self header:@"FOLDER SCANS (REAL NAMES + [PV])" pg:9];
    static const char *kScanFolders[] = { "mobtypes", "enemies", "pixelmon", "titans", "effects", "cars", "privatecars", "mapobjects" };
    [self gridBegin:9 cols:4 h:42];
    for (int i = 0; i < 8; i++) { const char *folder = kScanFolders[i];
        [self tact:@(folder) icon:nil pg:9 span:1 act:^{ [me logStr:DevFolderScan(folder)]; [me setInfo:@"Scan done - see Log tab for the real names found"]; }]; }
    [self gridEnd:9];
    [self gridBegin:9 cols:1 h:44];
    [self tact:@"Spawn next found-with-PV (cycles the last scan)" icon:nil pg:9 span:1 act:^{ [me setInfo:DevFolderNext()]; }];
    [self gridEnd:9];

    [self header:@"DIAGNOSTICS" pg:9];
    [self gridBegin:9 cols:2 h:44];
    [self tact:@"Dev diagnostics" icon:nil pg:9 span:1 act:^{ [me logStr:DevDiag()]; [me setInfo:@"Dev diagnostics - see Log tab"]; }];
    [self tact:@"Emote RPC diag" icon:nil pg:9 span:1 act:^{ [me logStr:DevEmoteDiag()]; [me setInfo:@"Emote diagnostics - see Log tab"]; }];
    [self tact:@"Pixelmon diag" icon:nil pg:9 span:1 act:^{ [me logStr:DevPxDiag()]; [me setInfo:@"Pixelmon diagnostics - see Log tab"]; }];
    [self tact:@"Dog / bunny network check" icon:nil pg:9 span:1 act:^{ [me logStr:DevNetCheck()]; [me setInfo:@"Network check - see Log tab"]; }];
    [self gridEnd:9];
}

// ---------- ACCESSIBILITY (new): ratio shape tiles, stretched look, stretched resolution ----------
// ---------- WEAPON LAB (own tab = page 12): hero card with the held weapon's AG icon + name, stat radar, loadouts, per-stat tuning, icon picker, saved weapons ----------
- (void)buildWeaponLab {
    __unsafe_unretained OEPanel *me = self;
    WkLoad();
    for (int p = 0; p < WK_N; p++) gWkMul[p] = 1.0;
    UIScrollView *sv = _scrolls[12];
    { CGFloat y = _cy[12];   // ---- HERO ----
      UIView *hero = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 180)]; hero.layer.cornerRadius = 20; hero.layer.cornerCurve = kCACornerCurveContinuous; hero.layer.borderWidth = 1.5; hero.clipsToBounds = YES;
      gWkHero = hero;
      gWkHeroGrad = [CAGradientLayer layer]; gWkHeroGrad.frame = hero.bounds; gWkHeroGrad.startPoint = CGPointMake(0, 0); gWkHeroGrad.endPoint = CGPointMake(1, 1); [hero.layer addSublayer:gWkHeroGrad];
      UIView *fr = [[UIView alloc] initWithFrame:CGRectMake(12, 12, 122, 122)]; fr.layer.cornerRadius = 18; fr.layer.cornerCurve = kCACornerCurveContinuous; fr.clipsToBounds = YES;
      fr.backgroundColor = [UIColor colorWithWhite:0 alpha:0.30]; fr.layer.borderWidth = 1; fr.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.12].CGColor;
      gWkIcon = [[UIImageView alloc] initWithFrame:CGRectInset(fr.bounds, 5, 5)]; gWkIcon.contentMode = UIViewContentModeScaleAspectFit; [fr addSubview:gWkIcon];
      gWkScan = [CAGradientLayer layer]; gWkScan.frame = CGRectMake(0, -20, 122, 20); gWkScan.startPoint = CGPointMake(0.5, 0); gWkScan.endPoint = CGPointMake(0.5, 1); [fr.layer addSublayer:gWkScan];
      CABasicAnimation *an = [CABasicAnimation animationWithKeyPath:@"position.y"]; an.fromValue = @(-10); an.toValue = @(134); an.duration = 2.4; an.repeatCount = HUGE_VALF; an.removedOnCompletion = NO; [gWkScan addAnimation:an forKey:@"scan"];
      gWkBr = [CAShapeLayer layer]; gWkBr.frame = fr.bounds; gWkBr.fillColor = nil; gWkBr.lineWidth = 2.5; gWkBr.lineCap = kCALineCapRound; gWkBr.shadowOpacity = 0.9; gWkBr.shadowRadius = 4; gWkBr.shadowOffset = CGSizeZero;
      { UIBezierPath *bp = [UIBezierPath bezierPath]; CGFloat L = 16, m = 5, W = 122;
        [bp moveToPoint:CGPointMake(m, m + L)]; [bp addLineToPoint:CGPointMake(m, m)]; [bp addLineToPoint:CGPointMake(m + L, m)];
        [bp moveToPoint:CGPointMake(W - m - L, m)]; [bp addLineToPoint:CGPointMake(W - m, m)]; [bp addLineToPoint:CGPointMake(W - m, m + L)];
        [bp moveToPoint:CGPointMake(m, W - m - L)]; [bp addLineToPoint:CGPointMake(m, W - m)]; [bp addLineToPoint:CGPointMake(m + L, W - m)];
        [bp moveToPoint:CGPointMake(W - m - L, W - m)]; [bp addLineToPoint:CGPointMake(W - m, W - m)]; [bp addLineToPoint:CGPointMake(W - m, W - m - L)];
        gWkBr.path = bp.CGPath; }
      [fr.layer addSublayer:gWkBr]; gWkTile = fr; [hero addSubview:fr];
      gWkName = [[UILabel alloc] initWithFrame:CGRectMake(146, 12, _cw - 158, 30)]; gWkName.font = [UIFont systemFontOfSize:20 weight:UIFontWeightHeavy];
      gWkName.adjustsFontSizeToFitWidth = YES; gWkName.minimumScaleFactor = 0.6; gWkName.text = @"No weapon held"; [hero addSubview:gWkName]; [_texts addObject:gWkName];
      gWkPill = [[UILabel alloc] initWithFrame:CGRectMake(146, 48, 110, 20)]; gWkPill.font = [UIFont monospacedSystemFontOfSize:10.5 weight:UIFontWeightBold]; gWkPill.textAlignment = NSTextAlignmentCenter;
      gWkPill.layer.cornerRadius = 10; gWkPill.layer.borderWidth = 1; gWkPill.clipsToBounds = YES; gWkPill.text = @"AG_?"; [hero addSubview:gWkPill];
      gWkSub = [[UILabel alloc] initWithFrame:CGRectMake(146, 76, _cw - 158, 58)]; gWkSub.font = [UIFont monospacedSystemFontOfSize:9.5 weight:UIFontWeightMedium]; gWkSub.numberOfLines = 4;
      gWkSub.text = @"Hold a weapon in a match to edit it"; [hero addSubview:gWkSub];
      gWkAmmoTrack = [[UIView alloc] initWithFrame:CGRectMake(12, 144, _cw - 24, 10)]; gWkAmmoTrack.layer.cornerRadius = 5; gWkAmmoTrack.clipsToBounds = YES;
      gWkAmmoFill = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, 10)]; [gWkAmmoTrack addSubview:gWkAmmoFill]; [hero addSubview:gWkAmmoTrack];
      gWkAmmo = [[UILabel alloc] initWithFrame:CGRectMake(12, 158, _cw - 24, 16)]; gWkAmmo.font = [UIFont monospacedDigitSystemFontOfSize:10 weight:UIFontWeightSemibold];
      gWkAmmo.adjustsFontSizeToFitWidth = YES; gWkAmmo.minimumScaleFactor = 0.6; gWkAmmo.text = @""; [hero addSubview:gWkAmmo]; [_texts addObject:gWkAmmo];
      [sv addSubview:hero]; _cy[12] = y + 188; sv.contentSize = CGSizeMake(_cw, _cy[12] + 8); }
    [self header:@"OG WEAPONS (4.4.1)" pg:12];
    [self gridBegin:12 cols:2 h:48];
    [self tact:@"OG this weapon" icon:nil pg:12 span:1 act:^{ [me setInfo:OgSetThis(gWkCurKey)]; OgTick(); [me wkSync]; }];
    [self tact:@"ALL weapons OG" icon:nil pg:12 span:1 act:^{ [me setInfo:OgSetAll()]; OgTick(); [me wkSync]; }];
    [self tact:@"Reset all to normal" icon:nil pg:12 span:1 act:^{ [me setInfo:OgResetAll()]; OgTick(); [me wkSync]; }];
    [self tact:@"HUD icons on/off" icon:nil pg:12 span:1 act:^{
        OgLoad(); gOgNoHud = !gOgNoHud; OgSave(); gOgTouched = YES; OgTick(); [me setInfo:gOgNoHud ? @"In-game icons: current" : @"In-game icons: OG when the gun is OG"]; }];
    [self gridEnd:12];
    [self header:@"STAT RADAR" pg:12];
    { CGFloat y = _cy[12];
      UIView *rc = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 176)]; rc.layer.cornerRadius = 18; rc.layer.cornerCurve = kCACornerCurveContinuous; rc.layer.borderWidth = 1;
      [sv addSubview:rc]; [_boxes addObject:rc];
      gWkRadar = [[UIImageView alloc] initWithFrame:CGRectMake(4, 4, 168, 168)]; [rc addSubview:gWkRadar];
      gWkLegend = [[UILabel alloc] initWithFrame:CGRectMake(176, 12, _cw - 184, 152)]; gWkLegend.numberOfLines = 7; gWkLegend.font = [UIFont monospacedSystemFontOfSize:9.5 weight:UIFontWeightSemibold];
      gWkLegend.adjustsFontSizeToFitWidth = YES; gWkLegend.minimumScaleFactor = 0.6; [rc addSubview:gWkLegend]; [_texts addObject:gWkLegend];
      _cy[12] = y + 184; sv.contentSize = CGSizeMake(_cw, _cy[12] + 8); }
    [self header:@"LOADOUTS" pg:12];
    [self gridBegin:12 cols:3 h:58];
    for (int i = 0; i < 6; i++) { int idx = i; [self tact:kWkPreName[i] icon:kWkPreIcon[i] pg:12 span:1 act:^{ [me wkPreset:idx]; }]; }
    [self gridEnd:12];
    [self header:@"TOOLS" pg:12];
    [self gridBegin:12 cols:4 h:44];
    [self tact:@"Reset this" icon:nil pg:12 span:1 act:^{ [me setInfo:WkResetCurrent()]; [me wkSync]; }];
    [self tact:@"Refill ammo" icon:nil pg:12 span:1 act:^{
        if (gWkCur && gWkCurKey.length && UAlive(gWkCur)) { WkApply(gWkCur, gWkCurKey, 3, YES); [me setInfo:@"Clip + reserve refilled"]; } else [me setInfo:@"Hold a weapon in a match first"]; }];
    [self tact:@"Reset all" icon:nil pg:12 span:1 act:^{ [me setInfo:WkResetAll()]; [me wkSync]; }];
    [self tact:@"Diag" icon:nil pg:12 span:1 act:^{
        NSDictionary *sn = WkSnapshot(); int ix = sn ? WkIcoFind(OgStrip(sn[@"sp"] ?: @"", @"_og"), gWkCurKey, sn[@"dn"]) : -1;
        [me logStr:[NSString stringWithFormat:@"Icon match: object '%@', preview sprite '%@', default name '%@' -> %@", gWkCurKey ?: @"-", sn[@"sp"] ?: @"-", sn[@"dn"] ?: @"-", ix >= 0 ? [NSString stringWithFormat:@"%s (%s, %s)", kWkIco[ix].name, kWkIco[ix].wid, kWkIco[ix].sprite] : @"no built-in picture"]];
        [me logStr:WkDiag()]; [me setInfo:@"Weapon diagnostics - see Log tab"]; }];
    [self gridEnd:12];
    [self header:@"TUNING (x THE WEAPON'S OWN VALUE)" pg:12];
    static const float lo[WK_N] = { 0.1f, 0.1f, 0.1f, 0.1f, 0.1f, 0.1f, 0.f }, hi[WK_N] = { 20.f, 20.f, 100.f, 20.f, 5.f, 20.f, 5.f }, tm[WK_N] = { 100.f, 100.f, 1000.f, 50.f, 10.f, 100.f, 10.f };
    for (int p = 0; p < WK_N; p++) {
        int pp = p;
        OESldRow *r = [self gauge:kWkTitle[p] pg:12 min:lo[p] max:hi[p] def:1.f tmax:tm[p] log:(p != 6) act:^(float v) { [me wkSlide:pp v:v]; }];
        r.persist = nil;   // per-weapon edits are saved by the Weapon Lab itself, not as one global slider value
        gWkRows[p] = r;
        if (p == 6) [self chips:@[@"0", @"0.5x", @"1x", @"2x"] values:@[@0, @0.5f, @1, @2] slider:r pg:12];
        else [self chips:@[@"0.5x", @"1x", @"2x", @"5x", @"10x"] values:@[@0.5f, @1, @2, @5, @10] slider:r pg:12];
    }
    [self header:@"AG ICON PICKER" pg:12];
    { CGFloat y = _cy[12];
      UIView *pc = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 72)]; pc.layer.cornerRadius = 16; pc.layer.cornerCurve = kCACornerCurveContinuous; pc.layer.borderWidth = 1;
      [sv addSubview:pc]; [_boxes addObject:pc];
      gWkPickIV = [[UIImageView alloc] initWithFrame:CGRectMake(9, 9, 54, 54)]; gWkPickIV.contentMode = UIViewContentModeScaleAspectFit; gWkPickIV.layer.cornerRadius = 12; gWkPickIV.clipsToBounds = YES;
      gWkPickIV.backgroundColor = [UIColor colorWithWhite:0 alpha:0.25]; [pc addSubview:gWkPickIV];
      gWkSpriteLab = [[UILabel alloc] initWithFrame:CGRectMake(72, 8, _cw - 80, 56)]; gWkSpriteLab.numberOfLines = 3; gWkSpriteLab.font = [UIFont monospacedSystemFontOfSize:9.5 weight:UIFontWeightSemibold];
      gWkSpriteLab.adjustsFontSizeToFitWidth = YES; gWkSpriteLab.minimumScaleFactor = 0.6; [pc addSubview:gWkSpriteLab]; [_texts addObject:gWkSpriteLab];
      _cy[12] = y + 80; sv.contentSize = CGSizeMake(_cw, _cy[12] + 8); }
    [self gridBegin:12 cols:4 h:44];
    [self tact:@"\u25C0 Prev" icon:nil pg:12 span:1 act:^{ gWkPickIdx--; [me wkPickShow]; }];
    [self tact:@"Next \u25B6" icon:nil pg:12 span:1 act:^{ gWkPickIdx++; [me wkPickShow]; }];
    [self tact:@"Preview" icon:nil pg:12 span:1 act:^{ NSString *nm = @(kWkSprites[gWkPickIdx]); if (WkIcoBySprite(nm) >= 0) { [me wkPickShow]; [me setInfo:@"Built-in picture"]; return; } [me wkIconFor:nm into:gWkPickIV tries:0]; [me setInfo:@"No built-in picture - loading it from the game, the menu hides for a moment"]; }];
    [self tact:@"Apply" icon:nil pg:12 span:1 act:^{
        if (!gWkCurKey.length) { [me setInfo:@"Hold a weapon in a match first"]; return; }
        WkSetSprite(@(kWkSprites[gWkPickIdx])); [me wkSync]; [me setInfo:[NSString stringWithFormat:@"%@ now uses the %s icon", gWkCurKey, kWkSprites[gWkPickIdx]]]; }];
    [self gridEnd:12];
    [self gridBegin:12 cols:1 h:42];
    [self tact:@"Back to the weapon's own icon" icon:nil pg:12 span:1 act:^{
        if (!gWkCurKey.length) { [me setInfo:@"Hold a weapon in a match first"]; return; }
        WkSetSprite(nil); [me wkSync]; [me setInfo:@"Icon back to the game's own"]; }];
    [self gridEnd:12];
    [self header:@"SAVED WEAPONS (TAP \u2715 TO RESET)" pg:12];
    gWkSavedBox = [[UIView alloc] initWithFrame:CGRectMake(0, _cy[12], _cw, 36)]; [sv addSubview:gWkSavedBox]; gWkSavedTop = _cy[12];
    sv.contentSize = CGSizeMake(_cw, _cy[12] + 36 + 48);
    gWkWant = ^BOOL { return me->_page == 12 && me.superview != nil; };
    gWkOnChange = ^{ [me wkSync]; };
    gWkOnLive = ^(NSString *t) {
        gWkAmmo.text = t; double a = 0, b = 0; BOOL ranged = (sscanf(t.UTF8String, "AMMO %lf / %lf", &a, &b) == 2 && b > 0);
        CGRect r = gWkAmmoTrack.bounds; r.size.width = ranged ? r.size.width * MIN(MAX(a / b, 0.0), 1.0) : 0;
        [UIView animateWithDuration:0.18 animations:^{ gWkAmmoFill.frame = r; }]; };
    [self wkPickShow]; [self wkSync];
}
- (void)wkPreset:(int)i {
    if (!gWkCurKey.length) { [self setInfo:@"Hold a weapon in a match first"]; return; }
    for (int p = 0; p < WK_N; p++) WkSetMult(p, kWkPre[i][p]);
    [self wkSync]; [self setInfo:[NSString stringWithFormat:@"%@ loadout on %@", kWkPreName[i], gWkCurKey]];
}
- (void)wkSlide:(int)p v:(float)v {
    if (!gWkCurKey.length) { [self setInfo:@"Hold a weapon in a match first"]; return; }
    WkSetMult(p, v);
    [self wkReadouts:WkSnapshot()]; [self wkSavedForce:NO];
    [self setInfo:[NSString stringWithFormat:@"%@ - %@ x%.3g", gWkCurKey, kWkTitle[p].capitalizedString, v]];
}
// legend, radar, gauge titles (real numbers: the game's own value -> the value now) and the hero's small line
- (void)wkReadouts:(NSDictionary *)s {
    static NSString *const lab[WK_N] = { @"CLIP", @"RSRV", @"DMG", @"ROF", @"MOB", @"RNG", @"SPR" };
    NSMutableString *leg = [NSMutableString string]; NSArray *o = s[@"o"], *c = s[@"c"], *h = s[@"h"];
    for (int p = 0; p < WK_N; p++) {
        BOOL has = s && [h[p] boolValue]; double ov = has ? [o[p] doubleValue] : 0, cv = has ? [c[p] doubleValue] : 0;
        gWkHas[p] = has; gWkMul[p] = (has && ov > 1e-9) ? cv / ov : 1.0;
        OESldRow *r = gWkRows[p];
        if (has) {
            [leg appendFormat:@"%@ %@\u2192%@ x%.2g\n", lab[p], WkFmt(ov), WkFmt(cv), gWkMul[p]];
            r.titleLab.text = [NSString stringWithFormat:@"%@   %@ \u2192 %@%@", kWkTitle[p], WkFmt(ov), WkFmt(cv), p == 3 ? @" /s" : @""];
        } else {
            [leg appendFormat:@"%@ n/a\n", lab[p]];
            r.titleLab.text = [NSString stringWithFormat:@"%@   n/a for this weapon", kWkTitle[p]];
        }
    }
    gWkLegend.text = leg; [self wkRadarDraw];
    if (s) {
        NSUInteger n = [gWkEdits[gWkCurKey] count];
        gWkSub.text = [NSString stringWithFormat:@"%@  \u2022  %@%@", gWkCurKey, s[@"cls"], n ? [NSString stringWithFormat:@"\n%lu STAT%@ EDITED", (unsigned long)n, n == 1 ? @"" : @"S"] : @""];
    }
}
// heptagon radar: dashed ring = the game's own value (x1), filled shape = now (log scale: x0.1 centre ... x1 ring ... x10 edge)
- (void)wkRadarDraw {
    if (!gWkRadar) return;
    CGSize sz = gWkRadar.bounds.size; static NSString *const lab[WK_N] = { @"CLP", @"RES", @"DMG", @"ROF", @"MOB", @"RNG", @"SPR" };
    UIColor *ac = cAccent(), *tx = cTxt();
    gWkRadar.image = [[[UIGraphicsImageRenderer alloc] initWithSize:sz] imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        CGContextRef g = ctx.CGContext; CGPoint ct = CGPointMake(sz.width / 2, sz.height / 2); CGFloat R = sz.width / 2 - 24;
        for (int ring = 1; ring <= 4; ring++) {
            UIBezierPath *rp = [UIBezierPath bezierPath];
            for (int i = 0; i < WK_N; i++) { CGFloat a = -M_PI_2 + i * 2 * M_PI / WK_N, rr = R * ring / 4.0; CGPoint pt = CGPointMake(ct.x + cos(a) * rr, ct.y + sin(a) * rr); if (i) [rp addLineToPoint:pt]; else [rp moveToPoint:pt]; }
            [rp closePath]; rp.lineWidth = 1;
            if (ring == 2) { CGFloat d[2] = { 3, 3 }; [rp setLineDash:d count:2 phase:0]; [[tx colorWithAlphaComponent:0.35] setStroke]; } else [[tx colorWithAlphaComponent:0.12] setStroke];
            [rp stroke];
        }
        CGContextSetLineWidth(g, 1); [[tx colorWithAlphaComponent:0.12] setStroke];
        for (int i = 0; i < WK_N; i++) { CGFloat a = -M_PI_2 + i * 2 * M_PI / WK_N; CGContextMoveToPoint(g, ct.x, ct.y); CGContextAddLineToPoint(g, ct.x + cos(a) * R, ct.y + sin(a) * R); CGContextStrokePath(g); }
        UIBezierPath *dp = [UIBezierPath bezierPath]; CGPoint pts[WK_N];
        for (int i = 0; i < WK_N; i++) {
            double m = gWkMul[i], n = m <= 0.1 ? 0 : 0.5 + 0.5 * fmin(fmax(log10(m), -1.0), 1.0); CGFloat a = -M_PI_2 + i * 2 * M_PI / WK_N;
            pts[i] = CGPointMake(ct.x + cos(a) * R * n, ct.y + sin(a) * R * n); if (i) [dp addLineToPoint:pts[i]]; else [dp moveToPoint:pts[i]];
        }
        [dp closePath]; [[ac colorWithAlphaComponent:0.30] setFill]; [dp fill]; [ac setStroke]; dp.lineWidth = 2; dp.lineJoinStyle = kCGLineJoinRound; [dp stroke];
        [ac setFill]; for (int i = 0; i < WK_N; i++) [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(pts[i].x - 3, pts[i].y - 3, 6, 6)] fill];
        NSDictionary *at = @{ NSFontAttributeName: [UIFont monospacedSystemFontOfSize:8.5 weight:UIFontWeightBold], NSForegroundColorAttributeName: [tx colorWithAlphaComponent:0.85] };
        for (int i = 0; i < WK_N; i++) {
            CGFloat a = -M_PI_2 + i * 2 * M_PI / WK_N; CGSize ts = [lab[i] sizeWithAttributes:at];
            [lab[i] drawAtPoint:CGPointMake(ct.x + cos(a) * (R + 13) - ts.width / 2, ct.y + sin(a) * (R + 13) - ts.height / 2) withAttributes:at];
        }
    }];
}
// hero icon: cached picture of the weapon's AG_ sprite, fetched once (the menu hides for a moment while the game draws it) and then kept on disk
- (void)wkIconFor:(NSString *)ag into:(UIImageView *)iv tries:(int)tries {
    UIImage *ph = [[UIImage systemImageNamed:@"scope"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    iv.accessibilityIdentifier = ag ?: @"";
    if (!ag.length) { iv.image = ph; iv.tintColor = [cTxt() colorWithAlphaComponent:0.4]; return; }
    UIImage *im = WkIconGet(ag);
    if (im) { iv.image = im; return; }
    iv.image = ph; iv.tintColor = [cTxt() colorWithAlphaComponent:0.4];
    if (gWkIcons[ag]) return;   // tried this session, the game has no picture for it
    __unsafe_unretained OEPanel *me = self; __unsafe_unretained UIImageView *wiv = iv;
    if (gWkIconBusy) {
        if (tries < 10) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if ([wiv.accessibilityIdentifier isEqualToString:ag]) [me wkIconFor:ag into:wiv tries:tries + 1]; });
        return;
    }
    WkIconFetch(ag, ^(BOOL h) { [OEPanel shared].alpha = h ? 0 : 1; }, ^(UIImage *i) { if (i && [wiv.accessibilityIdentifier isEqualToString:ag]) wiv.image = i; });
}
- (void)wkPickShow {
    int n = WK_NSPR - 1; if (n <= 0) return;
    gWkPickIdx = ((gWkPickIdx % n) + n) % n; NSString *nm = @(kWkSprites[gWkPickIdx]);
    gWkSpriteLab.text = [NSString stringWithFormat:@"%@\n%d / %d\nPreview loads the picture, Apply gives it to the held weapon", nm, gWkPickIdx + 1, n];
    UIImage *im = WkIcoImage(WkIcoBySprite(nm)) ?: WkIconGet(nm);
    gWkPickIV.image = im ?: [[UIImage systemImageNamed:@"photo"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate]; gWkPickIV.tintColor = [cTxt() colorWithAlphaComponent:0.35];
}
// the weapon's name, AG_ sprite pill + icon, ammo bar, and every slider on this weapon's saved multiplier
- (void)wkSync {
    if (!gWkRows[0]) return;
    NSDictionary *s = WkSnapshot();
    [self wkReadouts:s];
    if (!s) {
        gWkName.text = @"No weapon held"; gWkPill.text = @"AG_?"; gWkSub.text = @"Hold a weapon in a match to edit it"; gWkAmmo.text = @"";
        gWkAmmoFill.frame = CGRectMake(0, 0, 0, 10);
        for (int p = 0; p < WK_N; p++) { OESldRow *r = gWkRows[p]; [r setV:1.f fire:NO]; r.alpha = 0.45; }
        [self wkIconFor:nil into:gWkIcon tries:0]; [self wkSavedForce:NO];
        return;
    }
    NSString *dn = s[@"dn"], *sp = OgStrip(s[@"sp"] ?: @"", @"_og"), *ag = WkAGName(sp, gWkCurKey); int ix = WkIcoFind(sp, gWkCurKey, dn);
    if (!ag.length && ix >= 0 && kWkIco[ix].sprite[0]) ag = @(kWkIco[ix].sprite);
    gWkName.text = ix >= 0 ? @(kWkIco[ix].name) : (dn.length ? dn : gWkCurKey);
    gWkPill.text = ag.length ? ag : (ix >= 0 ? @(kWkIco[ix].wid) : @"AG_?");
    { CGSize ts = [gWkPill.text sizeWithAttributes:@{ NSFontAttributeName: gWkPill.font }]; gWkPill.frame = CGRectMake(146, 48, MIN(ts.width + 20, _cw - 158), 20); }
    UIImage *li = ix >= 0 ? WkIcoImage(ix) : nil;
    if (ix >= 0 && OgWanted(gWkCurKey)) { UIImage *og = OgPicture(kWkIco[ix].wid); if (og) { li = og; gWkName.text = [gWkName.text stringByAppendingString:@" (OG)"]; } }
    if (li) { gWkIcon.accessibilityIdentifier = @"local"; gWkIcon.image = li; } else [self wkIconFor:ag into:gWkIcon tries:0];
    NSArray *o = s[@"o"], *c = s[@"c"], *h = s[@"h"];
    for (int p = 0; p < WK_N; p++) {
        OESldRow *r = gWkRows[p]; BOOL has = [h[p] boolValue]; double ov = [o[p] doubleValue], cv = [c[p] doubleValue];
        [r setV:(has && ov > 1e-9) ? (float)(cv / ov) : 1.f fire:NO]; r.alpha = has ? 1.0 : 0.45;
    }
    if (ag) for (int i = 0; kWkSprites[i]; i++) if ([@(kWkSprites[i]) caseInsensitiveCompare:ag] == NSOrderedSame) { gWkPickIdx = i; [self wkPickShow]; break; }
    [self wkSavedForce:NO];
}
// list of every weapon that has saved edits, each with its own reset button
- (void)wkSavedForce:(BOOL)force {
    if (!gWkSavedBox) return;
    NSArray *keys = [gWkEdits.allKeys sortedArrayUsingSelector:@selector(compare:)]; NSMutableString *sig = [NSMutableString string];
    for (NSString *k in keys) [sig appendFormat:@"%@:%lu,", k, (unsigned long)[gWkEdits[k] count]];
    if (!force && [sig isEqualToString:gWkSavedSig]) return;
    gWkSavedSig = [sig copy];
    for (UIView *v in [gWkSavedBox.subviews copy]) [v removeFromSuperview];
    __unsafe_unretained OEPanel *me = self; CGFloat y = 0; int n = 0; UIColor *ac = cAccent();
    for (NSString *k in keys) {
        if (n++ >= 14) break;
        UIView *row = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 40)]; row.layer.cornerRadius = 12; row.layer.cornerCurve = kCACornerCurveContinuous; row.layer.borderWidth = 1;
        row.backgroundColor = cBox(); row.layer.borderColor = [cTxt() colorWithAlphaComponent:0.10].CGColor;
        UILabel *nl = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, _cw - 128, 40)]; nl.text = k; nl.textColor = cTxt(); nl.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
        nl.adjustsFontSizeToFitWidth = YES; nl.minimumScaleFactor = 0.7; [row addSubview:nl];
        UILabel *cl = [[UILabel alloc] initWithFrame:CGRectMake(_cw - 112, 0, 72, 40)]; NSUInteger ec = [gWkEdits[k] count];
        cl.text = [NSString stringWithFormat:@"%lu edit%@", (unsigned long)ec, ec == 1 ? @"" : @"s"]; cl.textAlignment = NSTextAlignmentRight; cl.textColor = ac;
        cl.font = [UIFont monospacedSystemFontOfSize:10 weight:UIFontWeightBold]; [row addSubview:cl];
        OEBtn *x = [OEBtn buttonWithType:UIButtonTypeCustom]; x.frame = CGRectMake(_cw - 34, 7, 26, 26); x.layer.cornerRadius = 13; x.backgroundColor = cSide();
        [x setTitle:@"\u2715" forState:UIControlStateNormal]; [x setTitleColor:cTxt() forState:UIControlStateNormal]; x.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
        NSString *key = k; x.act = ^{ [me setInfo:WkResetKey(key)]; [me wkSync]; [me wkSavedForce:YES]; };
        [x addTarget:x action:@selector(fire) forControlEvents:UIControlEventTouchUpInside]; [row addSubview:x];
        [gWkSavedBox addSubview:row]; y += 46;
    }
    if (!keys.count) {
        UILabel *e = [[UILabel alloc] initWithFrame:CGRectMake(6, 0, _cw - 12, 36)]; e.text = @"No saved weapon edits yet - edit a weapon and it shows up here"; e.numberOfLines = 2;
        e.textColor = [cTxt() colorWithAlphaComponent:0.55]; e.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium]; [gWkSavedBox addSubview:e]; y = 36;
    }
    CGRect f = gWkSavedBox.frame; f.size.height = y; gWkSavedBox.frame = f;
    UIScrollView *sv = _scrolls[12]; sv.contentSize = CGSizeMake(_cw, f.origin.y + y + 48);
}
// theme colours for the hand-drawn parts
- (void)wkStyle {
    if (!gWkHero) return;
    UIColor *ac = cAccent();
    [CATransaction begin]; [CATransaction setDisableActions:YES];
    gWkHeroGrad.colors = @[(id)[ac colorWithAlphaComponent:0.34].CGColor, (id)[cBox() colorWithAlphaComponent:0.96].CGColor];
    gWkScan.colors = @[(id)[ac colorWithAlphaComponent:0].CGColor, (id)[ac colorWithAlphaComponent:0.55].CGColor, (id)[ac colorWithAlphaComponent:0].CGColor];
    gWkBr.strokeColor = ac.CGColor; gWkBr.shadowColor = ac.CGColor;
    [CATransaction commit];
    gWkHero.layer.borderColor = [ac colorWithAlphaComponent:0.55].CGColor;
    gWkSub.textColor = [cTxt() colorWithAlphaComponent:0.68];
    gWkPill.backgroundColor = [ac colorWithAlphaComponent:0.28]; gWkPill.textColor = cTxt(); gWkPill.layer.borderColor = [ac colorWithAlphaComponent:0.7].CGColor;
    gWkAmmoTrack.backgroundColor = cThumb(); gWkAmmoFill.backgroundColor = ac;
    [self wkRadarDraw]; [self wkSavedForce:YES];
}
- (void)buildAccessibilityTab {
    __unsafe_unretained OEPanel *me = self;
    AxLoad();
    gAxBTiles = [NSMutableArray array]; gAxSTiles = [NSMutableArray array]; gAxRTiles = [NSMutableArray array];
    [self header:@"SCREEN" pg:11];
    { UIScrollView *sv = _scrolls[11]; CGFloat y = _cy[11];
      UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 64)]; card.layer.cornerRadius = 14; card.layer.cornerCurve = kCACornerCurveContinuous; card.layer.borderWidth = 1;
      [sv addSubview:card]; [_boxes addObject:card];
      gAxInfoLab = [[UILabel alloc] initWithFrame:CGRectMake(14, 6, _cw - 28, 52)]; gAxInfoLab.numberOfLines = 3; gAxInfoLab.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold];
      gAxInfoLab.adjustsFontSizeToFitWidth = YES; gAxInfoLab.minimumScaleFactor = 0.7; [card addSubview:gAxInfoLab]; [_texts addObject:gAxInfoLab];
      _cy[11] = y + 72; sv.contentSize = CGSizeMake(_cw, _cy[11] + 8); }
    [self gridBegin:11 cols:1 h:48];
    [self tact:@"Back to normal (native screen)" icon:@"arrow.counterclockwise" pg:11 span:1 act:^{
        gAxMode = 0; gAxSX = 1.f; gAxSY = 1.f; [gAxRowX setV:1.f fire:NO]; [gAxRowY setV:1.f fire:NO];
        AxSave(); gAxDirty = YES; AxApply(); if (gAxResOn) { [gAxRowR setV:100.f fire:NO]; AxResetRes(); }
        [me axRefresh]; [me setInfo:@"Screen back to native"]; }];
    [self gridEnd:11];

    [self header:@"ASPECT RATIO - BLACK BARS" pg:11];
    [self gridBegin:11 cols:4 h:58];
    for (int i = 0; i < NAXB; i++) {
        float r = kAxBars[i].w / kAxBars[i].h;
        OEBtn *b = [self tileIn:[self gridCell:11 span:1] title:@(kAxBars[i].l) icon:nil toggle:YES on:NO pg:11];
        [self addRatioIcon:r to:b];
        b.act = ^{ gAxMode = 1; gAxBars = r; AxSave(); gAxDirty = YES; AxApply(); [me axRefresh]; [me setInfo:[NSString stringWithFormat:@"Black bars %.3f : 1", r]]; };
        [gAxBTiles addObject:@[b, @(r)]];
    }
    [self gridEnd:11];

    [self header:@"STRETCHED LOOK (FULL SCREEN)" pg:11];
    [self gridBegin:11 cols:4 h:58];
    for (int i = 0; i < NAXS; i++) {
        float r = kAxStr[i].w / kAxStr[i].h;
        OEBtn *b = [self tileIn:[self gridCell:11 span:1] title:[@(kAxStr[i].l) stringByAppendingString:@" \u2194"] icon:nil toggle:YES on:NO pg:11];
        [self addRatioIcon:r to:b];
        b.act = ^{
            float nat = AxScreenAsp(); gAxMode = 2;
            if (r < nat) { gAxSX = nat / r; gAxSY = 1.f; } else { gAxSX = 1.f; gAxSY = r / nat; }
            gAxSX = MIN(gAxSX, 5.f); gAxSY = MIN(gAxSY, 5.f);
            [gAxRowX setV:gAxSX fire:NO]; [gAxRowY setV:gAxSY fire:NO]; AxSave(); gAxDirty = YES; AxApply(); [me axRefresh];
            [me setInfo:[NSString stringWithFormat:@"Stretched look %.3f : 1", r]]; };
        [gAxSTiles addObject:@[b, @(r)]];
    }
    [self gridEnd:11];
    gAxRowX = [self gauge:@"Screen stretch width (x - the bigger, the wider everything looks)" pg:11 min:1.f max:3.f def:1.f tmax:5.f log:NO act:^(float v) {
        gAxSX = v; gAxMode = 2; AxSave(); gAxDirty = YES; AxApply(); [me axRefresh]; }];
    gAxRowY = [self gauge:@"Screen stretch height (x - the bigger, the taller everything looks)" pg:11 min:1.f max:3.f def:1.f tmax:5.f log:NO act:^(float v) {
        gAxSY = v; gAxMode = 2; AxSave(); gAxDirty = YES; AxApply(); [me axRefresh]; }];
    [gAxRowX setV:gAxSX fire:NO]; [gAxRowY setV:gAxSY fire:NO];

    [self header:@"STRETCHED RESOLUTION (RENDER SIZE)" pg:11];
    [self gridBegin:11 cols:4 h:58];
    for (int i = 0; i < NAXR; i++) {
        float r = kAxRes[i].w / kAxRes[i].h;
        OEBtn *b = [self tileIn:[self gridCell:11 span:1] title:@(kAxRes[i].l) icon:nil toggle:YES on:NO pg:11];
        [self addRatioIcon:r to:b];
        b.act = ^{ AxApplyRes(r, gAxResScale); [me axRefresh]; [me setInfo:gAxMsg]; };
        [gAxRTiles addObject:@[b, @(r)]];
    }
    [self gridEnd:11];
    gAxRowR = [self gauge:@"Screen render scale (% of the native pixels - lower = blockier)" pg:11 min:25.f max:100.f def:100.f tmax:100.f log:NO act:^(float v) {
        gAxResScale = v / 100.f; AxQueueRes(); [me setInfo:[NSString stringWithFormat:@"Render scale %.0f%% (applies in a moment)", v]];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [me axRefresh]; }); }];
    [self gridBegin:11 cols:1 h:46];
    [self tact:@"Native resolution (undo stretched resolution)" icon:@"arrow.uturn.backward" pg:11 span:1 act:^{
        [gAxRowR setV:100.f fire:NO]; AxResetRes(); [me axRefresh]; [me setInfo:gAxResOn ? gAxMsg : @"Render resolution is already native"]; }];
    [self gridEnd:11];
    [self axRefresh];
}
// ===== v23.5 Sky tab (page 10) =====
// Colour row: hex box + live swatch + Apply. The value is remembered and re-applied at launch. Typing your own colour switches off a skybox template.
- (void)skyHex:(NSString *)label key:(NSString *)key def:(unsigned)def tgt:(Col *)tgt {
    UIScrollView *sv = _scrolls[10]; CGFloat y = _cy[10]; __unsafe_unretained OEPanel *me = self;
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 16)]; l.text = label;
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; [sv addSubview:l]; [_texts addObject:l]; y += 18;
    UITextField *tf = [[UITextField alloc] initWithFrame:CGRectMake(0, y, _cw - 130, 34)];
    tf.layer.cornerRadius = 8; tf.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium]; tf.textAlignment = NSTextAlignmentCenter;
    tf.placeholder = @"Hex, e.g. 008AEF"; tf.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters; tf.autocorrectionType = UITextAutocorrectionTypeNo;
    tf.returnKeyType = UIReturnKeyDone; [tf addTarget:tf action:@selector(resignFirstResponder) forControlEvents:UIControlEventEditingDidEndOnExit];
    [sv addSubview:tf]; [_typed addObject:tf];
    UIView *sw = [[UIView alloc] initWithFrame:CGRectMake(_cw - 126, y, 34, 34)]; sw.layer.cornerRadius = 8; sw.layer.borderWidth = 1;
    sw.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.35].CGColor; [sv addSubview:sw];
    NSString *sk = [@"oe_sk_" stringByAppendingString:key];
    BOOL skyKey = [key isEqualToString:@"sky"] || [key isEqualToString:@"eq"] || [key isEqualToString:@"gnd"];
    void (^apply)(NSString *, BOOL) = ^(NSString *txt, BOOL user) {
        unsigned v = 0; if (!HexParse(txt, &v)) { if (user) [me setInfo:@"Type a 6-digit hex code"]; return; }
        Col c = { ((v >> 16) & 255) / 255.f, ((v >> 8) & 255) / 255.f, (v & 255) / 255.f, 1 }; *tgt = c;
        sw.backgroundColor = RGB((int)v); tf.text = [NSString stringWithFormat:@"%06X", v]; gSkBoxDirty = YES;
        if (user && skyKey && gSkTpl >= 0) { gSkTpl = -1; [NSUserDefaults.standardUserDefaults setInteger:0 forKey:@"oe_sk_tpl"]; }   // your own colour replaces the template
        SkRefreshAll();
        if (user) { [NSUserDefaults.standardUserDefaults setObject:tf.text forKey:sk]; [me endEditing:YES]; [me setInfo:[NSString stringWithFormat:@"%@ #%06X", label, v]]; }
    };
    if (!gSkHexSet) gSkHexSet = [NSMutableDictionary dictionary];
    gSkHexSet[key] = ^(unsigned v) { apply([NSString stringWithFormat:@"%06X", v], NO); };   // lets templates / 'load scene values' move this box
    NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:sk];
    apply(saved.length ? saved : [NSString stringWithFormat:@"%06X", def], NO);
    OEBtn *ap = [OEBtn buttonWithType:UIButtonTypeCustom]; ap.frame = CGRectMake(_cw - 84, y, 84, 34); ap.layer.cornerRadius = 8;
    [ap setTitle:@"Apply" forState:UIControlStateNormal]; ap.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    ap.act = ^{ apply(tf.text, YES); }; [ap addTarget:ap action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:ap]; [_boxes addObject:ap]; [_stepBtns addObject:ap];
    _cy[10] = y + 42; sv.contentSize = CGSizeMake(_cw, _cy[10] + 8);
}
// Live scene preview card at the top of the tab (sky, skyline, fog, ambient and sun all drawn with your current settings).
- (void)skyHero {
    UIScrollView *sv = _scrolls[10]; CGFloat y = _cy[10], H = 150;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, H)];
    card.layer.cornerRadius = 18; card.layer.cornerCurve = kCACornerCurveContinuous; card.clipsToBounds = YES; card.layer.borderWidth = 1;
    gSkHero = [[UIImageView alloc] initWithFrame:card.bounds]; gSkHero.contentMode = UIViewContentModeScaleToFill; [card addSubview:gSkHero];
    UIView *bar = [[UIView alloc] initWithFrame:CGRectMake(0, H - 28, _cw, 28)]; bar.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45]; [card addSubview:bar];
    gSkHeroLab = [[UILabel alloc] initWithFrame:CGRectMake(8, 0, _cw - 16, 28)]; gSkHeroLab.textColor = UIColor.whiteColor;
    gSkHeroLab.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold]; gSkHeroLab.adjustsFontSizeToFitWidth = YES; gSkHeroLab.minimumScaleFactor = 0.6; [bar addSubview:gSkHeroLab];
    [sv addSubview:card]; [_boxes addObject:card];
    _cy[10] = y + H + 8; sv.contentSize = CGSizeMake(_cw, _cy[10] + 8);
}
// A row of switch tiles. defs: @{ t: title, s: subtitle, k: saved-state key, p: NSValue(BOOL *), f: block(BOOL on) }
- (void)skyTiles:(NSArray *)defs {
    UIScrollView *sv = _scrolls[10]; __unsafe_unretained OEPanel *me = self;
    if (!gSkTiles) gSkTiles = [NSMutableArray array];
    CGFloat gap = 8, y = _cy[10], w = (_cw - gap * ((CGFloat)defs.count - 1)) / (CGFloat)defs.count; int i = 0;
    for (NSDictionary *d in defs) {
        BOOL *p = (BOOL *)[d[@"p"] pointerValue]; NSString *key = [@"oe_sk_t_" stringByAppendingString:d[@"k"]];
        NSNumber *sv0 = [NSUserDefaults.standardUserDefaults objectForKey:key]; if (sv0) *p = sv0.boolValue;
        void (^onChange)(BOOL) = d[@"f"];
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(i * (w + gap), y, w, 66);
        b.layer.cornerRadius = 15; b.layer.cornerCurve = kCACornerCurveContinuous; b.layer.borderWidth = 1;
        UILabel *t = [[UILabel alloc] initWithFrame:CGRectMake(12, 11, w - 34, 17)]; t.text = d[@"t"]; t.userInteractionEnabled = NO;
        t.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightBold]; t.adjustsFontSizeToFitWidth = YES; t.minimumScaleFactor = 0.7;
        UILabel *s = [[UILabel alloc] initWithFrame:CGRectMake(12, 32, w - 20, 28)]; s.text = d[@"s"]; s.userInteractionEnabled = NO; s.numberOfLines = 2;
        s.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightMedium];
        UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(w - 21, 14, 9, 9)]; dot.layer.cornerRadius = 4.5; dot.userInteractionEnabled = NO;
        dot.layer.shadowRadius = 5; dot.layer.shadowOffset = CGSizeZero;
        [b addSubview:t]; [b addSubview:s]; [b addSubview:dot];
        b.act = ^{ BOOL nv = !*p; *p = nv; [NSUserDefaults.standardUserDefaults setBool:nv forKey:key]; SkRefreshAll(); if (onChange) onChange(nv); };
        [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [sv addSubview:b]; [gSkTiles addObject:@[b, t, s, dot, d[@"p"]]]; i++;
    }
    (void)me;
    _cy[10] = y + 74; sv.contentSize = CGSizeMake(_cw, _cy[10] + 8);
}
// 6 template tiles (5 game skies + your own colours), each showing the real gradient.
- (void)skyGallery {
    UIScrollView *sv = _scrolls[10]; __unsafe_unretained OEPanel *me = self;
    if (!gSkTplTiles) gSkTplTiles = [NSMutableArray array];
    CGFloat gap = 8, y = _cy[10], w = (_cw - gap * 2) / 3, h = 88;
    for (int n = 0; n < 6; n++) {
        int idx = n < 5 ? n : -1, col = n % 3, row = n / 3;
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(col * (w + gap), y + row * (h + gap), w, h);
        b.layer.cornerRadius = 14; b.layer.cornerCurve = kCACornerCurveContinuous; b.layer.borderWidth = 1;
        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(6, 6, w - 12, 52)]; iv.image = SkTplImage(idx, 8, 52);
        iv.layer.cornerRadius = 9; iv.clipsToBounds = YES; iv.contentMode = UIViewContentModeScaleToFill; iv.userInteractionEnabled = NO; [b addSubview:iv];
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, 62, w - 8, 18)]; l.text = idx >= 0 ? @(kSkTplName[idx]) : @"Custom"; l.textAlignment = NSTextAlignmentCenter;
        l.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold]; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.7; l.userInteractionEnabled = NO; [b addSubview:l];
        if (idx < 0) gSkCustomIV = iv;
        b.act = ^{
            SkTplSelect(idx); gSkBox = YES; gSkScanReq = YES;
            [NSUserDefaults.standardUserDefaults setBool:YES forKey:@"oe_sk_t_box"];
            if (gVer == 656 && IL2Ready()) SkBoxTick();
            SkRefreshAll();
            [me setInfo:gVer != 656 ? @"Skybox templates: 6.5.6 only" : [NSString stringWithFormat:@"%@ - %@", idx >= 0 ? @(kSkTplName[idx]) : @"Your colours", gSkBoxMsg]]; };
        [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [sv addSubview:b]; [gSkTplTiles addObject:@[b, @(idx), l]];
    }
    _cy[10] = y + 2 * h + gap + 10; sv.contentSize = CGSizeMake(_cw, _cy[10] + 8);
}
- (void)skyRefreshTiles {
    if (!gSkTiles) return;
    UIColor *ac = cAccent(), *hi = ContrastOn(cBg());
    for (NSArray *e in gSkTiles) {
        OEBtn *b = e[0]; UILabel *t = e[1], *s = e[2]; UIView *dot = e[3]; BOOL on = *(BOOL *)[e[4] pointerValue];
        b.backgroundColor = on ? [ac colorWithAlphaComponent:0.20] : cBox();
        b.layer.borderColor = (on ? ac : [cTxt() colorWithAlphaComponent:0.10]).CGColor;
        t.textColor = on ? hi : cTxt(); s.textColor = [cTxt() colorWithAlphaComponent:on ? 0.95 : 0.7];
        dot.backgroundColor = on ? ac : cThumb(); dot.layer.shadowColor = ac.CGColor; dot.layer.shadowOpacity = on ? 0.9 : 0;
    }
    for (NSArray *e in gSkTplTiles) {
        OEBtn *b = e[0]; UILabel *l = e[2]; BOOL sel = [e[1] intValue] == gSkTpl;
        b.backgroundColor = sel ? [ac colorWithAlphaComponent:0.16] : cBox(); b.layer.borderWidth = sel ? 2 : 1;
        b.layer.borderColor = (sel ? ac : [cTxt() colorWithAlphaComponent:0.10]).CGColor; l.textColor = sel ? hi : cTxt();
    }
}
- (void)buildSkyPanel {
    __unsafe_unretained OEPanel *me = self;
    gSkTpl = (int)[NSUserDefaults.standardUserDefaults integerForKey:@"oe_sk_tpl"] - 1; if (gSkTpl >= SK_NT) gSkTpl = -1;
    NSString *(^st)(NSString *, BOOL, NSString *) = ^NSString *(NSString *n, BOOL on, NSString *extra) {
        if (gVer != 656) return [n stringByAppendingString:@": 6.5.6 only"];
        if (!on) return [n stringByAppendingString:@" OFF - the scene's own values are back"];
        return [NSString stringWithFormat:@"%@ ON - applied every frame in every scene%@", n, extra.length ? [@". " stringByAppendingString:extra] : @""]; };
    [self header:@"SKY LAB" pg:10];
    [self skyHero];
    // ---- SKYBOX ----
    [self header:@"SKYBOX" pg:10];
    [self skyTiles:@[
        @{ @"t": @"Custom skybox", @"s": @"Replace the sky picture", @"k": @"box", @"p": [NSValue valueWithPointer:&gSkBox], @"f": [^(BOOL on) {
            gSkBoxDirty = YES; gSkScanReq = YES; if (gVer == 656 && IL2Ready()) SkBoxTick();
            [me setInfo:gVer != 656 ? @"Skybox rebuild: 6.5.6 only" : (on ? gSkBoxMsg : @"Custom skybox OFF - the game's own sky is back")]; } copy] },
        @{ @"t": @"Fog = sky", @"s": @"Fog takes the sky's horizon colour", @"k": @"fogauto", @"p": [NSValue valueWithPointer:&gSkFogAuto], @"f": [^(BOOL on) {
            Col h = SkHorizonCol(); unsigned v = ((unsigned)(h.r * 255.f + .5f) << 16) | ((unsigned)(h.g * 255.f + .5f) << 8) | (unsigned)(h.b * 255.f + .5f);
            [me setInfo:on ? [NSString stringWithFormat:@"Fog colour follows the sky's horizon (#%06X) in every scene, every frame", v] : @"Fog colour back to your own / the scene's colour"]; } copy] },
        @{ @"t": @"Stars", @"s": @"On every sky, all over", @"k": @"stars", @"p": [NSValue valueWithPointer:&gSkStars], @"f": [^(BOOL on) {
            gSkBoxDirty = YES; gSkScanReq = YES;
            if (on && !gSkBox) { gSkBox = YES; [NSUserDefaults.standardUserDefaults setBool:YES forKey:@"oe_sk_t_box"]; }
            if (gVer == 656 && IL2Ready()) SkBoxTick();
            SkRefreshAll();
            [me setInfo:gVer != 656 ? @"Stars: 6.5.6 only" : (on ? @"Stars ON - drawn on the custom sky (pick a template that matches your map)" : @"Stars OFF")]; } copy] } ]];
    [self skyGallery];
    [self slider:@"Star amount (per quarter sky)" pg:10 min:50.f max:1500.f def:350.f tmax:3000.f act:^(float v) { gSkStarN = (int)v; gSkBoxDirty = YES; SkRefreshAll(); }];
    [self slider:@"Star size x" pg:10 min:0.5f max:3.f def:1.f tmax:6.f act:^(float v) { gSkStarSize = v; gSkBoxDirty = YES; SkRefreshAll(); }];
    // ---- FOG ----
    [self header:@"FOG" pg:10];
    [self skyTiles:@[
        @{ @"t": @"Control fog", @"s": @"Every scene, every frame", @"k": @"fog", @"p": [NSValue valueWithPointer:&gSkFog], @"f": [^(BOOL on) { [me setInfo:st(@"Fog control", on, @"Also written into the game's own fog script")]; } copy] },
        @{ @"t": @"Fog on", @"s": @"Off pushes it out of sight", @"k": @"fogon", @"p": [NSValue valueWithPointer:&gSkFogOn], @"f": [^(BOOL on) {
            [me setInfo:on ? @"Fog on = your start / end / colour (the game's fog is LINEAR, density does nothing in most scenes)" : @"Fog off = start/end pushed far away (no fog switch exists in this build)"]; } copy] } ]];
    OESldRow *rStart = [self slider:@"Fog start" pg:10 min:0.f max:2000.f def:50.f tmax:10000.f act:^(float v) { gSkStart = v; SkRefreshAll(); }];
    OESldRow *rEnd = [self slider:@"Fog end" pg:10 min:0.f max:5000.f def:190.f tmax:100000.f act:^(float v) { gSkEnd = v; SkRefreshAll(); }];
    OESldRow *rDens = [self slider:@"Fog density (only for exponential fog)" pg:10 min:0.f max:0.05f def:0.002f tmax:1.f act:^(float v) { gSkDens = v; }];
    [self skyHex:@"Fog colour (used when 'Fog = sky' is off)" key:@"fog" def:0xADE2FC tgt:&gSkFogC];
    // ---- AMBIENT ----
    [self header:@"AMBIENT LIGHT" pg:10];
    [self skyTiles:@[
        @{ @"t": @"Control ambient", @"s": @"Colour x strength, every frame", @"k": @"amb", @"p": [NSValue valueWithPointer:&gSkAmb], @"f": [^(BOOL on) { [me setInfo:st(@"Ambient control", on, @"Also written into the game's own ambient copy")]; } copy] } ]];
    [self skyHex:@"Ambient colour" key:@"amb" def:0x7D9EAB tgt:&gSkAmbC];
    OESldRow *rAM = [self slider:@"Ambient strength x" pg:10 min:0.f max:8.f def:1.f tmax:20.f act:^(float v) { gSkAmbMul = v; SkRefreshAll(); }];
    // ---- SUN ----
    [self header:@"SUN" pg:10];
    [self skyTiles:@[
        @{ @"t": @"Control sun", @"s": @"Scales the directional light", @"k": @"sun", @"p": [NSValue valueWithPointer:&gSkSun], @"f": [^(BOOL on) { [me setInfo:st(@"Sun control", on, @"Halo / flare strength does not exist in this build")]; } copy] } ]];
    [self slider:@"Sun light strength x" pg:10 min:0.f max:4.f def:1.f tmax:20.f act:^(float v) { gSkSunMul = v; SkRefreshAll(); }];
    // ---- CUSTOM GRADIENT ----
    [self header:@"CUSTOM GRADIENT" pg:10];
    [self skyHex:@"Sky colour (top)" key:@"sky" def:0x008AEF tgt:&gSkSky];
    [self skyHex:@"Equator colour (horizon)" key:@"eq" def:0xADE2FC tgt:&gSkEq];
    [self skyHex:@"Ground colour (bottom)" key:@"gnd" def:0x6E8CA0 tgt:&gSkGnd];
    // ---- TOOLS ----
    [self header:@"TOOLS" pg:10];
    __unsafe_unretained OESldRow *aS = rStart, *aE = rEnd, *aD = rDens, *aA = rAM;
    [self gbtn:@"Load scene" pg:10 col:0 span:1 act:^{
        float d = 0, s = 0, e = 0; Col fc = {0}, am = {0};
        if (!SkReadScene(&d, &s, &e, &fc, &am)) { [me setInfo:@"Couldn't read this scene's fog (join a map first)"]; return; }
        gSkDens = d; gSkStart = s; gSkEnd = e; gSkAmbMul = 1.f;
        [aD setV:d fire:NO]; [aS setV:s fire:NO]; [aE setV:e fire:NO]; [aA setV:1.f fire:NO];
        SkSetHexCol(@"fog", fc); SkSetHexCol(@"amb", am); SkRefreshAll();
        [me setInfo:[NSString stringWithFormat:@"Loaded this scene: fog %.0f -> %.0f, density %.4f, colour + ambient - now edit them", s, e, d]]; }];
    [self gbtn:@"Save PNG" pg:10 col:1 span:1 act:^{ [me setInfo:SkGenerate()]; }];
    [self gbtn:@"Status" pg:10 col:2 span:1 act:^{ [me setInfo:gSkBoxMsg]; }];
    [self gbtn:@"Diag" pg:10 col:3 span:1 act:^{ [me logStr:SkyDiag()]; [me setInfo:@"Sky diagnostics - see Log tab"]; }];
    [self endRow:10];
    gSkUIRefresh = ^{ [me skyRefreshTiles]; if (gSkCustomIV) gSkCustomIV.image = SkTplImage(-1, 8, 52); };
    SkRefreshAll();
}
- (void)setThemeIndex:(int)idx {
    gTheme = idx;
    for (int j = 0; j < NTHEMES; j++) { OEBtn *o = _themeChecks[j]; o.selected = (j == idx); [self styleCheck:o]; }
    [NSUserDefaults.standardUserDefaults setInteger:idx forKey:@"oe_theme"];
    [self applyTheme];
    [self setInfo:[NSString stringWithFormat:@"Theme: %@", kThemeNames[idx]]];
}
- (void)applyCrossHex {
    NSString *s = [_crossHexTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    s = [s stringByReplacingOccurrencesOfString:@"#" withString:@""];
    if (s.length != 6) { [self setInfo:@"Type a 6-digit hex code"]; return; }
    NSScanner *sc = [NSScanner scannerWithString:s]; unsigned int v = 0;
    if (![sc scanHexInt:&v] || !sc.isAtEnd) { [self setInfo:@"Not a valid hex code"]; return; }
    [self setCrossHexValue:v]; [self endEditing:YES];
}
- (void)setCrossHexValue:(unsigned)v {   // v23.7: sets, shows and SAVES the crosshair colour
    gCrossHex = v; _crossHexTf.text = [NSString stringWithFormat:@"%06X", v];
    [NSUserDefaults.standardUserDefaults setObject:[NSString stringWithFormat:@"%06X", v] forKey:@"oe_xh_hex"];
    UpdateCrosshair(); [self setInfo:[NSString stringWithFormat:@"Crosshair color #%06X (saved)", v]];
}
- (void)applyHex {
    NSString *s = [_hexTf.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    s = [s stringByReplacingOccurrencesOfString:@"#" withString:@""];
    if (s.length != 6) { [self setInfo:@"Type a 6-digit hex code"]; return; }
    NSScanner *sc = [NSScanner scannerWithString:s]; unsigned int v = 0;
    if (![sc scanHexInt:&v] || !sc.isAtEnd) { [self setInfo:@"Not a valid hex code"]; return; }
    gCustomHex = v; gTheme = TH_CUSTOM;
    [NSUserDefaults.standardUserDefaults setInteger:TH_CUSTOM forKey:@"oe_theme"];
    [NSUserDefaults.standardUserDefaults setInteger:v forKey:@"oe_customhex"];
    for (int j = 0; j < NTHEMES; j++) { OEBtn *o = _themeChecks[j]; o.selected = NO; [self styleCheck:o]; }
    [self endEditing:YES];
    [self applyTheme];
    [self setInfo:[NSString stringWithFormat:@"Custom theme #%06X", v]];
}
- (void)addLog:(NSString *)t on:(BOOL)on {
    static NSDateFormatter *df; if (!df) { df = [NSDateFormatter new]; df.dateFormat = @"HH:mm:ss"; }
    UIScrollView *sv = _scrolls[6];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(4, _cy[6], _cw - 4, 18)];
    l.text = [NSString stringWithFormat:@"[%@]  %@  %@", [df stringFromDate:[NSDate date]], on ? @"ENABLED" : @"DISABLED", t];
    l.textColor = on ? cAccent() : RGB(0xE03434);
    l.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.6;
    [sv addSubview:l]; [_logLabels addObject:l];
    _cy[6] += 20; sv.contentSize = CGSizeMake(_cw, _cy[6] + 8);
    CGFloat over = sv.contentSize.height - sv.bounds.size.height;
    if (over > 0) [sv setContentOffset:CGPointMake(0, over) animated:NO];
}
- (void)logStr:(NSString *)s {
    for (NSUInteger i = 0; i < s.length; i += 60) [self addLog:[s substringWithRange:NSMakeRange(i, MIN((NSUInteger)60, s.length - i))] on:YES];
}
- (void)clearLog {
    for (UILabel *l in _logLabels) [l removeFromSuperview];
    [_logLabels removeAllObjects];
    UIScrollView *sv = _scrolls[6]; _cy[6] = _logStart; sv.contentSize = CGSizeMake(_cw, _cy[6] + 8);
}

// ---------- rows ----------
// kind 0 = toggle row (animated switch), kind 1 = action row (button with a chevron that lights up when pressed)
- (OEBtn *)rowWithTitle:(NSString *)t pg:(int)pg on:(BOOL)on kind:(int)kind {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(0, y, _cw, 46); b.layer.cornerRadius = 14; b.layer.cornerCurve = kCACornerCurveContinuous; b.kind = kind; b.layer.borderWidth = 1;
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(20, 0, _cw - 20 - 72, 46)]; l.text = OEClean(t);
    l.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]; l.userInteractionEnabled = NO; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.7;
    b.lab = l;
    b.bar = [[UIView alloc] initWithFrame:CGRectMake(7, 12, 3, 22)]; b.bar.layer.cornerRadius = 1.5; b.bar.userInteractionEnabled = NO; b.bar.alpha = on ? 1 : 0;
    if (kind == 0) {
        b.box = [[UIView alloc] initWithFrame:CGRectMake(_cw - 14 - 46, 10, 46, 26)]; b.box.layer.cornerRadius = 13;
        b.box.layer.shadowOffset = CGSizeZero; b.box.layer.shadowRadius = 7; b.box.layer.shadowOpacity = 0;
        b.box.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:b.box.bounds cornerRadius:13].CGPath;
        b.knob = [[UIView alloc] initWithFrame:CGRectMake(on ? 22 : 2, 2, 22, 22)]; b.knob.layer.cornerRadius = 11; b.knob.backgroundColor = UIColor.whiteColor;
        b.knob.layer.shadowColor = UIColor.blackColor.CGColor; b.knob.layer.shadowOpacity = 0.3; b.knob.layer.shadowRadius = 2.5; b.knob.layer.shadowOffset = CGSizeMake(0, 1);
        [b.box addSubview:b.knob]; b.mark = [UILabel new];
    } else {
        b.box = [[UIView alloc] initWithFrame:CGRectMake(_cw - 14 - 28, 9, 28, 28)]; b.box.layer.cornerRadius = 14;
        b.mark = [[UILabel alloc] initWithFrame:b.box.bounds]; b.mark.text = @"›"; b.mark.textAlignment = NSTextAlignmentCenter;
        b.mark.font = [UIFont systemFontOfSize:19 weight:UIFontWeightBold]; [b.box addSubview:b.mark];
    }
    b.box.userInteractionEnabled = NO;
    [b addSubview:b.bar]; [b addSubview:b.box]; [b addSubview:l]; b.selected = on;
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:b]; [_checks addObject:b]; [_texts addObject:l]; [_boxes addObject:b];
    _cy[pg] = y + 52; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return b;
}
- (OEBtn *)rowWithTitle:(NSString *)t pg:(int)pg on:(BOOL)on { return [self rowWithTitle:t pg:pg on:on kind:0]; }
- (OEBtn *)check:(NSString *)t pg:(int)pg on:(BOOL)on act:(void (^)(BOOL))a {
    // v21.1: every toggle (except the theme picker, which has its own saving) remembers its state; a saved state different from the default is re-applied by -restoreSaved
    BOOL persist = (pg != 5); NSNumber *saved = persist ? _pt[t] : nil; BOOL start = saved ? saved.boolValue : on;
    OEBtn *b = [self rowWithTitle:t pg:pg on:start kind:0];
    __unsafe_unretained OEBtn *wb = b; __unsafe_unretained OEPanel *me = self;
    NSString *title = OEClean(t);
    if (persist) { b.pkey = t; b.onSet = a; if (start != on) [_pending addObject:b]; }
    b.act = ^{ wb.selected = !wb.selected; [me styleCheck:wb]; if (a) a(wb.selected); [me addLog:title on:wb.selected]; if (wb.pkey) [me sweepToggles]; };
    return b;
}
- (OEBtn *)action:(NSString *)t pg:(int)pg act:(void (^)(void))a {
    OEBtn *b = [self rowWithTitle:t pg:pg on:NO kind:1];
    __unsafe_unretained OEBtn *wb = b; __unsafe_unretained OEPanel *me = self;
    b.act = ^{ wb.selected = YES; [me styleCheck:wb]; if (a) a();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ wb.selected = NO; [me styleCheck:wb]; }); };
    return b;
}
- (OEBtn *)gbtn:(NSString *)t pg:(int)pg col:(int)c span:(int)sp act:(void (^)(void))a {
    UIScrollView *sv = _scrolls[pg]; CGFloat gap = 6, w = (_cw - 3 * gap) / 4.0;
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(c * (w + gap), _cy[pg], w * sp + gap * (sp - 1), 36); b.layer.cornerRadius = 10;
    [b setTitle:t forState:UIControlStateNormal]; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; b.act = a;
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:b]; [_boxes addObject:b]; [_stepBtns addObject:b];
    return b;
}
- (void)endRow:(int)pg { UIScrollView *sv = _scrolls[pg]; _cy[pg] += 42; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8); }
- (void)note:(NSString *)t pg:(int)pg { /* v21: explanatory text removed - feature names only */ }
- (OESldRow *)slider:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm act:(void (^)(float))a {
    return [self slider:t pg:pg min:mn max:mx def:d tmax:tm log:NO act:a];
}
- (OESldRow *)slider:(NSString *)t pg:(int)pg min:(float)mn max:(float)mx def:(float)d tmax:(float)tm log:(BOOL)lg act:(void (^)(float))a {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    OESldRow *r = [[OESldRow alloc] initWithFrame:CGRectMake(0, y, _cw, 62) min:mn max:mx def:d tmax:tm log:lg act:a];
    r.titleLab.text = OEClean(t); [sv addSubview:r]; [_sliders addObject:r]; [_texts addObject:r.titleLab];
    // v21.1: slider values are remembered too (the picked-collider sliders on the Voxel tab depend on a live object, so they are not)
    if (![t hasPrefix:@"Box "]) {
        __unsafe_unretained OEPanel *me = self; NSString *key = t; NSNumber *saved = _ps[t];
        if (saved) { float v = saved.floatValue; if (v == v && fabsf(v - d) > 1e-6f) { [r setV:v fire:NO]; [_pendingS addObject:r]; } }
        r.persist = ^(float v) { me->_ps[key] = @(v); [me queueSave]; };
    }
    _cy[pg] = y + 68; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
    return r;
}
- (UILabel *)sectionLabel:(NSString *)t frame:(CGRect)fr in:(UIView *)host {
    UILabel *l = [[UILabel alloc] initWithFrame:fr]; l.text = t; l.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightHeavy];
    l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.7; [host addSubview:l]; [_texts addObject:l]; return l;
}
- (UITextField *)nameField:(CGRect)f hint:(NSString *)h tag:(int)tag in:(UIScrollView *)sv {
    UITextField *t = [[UITextField alloc] initWithFrame:f];
    t.layer.cornerRadius = 10; t.layer.borderWidth = 1; t.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium]; t.placeholder = h;
    t.textAlignment = NSTextAlignmentCenter; t.returnKeyType = UIReturnKeyDone; t.tag = tag; t.delegate = self;
    t.autocorrectionType = UITextAutocorrectionTypeNo; t.autocapitalizationType = UITextAutocapitalizationTypeNone;
    [t addTarget:self action:@selector(updatePreview) forControlEvents:UIControlEventEditingChanged];
    [sv addSubview:t]; [_typed addObject:t];
    return t;
}
- (void)nameRowPg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg], hw = (_cw - 6) / 2;
    [self sectionLabel:@"NAME" frame:CGRectMake(4, y, _cw - 4, 16) in:sv];
    _nameTf = [self nameField:CGRectMake(0, y + 20, _cw - 96, 34) hint:@"Name" tag:200 in:sv];
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(_cw - 90, y + 20, 90, 34); b.layer.cornerRadius = 10;
    [b setTitle:@"Copy" forState:UIControlStateNormal]; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    __unsafe_unretained OEPanel *me = self; b.act = ^{ [me copyName]; };
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
    [sv addSubview:b]; [_boxes addObject:b]; [_stepBtns addObject:b];
    _startTf = [self nameField:CGRectMake(0, y + 60, hw, 34) hint:@"Start hex" tag:301 in:sv];
    _endTf = [self nameField:CGRectMake(hw + 6, y + 60, hw, 34) hint:@"End hex" tag:302 in:sv];
    _preview = [[UILabel alloc] initWithFrame:CGRectMake(0, y + 100, _cw, 34)];
    _preview.backgroundColor = [UIColor colorWithWhite:0.35 alpha:1]; _preview.layer.cornerRadius = 10; _preview.clipsToBounds = YES;
    _preview.textAlignment = NSTextAlignmentCenter; _preview.font = [UIFont boldSystemFontOfSize:15];
    _preview.adjustsFontSizeToFitWidth = YES; _preview.minimumScaleFactor = 0.5; [sv addSubview:_preview];
    _cy[pg] = y + 142; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (void)typedRow:(int)g pg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg], fw = (_cw - 8) / 3.0;
    [self sectionLabel:(g ? @"BODY HITBOX" : @"HEAD HITBOX") frame:CGRectMake(4, y, _cw - 4, 16) in:sv];
    NSMutableArray *tfs = [NSMutableArray array]; NSArray *ax = @[@"X", @"Y", @"Z"];
    for (int i = 0; i < 3; i++) {
        UITextField *tf = [[UITextField alloc] initWithFrame:CGRectMake(i * (fw + 4), y + 20, fw, 34)];
        tf.layer.cornerRadius = 10; tf.layer.borderWidth = 1; tf.textAlignment = NSTextAlignmentCenter; tf.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
        tf.placeholder = ax[i]; tf.keyboardType = UIKeyboardTypeNumbersAndPunctuation; tf.returnKeyType = UIReturnKeyDone;
        tf.delegate = self; tf.tag = 100 + g; tf.text = [NSString stringWithFormat:@"%.3g", gSz[g][i]];
        [sv addSubview:tf]; [tfs addObject:tf]; [_typed addObject:tf];
    }
    [_hTf addObject:tfs];
    _cy[pg] = y + 60; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (void)stepper:(NSString *)t pg:(int)pg minus:(void (^)(void))m plus:(void (^)(void))p {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg];
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(0, y, _cw, 46)]; card.layer.cornerRadius = 14; card.layer.cornerCurve = kCACornerCurveContinuous; card.layer.borderWidth = 1; [sv addSubview:card]; [_boxes addObject:card];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(20, 0, _cw - 120, 46)]; l.text = OEClean(t);
    l.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.7; [card addSubview:l]; [_texts addObject:l];
    NSArray *tt = @[@"−", @"+"]; void (^acts[2])(void) = { m, p };
    for (int i = 0; i < 2; i++) {
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(_cw - 98 + i * 46, 8, 42, 30); b.layer.cornerRadius = 11; b.tag = 77;
        [b setTitle:tt[i] forState:UIControlStateNormal]; b.titleLabel.font = [UIFont boldSystemFontOfSize:18]; b.act = acts[i];
        [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [card addSubview:b]; [_boxes addObject:b]; [_stepBtns addObject:b];
    }
    _cy[pg] = y + 52; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}

// ---------- Edit tab: players + locations ----------
- (OEBtn *)miniBtn:(NSString *)t frame:(CGRect)fr in:(UIView *)host act:(void (^)(void))a {
    OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = fr; b.layer.cornerRadius = 10;
    [b setTitle:t forState:UIControlStateNormal]; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    b.titleLabel.adjustsFontSizeToFitWidth = YES; b.titleLabel.minimumScaleFactor = 0.7;
    b.backgroundColor = cBox(); [b setTitleColor:cTxt() forState:UIControlStateNormal]; b.act = a;
    [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside]; [host addSubview:b];
    return b;
}
- (void)teleportSectionPg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg] + 8;
    __unsafe_unretained OEPanel *me = self;
    [self sectionLabel:@"PLAYERS" frame:CGRectMake(4, y, _cw - 100, 34) in:sv];
    OEBtn *rb = [self miniBtn:@"Refresh" frame:CGRectMake(_cw - 90, y, 90, 34) in:sv act:^{ [me refreshPlayers]; }];
    [_boxes addObject:rb]; [_stepBtns addObject:rb];
    _plTop = y + 40;
    _plView = [[UIView alloc] initWithFrame:CGRectMake(0, _plTop, _cw, 10)]; [sv addSubview:_plView];
    _poiView = [[UIView alloc] initWithFrame:CGRectMake(0, _plTop + 10, _cw, 10)]; [sv addSubview:_poiView];
    CGFloat py = 0, gap = 6, w = (_cw - gap) / 2;
    [self sectionLabel:@"LOCATIONS" frame:CGRectMake(4, py, _cw - 4, 20) in:_poiView]; py += 26;
    for (int i = 0; i < NPOI; i++) {
        int col = i % 2, row = i / 2;
        OEBtn *b = [self miniBtn:[NSString stringWithUTF8String:kPOI[i].label] frame:CGRectMake(col * (w + gap), py + row * 42, w, 36) in:_poiView act:^{ [me tpPOI:i]; }];
        [_boxes addObject:b]; [_stepBtns addObject:b];
    }
    py += (NPOI / 2) * 42 + 4;
    OEBtn *dg = [self miniBtn:@"POI diagnostics" frame:CGRectMake(0, py, _cw, 36) in:_poiView act:^{ [me logStr:POIDiag()]; [me setInfo:@"POI diagnostics - see Log tab"]; }];
    [_boxes addObject:dg]; [_stepBtns addObject:dg]; py += 42;
    _poiH = py;
    [self layoutPlayerRows];
}
- (void)layoutPlayerRows {
    for (UIView *v in [_plView.subviews copy]) [v removeFromSuperview];
    __unsafe_unretained OEPanel *me = self; CGFloat y = 0;
    if (!_plData.count) {
        UILabel *e = [[UILabel alloc] initWithFrame:CGRectMake(4, y, _cw - 4, 30)]; e.text = @"No other players - tap Refresh";
        e.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium]; e.textColor = cTxt(); [_plView addSubview:e]; y += 34;
    } else for (NSUInteger i = 0; i < _plData.count && i < 24; i++) {
        NSDictionary *d = _plData[i];
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(0, y, _cw - 98, 36)];
        l.text = [NSString stringWithFormat:@"  %@  (%.0f m)", d[@"n"], [d[@"d"] floatValue]];
        l.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold]; l.textColor = cTxt(); l.backgroundColor = cBox();
        l.layer.cornerRadius = 10; l.clipsToBounds = YES; l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.7; [_plView addSubview:l];
        [self miniBtn:@"Teleport" frame:CGRectMake(_cw - 92, y, 92, 36) in:_plView act:^{ [me tpToPlayerAt:i]; }];
        y += 42;
    }
    _plView.frame = CGRectMake(0, _plTop, _cw, y);
    _poiView.frame = CGRectMake(0, _plTop + y + 8, _cw, _poiH);
    UIScrollView *sv = _scrolls[2]; _cy[2] = _plTop + y + 8 + _poiH; sv.contentSize = CGSizeMake(_cw, _cy[2] + 8);
}
- (void)refreshPlayers {
    NSMutableArray *a = [NSMutableArray array];
    void *mine = (gVer == 656 && IL2Ready()) ? MyPlayer() : NULL;
    if (mine) {
        void *live[TK_MAX]; int n = LivePlayers(live, TK_MAX); V3 mp = GetPos(GetTransform(mine));
        for (int i = 0; i < n; i++) {
            V3 p = GetPos(GetTransform(live[i])); float dx = p.x - mp.x, dy = p.y - mp.y, dz = p.z - mp.z; void *k = NULL; SafeRead(live[i], &k, 8);
            [a addObject:@{ @"n": PlayerLabel(live[i]), @"p": [NSValue valueWithPointer:live[i]], @"k": [NSValue valueWithPointer:k], @"d": @(sqrtf(dx*dx + dy*dy + dz*dz)) }];
        }
        [a sortUsingComparator:^NSComparisonResult(NSDictionary *x, NSDictionary *y) { return [x[@"d"] compare:y[@"d"]]; }];
    }
    _plData = a; [self layoutPlayerRows];
    [self setInfo:mine ? [NSString stringWithFormat:@"%lu other player(s)", (unsigned long)a.count] : @"No player yet - join a match"];
}
- (void)tpToPlayerAt:(NSUInteger)i {
    if (i >= _plData.count) return;
    NSDictionary *d = _plData[i];
    [self setInfo:TeleportToPlayer([d[@"p"] pointerValue], [d[@"k"] pointerValue])];
}
- (void)tpPOI:(int)i { [self setInfo:POITeleport(i)]; }

// ---------- v21.1: section headers, saved settings, page reveal ----------
- (void)header:(NSString *)t pg:(int)pg {
    UIScrollView *sv = _scrolls[pg]; CGFloat y = _cy[pg] + (_cy[pg] > 12 ? 8 : 0);
    NSAttributedString *as = [[NSAttributedString alloc] initWithString:t attributes:@{ NSKernAttributeName: @1.5, NSFontAttributeName: [UIFont systemFontOfSize:10.5 weight:UIFontWeightHeavy] }];
    CGFloat tw = ceil([as size].width);
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(6, y, tw + 6, 18)]; l.attributedText = as;
    UIView *ln = [[UIView alloc] initWithFrame:CGRectMake(6 + tw + 12, y + 9, MAX(0, _cw - (6 + tw + 12)), 1)];
    [sv addSubview:l]; [sv addSubview:ln]; [_heads addObject:l]; [_lines addObject:ln];
    _cy[pg] = y + 26; sv.contentSize = CGSizeMake(_cw, _cy[pg] + 8);
}
- (void)sweepToggles {
    for (OEBtn *b in _checks) if (b.pkey && (b.kind == 0 || b.kind == 2)) _pt[b.pkey] = @(b.selected);
    [self queueSave];
}
- (void)queueSave {
    if (_saveQueued) return; _saveQueued = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self flushSave]; });
}
- (void)flushSave {
    _saveQueued = NO; NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    [d setObject:[_pt copy] forKey:@"oe_toggles"]; [d setObject:[_ps copy] forKey:@"oe_sliders"]; [d synchronize];
}
- (void)rememberPage { [NSUserDefaults.standardUserDefaults setInteger:_page forKey:@"oe_page"]; }
// Called once, a moment after the mod starts: puts every saved toggle / slider back into the game exactly as you left it.
- (void)restoreSaved {
    NSArray *pb = [_pending copy]; [_pending removeAllObjects]; int n = 0;
    for (OEBtn *b in pb) if (b.onSet) { b.onSet(b.selected); [self addLog:OEClean(b.pkey) on:b.selected]; n++; }
    NSArray *ps = [_pendingS copy]; [_pendingS removeAllObjects];
    for (OESldRow *r in ps) if (r.act) { r.act(r.cur); n++; }
    [self startModRetry];
    if (n) [self setInfo:[NSString stringWithFormat:@"Restored %d saved setting%@", n, n == 1 ? @"" : @"s"]];
}
// Speed / jump / jetpack-speed need a live player to read the game's original values, so a saved value is retried every 2 s until it sticks.
- (void)startModRetry {
    __unsafe_unretained OEPanel *me = self; __block int tries = 0;
    [NSTimer scheduledTimerWithTimeInterval:2.0 repeats:YES block:^(NSTimer *t) {
        BOOL left = NO;
        for (int m = 0; m < 3 && m < (int)me->_mRows.count; m++) {
            OESldRow *r = me->_mRows[m]; FMod *f = &gMod[m];
            if (fabsf(r.cur - 1.f) < 0.0005f || f->on) continue;
            float cur[3] = {0, 0, 0};
            if (FRead(f, cur)) { memcpy(f->orig, cur, sizeof cur); f->on = YES; f->val = r.cur; FApply(f, r.cur); }
            else left = YES;
        }
        if (!left || ++tries > 90) [t invalidate];
    }];
}
// Rows glide up and fade in one after another whenever a page is shown (first screenful only, so it stays smooth).
- (void)revealRows:(int)pg {
    if (!self.superview || pg < 0 || pg >= (int)_scrolls.count) return;
    UIScrollView *sv = _scrolls[pg]; CGFloat top = sv.contentOffset.y, bot = top + sv.bounds.size.height; int n = 0;
    for (UIView *v in sv.subviews) {
        if (v.hidden || v.frame.size.width < 40 || v.frame.size.height < 8) continue;
        if (CGRectGetMaxY(v.frame) < top || v.frame.origin.y > bot) continue;
        if (n > 9) break;
        v.alpha = 0; v.transform = CGAffineTransformMakeTranslation(0, 12);
        [UIView animateWithDuration:0.5 delay:0.03 * n usingSpringWithDamping:0.82 initialSpringVelocity:0
            options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
            animations:^{ v.alpha = 1; v.transform = CGAffineTransformIdentity; } completion:nil];
        n++;
    }
}
- (void)tintAccents {
    UIColor *ac = cAccent();
    for (UILabel *l in _heads) l.textColor = ac;
    _dot.backgroundColor = ac; _dot.layer.shadowColor = ac.CGColor;
    [CATransaction begin]; [CATransaction setDisableActions:YES];
    _sheen.colors = @[(id)[ac colorWithAlphaComponent:0.22].CGColor, (id)[ac colorWithAlphaComponent:0].CGColor];
    _glow.colors = @[(id)[ac colorWithAlphaComponent:0].CGColor, (id)ac.CGColor, (id)[ac colorWithAlphaComponent:0].CGColor];
    [CATransaction commit];
}

// ---------- styling / theming (all 14 themes + custom hex) ----------
- (void)styleCheck:(OEBtn *)b {
    if (b.kind >= 2) { [self styleTile:b]; return; }   // v24 tiles
    BOOL on = b.selected; UIColor *hi = ContrastOn(cBg()), *ac = cAccent();
    b.lab.textColor = on ? hi : cTxt();
    b.box.backgroundColor = on ? ac : cThumb();
    if (b.bar) {
        b.bar.backgroundColor = ac; CGFloat want = on ? 1 : 0;
        if (fabs(b.bar.alpha - want) > 0.01) { if (b.window) [UIView animateWithDuration:0.25 animations:^{ b.bar.alpha = want; }]; else b.bar.alpha = want; }
    }
    if (b.kind == 0) {
        b.box.layer.shadowColor = ac.CGColor; b.box.layer.shadowOpacity = on ? 0.55 : 0;
        CGFloat tx = on ? 22 : 2; CGRect fr = b.knob.frame;
        if (fabs(fr.origin.x - tx) > 0.5) {
            fr.origin.x = tx;
            if (b.window) [UIView animateWithDuration:0.42 delay:0 usingSpringWithDamping:0.6 initialSpringVelocity:0.9
                options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{ b.knob.frame = fr; } completion:nil];
            else b.knob.frame = fr;
        }
    } else {
        b.mark.textColor = on ? ContrastOn(ac) : cTxt();
    }
}
- (void)applyTheme {
    self.backgroundColor = cBg(); self.layer.borderColor = [cTxt() colorWithAlphaComponent:0.22].CGColor;
    _title.backgroundColor = cSide(); _tabStrip.backgroundColor = cSide();
    _brand.textColor = ContrastOn(cBg()); _ttl.textColor = cTxt(); _closeBtn.tintColor = cTxt(); [_closeBtn setTitleColor:cTxt() forState:UIControlStateNormal];
    _closeBtn.backgroundColor = [cTxt() colorWithAlphaComponent:0.12];
    for (UIView *v in _boxes) {
        BOOL mini = (v.tag == 77);
        v.backgroundColor = mini ? cThumb() : cBox();
        v.layer.borderWidth = mini ? 0 : 1; v.layer.borderColor = [cTxt() colorWithAlphaComponent:0.10].CGColor;
    }
    for (UIView *v in _lines) v.backgroundColor = [cTxt() colorWithAlphaComponent:0.16];
    for (UILabel *l in _texts) l.textColor = cTxt();
    for (OEBtn *b in _stepBtns) [b setTitleColor:cTxt() forState:UIControlStateNormal];
    for (OEBtn *b in _checks) [self styleCheck:b];
    for (OESldRow *r in _sliders) [r restyle];
    for (UITextField *t in _typed) { t.backgroundColor = cBox(); t.textColor = cTxt(); t.layer.borderColor = [cTxt() colorWithAlphaComponent:0.22].CGColor; t.layer.cornerRadius = 12; }
    if (_plView) [self layoutPlayerRows];
    [self tintAccents]; [self styleTabs]; [self setupAnim]; [self skyRefreshTiles]; [self refreshVoxPreview]; [self wkStyle];
}
- (void)setupAnim {
    BOOL border = ThemeHasBorder(gTheme), anim = ThemeIsAnimated(gTheme);
    if (border) {
        if (!gBd) { gBd = [[OEBorder alloc] initWithFrame:self.bounds]; gBd.width = 3; }
        gBd.radius = 18; gBd.th = gTheme; gBd.frame = self.bounds; [gBd setNeedsLayout];
        if (gBd.superview != self) [self addSubview:gBd];
        [self bringSubviewToFront:gBd]; [gBd updatePhase:gPhase];
    } else [gBd removeFromSuperview];
    if (anim && !gAnim) {
        gAnim = [CADisplayLink displayLinkWithTarget:self selector:@selector(animTick:)];
        gAnim.preferredFramesPerSecond = 30; [gAnim addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    }
    gAnim.paused = !anim || !self.superview;
}
- (void)didMoveToSuperview {
    gAnim.paused = !self.superview || !ThemeIsAnimated(gTheme);
    if (!self.superview) return;
    self.alpha = 0; self.transform = CGAffineTransformConcat(CGAffineTransformMakeScale(0.93, 0.93), CGAffineTransformMakeTranslation(0, 14));   // spring-in when opened
    [UIView animateWithDuration:0.55 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0.6 options:UIViewAnimationOptionAllowUserInteraction
        animations:^{ self.alpha = 1; self.transform = CGAffineTransformIdentity; } completion:nil];
    [self revealRows:_page];
}
- (void)dismiss {
    if (!self.superview) return; [self endEditing:YES];
    [UIView animateWithDuration:0.22 delay:0 options:UIViewAnimationOptionCurveEaseIn | UIViewAnimationOptionAllowUserInteraction
        animations:^{ self.alpha = 0; self.transform = CGAffineTransformConcat(CGAffineTransformMakeScale(0.94, 0.94), CGAffineTransformMakeTranslation(0, 10)); }
        completion:^(BOOL d) { [self removeFromSuperview]; self.alpha = 1; self.transform = CGAffineTransformIdentity; }];
}
- (void)animTick:(CADisplayLink *)dl {
    gPhase = fmod(gPhase + dl.duration * 0.2, 1.0);
    if (gBd.superview) [gBd updatePhase:gPhase];
    UIColor *ac = cAccent();
    for (OESldRow *r in _sliders) [r.trk tint:ac];
    if (_page == 10) [self skyRefreshTiles];
    for (OEBtn *b in _checks) if (b.selected) [self styleCheck:b];
    [self tintAccents]; [self styleTabs];
}
- (void)styleTabs {
    UIColor *ac = cAccent();
    [CATransaction begin]; [CATransaction setDisableActions:YES];
    ((CAGradientLayer *)_ind.layer).colors = @[(id)ac.CGColor, (id)OEMix(ac, UIColor.whiteColor, 0.30).CGColor];
    _ind.layer.shadowColor = ac.CGColor;
    [CATransaction commit];
    for (int i = 0; i < NPAGES; i++) {
        OEBtn *t = _tabs[i]; BOOL on = (i == _page);
        UIColor *c = on ? ContrastOn(ac) : cTxt();
        t.tintColor = c; [t setTitleColor:c forState:UIControlStateNormal];
    }
}
- (void)revealTabX:(CGFloat)x w:(CGFloat)w animated:(BOOL)an {
    CGFloat vis = _tabStrip.bounds.size.width, off = x + w / 2 - vis / 2;
    off = MIN(MAX(off, 0), MAX(0, _tabStrip.contentSize.width - vis));
    [_tabStrip setContentOffset:CGPointMake(off, 0) animated:an];
}
- (void)placeIndicatorForOffset:(CGFloat)x {
    CGFloat f = MIN(MAX(x / _pw, 0), NPAGES - 1), a = floor(f), t = f - a; int s0 = (int)a, s1 = MIN(s0 + 1, NPAGES - 1);
    CGFloat ix = _tx[s0] + (_tx[s1] - _tx[s0]) * t, iw = _tw[s0] + (_tw[s1] - _tw[s0]) * t;
    _ind.frame = CGRectMake(ix, PILL_Y, iw, PILL_H);
    [self revealTabX:ix w:iw animated:NO];
}
- (void)updBar:(int)i {}   // v21: native scroll indicators are used instead of custom scrollbars
- (void)scrollViewDidScroll:(UIScrollView *)sv {
    if (sv == _pager && (_pager.isTracking || _pager.isDecelerating)) [self placeIndicatorForOffset:sv.contentOffset.x];
}
- (void)scrollViewDidEndDecelerating:(UIScrollView *)sv {
    if (sv != _pager) return;
    int slot = MIN(MAX((int)lround(sv.contentOffset.x / _pw), 0), NPAGES - 1), pg = kOrd[slot];
    if (pg == _page) return;
    OETick(); _page = pg; [self styleTabs]; [self endEditing:YES]; [self rememberPage]; [self revealRows:pg];
    [UIView animateWithDuration:0.3 delay:0 usingSpringWithDamping:0.9 initialSpringVelocity:0 options:UIViewAnimationOptionAllowUserInteraction animations:^{ [self placeIndicatorForOffset:self->_pager.contentOffset.x]; } completion:nil];
    if (pg == 7) [self phRefresh];
    if (pg == 2 && _plView) [self refreshPlayers];
}
- (void)showPage:(int)pg {
    [self endEditing:YES]; _page = pg; [self styleTabs];
    int slot = kSlot[pg]; CGPoint off = CGPointMake(slot * _pw, 0); CGRect ir = CGRectMake(_tx[slot], PILL_Y, _tw[slot], PILL_H);
    if (!self.superview) { _pager.contentOffset = off; _ind.frame = ir; [self revealTabX:_tx[slot] w:_tw[slot] animated:NO]; }
    else {
        [UIView animateWithDuration:0.5 delay:0 usingSpringWithDamping:0.86 initialSpringVelocity:0.2
            options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState animations:^{ self->_pager.contentOffset = off; self->_ind.frame = ir; } completion:nil];
        [self revealTabX:_tx[slot] w:_tw[slot] animated:YES];
        [self rememberPage]; [self revealRows:pg];
    }
    if (pg == 7) [self phRefresh];
    if (pg == 2 && _plView) [self refreshPlayers];
}
- (void)setInfo:(NSString *)s {
    _ttl.text = s; _editInfo.text = s;
    _ttl.alpha = 0; [UIView animateWithDuration:0.3 animations:^{ self->_ttl.alpha = 1; }];
}
- (void)closeMenu { [self dismiss]; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGRect sb = self.superview.bounds;
    if (g.state == UIGestureRecognizerStateBegan) {
        OETap();
        [UIView animateWithDuration:0.25 delay:0 usingSpringWithDamping:0.7 initialSpringVelocity:0 options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
            animations:^{ self.transform = CGAffineTransformMakeScale(1.02, 1.02); self.alpha = 0.94; } completion:nil];
    }
    CGPoint p = [g translationInView:self.superview];
    CGPoint c = CGPointMake(self.center.x + p.x, self.center.y + p.y);
    if (!CGRectIsEmpty(sb)) { c.x = MIN(MAX(c.x, 40), sb.size.width - 40); c.y = MIN(MAX(c.y, 30), sb.size.height - 30); }
    self.center = c;
    [g setTranslation:CGPointZero inView:self.superview];
    if (g.state == UIGestureRecognizerStateEnded || g.state == UIGestureRecognizerStateCancelled) {
        [UIView animateWithDuration:0.35 delay:0 usingSpringWithDamping:0.7 initialSpringVelocity:0 options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
            animations:^{ self.transform = CGAffineTransformIdentity; self.alpha = 1; } completion:nil];
        if (!CGRectIsEmpty(sb)) [NSUserDefaults.standardUserDefaults setObject:@[@(c.x / sb.size.width), @(c.y / sb.size.height)] forKey:@"oe_pos"];
    }
}
- (NSString *)builtName:(NSMutableAttributedString *)preview {
    unsigned a = 0, b = 0;
    BOOL grad = HexParse(_startTf.text, &a) && HexParse(_endTf.text, &b);
    return NameBuild(_nameTf.text ?: @"", grad, a, b, _soft, preview);
}
- (void)updatePreview {
    NSMutableAttributedString *p = [NSMutableAttributedString new];
    [self builtName:p]; _preview.attributedText = p;
}
- (void)copyName {
    [self endEditing:YES];
    if (!_nameTf.text.length) { [self setInfo:@"Type a name first"]; return; }
    unsigned c = 0;
    if (!gRainbow && (_startTf.text.length || _endTf.text.length) && !(HexParse(_startTf.text, &c) && HexParse(_endTf.text, &c))) {
        [self setInfo:@"Both colours need a hex code"]; return; }
    NSString *s = [self builtName:[NSMutableAttributedString new]];
    UIPasteboard.generalPasteboard.string = s;
    [self setInfo:[NSString stringWithFormat:@"Copied (%lu characters)", (unsigned long)s.length]];
}

- (void)setMod:(int)m value:(float)v {
    FMod *f = &gMod[m]; NSString *nm = m == 2 ? @"Jetpack speed" : (m ? @"Jump" : @"Speed");
    if (!f->on) {
        float cur[3] = {0, 0, 0};
        if (!FRead(f, cur)) { [self setInfo:@"No player yet - start a mission first"]; return; }
        memcpy(f->orig, cur, sizeof cur); f->on = YES;
    }
    f->val = v; FApply(f, v);
    [self setInfo:[NSString stringWithFormat:@"%@ x%.3g (original %.3g)", nm, v, f->orig[0]]];
}
- (void)resetMod:(int)m {
    FMod *f = &gMod[m]; NSString *nm = m == 2 ? @"Jetpack speed" : (m ? @"Jump" : @"Speed");
    [(OESldRow *)_mRows[m] setV:1.f fire:NO];
    if (!f->on) { [self setInfo:[NSString stringWithFormat:@"%@ is already normal", nm]]; return; }
    FApply(f, 1.f); f->on = NO; f->val = 1.f;
    [self setInfo:[NSString stringWithFormat:@"%@ reset to normal", nm]];
}
- (void)setGod:(BOOL)on {
    gGod = on; if (on) GodTick(); else SetImmortal(NO);
    [self setInfo:on ? (MyPlayer() ? @"God mode ON" : @"God mode ON - starts once a mission is running") : @"God mode OFF"];
}
- (void)setRapid:(BOOL)on {
    gRapid = on; WeaponModsTick();
    [self setInfo:on ? (MyPlayer() ? (gVer == 656 ? @"Rapid fire ON (300 bullets per shot)" : @"Rapid fire ON (300-bullet shots are 6.5.6 only)") : @"Rapid fire ON - starts once a mission is running") : @"Rapid fire OFF (original fire rate and bullets restored)"];
}
- (void)setNoSpread:(BOOL)on {
    gNoSpread = on; if (on) { gSuperSpread = NO; _superB.selected = NO; [self styleCheck:_superB]; }
    WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"No spread ON" : @"No spread ON - starts once a mission is running") : @"No spread OFF (original spread restored)"];
}
- (void)setSuperSpread:(BOOL)on {
    gSuperSpread = on; if (on) { gNoSpread = NO; _noSpreadB.selected = NO; [self styleCheck:_noSpreadB]; }
    WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"Super spread ON" : @"Super spread ON - starts once a mission is running") : @"Super spread OFF (original spread restored)"];
}
- (void)setOneShot:(BOOL)on { gOneShot = on; WeaponModsTick(); [self setInfo:on ? (MyPlayer() ? @"One shot ON (99999999 damage)" : @"One shot ON - starts once a mission is running") : @"One shot OFF (original damage restored)"]; }
- (void)setAntiFreeze:(BOOL)on { gAntiFreeze = on; ImmunTick(); [self setInfo:NewMsg(@"Anti-freeze", on)]; }
- (void)setAntiSnow:(BOOL)on { gAntiSnow = on; ImmunTick(); [self setInfo:NewMsg(@"Anti-snow", on)]; }
- (void)setNoFall:(BOOL)on { gNoFall = on; NoFallTick(); [self setInfo:NewMsg(@"No fall damage", on)]; }
- (void)setAntiBulldoze:(BOOL)on {
    gAntiBulldoze = on; BulldozeTick();
    if (L.carDmg < 0) { [self setInfo:@"Anti-bulldoze: not mapped for 4.4.1 yet"]; return; }
    [self setInfo:NewMsg(@"Anti-bulldoze", on)];
}
- (void)setJet:(BOOL)on {
    gJet = on; if (on) { gJB = NULL; gJFn = 0; JetTick(); }   // re-search from scratch every time it is switched on
    if (!on) { [self setInfo:@"Infinite jetpack OFF"]; return; }
    if (gVer == 441) { [self setInfo:@"Infinite jetpack ON (needs a jetpack equipped)"]; return; }
    [self setInfo:MyPlayer() ? (gJetOK ? @"Infinite jetpack ON (fuel kept full)" : @"Infinite jetpack ON - waiting for your jetpack object (equip/use it once)")
                             : @"Infinite jetpack ON - starts once a mission is running"];
}
- (void)setUnlock:(BOOL)on {
    gUnlock = on; if (on) UnlockTick();
    [self setInfo:on ? @"Unlock all ON (experimental) - reopen the shop/arsenal to check" : @"Unlock all OFF"];
}
- (void)tpEnemy {
    void *me = MyPlayer(); if (!me) { [self setInfo:@"No player found (start a mission first)"]; return; }
    void *mt = GetTransform(me); if (!mt) return; V3 mp = GetPos(mt);
    void *arr; long long len = Overlap(mp, &arr); float best = 1e30f; V3 bp = {0}; NSString *bn = nil;
    for (long long i = 0; i < len; i++) {
        void *col = ArrAt(arr, i); if (!col) continue;
        NSString *nm = NameOf(GOOf(col)).lowercaseString;
        if (![nm hasPrefix:@"enemy"] && ![nm hasPrefix:@"collidepoint"]) continue;
        V3 p = GetPos(GetTransform(col)); float dx = p.x - mp.x, dy = p.y - mp.y, dz = p.z - mp.z, dd = dx*dx + dy*dy + dz*dz;
        if (dd < 4.f) continue;
        if (dd < best) { best = dd; bp = p; bn = nm; }
    }
    if (!bn) { [self setInfo:@"No enemy found nearby"]; return; }
    Push(mt); bp.y += 1.5f; SetPos(mt, bp); [self setInfo:[NSString stringWithFormat:@"Teleported to %@", bn]];
}
- (void)tpSel {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    void *me = MyPlayer(); void *mt = me ? GetTransform(me) : NULL; if (!mt) { [self setInfo:@"No player found"]; return; }
    V3 p = GetPos(_sel); p.y += 2.f; Push(mt); SetPos(mt, p); [self setInfo:@"Teleported to the selected object"];
}
- (void)syncTyped:(int)g { [self refreshVoxPreview]; if (g >= (int)_hTf.count) return; for (int i = 0; i < 3; i++) ((UITextField *)_hTf[g][i]).text = [NSString stringWithFormat:@"%.3g", gSz[g][i]]; }
- (void)applyGroup:(int)g {
    int c[2]; ApplyBoxes(c); [self syncTyped:g];
    [self setInfo:[NSString stringWithFormat:@"%@ hitbox %.3g x %.3g x %.3g applied to %d box(es)", g ? @"Body" : @"Head", gSz[g][0], gSz[g][1], gSz[g][2], c[g]]];
}
- (void)commitTyped:(int)g {
    for (int i = 0; i < 3; i++) {
        float v = [((UITextField *)_hTf[g][i]).text floatValue];
        if (v > 0) gSz[g][i] = MIN(MAX(v, 0.01f), 200.f);
        [(OESldRow *)_hRows[g][i] setV:gSz[g][i] fire:NO];
    }
    [self endEditing:YES]; [self applyGroup:g];
}
- (void)resetGroup:(int)g {
    for (int i = 0; i < 3; i++) { gSz[g][i] = gDef[g][i]; [(OESldRow *)_hRows[g][i] setV:gDef[g][i] fire:NO]; }
    [self endEditing:YES]; [self applyGroup:g];
}
- (BOOL)textFieldShouldReturn:(UITextField *)tf {
    if (tf.tag == 200 || tf.tag == 301 || tf.tag == 302) [tf resignFirstResponder];
    else if (tf.tag == 300) [self applyHex];
    else if (tf.tag == 310) [self applyCrossHex];
    else if (tf.tag >= 100) [self commitTyped:(int)tf.tag - 100];
    else [tf resignFirstResponder];
    return YES;
}
- (void)selectTransform:(void *)t {
    _sel = t; V3 p = GetPos(t), s = GetScale(t); char ct[16]; ClassName(gCollider, ct);
    [self setInfo:[NSString stringWithFormat:@"%@ [%s]  |  pos %.2f %.2f %.2f\nscale %.2f %.2f %.2f   step %.2f", NameOf(GOOf(t)), ct, p.x, p.y, p.z, s.x, s.y, s.z, _step]];
}
- (void)setStep:(float)s { _step = s; [self setInfo:[NSString stringWithFormat:@"Move step %.3g", s]]; }
- (void)startPick {
    [self setInfo:@"Tap the object (invisible barriers work too)"];
    OEPickLayer *l = [[OEPickLayer alloc] initWithFrame:self.superview.bounds];
    l.backgroundColor = [UIColor colorWithWhite:0 alpha:0.01];
    [self.superview insertSubview:l belowSubview:self];
}
- (void)move:(int)i d:(float)d {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    Push(_sel); V3 p = GetPos(_sel); float v = d * _step;
    if (i == 0) p.x += v; else if (i == 1) p.y += v; else p.z += v;
    SetPos(_sel, p); [self selectTransform:_sel];
}
- (void)scale:(float)k {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    Push(_sel); V3 s = GetScale(_sel); s.x *= k; s.y *= k; s.z *= k; SetScale(_sel, s); [self selectTransform:_sel];
}
- (void)rot:(int)i d:(float)d {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    Push(_sel); SetRot(_sel, QMul(QAxis(i, d * 15.f), GetRot(_sel)));
}
- (void)undo {
    if (!gUndo.count) return; Snap s; [gUndo.lastObject getBytes:&s length:sizeof s]; [gUndo removeLastObject];
    SetPos(s.t, s.p); SetScale(s.t, s.s); SetRot(s.t, s.r); [self selectTransform:s.t];
}
- (void)dup {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    ICALL(f, "UnityEngine.Object::INTERNAL_CALL_Internal_InstantiateSingle"); if (!f) return;
    V3 p = GetPos(_sel); p.x += _step; Q4 q = GetRot(_sel);
    ((void *(*)(void *, V3 *, Q4 *))f)(GOOf(_sel), &p, &q);
    [self setInfo:@"Duplicate placed +X from the original. Select it to edit it."];
}
- (void)del {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    ICALL(f, "UnityEngine.Object::Destroy"); if (!f) return;
    NSString *nm = NameOf(GOOf(_sel));
    ((void (*)(void *, float))f)(GOOf(_sel), 0.f); _sel = NULL; gCollider = NULL;
    [self setInfo:[NSString stringWithFormat:@"Deleted '%@' (comes back when the map reloads)", nm]];
}
- (void)hide {
    if (!_sel) { [self setInfo:@"Select an object first"]; return; }
    ICALL(f, "UnityEngine.GameObject::SetActive"); if (!f) return;
    if (!gHidden) gHidden = [NSMutableArray array];
    void *go = GOOf(_sel); [gHidden addObject:[NSValue valueWithPointer:go]];
    ((void (*)(void *, BOOL))f)(go, NO); _sel = NULL; [self setInfo:@"Hidden (use Unhide to bring it back)"];
}
- (void)unhide {
    if (!gHidden.count) return; ICALL(f, "UnityEngine.GameObject::SetActive"); if (!f) return;
    void *go = [gHidden.lastObject pointerValue]; [gHidden removeLastObject];
    ((void (*)(void *, BOOL))f)(go, YES);
}
// v18.3: Free camera X/Y/Z buttons add to a persistent offset (gCamOff) that CamTick keeps applied to the real camera.
// The "Step x2" / "Step /2" buttons on the Edit tab change how far each press moves it.
- (void)cam:(int)i d:(float)d {
    gCamOff[i] += d * _step;
    [self setInfo:[NSString stringWithFormat:@"Camera offset  X %.2f  Y %.2f  Z %.2f", gCamOff[0], gCamOff[1], gCamOff[2]]];
}
- (void)setHud:(BOOL)on {
    if (!on) { [_dl invalidate]; _dl = nil; [_hud removeFromSuperview]; _hud = nil; return; }
    _hud = [[UILabel alloc] initWithFrame:CGRectMake(70, 4, 300, 32)];
    _hud.numberOfLines = 2; _hud.font = [UIFont boldSystemFontOfSize:11]; _hud.textColor = UIColor.greenColor;
    _hud.userInteractionEnabled = NO; [self.superview addSubview:_hud];
    _frames = 0; _last = CACurrentMediaTime();
    _dl = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick)]; [_dl addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}
- (void)tick {
    _frames++; CFTimeInterval now = CACurrentMediaTime();
    if (now - _last < 0.5) return;
    void *t = GetTransform(MainCam()); V3 p = t ? GetPos(t) : (V3){0};
    _hud.text = [NSString stringWithFormat:@"FPS %.0f\ncam %.1f %.1f %.1f", _frames / (now - _last), p.x, p.y, p.z];
    _frames = 0; _last = now;
}
- (NSString *)key:(int)i { return [NSString stringWithFormat:@"oe_slot_%d", i]; }
- (void)saveSlot:(int)i {
    if (!_sel) { [self setInfo:@"Select an object first (Edit tab)"]; return; }
    V3 p = GetPos(_sel), s = GetScale(_sel); Q4 r = GetRot(_sel);
    [NSUserDefaults.standardUserDefaults setObject:@[@(p.x), @(p.y), @(p.z), @(s.x), @(s.y), @(s.z), @(r.x), @(r.y), @(r.z), @(r.w)] forKey:[self key:i]];
    [self setInfo:[NSString stringWithFormat:@"Saved slot %d", i + 1]];
}
- (void)loadSlot:(int)i {
    NSArray *a = [NSUserDefaults.standardUserDefaults objectForKey:[self key:i]];
    if (!_sel || a.count != 10) { [self setInfo:@"Select an object (Edit tab) and pick a saved slot"]; return; }
    Push(_sel);
    V3 p = { [a[0] floatValue], [a[1] floatValue], [a[2] floatValue] }, s = { [a[3] floatValue], [a[4] floatValue], [a[5] floatValue] };
    Q4 r = { [a[6] floatValue], [a[7] floatValue], [a[8] floatValue], [a[9] floatValue] };
    SetPos(_sel, p); SetScale(_sel, s); SetRot(_sel, r);
    [self setInfo:[NSString stringWithFormat:@"Loaded slot %d", i + 1]];
}
- (void)loadCol {
    char n[16]; ClassName(gCollider, n);
    if (!gCollider) { [self setInfo:@"Select an object first (Edit tab)"]; return; }
    if (!IsBox(gCollider)) { [self setInfo:[NSString stringWithFormat:@"Collider type '%s' - need a BoxCollider", n]]; return; }
    V3 sz = BoxGet(gCollider, "UnityEngine.BoxCollider::INTERNAL_get_size"), c = BoxGet(gCollider, "UnityEngine.BoxCollider::INTERNAL_get_center");
    float v[6] = { sz.x, sz.y, sz.z, c.x, c.y, c.z };
    for (int i = 0; i < 6; i++) [(OESldRow *)_colRows[i] setV:v[i] fire:NO];
    [self setInfo:@"BoxCollider loaded: use the Box sliders below"];
}
- (void)colChanged {
    if (!gCollider || !IsBox(gCollider)) { [self setInfo:@"Pick a BoxCollider first, then 'Load picked box collider values'"]; return; }
    float v[6]; for (int i = 0; i < 6; i++) v[i] = ((OESldRow *)_colRows[i]).cur;
    V3 sz = { v[0], v[1], v[2] }, c = { v[3], v[4], v[5] };
    BoxSet(gCollider, "UnityEngine.BoxCollider::INTERNAL_set_size", sz);
    BoxSet(gCollider, "UnityEngine.BoxCollider::INTERNAL_set_center", c);
}
@end

// ===== v22.11 VEHICLE GRID MENU =====
@interface OEVehGrid : UIView <UITextFieldDelegate>
+ (instancetype)shared;
- (void)toggle;
@end
@implementation OEVehGrid {
    UIScrollView *_sv; UITextField *_search; UILabel *_status, *_title; NSMutableArray *_tiles, *_queue; BOOL _getIn, _pumping; int _tab;
    OEBtn *_tabB[3]; OEBtn *_inBtn; UIView *_head; OEBtn *_closeB;
}
+ (instancetype)shared {
    static OEVehGrid *m; static dispatch_once_t o;
    dispatch_once(&o, ^{
        CGRect b = gWin.bounds; CGFloat W = MAX(b.size.width, b.size.height), H = MIN(b.size.width, b.size.height);
        CGFloat pw = MIN(W * 0.62, 600), ph = MIN(H * 0.9, 430);
        m = [[OEVehGrid alloc] initWithFrame:CGRectMake((W - pw) / 2, (H - ph) / 2, pw, ph)];
    });
    return m;
}
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    __unsafe_unretained OEVehGrid *me = self; CGFloat W = f.size.width, H = f.size.height;
    self.layer.cornerRadius = 18; self.layer.borderWidth = 1; self.clipsToBounds = YES; self.layer.zPosition = 1100;
    _tiles = [NSMutableArray array]; _queue = [NSMutableArray array];
    if (!gVehIcons) gVehIcons = [NSMutableDictionary dictionary];
    _head = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 38)]; [self addSubview:_head];
    [_head addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    _title = [[UILabel alloc] initWithFrame:CGRectMake(14, 0, W - 70, 38)]; _title.text = @"Vehicle Spawner"; _title.font = [UIFont systemFontOfSize:13 weight:UIFontWeightHeavy]; [_head addSubview:_title];
    _closeB = [OEBtn buttonWithType:UIButtonTypeCustom]; _closeB.frame = CGRectMake(W - 38, 5, 28, 28); _closeB.layer.cornerRadius = 14;
    [_closeB setTitle:@"×" forState:UIControlStateNormal]; _closeB.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
    _closeB.act = ^{ [me toggle]; }; [_closeB addTarget:_closeB action:@selector(fire) forControlEvents:UIControlEventTouchUpInside]; [_head addSubview:_closeB];
    NSArray *tn = @[@"All", @"Public", @"Garage"]; CGFloat tw = 66;
    for (int i = 0; i < 3; i++) {
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(10 + i * (tw + 6), 42, tw, 28); b.layer.cornerRadius = 10;
        [b setTitle:tn[i] forState:UIControlStateNormal]; b.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
        int idx = i; b.act = ^{ me->_tab = idx; [me reload]; }; [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:b]; _tabB[i] = b;
    }
    _inBtn = [OEBtn buttonWithType:UIButtonTypeCustom]; _inBtn.frame = CGRectMake(W - 150, 42, 140, 28); _inBtn.layer.cornerRadius = 10;
    [_inBtn setTitle:@"Get in: OFF" forState:UIControlStateNormal]; _inBtn.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    _inBtn.act = ^{ me->_getIn = !me->_getIn; [me->_inBtn setTitle:me->_getIn ? @"Get in: ON" : @"Get in: OFF" forState:UIControlStateNormal]; [me restyle]; };
    [_inBtn addTarget:_inBtn action:@selector(fire) forControlEvents:UIControlEventTouchUpInside]; [self addSubview:_inBtn];
    _search = [[UITextField alloc] initWithFrame:CGRectMake(10, 76, W - 20, 30)]; _search.placeholder = @"Search"; _search.font = [UIFont systemFontOfSize:13];
    _search.layer.cornerRadius = 10; _search.layer.borderWidth = 1; _search.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)]; _search.leftViewMode = UITextFieldViewModeAlways;
    _search.autocorrectionType = UITextAutocorrectionTypeNo; _search.autocapitalizationType = UITextAutocapitalizationTypeNone; _search.returnKeyType = UIReturnKeyDone; _search.delegate = self;
    [_search addTarget:self action:@selector(reload) forControlEvents:UIControlEventEditingChanged]; [self addSubview:_search];
    _sv = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 112, W, H - 112 - 44)]; _sv.alwaysBounceVertical = YES; [self addSubview:_sv];
    _status = [[UILabel alloc] initWithFrame:CGRectMake(12, H - 42, W - 24, 38)]; _status.numberOfLines = 2; _status.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium]; [self addSubview:_status];
    [self restyle]; return self;
}
- (BOOL)textFieldShouldReturn:(UITextField *)t { [t resignFirstResponder]; return YES; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.superview]; self.center = CGPointMake(self.center.x + p.x, self.center.y + p.y); [g setTranslation:CGPointZero inView:self.superview];
}
- (void)restyle {
    self.backgroundColor = cBg(); self.layer.borderColor = [cTxt() colorWithAlphaComponent:0.25].CGColor; _head.backgroundColor = cSide();
    _title.textColor = ContrastOn(cBg()); _closeB.backgroundColor = [cTxt() colorWithAlphaComponent:0.15]; [_closeB setTitleColor:cTxt() forState:UIControlStateNormal];
    for (int i = 0; i < 3; i++) { BOOL on = i == _tab; _tabB[i].backgroundColor = on ? cAccent() : cBox(); [_tabB[i] setTitleColor:on ? ContrastOn(cAccent()) : cTxt() forState:UIControlStateNormal]; }
    _inBtn.backgroundColor = _getIn ? cAccent() : cBox(); [_inBtn setTitleColor:_getIn ? ContrastOn(cAccent()) : cTxt() forState:UIControlStateNormal];
    _search.backgroundColor = cBox(); _search.textColor = ContrastOn(cBg()); _search.layer.borderColor = [cTxt() colorWithAlphaComponent:0.22].CGColor;
    _status.textColor = cTxt();
}
- (void)reload {
    [self restyle];
    for (NSDictionary *t in _tiles) [t[@"b"] removeFromSuperview];
    [_tiles removeAllObjects]; [_queue removeAllObjects];
    DevVehBuild();
    if (!gVehList.count) { _status.text = @"Vehicle list is empty - join a match first"; return; }
    NSString *q = _search.text.lowercaseString; int cols = 5; CGFloat gap = 6, tw = (_sv.bounds.size.width - gap * (cols + 1)) / cols, th = tw + 18, y = gap; int n = 0;
    __unsafe_unretained OEVehGrid *me = self;
    for (NSArray *e in gVehList) {
        NSString *path = e[0];
        if (_tab == 1 && ![path hasPrefix:@"cars/"]) continue;
        if (_tab == 2 && ![path hasPrefix:@"privatecars/"]) continue;
        if (q.length && ![path.lowercaseString containsString:q]) continue;
        int col = n % cols, row = n / cols; n++;
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(gap + col * (tw + gap), gap + row * (th + gap), tw, th);
        b.layer.cornerRadius = 10; b.backgroundColor = cBox(); b.layer.borderWidth = 1; b.layer.borderColor = [cTxt() colorWithAlphaComponent:0.12].CGColor;
        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(4, 4, tw - 8, tw - 8)]; iv.contentMode = UIViewContentModeScaleAspectFit; iv.userInteractionEnabled = NO; [b addSubview:iv];
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(2, tw - 2, tw - 4, 16)]; l.text = path.lastPathComponent; l.font = [UIFont systemFontOfSize:8.5 weight:UIFontWeightSemibold];
        l.textAlignment = NSTextAlignmentCenter; l.textColor = cTxt(); l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.6; l.userInteractionEnabled = NO; [b addSubview:l];
        if (e[2] == NSNull.null) b.alpha = 0.35;
        b.act = ^{ me->_status.text = DevVehSpawnEntry(e, me->_getIn); };
        [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [_sv addSubview:b];
        id cached = gVehIcons[path.lastPathComponent];
        if ([cached isKindOfClass:UIImage.class]) iv.image = cached;
        else if (!cached) [_queue addObject:@{ @"iv": iv, @"name": path.lastPathComponent, @"path": path }];
        [_tiles addObject:@{ @"b": b }]; y = gap + (row + 1) * (th + gap);
    }
    _sv.contentSize = CGSizeMake(_sv.bounds.size.width, y + 6);
    int missing = 0; for (NSArray *e in gVehList) if (e[2] == NSNull.null) missing++;
    _status.text = [NSString stringWithFormat:@"%d shown | %lu of %lu vehicles are loadable%@ | tap a picture to spawn", n, gVehList.count - missing, (unsigned long)gVehList.count, missing ? @" (greyed = download-only)" : @""];
    [self pump];
}
- (void)pump { if (_pumping) return; _pumping = YES; [self pumpStep]; }
- (void)pumpStep {
    if (!self.superview || !_queue.count) { _pumping = NO; return; }
    NSDictionary *t = _queue.firstObject; [_queue removeObjectAtIndex:0];
    NSString *name = t[@"name"]; __unsafe_unretained OEVehGrid *me = self;
    DevVehIconAsync(t[@"path"], ^(UIImage *im) {
        gVehIcons[name] = im ?: (id)NSNull.null;
        if (im) ((UIImageView *)t[@"iv"]).image = im;
        [me pumpStep];
    });
}
- (void)toggle {
    if (self.superview) { [self endEditing:YES]; [self removeFromSuperview]; return; }
    [gWin addSubview:self]; [self reload];
}
@end

// ===== v22.16 NPC SKIN GRID MENU =====
@interface OENpcGrid : UIView <UITextFieldDelegate>
+ (instancetype)shared;
- (void)toggle;
@end
@implementation OENpcGrid {
    UIScrollView *_sv; UITextField *_search; UILabel *_status, *_title; NSMutableArray *_tiles, *_queue; BOOL _pumping;
    UIView *_head; OEBtn *_closeB;
}
+ (instancetype)shared {
    static OENpcGrid *m; static dispatch_once_t o;
    dispatch_once(&o, ^{
        CGRect b = gWin.bounds; CGFloat W = MAX(b.size.width, b.size.height), H = MIN(b.size.width, b.size.height);
        CGFloat pw = MIN(W * 0.62, 600), ph = MIN(H * 0.9, 430);
        m = [[OENpcGrid alloc] initWithFrame:CGRectMake((W - pw) / 2, (H - ph) / 2, pw, ph)];
    });
    return m;
}
- (instancetype)initWithFrame:(CGRect)f {
    if (!(self = [super initWithFrame:f])) return nil;
    __unsafe_unretained OENpcGrid *me = self; CGFloat W = f.size.width, H = f.size.height;
    self.layer.cornerRadius = 18; self.layer.borderWidth = 1; self.clipsToBounds = YES; self.layer.zPosition = 1100;
    _tiles = [NSMutableArray array]; _queue = [NSMutableArray array];
    if (!gNpcIcons) gNpcIcons = [NSMutableDictionary dictionary];
    _head = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 38)]; [self addSubview:_head];
    [_head addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(drag:)]];
    _title = [[UILabel alloc] initWithFrame:CGRectMake(14, 0, W - 70, 38)]; _title.text = @"NPC Spawner"; _title.font = [UIFont systemFontOfSize:13 weight:UIFontWeightHeavy]; [_head addSubview:_title];
    _closeB = [OEBtn buttonWithType:UIButtonTypeCustom]; _closeB.frame = CGRectMake(W - 38, 5, 28, 28); _closeB.layer.cornerRadius = 14;
    [_closeB setTitle:@"×" forState:UIControlStateNormal]; _closeB.titleLabel.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
    _closeB.act = ^{ [me toggle]; }; [_closeB addTarget:_closeB action:@selector(fire) forControlEvents:UIControlEventTouchUpInside]; [_head addSubview:_closeB];
    _search = [[UITextField alloc] initWithFrame:CGRectMake(10, 44, W - 20, 30)]; _search.placeholder = @"Search"; _search.font = [UIFont systemFontOfSize:13];
    _search.layer.cornerRadius = 10; _search.layer.borderWidth = 1; _search.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 10)]; _search.leftViewMode = UITextFieldViewModeAlways;
    _search.autocorrectionType = UITextAutocorrectionTypeNo; _search.autocapitalizationType = UITextAutocapitalizationTypeNone; _search.returnKeyType = UIReturnKeyDone; _search.delegate = self;
    [_search addTarget:self action:@selector(reload) forControlEvents:UIControlEventEditingChanged]; [self addSubview:_search];
    _sv = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 80, W, H - 80 - 44)]; _sv.alwaysBounceVertical = YES; [self addSubview:_sv];
    _status = [[UILabel alloc] initWithFrame:CGRectMake(12, H - 42, W - 24, 38)]; _status.numberOfLines = 2; _status.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium]; [self addSubview:_status];
    [self restyle]; return self;
}
- (BOOL)textFieldShouldReturn:(UITextField *)t { [t resignFirstResponder]; return YES; }
- (void)drag:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.superview]; self.center = CGPointMake(self.center.x + p.x, self.center.y + p.y); [g setTranslation:CGPointZero inView:self.superview];
}
- (void)restyle {
    self.backgroundColor = cBg(); self.layer.borderColor = [cTxt() colorWithAlphaComponent:0.25].CGColor; _head.backgroundColor = cSide();
    _title.textColor = ContrastOn(cBg()); _closeB.backgroundColor = [cTxt() colorWithAlphaComponent:0.15]; [_closeB setTitleColor:cTxt() forState:UIControlStateNormal];
    _search.backgroundColor = cBox(); _search.textColor = ContrastOn(cBg()); _search.layer.borderColor = [cTxt() colorWithAlphaComponent:0.22].CGColor;
    _status.textColor = cTxt();
}
- (void)reload {
    [self restyle];
    for (NSDictionary *t in _tiles) [t[@"b"] removeFromSuperview];
    [_tiles removeAllObjects]; [_queue removeAllObjects];
    DevNpcBuild();
    if (!gNpcList.count) { _status.text = @"NPC list is empty - join a match first"; return; }
    NSString *q = _search.text.lowercaseString; int cols = 5; CGFloat gap = 6, tw = (_sv.bounds.size.width - gap * (cols + 1)) / cols, th = tw + 18, y = gap; int n = 0;
    __unsafe_unretained OENpcGrid *me = self;
    for (NSArray *e in gNpcList) {
        NSString *path = e[0]; if (![e[2] boolValue]) continue;   // not loadable in this build
        if (q.length && ![path.lowercaseString containsString:q]) continue;
        int col = n % cols, row = n / cols; n++;
        OEBtn *b = [OEBtn buttonWithType:UIButtonTypeCustom]; b.frame = CGRectMake(gap + col * (tw + gap), gap + row * (th + gap), tw, th);
        b.layer.cornerRadius = 10; b.backgroundColor = cBox(); b.layer.borderWidth = 1; b.layer.borderColor = [cTxt() colorWithAlphaComponent:0.12].CGColor;
        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(4, 4, tw - 8, tw - 8)]; iv.contentMode = UIViewContentModeScaleAspectFit; iv.userInteractionEnabled = NO; [b addSubview:iv];
        UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(2, tw - 2, tw - 4, 16)]; l.text = path.lastPathComponent; l.font = [UIFont systemFontOfSize:8.5 weight:UIFontWeightSemibold];
        l.textAlignment = NSTextAlignmentCenter; l.textColor = cTxt(); l.adjustsFontSizeToFitWidth = YES; l.minimumScaleFactor = 0.6; l.userInteractionEnabled = NO; [b addSubview:l];
        if (![e[1] boolValue]) b.alpha = 0.75;   // dimmed = no PhotonView, local-only
        b.act = ^{ me->_status.text = DevNpcSpawnEntry(e, gDevCount); };
        [b addTarget:b action:@selector(fire) forControlEvents:UIControlEventTouchUpInside];
        [_sv addSubview:b];
        id cached = gNpcIcons[path.lastPathComponent];
        if ([cached isKindOfClass:UIImage.class]) iv.image = cached;
        else if (!cached) [_queue addObject:@{ @"iv": iv, @"name": path.lastPathComponent, @"path": path }];
        [_tiles addObject:@{ @"b": b }]; y = gap + (row + 1) * (th + gap);
    }
    _sv.contentSize = CGSizeMake(_sv.bounds.size.width, y + 6);
    _status.text = [NSString stringWithFormat:@"%d shown | full brightness = visible to others, dimmed = local only | tap to spawn", n];
    [self pump];
}
- (void)pump { if (_pumping) return; _pumping = YES; [self pumpStep]; }
- (void)pumpStep {
    if (!self.superview || !_queue.count) { _pumping = NO; return; }
    NSDictionary *t = _queue.firstObject; [_queue removeObjectAtIndex:0];
    NSString *name = t[@"name"]; __unsafe_unretained OENpcGrid *me = self;
    DevNpcIconAsync(t[@"path"], ^(UIImage *im) {
        gNpcIcons[name] = im ?: (id)NSNull.null;
        if (im) ((UIImageView *)t[@"iv"]).image = im;
        [me pumpStep];
    });
}
- (void)toggle {
    if (self.superview) { [self endEditing:YES]; [self removeFromSuperview]; return; }
    [gWin addSubview:self]; [self reload];
}
@end
static void OENpcMenuToggle(void) { [[OENpcGrid shared] toggle]; }
static UIView *OENpcGridIfShown(void) { OENpcGrid *g = [OENpcGrid shared]; return g.superview ? g : nil; }
static UIView *OEVehGridIfShown(void) { OEVehGrid *g = [OEVehGrid shared]; return g.superview ? g : nil; }
static void OEVehMenuToggle(void) { [[OEVehGrid shared] toggle]; }

@interface OEOpener : NSObject <UIGestureRecognizerDelegate> @property (nonatomic, weak) UIWindow *w; @end
@implementation OEOpener
- (void)tap {
    OEPanel *p = [OEPanel shared];
    if (p.superview) [p dismiss]; else [self.w addSubview:p];
}
- (void)frame { SkFrameTick(); CrosshairRecenter(); AxFrame(); }   // v23.5: Sky tab writes fog / ambient every display frame
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)o { return YES; }
@end
static OEOpener *gOpener;

// ===================== CROC LOGIN SYSTEM =====================
#define API @"https://croc-mod2.bcwcroc.workers.dev"   // your Worker URL, no slash at the end
#define HB_FAILS_MAX 3
#define HB_INTERVAL 2   // seconds between ban checks (lower = faster crash after a ban)
static NSString *gUser, *gToken; static int gHbFails;

static void CrashNow(void) {
    static BOOL going; if (going) return; going = YES;
    // watchdog on a background queue: kills the game even if the main thread is busy mid-match
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ abort(); });
    dispatch_async(dispatch_get_main_queue(), ^{
        UIWindow *w = gWin ?: UIApplication.sharedApplication.windows.firstObject;
        UIView *v = [[UIView alloc] initWithFrame:w.bounds]; v.backgroundColor = UIColor.blackColor;
        UILabel *l = [[UILabel alloc] initWithFrame:v.bounds]; l.text = @"Error 404"; l.textColor = UIColor.whiteColor;
        l.textAlignment = NSTextAlignmentCenter; l.font = [UIFont boldSystemFontOfSize:36];
        [v addSubview:l]; [w addSubview:v];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ abort(); });
    });
}
static NSString *DevID(void) { return UIDevice.currentDevice.identifierForVendor.UUIDString ?: @"x"; }
static void Api(NSString *path, NSDictionary *body, void (^cb)(int, NSDictionary *)) {
    NSURL *url = [NSURL URLWithString:[API stringByAppendingString:path]];
    if (!url) { cb(-1, @{@"_err": @"bad API url"}); return; }
    NSMutableURLRequest *r = [NSMutableURLRequest requestWithURL:url];
    r.HTTPMethod = @"POST"; r.cachePolicy = NSURLRequestReloadIgnoringLocalAndRemoteCacheData; r.timeoutInterval = 15; [r setValue:@"application/json" forHTTPHeaderField:@"content-type"];
    r.HTTPBody = [NSJSONSerialization dataWithJSONObject:body options:0 error:nil];
    [[NSURLSession.sharedSession dataTaskWithRequest:r completionHandler:^(NSData *d, NSURLResponse *resp, NSError *e) {
        int code = e ? -1 : (int)((NSHTTPURLResponse *)resp).statusCode;
        id j = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
        if (![j isKindOfClass:NSDictionary.class]) j = @{};
        if (e) j = @{@"_err": e.localizedDescription ?: @"network"};
        dispatch_async(dispatch_get_main_queue(), ^{ cb(code, j); });
    }] resume];
}
static BOOL HbKicked(int c, NSDictionary *j) {
    if (c != 200) return YES;
    if ([j[@"banned"] boolValue]) return YES;
    id ok = j[@"ok"]; if (ok && ![ok boolValue]) return YES;
    return NO;
}
static void HbOnce(void) {
    Api(@"/hb", @{@"user": gUser ?: @"", @"token": gToken ?: @"", @"device": DevID()}, ^(int c, NSDictionary *j) {
        if (c == -1) { if (++gHbFails >= HB_FAILS_MAX) CrashNow(); return; }
        if (HbKicked(c, j)) { CrashNow(); return; }
        gHbFails = 0;
    });
}
static void StartHeartbeat(void) {
    [NSTimer scheduledTimerWithTimeInterval:HB_INTERVAL repeats:YES block:^(NSTimer *t) { HbOnce(); }];
    [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidBecomeActiveNotification object:nil
        queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *n) { HbOnce(); }];
}
static void StartMod(void) {
    gOpener = [OEOpener new]; gOpener.w = gWin;
    UITapGestureRecognizer *g = [[UITapGestureRecognizer alloc] initWithTarget:gOpener action:@selector(tap)];
    g.numberOfTouchesRequired = 4; g.cancelsTouchesInView = NO; g.delaysTouchesEnded = NO; g.delegate = gOpener;
    [gWin addGestureRecognizer:g];
    [NSTimer scheduledTimerWithTimeInterval:1.5 repeats:YES block:^(NSTimer *t) { if (gAuto) { int c[2]; ApplyBoxes(c); } }];
    [NSTimer scheduledTimerWithTimeInterval:0.1 repeats:YES block:^(NSTimer *t) { Enforce(); }];
    [NSTimer scheduledTimerWithTimeInterval:0.02 repeats:YES block:^(NSTimer *t) { FastTick(); }];
    CADisplayLink *tk = [CADisplayLink displayLinkWithTarget:gOpener selector:@selector(frame)];   // v20.2: per-frame Telekill hold
    [tk addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    // v21.1: build the menu now (not on the first tap) and put every saved toggle / slider back after the game has settled
    OEPanel *savedPanel = [OEPanel shared];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [savedPanel restoreSaved]; });
}

// ---- Small reusable "toast" popup shown after a successful login ----
static void ShowToast(UIWindow *w, NSString *text) {
    if (!w) return;
    UILabel *l = [[UILabel alloc] init];
    l.text = text; l.textColor = UIColor.whiteColor; l.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    l.textAlignment = NSTextAlignmentCenter; l.numberOfLines = 1;
    [l sizeToFit];
    CGFloat pad = 20, w2 = l.bounds.size.width + pad * 2, h2 = 44;
    UIView *card = [[UIView alloc] initWithFrame:CGRectMake((w.bounds.size.width - w2) / 2, 60, w2, h2)];
    card.backgroundColor = [RGB(0x101216) colorWithAlphaComponent:0.96]; card.layer.cornerRadius = h2 / 2;
    card.layer.borderWidth = 1; card.layer.borderColor = RGB(0x2F6BFF).CGColor;
    card.layer.shadowColor = UIColor.blackColor.CGColor; card.layer.shadowOpacity = 0.4; card.layer.shadowRadius = 14; card.layer.shadowOffset = CGSizeMake(0, 6);
    l.frame = CGRectMake(pad, 0, l.bounds.size.width, h2);
    [card addSubview:l]; [w addSubview:card];
    card.alpha = 0; card.transform = CGAffineTransformMakeTranslation(0, -16);
    [UIView animateWithDuration:0.3 delay:0 usingSpringWithDamping:0.8 initialSpringVelocity:0.4 options:0 animations:^{
        card.alpha = 1; card.transform = CGAffineTransformIdentity;
    } completion:^(BOOL done) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [UIView animateWithDuration:0.25 animations:^{ card.alpha = 0; card.transform = CGAffineTransformMakeTranslation(0, -16); }
                              completion:^(BOOL d2) { [card removeFromSuperview]; }];
        });
    }];
}

// ===================== WELCOME / LOGIN SCREEN (OEGate) - frame-based layout ====================
@interface OEGate : UIView <UITextFieldDelegate> @end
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

    _foot = [self label:11 w:UIFontWeightSemibold c:RGB(0x4A505C)]; _foot.text = @"MOD MADE BY CROC  \u2022  v23"; _foot.textAlignment = NSTextAlignmentCenter; [_card addSubview:_foot];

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
                s->_poll = [NSTimer scheduledTimerWithTimeInterval:2 target:s selector:@selector(pollTick) userInfo:nil repeats:YES];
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
        NSString *st = j[@"status"];
        if ([st isEqualToString:@"banned"]) { CrashNow(); return; }   // banned accounts crash on login
        if ([st isEqualToString:@"denied"]) { [g->_poll invalidate]; g->_poll = nil; [g setBusy:NO]; [g fail:@"Your request was denied."]; return; }
        if (c == 202) { if (!s) { [g setBusy:NO]; [g setStatus:1 text:@"Your request is still waiting for approval."]; } return; }
        [g->_poll invalidate]; g->_poll = nil; [g setBusy:NO];
        if (c == 400) [g fail:@"Username: 3-20 letters, numbers or _ only"];
        else [g fail:@"No approved account for this username on this device."];
    });
}
@end

%ctor {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        BOOL found = NO;
        for (uint32_t i = 0; i < _dyld_image_count(); i++) {
            const char *p = _dyld_get_image_name(i);
            if (!p) continue;
            if (strstr(p, ".app/standard")) { gVer = 656; gSlide = _dyld_get_image_vmaddr_slide(i); gHdr = (const struct mach_header_64 *)_dyld_get_image_header(i); found = YES; break; }
            if (strstr(p, ".app/qwe.qwe.sdd")) { gVer = 441; gSlide = _dyld_get_image_vmaddr_slide(i); gHdr = (const struct mach_header_64 *)_dyld_get_image_header(i); found = YES; break; }
        }
        if (!found) return;
        gSub = 0;
        if (gVer == 656 && gHdr) {
            // Tell the two 6.5.6 "standard" builds apart by their __TEXT segment vmsize (unaffected by ASLR):
            // the original build is 0x20d8000; the newer build is 0x24b4000.
            const struct load_command *lc = (const struct load_command *)(gHdr + 1);
            for (uint32_t i = 0; i < gHdr->ncmds; i++) {
                if (lc->cmd == LC_SEGMENT_64) {
                    const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
                    if (!strcmp(sg->segname, "__TEXT")) { if (sg->vmsize > 0x2200000) gSub = 1; break; }
                }
                lc = (const struct load_command *)((const char *)lc + lc->cmdsize);
            }
        }
        InitLayout();
        gTheme = (int)[NSUserDefaults.standardUserDefaults integerForKey:@"oe_theme"]; // 0 (Dark) if never set
        if (gTheme < 0 || gTheme >= NTHEMES) gTheme = 0;
        unsigned int savedHex = (unsigned int)[NSUserDefaults.standardUserDefaults integerForKey:@"oe_customhex"];
        if (savedHex) gCustomHex = savedHex;
        UIWindow *w = nil;
        for (UIWindow *c in UIApplication.sharedApplication.windows) if (c.isKeyWindow) { w = c; break; }
        if (!w) w = UIApplication.sharedApplication.windows.firstObject;
        if (!w) return;
        gWin = w;
        [w addSubview:[[OEGate alloc] initWithFrame:w.bounds]]; // welcome + login screen; mods only start after the server approves
    });
}
