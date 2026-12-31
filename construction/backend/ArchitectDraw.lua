ArchitectDraw={Properties={object_Model="",bSaved_by_game=0,bSerialize=0,MultiplayerOptions={bNetworked=false}},Client={},Server={}}
EntityCommon.Derive(ArchitectDraw,BasicEntity)
local function activateHUD(self)
 -- HUD is a script update host, never a visible or physical prop.
 self:DrawSlot(0,0)
 self:DestroyPhysics()
 self:Activate(1)
end
function ArchitectDraw:OnSpawn() activateHUD(self) end
function ArchitectDraw:OnReset() activateHUD(self) end
local function run(e,dt,source)
 local a=Architect
 if not a or a.hudId~=e.id then return end
 if not e.archSource then e.archSource=source end
 if e.archSource~=source then return end
 local ok,err=pcall(a.frame,a,tonumber(dt) or .016)
 if not ok then
  a:flyOff()
  if not e.failed then System.LogAlways('[Architect] HUD error '..tostring(err)); e.failed=true end
 end
end
function ArchitectDraw.Server:OnUpdate(dt) run(self,dt,1) end
function ArchitectDraw.Client:OnUpdate(dt) run(self,dt,2) end
