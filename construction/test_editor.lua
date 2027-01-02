-- Actual shipped 1.4 Lua backend + Alpha18 extension with mocked CryEngine/Mercenaries.
local dir=arg[1] or "construction"
local entities,store,vars={}, {}, {}
local nextId,failSpawn,failStore,aimId=0,false,false,nil
local messages={}
local failAtSpawn=nil
local spawnCount=0
local groundHook=nil
local pathBoundsBad=false
local failGrassField=nil
local failConstructionField=nil
math.atan2=math.atan2 or function(y,x) return math.atan(y,x) end
ent_terrain=1;ent_static=2
local function newEntity()
 nextId=nextId+1
 local e={id=nextId}
 function e:GetName() return self.name or "" end
 function e:PhysicalizeThis() end
 function e:SetInteractiveCollisionType() end
 function e:SetPos(p) self.pos=p end
 function e:SetAngles(a) self.a=a end
 function e:GetLocalBBox()
  if self.model and self.model:match("/soil_path_[a-g]%.cgf$") and not pathBoundsBad then return {x=-2,y=-.8,z=-.05},{x=2,y=.8,z=.05} end
  return {x=-.5,y=-.5,z=-.5},{x=.5,y=.5,z=.5}
 end
 function e:DrawSlot(slot,value) self.draw=value end
 function e:RenderShadow() end
 function e:SetViewDistRatio() end
 entities[e.id]=e;return e
