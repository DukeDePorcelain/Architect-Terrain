ARCHITECT TERRAIN ALPHA 8: see README_ALPHA8_RU.txt for current workflow, separate Lua mod, API v2, installation and caveats. Below is the historical Rev.4 baseline.

Architect Terrain 1.6.2 Alpha 6-7 Rev.4 — Height API & Brush Preview
KCD2 1.5.3 / Windows x64 / read-only diagnostic ASI

BASELINE
Alpha45 Rev.2 gameplay logs: initial nodes empty, then 10 successful rounds:
4096/4096 valid, 4095 independent matches, 0 rejections/read failures/changed,
unit=1, LOD=0 only, active_evidence=1. kcd.log records two same-map save loads
and clean exit. This is strong evidence for the read chain, not a proof of
synchronized memory writes, a callable engine ABI or completed terrain editing.

WHAT IS NEW
- Native C ABI height_api.h: AT_GetHeight(X,Y,&z), AT_GetCursor(&ATPoint),
  AT_GetStatus(). Status AT_OK=0; output is not modified on failure.
  Clients must supply valid writable caller-owned outputs. No raw game pointer
  is exported. Calls serialized; not intended for loader-lock or DllMain.
- Actual height-function triangle interpolation on the 1m LOD0 lattice.
- Read-only ray intersection from the current System view camera along its
  forward vector, 100m max (center reticle, not the Windows mouse pointer).
  Grid cell traversal splits the ray at the engine triangle diagonal. This is
  a terrain-only ray: buildings, bridges, vegetation and other objects do not
  occlude the hit. It does not call Physics or modify collision.
- 64-point ring sampled from verified ground; radius 1..30m (default 5).
  Separate per-pixel alpha layered, nonactivating and click-through
  Win32 window (32-bit DIB + UpdateLayeredWindow). No DirectX hook, no PAK change, no TPVCamera replacement.
  The ring is a preview drawn on top of the game; no 3D depth/occlusion test.
  The ring is piecewise linear between points, so it only approximates ground
  between samples. Points behind the camera/outside viewport are omitted.
  Projection requires validated camera basis/near plane and matching aspect.
- Scanner is entirely absent from the compiled Alpha67 runtime. Eight
  distributed reference sectors are checked every ~3 seconds (>=3 unique
  matches required). No address-space scans, no engine calls, no game writes.
  probe.hpp/test_scanner.cpp from the older repo, if present, are unused.
- Each query re-acquires System/level/table/node and copies complete LOD0
  sectors only into private temporary buffers. Every fetched sector must pass
  sparse reference comparison. Up to 32 sectors in a batch; full data and
  node header/entry/level chain are reread before publishing.
  Neighbouring seam vertices checked, incl. four-sector junctions; allowable
  difference min(0.11m, max(0.055m, quantization step sum +0.005m)).
  All six pairs checked at four-sector junctions; deliberately conservative.
  A nonmatching, flat, missing, duplicate, coarse or unconfirmed sector
  returns status instead of guessed height.
- API admission only while CSystem RUNNING=13 and exact Trosky geometry.
  Map/system/chain changes clear verification. No game pointers are retained
  for future reads except the layout identity that must be revalidated.
  A same-address/reload between polls cannot be guaranteed to be detected;
  every query nevertheless rereads its current data and verifies it.
  No engine synchronization lock: not an atomic snapshot, fail closed on
  detected races. Other maps and nonzero LOD remain unsupported in this alpha.
- No Lua changes: current API is an exported native interface and separate
  preview, not a Lua callable function yet. No stable Architect files touched.

BUILD
GitHub Actions "Architect Terrain Windows x64", branch architect-terrain-alpha67-r4.
Artifact: Architect-Terrain-1.6.2-Alpha67-Rev4-Win64.
Local:
  cmake -S . -B build -A x64
  cmake --build build --config Release
  ctest --test-dir build -C Release --output-on-failure

INSTALL AND TEST
1. Close KCD2 completely. Back up the present ArchitectTerrain.asi OUTSIDE
   the loaded ASI folder. Replace only this one ASI in
   D:\Kingdom Come Deliverance II\Bin\Win64MasterMasterSteamPGO
   (or your actual installation path). Existing ASI loader required.
   No original game PAK, Lua, camera or other ASI changes.
2. Use borderless/windowed display mode (transparent Win32 overlay may not
   appear in exclusive fullscreen). Load Trosky; allow world to finish loading.
3. Preview defaults OFF. When game window is focused, Ctrl+Alt+T toggles preview;
   Ctrl+Alt+Up / Ctrl+Alt+Down changes radius by 1m. No key remap, no key capture:
   if other mods have these combinations, their actions may still occur.
   Press Ctrl+Alt+T again before leaving gameplay. Overlay auto-hides on
   loss of focus or non-RUNNING state; pause UI may still be RUNNING.
