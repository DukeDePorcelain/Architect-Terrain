"""Static package contract; real behavioral checks are C++ and Lua tests."""
from pathlib import Path
r=Path(__file__).resolve().parents[1]
wire=(r/'alpha18/construction_wire.hpp').read_text()
bridge=(r/'alpha18/construction_win.hpp').read_text()
lua=(r/'construction/alpha18.lua').read_text()
ui=(r/'alpha18/editor_win.cpp').read_text()
for k in ('receipt','preview','aim_uid','catalog'):
    assert f'"at18_{k}"' in wire
assert 'channel.observe(ready,ack,result,now,reason,receipt)' in bridge
assert 'self:ack(self.seen,ok and res and 1 or -1,reason,self.receipt or 0)' in lua
assert 'function B:record(t)' in lua and 'function B:history(redo,expected)' in lua
assert 'function B:aim(w)' in lua and 'boxhit(q,u,box)' in lua
assert 'samePreview(self.shown,self:poses(p))' in lua
assert 'if(fire[Toggle]&&!enabled&&!sessionStarted)' in ui
assert 'timeline.finish(remoteRedo,remoteEntry)' in ui
assert 'next.expectedGroup=historyGroup' in ui
assert 'session_delta(profile,sessionBaseline,cancelPatches)' in ui
assert 'cancelRetryAt' in ui and 'editor_settings::decode' in ui
assert 'ArchitectTerrainAlpha18Rev7.log' in ui
assert 'ArchitectTerrainAlpha18Rev7' in (r/'alpha18/CMakeLists.txt').read_text()
assert 'test_global_history' in (r/'alpha18/CMakeLists.txt').read_text()
for f in ['install','rollback']:
    s=(r/f'scripts/{f}.ps1').read_text()
    assert 'ArchitectTerrainAlpha18Rev7.asi' in s and 'ArchitectTerrainAlpha18Rev6.asi' in s
w=(r/'.github/workflows/alpha18-rev7.yml').read_text()
assert 'Architect-Terrain-Alpha18-Rev7-Win64' in w and 'test_global_history' in w
assert 'ARCHITECT_ALPHA18_REV7' in (r/'scripts/patch_builder.ps1').read_text()
assert lua.count('ARCHITECT_ALPHA18_BRIDGE_V1')==1
print('PASS: Rev7 package contract, action receipts, history dispatch, checked preview/selection, session preservation, settings, install/rollback/CI')

assert 'op>CatalogHighlight' in wire
assert 'at18_preview_reason' in wire and 'at18_preview_build_serial' in wire
assert 'if w.catalog==1 then log("Catalog open' in lua
assert 'self.browseShown=poses;m.PlaceValid=false' in lua
assert 'self:catalogSave()' in lua and 'AT18CAT1' in lua
assert 'restoreGate.completed' in ui and 'restore.restorePair=brush::compact_replay_pair(patch)' in ui
assert 'merged_sync::allowAcceleration=false' in ui and 'enable_wait' not in ui
assert 'test_rev7' in w
print('PASS: Rev7 browse-only preview, profile isolation, bounded restore and acceleration off')
