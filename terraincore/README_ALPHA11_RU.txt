Architect Terrain 1.6.2 Alpha 11 Terrain Core — KCD2 1.5.3
Combined 10G/10H/11: targeted native lifecycle diagnostics + private brush core.
IMPORTANT: no live terrain mutation or forced rebuild. No live brush control.
Evidence is insufficient to permit calling ResetTerrainVertBuffers or SyncAllJobs(true).
The executable replaces ONLY the experimental ArchitectTerrainFrameProbe.asi from 10F.
Stable ASIs, Lua, camera, input, collisions, original game files and CVars unchanged.
Four temporary vtable observer slots; module pinned, originals restored on stop.

PUBLICATION AND INSTALL
1. Unzip source. In PowerShell run Publish_Alpha11.ps1 (clean git branch architect-terrain-alpha10f).
2. New branch architect-terrain-alpha11, Actions workflow terrain-core.yml:
   Architect Terrain Alpha 11 Terrain Core Windows x64.
3. Download successful artifact Architect-Terrain-1.6.2-Alpha11-Win64.zip.
   Close game. Run Install_Alpha11.ps1, which finds the artifact, checks SHA of
   WHGame.dll and ASI, backs up/replaces only the experimental ASI.
   Restore_ExperimentalASI.ps1 -Backup <printed path> can restore it while game closed.
4. Optional: put ArchitectTerrainCore.ini beside WHGame.dll, example provided.
   [Preview] Radius=3 (1..30 m), Strength=0.5 (metres per stamp, >0..2).
   These settings affect ONLY the private CPU demonstration on a copy of one sector.
   Invalid values skip preview. No engine writing, no runtime sculpt hotkeys.

IN-GAME TEST (one session, up to 120 seconds)
1. Load a save, stand outdoors on visible terrain; choose camera position over ground.
   Do not use Lab to change heights. Ideally start near an open road with room to travel.
2. Ctrl+Alt+Backspace starts, target is the sector under CAMERA at that instant.
   In the first seconds move/fly using existing FreeCam or ordinary travel.
3. Move at least 700–900 m from the original point (no teleport/reload).
   Keep camera looking away from target, wait at least 20–25 seconds away.
   Stock unload needs last use >16 s and zoom-adjusted point-to-AABB distance >512 m,
   plus incremental scan. Merely moving 429 m is NOT sufficient.
   The 700–900 m instruction is an approximation, not a guarantee of zoom-adjusted distance.
4. Return to the original point and wait several seconds. Keep game foreground.
   Ctrl+Alt+L stops immediately; automatic stop after 120 s, focus loss or world change.
   No F6/K interception. Start again only after restarting game.
5. Exit normally and send ArchitectTerrainCore.log and fresh kcd.log.
   RESTORE release/delete/frame/bbox must all PASS. On FAIL restart immediately.
   No visible change expected: writes intentionally disabled.

LOG
kind 0/1 sampled native EndEf3D enter/leave; sample 1 in 4 main frame pairs.
kind 2 Release zero; 3/4 deleting destructor entry/exit; 5 nonzero Release via selected
terrain/smart-pointer paths; 6 native terrain build-path SetBBox return (523F10).
Only retain lifecycle events matching previously observed base/detail mesh addresses
of fixed sector, or SetBBox matching sector XY AABB. Unrelated Release-zero/destruction
counts are aggregate only. No polling mesh fields outside initial selection,
private snapshot preview and sampled native frame callbacks.
Target detail array uses node+A8/B0, 32B records, 3 mesh pointers per record at +8,+16,+24,
capped 128 records. Base mesh node+E0 owner+830. Double-read not atomic.
History stores at most 256 base and 1024 detail addresses; overflow invalidates coverage.
No object dereferences after Release/deletion; pointer reuse (ABA) is possible.
SetBBox observes actual native create path after mesh assignment, not a standalone
call to CreateRenderMeshInitialized; bbox candidate does not prove identity or GPU completion.
cameraDistance is horizontal camera-to-sector-center distance, not engine zoomed AABB distance.
STRICT GATE stage is first missing proof (0..10 per terrain_gate.hpp).
Even if all hypothetical gates pass, build cannot write (no live IO backend).
PREVIEW modes 0 Raise, 1 Lower, 2 Flatten, 3 Smooth. On verified copied LOD0 sector,
radius and strength are configurable; center at (32,32) of fixed sector. Quantize
only height bits, retain materials, reject edges and overflow. Undo/redo bounded 16
snapshots with whole-image comparison and logical sector identity. This is a private
demonstration, not a live user editing session. Actual 5x5 +0.5m experiment deferred.