end
System={
 LogAlways=function(s) messages[#messages+1]=s end,
 AddCCommand=function() end, DrawText=function() end,
 GetEntities=function() return entities end,
 GetEntity=function(id) return entities[id] end,
 RemoveEntity=function(id) entities[id]=nil end,
 SpawnEntity=function(x) spawnCount=spawnCount+1;if failSpawn or spawnCount==failAtSpawn then return nil end; local e=newEntity();e.name=x.name;e.model=x.properties and x.properties.object_Model;return e end,
 GetCVar=function(k) return vars[k] end,
 SetCVar=function(k,v)
  if k==failGrassField or k==failConstructionField then return end
  if k:match("^at18g_") then assert(type(v)=="number","numeric grass write expected") end
  vars[k]=tonumber(v)
 end,
}
Script={SetTimerForFunction=function() return 1 end,KillTimer=function() end}
UIAction={RegisterEventSystemListener=function()end}
ActionMapManager={EnableActionMap=function()end}
player={id=1,GetWorldPos=function() return {x=100,y=100,z=20} end}
Physics={RayWorldIntersection=function(p,d,n,flags,skip1,skip2,out)
 if flags==1 then out[1]={pos={x=p.x,y=p.y,z=groundHook and groundHook(p) or 20}};return 1 end
 if aimId then out[1]={entity=entities[aimId]};return 1 end
 return 0
end}
mercenaries={CampHouseWallCollider="crate",HandlePlacementAction=function()end,
 PatrolLocationRouteSet=function() return {key="PatrolRoutesTrosky"} end,
 LoadString=function(self,tag) return store[tag] end,
 SaveString=function(self,tag,value)
  if failStore and (tag=="ArchitectAlpha18_trosecko" or tag=="ArchitectAlpha18_trosecko_grass_v1") then return end
  store[tag]=value
 end,
 SpawnHousePart=function(self,path,p,x,y,z,scale,name,ids)
  if failSpawn then return nil end
  local e=newEntity();e.pos=p;e.a=z;ids[#ids+1]=e.id;return e
 end,
 GhostBuild=function(self,parts)
  self.ghostBuilds=(self.ghostBuilds or 0)+1
  for _,g in ipairs(self.GhostParts or {}) do if g.ent then entities[g.ent.id]=nil end end
  self.GhostParts={};for i=1,#parts do self.GhostParts[i]={ent=newEntity()};self.GhostParts[i].ent.model=parts[i].model end
 end,
 GhostSetValid=function(self,v) self.valid=v end,
 GhostMove=function(self,p,a,z) self.ghostMoves=(self.ghostMoves or 0)+1 end,
 EndPlacement=function(self) self.ActivePlacement=nil;for _,g in ipairs(self.GhostParts or {}) do entities[g.ent.id]=nil end;self.GhostParts={} end,
}
local function read(path)
 local f=assert(io.open(path,"rb"));local s=f:read("*a");f:close();return (s:gsub("^\239\187\191",""))
end
assert((loadstring or load)(read(arg[2] or dir.."/backend/architect.lua").."\n"..read(dir.."/alpha18.lua")))()
local A,B=Architect,Architect18
local function check(x,msg) if not x then error(msg or (messages[#messages] or "check"),2) end end
local function num(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
local function rows() return #B.rows end
A:restore();check(A.ready)
B:load();check(B.loaded and rows()==0)
-- realistic baked house selection, generated physics via old 1.4 implementation.
check(B:start());local i=B.index
check(A.catalog[i][1]=="house_1s_2r_a")
check(B:place({x=111,y=120,z=20}));check(rows()==1)
local first=B.rows[1];local count=num(first.owned);check(#first.hidden>0 and count>20)
if arg[2] then check(#first.estateDoorHosts==2);for _,id in ipairs(first.estateDoorHosts) do check(first.owned[id]==entities[id]) end end
local footprints=0
for _,k in ipairs(B.catalog) do
 local c=A.catalog[k]
 if c[6]=="building12" then
  local original=first.i;first.i=k
  local m=B:maskSnapshot();first.i=original
  check(#m==1,c[1])
  footprints=footprints+#m
 end
end
check(footprints>=(arg[2] and 10 or 1))
local eid,entity=next(first.owned);entities[eid]=nil
check(#B:maskSnapshot()==1,"committed footprint lost on partial entity stream")
entities[eid]=entity
local masks=B:maskSnapshot();check(#masks==1 and masks[1][1]==1 and masks[1][5]==3017 and masks[1][6]==6304)
check(math.abs(masks[1][2]-111006)<=1 and math.abs(masks[1][3]-120442)<=1)
-- A native receiver emulator checks actual Lua snapshot fields and ACKs.
vars.at18g_epoch=11
local delivered
local function checkHash(rows)
 local h=17
 local function add(v) h=(h*31+v%65521)%65521 end
 for _,v in ipairs({vars.at18g_epoch,vars.at18g_serial,vars.at18g_revision,vars.at18g_total,vars.at18g_offset}) do add(v) end
 for _,w in ipairs(rows) do for _,v in ipairs(w) do add(v) end end
 check(vars.at18g_checksum==h,"checksum mismatch")
end
local function pump()
 local stage,rev={},nil
 for n=1,130 do
  B:grassPoll()
  local serial=vars.at18g_serial
  if serial and vars.at18g_ack~=serial then
   check(vars.at18g_request_epoch==vars.at18g_epoch)
   if rev~=vars.at18g_revision then rev=vars.at18g_revision;stage={} end
   check(vars.at18g_offset==#stage)
   local count=math.min(4,vars.at18g_total-#stage)
   local batch={}
   for i=1,count do
    local row={};for j=1,7 do row[j]=vars["at18g_d"..((i-1)*7+j-1)] end
    check(#row==7);stage[#stage+1]=row;batch[#batch+1]=row
   end
   checkHash(batch);vars.at18g_next=#stage;vars.at18g_result=#stage==vars.at18g_total and 2 or 1;vars.at18g_ack=serial
   if vars.at18g_result==2 then delivered=stage end
  end
  if B.grassApplied and not B.grassTransfer and not B.grassDirty then return end
 end
 error("grass transport timeout")
end
-- Reproduce failure on a nonempty packet; accepted empty snapshots
-- are not enough. Keep desired mask when one data CVar refuses a write.
failGrassField="at18g_d1"
B:grassPoll()
check(B.grassDirty and not B.grassApplied and vars.at18g_lua_state==-23)
failGrassField=nil
pump();check(#delivered==1)
local stroke={valid=1,x=115000,y=120000,z=20000,arg=4,grass=1,panel=0,op=18}
B.grassApplied=false -- previous ACK unavailable; accept durable desired state
check(B:command(stroke));pump();check(#delivered==2 and delivered[2][1]==2)
check(B:history(false));pump();check(#delivered==1)
check(B:history(true));pump();check(#delivered==2)
stroke.op=19;check(B:command(stroke));pump();check(#delivered==1 and #B.grassRows==0)
-- Undo restore, then undo paint, leaving only original house in history.
check(B:history(false));pump();check(#delivered==2)
check(B:history(false));pump();check(#delivered==1)
-- Failing profile write preserves rows.
failStore=true;stroke.op=18;check(not B:command(stroke));check(#B.grassRows==0);failStore=false

local disk=store[B.tag];check(disk:find("^AT18SC1;"))
local oldids={};for id in pairs(first.owned) do oldids[#oldids+1]=id end
local delayed=(first.estateDoorHosts or {})[1] or oldids[1]
local remove=System.RemoveEntity
System.RemoveEntity=function(id) if id~=delayed then remove(id) end end
check(B:history(false) and rows()==0);pump();check(#delivered==0)
check(B.retiring[delayed] and entities[delayed])
System.RemoveEntity=remove
for j=1,6 do B:drain() end
check(not B.retiring[delayed])
for _,id in ipairs(oldids) do check(entities[id]==nil) end
check(B:history(true) and rows()==1);pump();check(#delivered==1)
check(B.rows[1].uid==first.uid and num(B.rows[1].owned)==count)
-- Move selection based on owned ray target, rotating and moving rebuilds colliders.
aimId=next(B.rows[1].owned)
check(B:command({op=8,panel=0,px=100000,py=100000,pz=25000,dx=1000000,dy=0,dz=0}))
check(B:command({op=5,panel=0,arg=1}));check(B:place({x=130,y=125,z=20}))
check(B.rows[1].x==130 and B.rows[1].a>0);pump();check(#delivered==1 and delivered[1][2]>129000 and delivered[1][7]~=0)
check(B:history(false) and B.rows[1].x==111);check(B:history(true) and B.rows[1].x==130)
aimId=next(B.rows[1].owned);check(B:command({op=9,panel=0,px=100000,py=100000,pz=25000,dx=1000000,dy=0,dz=0}))
check(rows()==0);pump();check(#delivered==0);check(B:history(false) and rows()==1);pump();check(#delivered==1)
-- Rev6: exact owned fallback boxes when the native ray has no entity.
local selected=B.rows[1]
aimId=nil
local found=B:aim({px=math.floor(selected.x*1000),py=math.floor((selected.y-18)*1000),pz=math.floor((selected.z+1)*1000),dx=0,dy=1000000,dz=0})
check(found==selected,"measured owned-box aim")
local actualRay=Physics.RayWorldIntersection
Physics.RayWorldIntersection=function(p,d,n,flags,skip1,skip2,out)
 if flags==1 then return actualRay(p,d,n,flags,skip1,skip2,out) end
 out[1]={pos={x=p.x,y=p.y+1,z=p.z}};return 1
end
check(not B:aim({px=math.floor(selected.x*1000),py=math.floor((selected.y-18)*1000),pz=math.floor((selected.z+1)*1000),dx=0,dy=1000000,dz=0}),"occluder must prevent fallback")
Physics.RayWorldIntersection=actualRay
aimId=next(selected.owned)
check(B:command({op=21,arg=selected.uid,panel=0,px=100000,py=100000,pz=25000,dx=1000000,dy=0,dz=0}) and not B.moving and B.receipt==0)
check(not B:command({op=9,arg=selected.uid+100,panel=0,px=100000,py=100000,pz=25000,dx=1000000,dy=0,dz=0}))
aimId=nil
local latest=B.undo[#B.undo].id;check(latest>0)
check(not B:history(false,latest+999),"wrong id refused")
check(B:history(false,latest) and B.receipt==latest)
check(B:history(true,latest) and B.receipt==latest)
-- Real ghost lifecycle: all assembly parts positioned, hidden and re-shown,
-- no placement if preview stale. A preview never adds an owned row.
B:select(i);local countBefore=rows()
local target={valid=1,x=160000,y=160000,z=20000,panel=0,op=1}
check(not B:command(target),"blind placement refused")
check(B:preview(B:target(target),false));check(#mercenaries.GhostParts==#A.buildingParts[i] and mercenaries.ghostMoves>0)
for _,g in ipairs(mercenaries.GhostParts) do check(g.ent.draw==1 and g.ent.pos) end
check(not B:preview(nil,true));for _,g in ipairs(mercenaries.GhostParts) do check(g.ent.draw==0) end
check(B:preview(B:target(target),false));for _,g in ipairs(mercenaries.GhostParts) do check(g.ent.draw==1) end
check(rows()==countBefore)
local wrong={valid=1,x=162000,y=160000,z=20000,panel=0,op=1}
check(not B:command(wrong),"moving target refused")
-- Failure must retain original scene and original on-disk string.
local saved=store[B.tag];local old=B.rows[1]
failStore=true;check(not B:commit({{uid=old.uid,i=old.i,x=old.x,y=old.y,z=old.z,a=old.a}},{}))
check(rows()==1 and store[B.tag]==saved and B:live(old));failStore=false
-- Search and choose a fence; line is grouped in one undo.
B.query="fence_4rod_01";B.cursor=1;B:search();check(#B.matches>0)
check(B:command({op=16,panel=1}));check(A.catalog[B.index][4]=="Fences")
check(B:command({op=7,panel=0}));check(B:place({x=150,y=150,z=20}));check(B:place({x=158,y=150,z=20}));check(rows()==5)
check(B:history(false) and rows()==1);check(B:history(true) and rows()==5)
-- grid and ray ground; unsupported ray target is refused.
B.grid=1;local t=B:target({valid=1,x=151300,y=152700,z=20000})
check(t.x==151 and t.y==153 and t.z==20);check(not B:target({valid=0}))
-- Save/reload, no duplicate, original legacy storage unchanged.
local scene=store[B.tag];check(store["ArchitectAlpha_trosecko"]==nil)
pump();stroke.op=18;check(B:command(stroke));pump();check(#delivered==2)
local grassDisk=store[B.grassTag];check(grassDisk:find("^AT18GR1;"))
for _,r in ipairs(B.rows) do B:remove(r) end
B:stop();B.rows={};B.loaded=false;B.locked=false;B:load()
check(B.loaded and rows()==5 and store[B.tag]==scene);pump();check(#delivered==2 and store[B.grassTag]==grassDisk and #B.grassRows==1)
-- Capture session/sequence and stale heartbeat gate.
for _,k in ipairs({"active","session","tick","seq","op","arg","x","y","z","px","py","pz","dx","dy","dz","valid","panel","grass","ack","ready","result"}) do vars["at18_"..k]=0 end
vars.at18_protocol=0;vars.at18_active=1;vars.at18_session=7;vars.at18_tick=1;vars.at18_seq=4
B:poll();check(B.active and vars.at18_ready==7 and vars.at18_ack==4 and vars.at18_protocol==19)
vars.at18_op=0;vars.at18_valid=1;vars.at18_x=180000;vars.at18_y=180000;vars.at18_z=20000
vars.at18_tick=2;B:poll();check(B.shown and vars.at18_preview==1,"visible ghost required")
failConstructionField="at18_receipt"
vars.at18_op=1;vars.at18_seq=5;vars.at18_tick=3;B:poll();check(rows()==6 and vars.at18_ack==4 and B.pendingAck)
failConstructionField=nil
vars.at18_tick=4;B:poll();check(rows()==6 and vars.at18_ack==5 and vars.at18_receipt>0 and not B.pendingAck)
local last=B.rows[6]
aimId=next(last.owned)
delayed=(last.estateDoorHosts or {})[1] or aimId
System.RemoveEntity=function(id) if id~=delayed then remove(id) end end
vars.at18_op=9;vars.at18_seq=6;vars.at18_tick=5;vars.at18_dx=1000000;vars.at18_px=180000;vars.at18_py=180000;vars.at18_pz=25000
B:poll();check(rows()==5 and vars.at18_ack==5 and B.waitRemoval==6)
System.RemoveEntity=remove
for i=1,6 do vars.at18_tick=5+i;B:poll() end
check(vars.at18_ack==6 and vars.at18_result==1 and not entities[delayed])
for i=1,6 do B:poll() end;check(not B.active and vars.at18_ready==0 and vars.at18_protocol==0)
-- Rev5 edit epoch remains stable across reconnect; rollback preserves old
-- owned entities and prior grass, even when Undo history is exhausted.
B:beginEdit(99);local earlier=B.rows[1];local priorId=next(earlier.owned)
local sceneBefore=store[B.tag];local grassBefore=store[B.grassTag]
B:beginEdit(99);check(B:place({x=190,y=190,z=20}));check(rows()==6)
local token=B.undo[#B.undo].id;B:stop();check(B:start(99));B:beginEdit(99)
check(B.undo[#B.undo].id==token and B:history(false,token) and rows()==5)
check(B:history(true,token) and rows()==6)
stroke.op=18;stroke.x=190000;stroke.y=190000;check(B:command(stroke))
B.undo={};B.redo={};check(not B:cancelEdit(98));for i=1,20 do local v=B:cancelEdit(99);if v~=nil then check(v);break end end
check(rows()==5 and B.rows[1]==earlier and entities[priorId]~=nil)
check(store[B.tag]==sceneBefore and store[B.grassTag]==grassBefore)
check(B:cancelEdit(99))
-- Actual wire op20 is asynchronous and ACKs only after the completed rollback.
vars.at18_epoch=100;vars.at18_session=8;vars.at18_seq=0;vars.at18_tick=30;vars.at18_op=0
B:poll();check(B.active and vars.at18_ready==8 and B.editEpoch==100)
check(B:place({x=195,y=195,z=20}));check(rows()==6)
vars.at18_seq=1;vars.at18_tick=31;vars.at18_op=20;B:poll();check(B.cancelJob and vars.at18_ack==0)
for i=32,55 do vars.at18_tick=i;B:poll();if vars.at18_ack==1 then break end end
check(vars.at18_ack==1 and vars.at18_result==1 and rows()==5 and not B.cancelJob)
vars.at18_op=10;vars.at18_seq=2;vars.at18_tick=58;B:poll()
check(vars.at18_ack==2 and vars.at18_result==-1 and vars.at18_reason==1)
-- Rev7: catalog browsing is display-only, can be scrolled/paged while open.
-- Run through the actual Lua timer/CVar dispatcher, not only direct helpers.
local function browseTick(t,op,arg)
 vars.at18_tick=t
 if op then vars.at18_seq=vars.at18_seq+1;vars.at18_op=op;vars.at18_arg=arg or 0 else vars.at18_op=0 end
 B:poll()
end
local selectedBefore=B.index;local ownedBefore=rows();local sceneBeforeCatalog=store[B.tag]
vars.at18_catalog=1;vars.at18_panel=1;vars.at18_valid=1;vars.at18_x=180000;vars.at18_y=180000;vars.at18_z=20000
B.query="";B.cat=1;B.cursor=1;B:search();local fullCount=#B.matches
check(fullCount==#B.catalog and fullCount>100)
browseTick(59,22,103);check(B.cat==3 and #B.matches>1 and B.index==selectedBefore)
browseTick(60,17,2);browseTick(61,17,1)
local finalBarrel=B.matches[B.cursor];check(finalBarrel~=nil)
browseTick(63);check(vars.at18_preview==2 and B.browseShown[1].i==finalBarrel and not B.shown and not mercenaries.PlaceValid)
check(B.index==selectedBefore and rows()==ownedBefore and store[B.tag]==sceneBeforeCatalog)
browseTick(64,23);check(#B.favorites==1 and B.favorites[1]==finalBarrel)
browseTick(65,22,104);check(B.cat==4 and #B.matches>0)
browseTick(66,13,string.byte("c"));check(B.query=="c" and #B.matches>0)
browseTick(67,15);check(B.query=="")
browseTick(68,22,115);check(B.matches[1]==finalBarrel and #B.matches==1)
browseTick(69,1);check(vars.at18_result==-1 and vars.at18_reason==13 and rows()==ownedBefore)
browseTick(72);check(vars.at18_preview==2 and B.browseShown[1].i==finalBarrel)
local builds=mercenaries.ghostBuilds
browseTick(73,16);check(B.index==finalBarrel and B.recent[1]==finalBarrel and vars.at18_result==1)
check(mercenaries.ghostBuilds==builds,"confirm should reuse ghost of same model")
check(not B.shown and rows()==ownedBefore and store[B.tag]==sceneBeforeCatalog)
vars.at18_catalog=0;vars.at18_panel=0;browseTick(74);check(vars.at18_preview==1 and B.shown[1].i==finalBarrel)
vars.at18_valid=0;browseTick(75);check(vars.at18_preview==-1 and vars.at18_preview_reason==1 and not B.shown)
vars.at18_valid=1;browseTick(76);check(vars.at18_preview==1)
browseTick(77,7);check(vars.at18_result==-1 and vars.at18_reason==10)
-- Profile is independent of scene storage, survives restart, rejects corruption.
B:catalogSave();local prefs=store[B.catTag];check(prefs and prefs:find("^AT18CAT1;"))
B.catalogMap=nil;B:catalogLoad();B:search(B.positions[B.cat])
check(B.cat==15 and B.lastIndex==finalBarrel and B.recent[1]==finalBarrel and B.matches[1]==finalBarrel)
store[B.catTag]="AT18CAT1;broken";B.catalogMap=nil;B:catalogLoad()
check(not B.catWritable);B.catDirty=true;B:catalogSave();check(store[B.catTag]=="AT18CAT1;broken")
store[B.catTag]=prefs;B.catalogMap=nil;B:catalogLoad()
-- Missing ghost entity -> explicit reason 3 and no placement. Retry is bounded.
local realBuild=mercenaries.GhostBuild
mercenaries.GhostBuild=function(self,parts) realBuild(self,parts);entities[self.GhostParts[1].ent.id]=nil end
B.ghostKey=nil;B:select(finalBarrel);browseTick(80)
check(vars.at18_preview==-1 and vars.at18_preview_reason==3 and not B.shown)
local failedBuilds=mercenaries.ghostBuilds;browseTick(84);check(mercenaries.ghostBuilds==failedBuilds)
mercenaries.GhostBuild=realBuild;B.failedGhost=nil;browseTick(88);check(vars.at18_preview==1)
check(rows()==ownedBefore and store[B.tag]==sceneBeforeCatalog)
print("PASS Rev7 catalog: "..fullCount.." allowed models, live browse, no mutation, categories/search, favorites/recents, preferences, ACK reason 10/13, failed ghost cooldown")
-- Alpha19 Scene: real dispatcher and persistence, using synthetic geometry.
local function index(name)
 for _,k in ipairs(B.catalog) do if A.catalog[k][1]==name then return k end end
 error("missing "..name)
end
local function packet(x,y) return {op=1,arg=0,valid=1,panel=0,grass=0,action=0,x=x*1000,y=y*1000,z=20000} end
local function previewPlace(x,y)
 local w=packet(x,y);check(B:preview(B:target(w),false,nil));return w
end
local function uidrow(uid)
 for _,r in ipairs(B.rows) do if r.uid==uid then return r end end
end
local function choose(uid)
 local r=assert(uidrow(uid));aimId=next(r.owned)
 return B:command({op=25,arg=uid,panel=0,action=5,px=240000,py=240000,pz=25000,dx=1000000,dy=0,dz=0})
end
vars.at18_epoch=101;B:beginEdit(101);pump()
local legacyTag=B.tag.."_catalog_v1";store[legacyTag]=prefs;store[B.catTag]=nil;B.catalogMap=nil;B:catalogLoad()
check(B.favorites[1]==finalBarrel);B:changeCategory(117);check(#B.matches>0)
B:changeCategory(118);check(#B.matches>0)
B:changeCategory(119);check(#B.matches>=7);B:catalogSave();check(store[legacyTag]==prefs and store[B.catTag]~=nil)
local path=index("soil_path_a");local tree=index("abies_alba_small_a");local bush=index("blackberry_bush_a")
local maskBefore=#B:maskSnapshot()
check(B:select(path))
check(not B:command({op=7}))
local w=previewPlace(220,220)
check(B:command({op=7}));w=previewPlace(220,220);check(B:command(w))
groundHook=function(p) return p.y>220.2 and 21 or 20 end
check(not B:preview({x=232,y=220,z=20},false,nil));groundHook=nil
w=previewPlace(232,220);check(#B.shown==3)
local entityBefore=num(entities);local diskBefore=store[B.tag]
pathBoundsBad=true;check(not B:command(w));pathBoundsBad=false
check(rows()==ownedBefore and store[B.tag]==diskBefore and num(entities)==entityBefore)
check(B:command(w));check(rows()==ownedBefore+3 and #B:maskSnapshot()==maskBefore+3);pump();check(#delivered==maskBefore+3)
local pathReceipt=B.receipt;check(pathReceipt>0 and #B.undo[#B.undo].after==3)
check(B:history(false,pathReceipt) and rows()==ownedBefore and #B:maskSnapshot()==maskBefore);pump();check(#delivered==maskBefore)
check(B:history(true,pathReceipt) and rows()==ownedBefore+3 and #B:maskSnapshot()==maskBefore+3);pump();check(#delivered==maskBefore+3)
check(B:select(index("soil_path_a_curve")));check(not B:command({op=7}))
check(B:select(tree));check(B:command({op=28}));check(B.scatter==3);check(B:command({op=29,arg=1}));check(B.scatterRadius==5)
check(#B:poses({x=1,y=1,z=20})==0)
w=previewPlace(240,240);check(#B.shown==3)
entityBefore=num(entities);diskBefore=store[B.tag]
failAtSpawn=spawnCount+2;check(not B:command(w));failAtSpawn=nil
check(rows()==ownedBefore+3 and store[B.tag]==diskBefore and num(entities)==entityBefore)
failStore=true;check(not B:command(w));failStore=false;check(rows()==ownedBefore+3 and store[B.tag]==diskBefore)
check(B:command(w));local treeReceipt=B.receipt;check(rows()==ownedBefore+6 and #B.undo[#B.undo].after==3)
local u1,u2=B.rows[#B.rows-2].uid,B.rows[#B.rows-1].uid
check(B:history(false,treeReceipt) and rows()==ownedBefore+3)
check(B:history(true,treeReceipt) and rows()==ownedBefore+6)
check(B:select(bush));check(B:command({op=28}) and B.scatter==3);check(B:command({op=28}) and B.scatter==5);check(B:command({op=28}) and B.scatter==7);check(B:command({op=28}) and B.scatter==0)
vars.at18_action=5;vars.at18_panel=0;vars.at18_valid=0;vars.at18_px=240000;vars.at18_py=240000;vars.at18_pz=25000;vars.at18_dx=1000000;vars.at18_dy=0;vars.at18_dz=0
aimId=next(uidrow(u1).owned);browseTick(90,25,u1)
check(vars.at18_ack==vars.at18_seq and vars.at18_result==1 and #B.groupSelection==1)
vars.at18_tick=91;B:poll();check(#B.groupSelection==1)
browseTick(92,25,u1);check(#B.groupSelection==0)
vars.at18_action=0;vars.at18_valid=1;vars.at18_panel=0
check(choose(u1) and choose(u2));check(#B.groupSelection==2)
local old1,old2=uidrow(u1),uidrow(u2)
vars.at18_panel=1;browseTick(93,26);check(vars.at18_result==1 and B.group and #B.group.items==2);vars.at18_panel=0;check(B:command({op=5,arg=1}))
w=previewPlace(260,260);check(#B.shown==2)
local dx,dy=old2.x-old1.x,old2.y-old1.y
check(math.abs(B.shown[2].x-B.shown[1].x-(dx*math.cos(B.yaw)-dy*math.sin(B.yaw)))<.001)
check(math.abs(B.shown[2].y-B.shown[1].y-(dx*math.sin(B.yaw)+dy*math.cos(B.yaw)))<.001)
failStore=true;check(not B:command(w));failStore=false
check(B:command(w));check(rows()==ownedBefore+8 and #B.undo[#B.undo].after==2 and uidrow(u1)==old1)
local cpReceipt=B.receipt
check(B:history(false,cpReceipt) and rows()==ownedBefore+6)
check(B:history(true,cpReceipt) and rows()==ownedBefore+8)
check(choose(u1) and choose(u2));check(B:command({op=27,panel=1}))
w=previewPlace(280,280);check(B:command(w));local mvReceipt=B.receipt
check(rows()==ownedBefore+8 and uidrow(u1).x==280 and uidrow(u2).x~=old2.x)
check(B:history(false,mvReceipt) and uidrow(u1).x==old1.x)
check(B:history(true,mvReceipt) and uidrow(u1).x==280)
-- Group containing a path: same terrain/bounds checks as line placement.
local pathUid
for _,r in ipairs(B.rows) do if r.i==path then pathUid=r.uid;break end end
check(pathUid~=nil);check(B:select(path));check(choose(pathUid))
check(B:command({op=26,panel=1}))
groundHook=function(p) return p.y>300.2 and 21 or 20 end
check(not B:preview({x=300,y=300,z=20},false,nil));groundHook=nil
w=previewPlace(300,300);local oldCount=rows();diskBefore=store[B.tag]
pathBoundsBad=true;check(not B:command(w));pathBoundsBad=false
check(rows()==oldCount and store[B.tag]==diskBefore)
check(B:command(w));check(rows()==oldCount+1 and #B:maskSnapshot()==maskBefore+4)
check(B:history(false,B.receipt) and rows()==oldCount and #B:maskSnapshot()==maskBefore+3)
-- World reload: persist exact IDs/positions; recreate path masks from actual bounds.
local finalScene=store[B.tag];local finalCount=rows()
B:stop();for _,r in ipairs(B.rows) do B:remove(r) end
B.rows={};B.loaded=false;B.locked=false;B.retiring={};B:load()
check(B.loaded and rows()==finalCount and uidrow(u1).x==280 and store[B.tag]==finalScene)
check(#B:maskSnapshot()==maskBefore+3 and #(B.groupSelection or {})==0);pump();check(#delivered==maskBefore+3)
print("PASS Alpha19 Scene: category migration, paths with actual measured bounds, slope rejection, mask undo/redo and reload; scatter 3/5/7, atomic second-spawn and save failure; group rigid rotate/copy/move, identity, grouped undo/redo and reload")

-- Corrupt scene refuses writes and restore, without deleting saved data.
B.rows={};B.loaded=false;B.locked=false;store[B.tag]="AT18SC1;bad";B:load();check(B.locked and not B.loaded and store[B.tag]=="AT18SC1;bad")
print("PASS: actual Lua backend, house proxy count="..count..", placement/move/delete, grouped fence undo/redo, save backup/rollback, grid/search, replay, session ACK/dedup/expiry, corruption; grass footprint, brush/restore history, native snapshot ACK, profile failure/reload")
