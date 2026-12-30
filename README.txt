Architect Terrain 1.6.2 Alpha 3 - READ ONLY diagnostic.
No engine calls, hooks, terrain writes, or changes to Grass/FreeCam/PAK.
Exact WHGame.dll inspected SHA256 b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2.
Disassembly RVA 44538c confirms grid indexing; 4a231c confirms node offsets C0/C4/C8/D0/D2 and height shift 20; 21dd268 confirms nonzero LOD path and coordinate right shifts. Runtime anchor checks added. Grid size relation (64 >> lod)+1 is a hypothesis; rejected headers are logged. Material slots and weights remain candidates. Samples are lattice vertices, not interpolated player height. Scans all sectors, caps detailed samples; repeated reads reduce but do not eliminate races. No runtime proof until tested in game. Alpha2 palette logic retained.
Build workflow Architect Terrain Windows x64, artifact Architect-Terrain-1.6.2-Alpha3-Win64.
