"""Static checks; behavioral proof lives in C++/Lua tests."""
from pathlib import Path
r=Path(__file__).resolve().parents[1]
ui=(r/'alpha18/editor_win.cpp').read_text()
reader=(r/'alpha18/surface_material_win.hpp').read_text()
wire=(r/'alpha18/construction_wire.hpp').read_text()
bridge=(r/'alpha18/construction_win.hpp').read_text()
lua=(r/'construction/alpha18.lua').read_text()
menu=(r/'alpha18/menu.hpp').read_text()
workflow=(r/'.github/workflows/alpha19-scene.yml').read_text()
for k in ('receipt','preview','aim_uid','catalog','protocol'):
    assert f'"at18_{k}"' in wire
assert 'channel.observe(ready,ack,result,now,reason,receipt)' in bridge
assert 'self:ack(self.seen,ok and res and 1 or -1,reason,self.receipt or 0)' in lua
assert 'function B:record(t)' in lua and 'function B:history(redo,expected)' in lua
assert 'function B:aim(w)' in lua and 'boxhit(q,u,box)' in lua
assert 'samePreview(self.shown,self:poses(p))' in lua
assert 'timeline.finish(remoteRedo,remoteEntry)' in ui
assert 'next.expectedGroup=historyGroup' in ui
assert 'session_delta(profile,sessionBaseline,cancelPatches)' in ui
assert 'restoreGate.completed' in ui and 'restore.restorePair=brush::compact_replay_pair(patch)' in ui
assert 'merged_sync::allowAcceleration=false' in ui
assert 'self:catalogSave()' in lua and 'AT18CAT1' in lua
assert 'material_live::anchors(rt.base)' in ui and 'material_live::catalog(io,materialCatalog)' in ui
assert 'material::plan(' in ui and 'material_live::sample(' in ui
assert 'apply=!materialMode' in ui and 'lower=!materialMode' in ui and 'if(materialMode||blockClick' in ui
assert 'apply_plan(' not in ui and 'surface_profile.hpp' not in ui
assert 'WriteProcessMemory' not in reader and 'VirtualProtect' not in reader and 'Invalidate' not in reader
assert ui.count('WriteProcessMemory(')==1 # only old checked height store
assert 'liveWrites=0' in ui and 'textureRefresh=unverified' in ui
assert 'Покрытия' in menu and 'page==3?7' in menu
assert 'ArchitectTerrainAlpha19Scene.log' in ui
assert 'ArchitectTerrainAlpha16Profiles' in ui
assert 'ArchitectTerrainAlpha18Rev6.settings' in ui
assert 'ArchitectTerrainAlpha19Scene' in (r/'alpha18/CMakeLists.txt').read_text()
assert 'test_material' in workflow and 'test_win_host' in workflow
assert 'test_surface_reader' in (r/'alpha18/CMakeLists.txt').read_text()
for f in ['install','rollback']:
    s=(r/f'scripts/{f}.ps1').read_text()
    assert 'ArchitectTerrainAlpha19Scene.asi' in s and 'ArchitectTerrainAlpha18Rev7.asi' in s and 'ArchitectTerrainAlpha19_1.asi' in s
    assert 'architect.pak.original' in s and 'pakOriginalHash' in s and 'pakInstalledHash' in s and '[IO.File]::Replace' in s
assert 'Architect-Terrain-Alpha19-Scene-Win64' in workflow
assert 'GroupToggle, GroupCopy, GroupMove, ScatterCycle, ScatterRadius' in wire
assert 'extension_op(op)&&protocol!=SceneProtocol' in bridge
for k in ('GroupCopy','GroupMove','ScatterCycle','ScatterRadius','GroupToggle'):
    assert f'construction::{k}' in ui or k in ui
assert 'self:commit(before,rows' in lua and 'expectedPath' in lua
assert 'self:transaction(before,after,expectedPath)' in lua
assert 'self:prepareGroup(op==27)' in lua and 'pathbox(System.GetEntity(r.id))' in lua
assert 'AT18SC1' in lua and '_catalog_v2' in lua and '_catalog_v1' in lua
assert 'set("protocol",19)' in lua and 'set("protocol",0)' in lua
assert 'New-ArchitectBuilderStage' in (r/'scripts/install.ps1').read_text()
assert '-RequireRev7' in (r/'scripts/install.ps1').read_text()
assert 'test_surface_rebuild_preflight' in workflow
assert 'construction/alpha18.lua' in workflow
print('PASS: Rev7 action receipts, history, catalog, pacing and settings; new checked read-only Surface API/preview; height-write isolation; no new native calls; group/scatter/path bridge negotiation; ASI + PAK paired upgrade/rollback contract.')
