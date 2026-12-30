"""Build separate mod PAK, without touching Architect or any original game file."""
from pathlib import Path
import zipfile
base=Path(__file__).resolve().parents[1]
output=base/'mod'/'architectterrainbridge'/'Data'/'architectterrainbridge.pak'
output.parent.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED) as z:
 z.write(base/'lua'/'architectterrainbridge.lua','Scripts/mods/architectterrainbridge.lua')
with zipfile.ZipFile(output) as z:
 assert z.testzip() is None
 assert z.namelist()==['Scripts/mods/architectterrainbridge.lua']
print('PASS independent mod PAK:',output)
