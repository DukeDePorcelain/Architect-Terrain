"""Portable checks of the source/package contract; not a native runtime test."""
from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]
wire=(root/'alpha18/construction_wire.hpp').read_text()
lua=(root/'construction/alpha18.lua').read_text()
ui=(root/'alpha18/editor_win.cpp').read_text()
assert '"at18_epoch"' in wire and '"at18_reason"' in wire and 'CancelSession' in wire
assert 'w.epoch=cv("epoch")' in lua and 'set("reason",reason)' in lua
assert 'function B:cancelEdit(epoch)' in lua and 'self.cancelJob' in lua
assert 'next.aimPointer=flying.pointer' in ui
assert 'session_delta(profile,sessionBaseline,cancelPatches)' in ui
assert 'store.checkpoint(profile)' in ui
assert 'ArchitectTerrainAlpha18Rev5.log' in ui
assert 'ArchitectTerrainAlpha18Rev5' in (root/'alpha18/CMakeLists.txt').read_text()
for f in ['install','rollback']:
 s=(root/f'scripts/{f}.ps1').read_text()
 assert 'ArchitectTerrainAlpha18Rev5.asi' in s and 'ArchitectTerrainAlpha18Rev4.asi' in s
assert 'Architect-Terrain-Alpha18-Rev5-Win64' in (root/'.github/workflows/alpha18-rev5.yml').read_text()
assert (root/'scripts/patch_builder.ps1').read_text().count('ARCHITECT_ALPHA18_BRIDGE_V1')==1
print('PASS Rev5 source contract: new wire, grouped/session rollback, mouse freshness, backup, CI, installer + rollback names')