4. Look down at open terrain in normal view, then in Architect FreeCam.
   Verify the center and ring move with the reticle, display sensible Z, change
   radius and cross a sector boundary. A status panel at top left and a
   fixed center cross should be visible even when the ring is clipped.
   NOTE: the ray sees underlying terrain even when an object blocks the camera;
   the overlay ring can be visible through objects by design. No placement.
5. Reload same save, check preview recovers. Switch level if convenient;
   incompatible geometry must result in no preview. Return to Trosky.
6. Send ArchitectTerrain.log (ASI folder) and kcd.log; screenshot optional.
   If projection mismatch/overlay invisible, send display mode and screenshot.
   Do not force any unsupported RVA or change terrain memory.
7. Rollback: close game, restore old Rev.2 ASI (or remove diagnostic ASI).
   No masks, terrain changes, save modifications or persistent game state.

LOGS
CAMERA / SYSTEM STATE static=PASS proves static anchors; SYSTEM STATE 13 is
RUNNING. GENERATION opened/closed and VERIFY anchors=... scanner=OFF.
HEIGHT XY: pre-selected probe coordinates including 63.99/64/64.01 on a seam,
4096 and negative outside. CURSOR status, brush, radius, camera pose/dir,
hit/distance and projected. Successful cursor log only when verified.
No visible geometry editing. No material palette mapping or vegetation change.
Windows build / actual camera and overlay behavior pending GitHub + in-game test.

REV.2: LIVE RUN AND OVERLAY FIX
ArchitectTerrain(2).log from Alpha67: 58 successful verification rounds, 26
verified terrain cursor/brush hits with projection enabled, one no-hit; radius
5->8; all static anchors passed. A FreeCam pose in kcd.log matches the terrain
camera read. Game exit 0. User reports nothing visible. Overlay init alone
never proved the compositor presented a frame, and projected=1 only indicated
the projection was admitted, not the number of visible edge segments.
Rev.2 removes color-key WM_PAINT/BitBlt presentation; uses explicit per-pixel
alpha and UpdateLayeredWindow. Diagnostics: OVERLAY update, error, topmost,
posError, visible, target rectangle, segments and opaque pixels. If still
invisible, try a normal window (not borderless) and send log + screenshot.
Even update=1 cannot prove a frame appeared over exclusive fullscreen or
hardware composition. No game memory reads/ABI/address logic changed.

REV.3: REVIEW HARDENING (supersedes Rev.2; still read-only)
- Window manager calls, drawing and compositing are outside the Height API
  mutex. A value-only frame is copied under lock, presented after release.
  Recheck foreground HWND, position and client size before drawing; accept
  only visible unowned top-level non-tool windows belonging to this process.
  This is a conservative heuristic, not engine-confirmed game HWND.
- Window class registration accepts an existing class only when its module
  and procedure match; unregister only a class registered by this instance
  on normal worker exit. ASI is process-pinned, not hot-unloadable.
- AT_BELOW_SURFACE=10 is a new additive status. A ray beginning below ground
  still fails closed, not a backwards or exit-surface hit. The legacy NO_HIT
  log alone cannot prove the camera was under terrain.
- Hit stays on the normalized ray and its distance is consistent; verify
  the residual rather than independently snapping Z.
- PREVIEW METRICS logs cumulative counts for attempted cursor/brush queries
  (CHANGED / SEAM / NO_HIT / BELOW), maximum query and finish timings in ms.
  Counts are preview telemetry, not a count of all external API calls.
- PE mismatch logs observed timestamp and image size. Strict version checks,
  Trosky-only LOD0, read-only, no scanner and no game hooks remain unchanged.
- GDI alpha is intentionally hard-edged; antialiasing and measured game FPS
  remain future visual/performance work. Double reads are not atomic.
- Caller outputs must be valid caller-owned writable objects. C++ catch
  does not promise SEH recovery from bad caller pointers.

REV.4: VERIFIED SECTOR STEP FIX
- The previous ray traversal reported AT_SEAM when a ray crossed from above
  a lower sector to below the neighboring higher sector by a normal
  quantization discrepancy. Rev.4 accepts a boundary crossing on the ray
  only when both cells were admitted by Batch, a real 64m sector boundary
  was crossed, the previous exit was above ground and the combined jump
  is at most 0.11m (the existing hard cap; Batch may reject a smaller
  discrepancy when the actual quantization tolerance is lower).
- The hit is the intersection with a virtual vertical face at the shared
  boundary. Its Z stays on the ray and may be between the two edge heights.
  AT_GetHeight still returns the exact owning sector's triangulated height;
  there is no averaging and no modification of game data. This is diagnostic
  interpolation, not a claim that the engine generates such a vertical face.
- Reject true mismatches, within-sector jumps, failed Batch validation,
  and cameras beginning below the terrain as before.
- CURSOR seam_transition=1 and PREVIEW METRICS seam_hits count the new case.
- No changes to overlay, pointer admission, LOD support or stable modules.
