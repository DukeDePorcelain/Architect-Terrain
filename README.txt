Architect Terrain 1.6.2 Alpha 4-5 Rev.2
KCD2 1.5.3 / Windows x64 / diagnostic ASI only

Purpose: distinguish candidate memory copies from data reachable through the
actual height-function pointer chain. No game memory writes, engine calls,
hooks, CVars, or changes to game files. No Lua or other Architect modifications.
No API delivering heights, grass masks, deformation or materials to the editor.

Build: GitHub Actions "Architect Terrain Windows x64", branch
architect-terrain-alpha45-r2. Artifact Architect-Terrain-1.6.2-Alpha45-Rev2-Win64.
Alternatively: cmake -S . -B build -A x64; cmake --build build --config Release;
ctest --test-dir build -C Release --output-on-failure.

Install on the same ASI loader already used by Alpha3. Close the game.
Back up only the existing ArchitectTerrain.asi outside the active ASI folder.
Copy the new ArchitectTerrain.asi into the same folder; do not install both.
Leave Architect, FreeCam, vegetation, controls, door and collision modules
unchanged. The sole output is ArchitectTerrain.log alongside the ASI; it is
overwritten on a new process launch. No original PAK is needed at runtime.

Testing: load Trosky / trosecko (same map as reference PAK), walk or travel
between areas for 2-3 minutes, then load another save. Leave the game running
long enough for several 30 second probes. Save ArchitectTerrain.log and kcd.log.
For a second map the references will not be reliable; evidence is not exposed
as a terrain API in either case. To revert, close game and restore backed-up ASI.

Logs:
- PE GLOBAL / ANCHOR / RIP TARGETS: exact version and signature guard.
- LAYOUT CANDIDATE: current globals, not cached values from menu. The file
  initializers 2 / 0.5 may change after the map loads. Geometry compares
  runtime unit*units, current world extent and file extent.
- NODE REJECT: bounded 256-byte diagnostic dumps (first 8 rejects per probe).
- REFERENCE MATCH: independent reachable nodes with decoded height comparisons
  in both dimensions, no raw equality requirement. 25 sparse points per leaf,
  or overlapping points when LOD or sector span differs. At least 9 points,
  >=1m height range and bounded errors are required. Quantization tolerance
  min(0.20 m, runtime step+0.056 m), RMS <= 75% of that tolerance.
- Probe rotates its sector cursor if a 3 s / 160 MiB sample-read budget is
  reached. SUMMARY examined/total records its coverage. A partial probe
  is not evidence that unexamined nodes are absent.
- SUMMARY active_evidence=1 requires three distinct node and sample addresses,
  stable full chain and consistent map geometry in the same round. This is
  evidence, not proof of an atomic snapshot, map identity or callable ABI.
- MEMORY FINGERPRINT: three hashes of 8 height codes from different rows.
  A match may be any copy. Unchanged quantization is needed for this fallback.
  It never contributes to active evidence. May miss modified/streamed data.
- SCAN PROGRESS: roughly 64 MiB or 1 s per slice (chunk-boundary budget),
  progressive cursor, only committed readable MEM_PRIVATE, excluding own
  VirtualAlloc arena and worker stack allocation; MEM_IMAGE excluded
  (reference data resides in the ASI image). Scanner does not allocate sample
  copies on CRT heap. Cross-region patterns may be missed. Other software's
  copies and previously allocated memory may match. No matches != no terrain.
- SCAN PASS FINISHED: scan reached end of address space; next pass restarts.
- On changed layout or missing map all scanner evidence/cursor reset; headers,
  buffers, pointer chain reacquired each round. Same-address reuse or short
  unload/reload between polls cannot be ruled out. No raw address is exposed
  to editor or cached as active proof.
- Scanner is paused when a probe produces active evidence; it resumes if
  evidence disappears. Diagnostic worker stays resident until process exit.
  Logging continues periodically and can grow over long sessions.

Reference regeneration (optional): python tools/make_reference.py path/to/terrain.pak
Offline binary audit: python tools/audit_dll.py path/to/WHGame.dll
The PAK and DLL are not included. Material codes are logged only as aggregate
counts; file had no nonzero weight bits, so blend ABI/global palette unverified.
This is NOT Alpha6 and NOT a vegetation clearing patch.

Offline tests: test_decode, test_scanner (mock virtual address space).
Windows binary not compiled in this environment; GitHub workflow builds and
runs the tests. In-game verification still required. If the signatures fail,
the diagnostic exits instead of searching variants or calling game code.
