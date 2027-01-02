-- Architect Alpha18: append to the user's existing 1.4/1.5 builder Lua.
-- All entities are spawned through the already available Mercenaries backend.
-- No new native physics calls; original terrain profile and legacy buildings unchanged.
-- ARCHITECT_ALPHA18_BRIDGE_V1
-- ARCHITECT_ALPHA18_REV7
-- ARCHITECT_ALPHA19_SCENE_V2
do
local A=assert(Architect,"Architect backend absent")
local B={rows={},undo={},redo={},session=0,lastTick=-1,quiet=0,seen=0,active=false,
  grid=1,offset=0,yaw=0,query="",cursor=1,index=1,nextId=1,loaded=false,locked=false}
Architect18=B
local MAX=150
local MAX_HISTORY=256
B.historySerial=0;B.receipt=0
local function log(s) System.LogAlways("[Architect18] "..tostring(s)); B.note=tostring(s) end
local function cv(k) local ok,v=pcall(System.GetCVar,"at18_"..k); return ok and tonumber(v) or nil end
local function set(k,v)
 if cv(k)==v then return true end
 local ok=pcall(System.SetCVar,"at18_"..k,v)
 if ok and cv(k)==v then return true end
 ok=pcall(System.SetCVar,"at18_"..k,tostring(v))
 return ok and cv(k)==v
end
-- Publish a receipt before ACK, and retry only the output fields (never
-- the scene mutation). This uses the same verified numeric CVar branch.
function B:ack(seq,result,reason,receipt)
 if set("receipt",receipt) and set("reason",reason) and set("result",result) and set("ack",seq) then self.pendingAck=nil;return true end
 self.pendingAck={seq=seq,result=result,reason=reason,receipt=receipt,tries=(self.pendingAck and self.pendingAck.tries or 0)+1}
 return false
end
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<100000 end
local function pos(x,y,z) return {x=x,y=y,z=z} end
local function clone(r) return {uid=r.uid,i=r.i,x=r.x,y=r.y,z=r.z,a=r.a} end
local function eq(a,b) return a and b and a.uid==b.uid and a.i==b.i and a.x==b.x and a.y==b.y and a.z==b.z and a.a==b.a end
local function modelok(i)
 local c=A.catalog[i]
 if not c or c[5] or type(c[1])~="string" or type(c[2])~="string" then return false end
 -- Reject bare house shells and unqualified assemblies. Use existing physical
 -- Homestead kits and Estate box-collision path, other static props are TEST.
 if c[6]=="building12" then return c[4]=="Estate Houses" or c[4]=="Estate Utility" end
 if c[4]=="Houses" or c[4]=="Complete Houses TEST" or c[4]=="Complete Workshops TEST" or c[4]=="Legacy" then return false end
 return c[6]~=nil or c[4]=="Fences" or c[4]=="Wells" or c[4]=="Furniture" or c[4]=="Interior" or c[4]=="Yard" or c[4]=="Farm" or c[4]=="Garden" or c[4]=="Paths" or c[4]=="Trees"
end
-- Only paths and vegetation already in the existing model allowlist.
local function straightpath(c)
 return c and not c[5] and not c[6] and c[4]=="Paths" and c[1]:match("^soil_path_[a-g]$")~=nil
end
local function vegetation(c)
 return c and not c[5] and not c[6] and (c[4]=="Trees" or c[4]=="Garden") and
  (c[2]:find("objects/natural/vegetation/trees/",1,true)==1 or c[2]:find("objects/natural/vegetation/bushes/",1,true)==1)
end
local function bush(c) return vegetation(c) and c[2]:find("/bushes/",1,true)~=nil end
local function stone(c)
 return c and not c[5] and not c[6] and c[2]:find("objects/manmade/common_decorations/ground_deco/stones/",1,true)==1
end
-- Same GetLocalBBox API previously used by smart fences. Only accept a narrow,
-- elongated, bounded straight segment. A square/invalid/huge mesh is not a road.
local function pathbox(e)
 if not e or not e.GetLocalBBox then return nil end
 local ok,lo,hi=pcall(e.GetLocalBBox,e)
 if not ok or type(lo)~="table" or type(hi)~="table" then return nil end
 for _,k in ipairs({"x","y","z"}) do if not finite(lo[k]) or not finite(hi[k]) or hi[k]<lo[k] or (k~="z" and hi[k]==lo[k]) then return nil end end
 local x,y=hi.x-lo.x,hi.y-lo.y
 if math.min(x,y)<.66 or math.max(x,y)>30 or math.max(x,y)<1.25*math.min(x,y) or hi.z-lo.z>2 then return nil end
 if math.abs(lo.x+hi.x)>30 or math.abs(lo.y+hi.y)>30 or math.abs(lo.z)>.30 then return nil end
 return {length=math.max(x,y),axis=y>x and math.pi/2 or 0,cx=(lo.x+hi.x)/2,cy=(lo.y+hi.y)/2,hx=x/2,hy=y/2,cz=lo.z}
end
local function signature(i)
 local c=A.catalog[i]; if not c then return 0 end
 local s=table.concat({tostring(c[1]),tostring(c[2]),tostring(c[3]),tostring(c[6])},"|")
 local h=1
 for j=1,#s do h=(h*131+s:byte(j))%2147483647 end
 for _,p in ipairs((A.buildingParts or {})[i] or {}) do
  for _,v in ipairs(p) do local q=tostring(v);for j=1,#q do h=(h*131+q:byte(j))%2147483647 end end
 end
 return h
end
local function cost(r)
 if r.owned then local n=0;for _ in pairs(r.owned) do n=n+1 end;return n end
 local c=A.catalog[r.i] or {}; local p=(A.buildingParts or {})[r.i]
 if p then return #p+200 end
 if c[6]=="home" or c[6]=="empty" then return 150 end
 if c[6]=="wall" or c[6]=="short" then return 24 end
 if c[6]=="well" or c[6]=="fence" or c[6]=="bed" then return 16 end
 return 1
end
local function valid(r)
 return type(r.uid)=="number" and r.uid>=1 and r.uid<=1000000000 and r.uid%1==0 and
 modelok(r.i) and finite(r.x) and finite(r.y) and finite(r.z) and finite(r.a) and
 r.x>=0 and r.x<4096 and r.y>=0 and r.y<4096 and r.z>-500 and r.z<2000 and math.abs(r.a)<=7
end
local function serialize(rows)
 local out={"AT18SC1"}
 for _,r in ipairs(rows) do assert(valid(r),"invalid record")
  out[#out+1]=string.format("%d,%d,%.5f,%.5f,%.5f,%.6f,%d",r.uid,r.i,r.x,r.y,r.z,r.a,signature(r.i))
 end
 return table.concat(out,";")
end
local function decode(s)
 if s==nil or s=="" or s=="-" then return {},1 end
 if type(s)~="string" or #s>65536 or s:sub(1,7)~="AT18SC1" then return nil end
 if s=="AT18SC1" then return {},1 end
 if s:sub(8,8)~=";" or s:sub(-1)==";" or s:find(";;",1,true) then return nil end
 local out,ids,max={}, {},0
 for token in s:sub(9):gmatch("[^;]+") do
  local uid,i,x,y,z,a,h=token:match("^(%d+),(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+),(%d+)$")
  local r={uid=tonumber(uid),i=tonumber(i),x=tonumber(x),y=tonumber(y),z=tonumber(z),a=tonumber(a)}
  if not valid(r) or signature(r.i)~=tonumber(h) or ids[r.uid] or #out>=MAX then return nil end
  ids[r.uid]=true;max=math.max(max,r.uid);out[#out+1]=r
 end
 return out,max+1
end
local function getstore(tag)
 local ok,s=pcall(function() return mercenaries:LoadString(tag) end)
 if not ok then return false end
 if s==nil or s=="" or s=="-" then return true,"AT18SC1" end
 return type(s)=="string",s
end
local function putstore(tag,s)
 local ok=pcall(function() assert(not mercenaries.UninstallScrubbed,"storage disabled");mercenaries:SaveString(tag,s) end)
 local good,t=getstore(tag)
 return ok and good and t==s
end
function B:save(rows)
 local new=serialize(rows)
 local ok,old=getstore(self.tag)
 if not ok or old~=self.disk then self.locked=true;log("SAVE external change; locked");return false end
 if new==old then return true end
 if not putstore(self.tag.."_backup",old) then log("SAVE backup refused");return false end
 if not putstore(self.tag,new) then
  if not putstore(self.tag,old) then self.locked=true;log("SAVE recovery ambiguous; locked") else log("SAVE failed; old scene restored") end
  return false
 end
 self.disk=new;log("SAVE ok rows="..#rows);return true
end
local function entities(r)
 local ids={}
 if r.id then ids[#ids+1]=r.id end
 for _,list in ipairs({r.ids or {},r.estateDoorHosts or {},r.hidden or {}}) do for _,id in ipairs(list) do ids[#ids+1]=id end end
 return ids
end
function B:own(r)
 r.owned={}
 local ids=entities(r);local complete=#ids>0
 for _,id in ipairs(ids) do
  local e=System.GetEntity(id)
  if e then r.owned[id]=e else complete=false end
 end
 return complete and next(r.owned)~=nil
end
function B:live(r)
 if not r.owned or not next(r.owned) then return false end
 for id,e in pairs(r.owned) do if System.GetEntity(id)~=e then return false end end
 return true
end
-- Only retire entities whose object identity we captured at spawn. The engine
-- may defer deletion to the next frame. Never issue a second delete on a reused ID.
B.retiring={}
function B:drain()
 for id,q in pairs(self.retiring) do
  if System.GetEntity(id)~=q.e then self.retiring[id]=nil
  else
   q.age=q.age+1
   if q.age==5 or q.age==15 then pcall(System.RemoveEntity,id) end
   if q.age>=30 then self.locked=true;self.retiring[id]=nil;log("REMOVE unresolved uid="..q.uid.." id="..tostring(id)) end
  end
 end
end
function B:remove(r)
 local ok=true
 local function retire(id,e)
  if not e or self.retiring[id] then return end
  local current=System.GetEntity(id)
  if current==e then
   pcall(System.RemoveEntity,id)
   if System.GetEntity(id)==e then self.retiring[id]={e=e,age=0,uid=r.uid} end
  elseif current~=nil then ok=false end
 end
 for _,id in ipairs(r.estateDoorHosts or {}) do retire(id,(r.owned or {})[id]) end
 for id,e in pairs(r.owned or {}) do if System.GetEntity(id)==e then retire(id,e) end end
 if not ok then log("REMOVE reused ID skipped") end
 return ok
end
function B:spawn(r,staged)
 local legacy=A.records
 local all={}
 for _,list in ipairs({legacy,self.rows,staged or {}}) do for _,v in ipairs(list) do all[#all+1]=v end end
 local budget=cost(r);for _,v in ipairs(all) do budget=budget+cost(v) end
 if budget>1200 then log("Entity budget exceeded");return false end
 A.records=all
 local ok,res=pcall(A.spawn,A,r)
 A.records=legacy
 local owned=self:own(r)
 if not ok or not res or not owned then
  self:remove(r)
  if not ok then self.locked=true;log("SPAWN exception; locked: "..tostring(res)) else log("SPAWN refused") end
  return false
 end
 -- The existing Estate backend only succeeds when all physical box entities
 -- were created. Do not silently accept a visual-only shell.
 if A.catalog[r.i][6]=="building12" and #(r.hidden or {})==0 then self:remove(r);log("No Estate colliders; refused");return false end
 -- The committed entity provides the actual local bounds; masks are derived
 -- from saved transforms + remeasured bounds on every restore, never ghost IDs.
 if straightpath(A.catalog[r.i]) and r.id then
  r.pathBox=pathbox(System.GetEntity(r.id));if not r.pathBox then log("Path bounds unavailable; automatic path mask skipped uid="..r.uid) end
 end
 log("SPAWN uid="..r.uid.." item="..r.i.." entities="..#entities(r).." proxy="..#(r.hidden or {}))
 return true
end
-- Rev2: no changes to legacy terrain or construction save format. A separate
-- per-world key stores ordered manual discs; automatic masks are derived ONLY
-- from committed, owned buildings. Restoring a manual disc never clears a house.
local MAX_GRASS=256
local function int(n) return type(n)=="number" and n==n and n%1==0 end
local function mm(n) return math.floor(n*1000+.5) end
local function grassvalid(w)
 return #w==7 and (w[1]==2 or w[1]==3) and int(w[2]) and w[2]>=0 and w[2]<4096000
  and int(w[3]) and w[3]>=0 and w[3]<4096000 and int(w[4]) and w[4]>=-500000 and w[4]<=2000000
  and int(w[5]) and w[5]>=1000 and w[5]<=16000 and w[5]==w[6] and w[7]==0
end
local function grassencode(rows)
 local out={"AT18GR1"}
 for _,w in ipairs(rows) do assert(grassvalid(w),"bad grass record");out[#out+1]=table.concat(w,",") end
 return table.concat(out,";")
end
local function grassdecode(s)
 -- getstore normalizes an absent key to AT18SC1; only absence/empty accepted.
 if s=="AT18GR1" or s=="AT18SC1" then return {} end
 if type(s)~="string" or #s>65536 or s:sub(1,8)~="AT18GR1;" or s:sub(-1)==";" or s:find(";;",1,true) then return nil end
 local out={}
 for token in s:sub(9):gmatch("[^;]+") do
  local a,b,c,d,e,f,g=token:match("^(%d+),(%d+),(%d+),(%-?%d+),(%d+),(%d+),(%d+)$")
  local w={tonumber(a),tonumber(b),tonumber(c),tonumber(d),tonumber(e),tonumber(f),tonumber(g)}
  if not grassvalid(w) or #out>=MAX_GRASS then return nil end;out[#out+1]=w
 end
 return out
end
local function copylist(rows)
 local out={};for _,w in ipairs(rows) do out[#out+1]=w end;return out
end
local function gc(k) local ok,v=pcall(System.GetCVar,"at18g_"..k);return ok and tonumber(v) or nil end
-- WHGame System.SetCVar has a numeric (float->integer) branch and a
-- string branch. Use the numeric branch for the exact bounded wire values.
local WIRE_LIMIT=16000000
local function gs(k,v)
 if not int(v) or math.abs(v)>WIRE_LIMIT then return false end
 if gc(k)==v then return true end
 local ok=pcall(System.SetCVar,"at18g_"..k,v)
 if ok and gc(k)==v then return true end
 -- Compatibility fallback for script bindings that only accept strings.
 ok=pcall(System.SetCVar,"at18g_"..k,string.format("%d",v))
 return ok and gc(k)==v
end
local function checksum(epoch,serial,rev,total,offset,rows)
 local h=17
 local function append(v) h=(h*31+v%65521)%65521 end
 for _,v in ipairs({epoch,serial,rev,total,offset}) do append(v) end
 for _,w in ipairs(rows) do for _,v in ipairs(w) do append(v) end end
 return h
end
function B:grassStatus(state,count)
 gs("lua_state",state);if count then gs("lua_count",count) end
end
function B:grassLoad()
 self.grassTag=self.tag.."_grass_v1";self.grassRows={};self.grassLocked=false
 local ok,s=getstore(self.grassTag);local rows=ok and grassdecode(s)
 if not rows then self.grassLocked=true;log("GRASS profile invalid; manual brush locked")
 else self.grassRows=rows;self.grassDisk=s;log("GRASS restored records="..#rows) end
 self.grassDirty=true
end
function B:grassSave(rows)
 if self.grassLocked or not self.loaded or A:level()~=self.map or #rows>MAX_GRASS then return false end
 local old=self.grassDisk;local ok,s=getstore(self.grassTag)
 if not ok or s~=old then self.grassLocked=true;log("GRASS external profile change; locked");return false end
 local new=grassencode(rows)
 if new==old then return true end
 if not putstore(self.grassTag.."_backup",old) then log("GRASS backup refused");return false end
 if not putstore(self.grassTag,new) then
  if not putstore(self.grassTag,old) then self.grassLocked=true;log("GRASS storage recovery ambiguous; locked") end
  return false
 end
 self.grassDisk=new;self.grassRows=rows;self.grassDirty=true;return true
end
function B:record(t)
 self.historySerial=self.historySerial+1;t.id=self.historySerial
 self.undo[#self.undo+1]=t
 if #self.undo>MAX_HISTORY then table.remove(self.undo,1) end
 self.redo={};self.receipt=t.id
end
function B:grassStroke(w,restore)
 if not self.loaded or self.locked or self.grassLocked or w.valid~=1 then
  self:grassStatus(-10);log("GRASS brush refused: profile, scene or target invalid");return false
 end
 local epoch=gc("epoch")
 if not int(epoch) or epoch<=0 then self:grassStatus(-11);log("GRASS brush refused: native lane unavailable");return false end
 -- Saving a desired mask is independent of an earlier transfer. Keep the
 -- desired state durable and let the bounded sender deliver the newest state.
 local r=w.arg
 if not int(r) or r<1 or r>16 then return false end
 local v={restore and 3 or 2,w.x,w.y,w.z,r*1000,r*1000,0}
 if not grassvalid(v) then return false end
 local before=copylist(self.grassRows);local after=copylist(before)
 -- Repeated identical stamps do not consume history or disk.
 local last=after[#after];if last and table.concat(last,",")==table.concat(v,",") then return true end
 -- A restore disc fully covering an older disc can remove it. Only manual
 -- entries are compacted, in chronological order; house exclusions dominate.
 if restore then
  local keep={}
  for _,q in ipairs(after) do
   local dx,dy=q[2]-v[2],q[3]-v[3]
   if math.sqrt(dx*dx+dy*dy)+q[5]>v[5] then keep[#keep+1]=q end
  end
  after=keep
  -- If nothing can still overlap, a restore record is unnecessary.
  local overlap=false
  for _,q in ipairs(after) do if q[1]==2 and (q[2]-v[2])^2+(q[3]-v[3])^2<(q[5]+v[5])^2 then overlap=true;break end end
  if overlap then after[#after+1]=v end
 else after[#after+1]=v end
 if #after>MAX_GRASS then log("Grass brush capacity; restore areas to free slots");return false end
 if grassencode(before)==grassencode(after) then return true end
 if not self:grassSave(after) then self:grassStatus(-12);log("Grass save refused");return false end
 self:record({grassBefore=before,grassAfter=after});log("GRASS brush saved rows="..#after);return true
end
local function footprint(r)
 local c=A.catalog[r.i];if not c then return nil end
 local ox,oy,oz,hx,hy,yaw=0,0,0,nil,nil,r.a
 if c[6]=="building12" then
  local p=(A.buildingParts or {})[r.i];p=p and p[1]
  -- Exact measured floor proxy 310 from the user's CGF (not roof/eaves).
  if not p or p[1]~=c[2] or
    math.abs(p[5])>.0001 or math.abs(p[6])>.0001 or math.abs(p[8]-1)>.0001 or math.abs(p[9]-1)>.0001 or math.abs(p[10]-1)>.0001 then return nil end
  yaw=r.a+p[7]
  local x,y,z=.00555,.44223,-.10348
  hx,hy=6.03456/2,12.60838/2
  if c[1]~="house_1s_2r_a" then
   -- arch14Data is local in the SAME chunk as this suffix in the PAK.
   local data=arch14Data and arch14Data[c[1]]
   local l,b,h,t=math.huge,math.huge,-math.huge,-math.huge
   local count=0
   for _,v in ipairs(data and data.boxes or {}) do
    if v[6]>=1 and math.min(v[4],v[5])<1.2 and v[3]-v[6]/2<1.1 then
     count=count+1;l=math.min(l,v[1]-v[4]/2);h=math.max(h,v[1]+v[4]/2)
     b=math.min(b,v[2]-v[5]/2);t=math.max(t,v[2]+v[5]/2)
    end
   end
   if count<3 or h-l<2 or t-b<2 or h-l>40 or t-b>40 then log("GRASS no qualified perimeter "..c[1]);return nil end
   x,y,z=(l+h)/2,(b+t)/2,0;hx,hy=(h-l)/2-.12,(t-b)/2-.12
  end
  ox=p[2]*math.cos(r.a)-p[3]*math.sin(r.a)+x*math.cos(yaw)-y*math.sin(yaw)
  oy=p[2]*math.sin(r.a)+p[3]*math.cos(r.a)+x*math.sin(yaw)+y*math.cos(yaw)
  oz=p[4]+z
 elseif straightpath(c) and r.pathBox then
  local b=r.pathBox;ox=b.cx*math.cos(r.a)-b.cy*math.sin(r.a);oy=b.cx*math.sin(r.a)+b.cy*math.cos(r.a)
  -- Conservative rectangular footprint, inset to leave neighbouring grass.
  hx,hy=b.hx-(b.axis==0 and 0 or .08),b.hy-(b.axis==0 and .08 or 0);oz=0
  if hx<.25 or hy<.25 then return nil end
 elseif c[6]=="home" or c[6]=="empty" then
  -- Existing cabin kit wall extents, same local transform as collision code.
  local lx,ly,hx0,hy0=math.huge,math.huge,-math.huge,-math.huge
  for _,w in ipairs(mercenaries.CampHouseWalls or {}) do
   if not(finite(w.ax) and finite(w.ay) and finite(w.bx) and finite(w.by)) then return nil end
   lx=math.min(lx,w.ax,w.bx);ly=math.min(ly,w.ay,w.by);hx0=math.max(hx0,w.ax,w.bx);hy0=math.max(hy0,w.ay,w.by)
  end
  if not finite(lx) or hx0-lx<.5 or hy0-ly<.5 or hx0-lx>30 or hy0-ly>30 then return nil end
  local x,y=(lx+hx0)/2,(ly+hy0)/2
  local p=mercenaries:HouseLocalToWorld(pos(r.x,r.y,r.z),r.a,x,y,0)
  ox,oy,oz=p.x-r.x,p.y-r.y,p.z-r.z;hx,hy=(hx0-lx)/2,(hy0-ly)/2
 else return nil end
 if not(finite(ox) and finite(oy) and finite(oz) and finite(hx) and finite(hy)) then return nil end
 local w={1,mm(r.x+ox),mm(r.y+oy),mm(r.z+oz),mm(hx),mm(hy),mm((yaw+math.pi)%(2*math.pi)-math.pi)}
 if w[2]<0 or w[2]>=4096000 or w[3]<0 or w[3]>=4096000 or w[4]<-500000 or w[4]>2000000 then return nil end
 return w
end
function B:maskSnapshot()
 local out={}
 if self.loaded and A:level()==self.map then
  for _,r in ipairs(self.rows) do
   -- rows contains only committed/restored records. Streaming one door or
   -- collision proxy out of range must not remove the house's mask.
   local ok,w=pcall(footprint,r)
   if ok and w then out[#out+1]=w
   elseif not ok then log("GRASS footprint error uid="..tostring(r.uid).." "..tostring(w)) end
  end
  -- Stable order independent of undo/move insertion order.
  table.sort(out,function(a,b) return table.concat(a,",")<table.concat(b,",") end)
  for _,w in ipairs(self.grassRows or {}) do out[#out+1]=w end
 end
 return out
end
function B:grassPoll()
 local epoch=gc("epoch")
 if not int(epoch) or epoch<=0 then self.grassEpoch=nil;self.grassApplied=false;return end
 if self.grassEpoch~=epoch then
  self.grassEpoch=epoch;self.grassDirty=true;self.grassBackoff=0;self.grassTransfer=nil;self.grassApplied=false
  self.grassSerial=math.max(0,gc("ack") or 0,gc("serial") or 0)
  self.grassRevision=math.max(0,gc("revision") or 0)
 end
 if (self.grassBackoff or 0)>0 then self.grassBackoff=self.grassBackoff-1;return end
 -- Do not publish a transient empty scene while save data is loading.
 if not self.loaded or A:level()~=self.map then return end
 if self.cancelJob and self.grassDirty then return end -- send final desired masks once after rollback
 if self.grassDirty then
  self.grassDirty=false;self.grassApplied=false;self.grassRevision=(self.grassRevision or 0)+1
  self.grassTransfer={rows=self:maskSnapshot(),rev=self.grassRevision,offset=0}
  self:grassStatus(1,#self.grassTransfer.rows)
  log("GRASS snapshot revision="..self.grassRevision.." masks="..#self.grassTransfer.rows)
 end
 local t=self.grassTransfer;if not t then return end
 local function retry(state,reason)
  self.grassApplied=false;self.grassTransfer=nil;self.grassDirty=true;self.grassBackoff=8
  self:grassStatus(state,#t.rows);log("GRASS snapshot retry: "..reason)
 end
 if t.wait then
  local ack=gc("ack")
  if ack~=t.wait then
   t.age=(t.age or 0)+1
   if t.age>40 then retry(-21,"ACK timeout serial="..t.wait.." actual="..tostring(ack)) end
   return
  end
  local result,nextOffset=gc("result"),gc("next")
  if result==2 and nextOffset==#t.rows then
   self.grassTransfer=nil;self.grassApplied=true;self:grassStatus(2,#t.rows)
   log("GRASS native snapshot accepted masks="..#t.rows);return
  end
  if result~=1 or nextOffset~=t.offset+math.min(4,#t.rows-t.offset) then
   retry(-22,"native result="..tostring(result).." offset="..tostring(nextOffset));return
  end
  t.offset=nextOffset;t.wait=nil
 end
 local serial=math.max(self.grassSerial or 0,gc("ack") or 0,gc("serial") or 0)+1
 if serial>WIRE_LIMIT or t.rev>WIRE_LIMIT then retry(-24,"wire counter exhausted");return end
 self.grassSerial=serial
 local batch={}
 for i=1,math.min(4,#t.rows-t.offset) do batch[i]=t.rows[t.offset+i] end
 local failed=nil
 local function write(k,v) if not failed and not gs(k,v) then failed=k end end
 write("request_epoch",0);write("revision",t.rev);write("offset",t.offset);write("total",#t.rows)
 for i,w in ipairs(batch) do for j,v in ipairs(w) do write("d"..((i-1)*7+j-1),v) end end
 write("checksum",checksum(epoch,serial,t.rev,#t.rows,t.offset,batch))
 write("request_epoch",epoch);write("serial",serial)
 if not failed then t.wait=serial;t.age=0
 else
  gs("request_epoch",0);retry(-23,"CVar "..failed.." write refused")
 end
end

function B:load()
 if self.loaded or self.locked or not A.ready or not player or not mercenaries or not mercenaries.LoadString then return end
 local level=A:level()
 if level~="trosecko" and level~="kutnohorsko" then return end
 self.map=level;self.tag="ArchitectAlpha18_"..level
 local ok,s=getstore(self.tag);if not ok then self.locked=true;log("LOAD refused");return end
 local rows,nextId=decode(s)
 if not rows then self.locked=true;log("LOAD corrupt or catalog changed; no entities spawned");return end
 self.disk=s; self.nextId=nextId
 local staged={}
 for _,v in ipairs(rows) do
  if not self:spawn(v,staged) then
   for _,r in ipairs(staged) do self:remove(r) end
   self.locked=true;log("RESTORE rolled back; data retained");return
  end
  staged[#staged+1]=v
 end
 self.rows=staged;self.loaded=true;self.legacyRecords=A.records;self:grassLoad();log("RESTORE ok map="..level.." rows="..#staged)
end
-- One transaction = exact removed records + exact new record descriptors.
-- Spawn before touching storage or removing prior entities; undo uses inverse.
function B:transaction(before,after,expectedPath)
 if not self.loaded or self.locked or next(self.retiring) or A:level()~=self.map then return false end
 local remove,keep,ids={},{},{}
 for _,r in ipairs(self.rows) do ids[r.uid]=r end
 for _,r in ipairs(before) do
  local old=ids[r.uid]
  if not eq(old,r) or not self:live(old) or remove[r.uid] then log("Target changed; refused");return false end
  remove[r.uid]=old
 end
 for _,r in ipairs(self.rows) do if not remove[r.uid] then keep[#keep+1]=r end end
 if #keep+#after>MAX then log("Building limit reached");return false end
 local staged={}
 for _,d in ipairs(after) do
  local r=clone(d)
  if not valid(r) or (ids[r.uid] and not remove[r.uid]) then
   for _,v in ipairs(staged) do self:remove(v) end;log("Invalid replacement");return false
  end
  for _,v in ipairs(staged) do if v.uid==r.uid then for _,w in ipairs(staged) do self:remove(w) end;return false end end
  if not self:spawn(r,staged) then for _,v in ipairs(staged) do self:remove(v) end;return false end
  staged[#staged+1]=r
  local expected=expectedPath and (expectedPath.length and expectedPath or expectedPath[r.uid])
  if expected then
   local b=r.pathBox;local ok=b~=nil
   for _,k in ipairs({"length","axis","cx","cy","hx","hy","cz"}) do if not b or math.abs(b[k]-expected[k])>.03 then ok=false end end
   if not ok then for _,v in ipairs(staged) do self:remove(v) end;log("Path actual bounds differ from preview");return false end
  end
 end
 for _,r in ipairs(staged) do keep[#keep+1]=r end
 if not self:save(keep) then for _,r in ipairs(staged) do self:remove(r) end;return false end
 self.rows=keep;self.grassDirty=true
 for _,r in pairs(remove) do self:remove(r) end
 return not self.locked
end
function B:commit(before,after,expectedPath)
 if not self:transaction(before,after,expectedPath) then return false end
 self:record({before=before,after=after});return true
end
function B:history(redo,expected)
 local from,to=redo and self.redo or self.undo,redo and self.undo or self.redo
 local t=from[#from];if not t then log("History empty");return false end
 if expected and expected>0 and t.id~=expected then log("History identity changed");return false end
 local ok
 if t.grassBefore then ok=self:grassSave(redo and t.grassAfter or t.grassBefore)
 else ok=self:transaction(redo and t.before or t.after,redo and t.after or t.before) end
 if ok then table.remove(from);to[#to+1]=t;self.receipt=t.id end
 return ok
end
-- Session baseline survives transport reconnects, but never a world reload.
-- Diff owned UIDs only; pre-existing equivalent objects are not respawned.
function B:beginEdit(epoch)
 if not epoch or epoch<=0 or epoch==self.editEpoch then return end
 self.editEpoch=epoch;self.sessionRows={}
 for _,r in ipairs(self.rows) do self.sessionRows[#self.sessionRows+1]=clone(r) end
 self.sessionGrass=copylist(self.grassRows or {})
 self.undo={};self.redo={};self.historySerial=0;self.receipt=0
 log("SESSION baseline epoch="..epoch.." rows="..#self.sessionRows)
end
function B:cancelEdit(epoch)
 if epoch~=self.editEpoch or not self.sessionRows or self.grassLocked or self.locked then return false end
 if next(self.retiring) then return nil end
 self.undo={};self.redo={}
 local current,baseline={},{ }
 for _,r in ipairs(self.rows) do current[r.uid]=r end
 for _,r in ipairs(self.sessionRows) do baseline[r.uid]=r end
 -- Delete only additions first to release budget; at most one owned
 -- assembly is replaced per Lua tick, never all buildings in one frame.
 for _,r in ipairs(self.rows) do
  if not baseline[r.uid] then if not self:transaction({clone(r)},{}) then return false end;return nil end
 end
 for _,r in ipairs(self.sessionRows) do
  local old=current[r.uid]
  if not eq(old,r) then
   if not self:transaction(old and {clone(old)} or {},{r}) then return false end
   return nil
  end
 end
 if not self:grassSave(copylist(self.sessionGrass)) then log("SESSION partial rollback: grass save refused; retry");return false end
 self.undo={};self.redo={};self:resetPlacement();self.ghostKey=nil
 log("SESSION rollback epoch="..epoch);return true
end
-- Only the existing modelok set is exposed; a catalog is not a new physics whitelist.
local categories={"All","Houses","Barrels","Chests","Furniture","Interior","Fences","Wells","Farm","Yard","Garden","Paths","Trees","Other","Favorites","Recent","Bushes","Stone decor","Straight paths"}
local function category(i)
 local c=A.catalog[i];local n=(c[1].." "..c[2]):lower()
 if c[6]=="building12" or c[6]=="home" or c[6]=="empty" or c[4]=="Estate Houses" or c[4]=="Estate Utility" then return 2 end
 if n:find("barrel",1,true) or n:find("cask",1,true) then return 3 end
 if n:find("chest",1,true) or n:find("trunk",1,true) then return 4 end
 for k=5,13 do if c[4]==categories[k] then return k end end
 return 14
end
local function catalog()
 local out={}
 for i,c in ipairs(A.catalog) do if modelok(i) then out[#out+1]=i end end
 return out
end
local function ref(i) return tostring(i)..":"..signature(i) end
local function unref(token)
 local i,h=token:match("^(%d+):(%d+)$");i=tonumber(i)
 if not i or not modelok(i) or signature(i)~=tonumber(h) then return nil end
 return i
end
local function listEncode(list)
 local out={};for _,i in ipairs(list) do out[#out+1]=ref(i) end;return table.concat(out,",")
end
local function listDecode(raw,max)
 local out,seen={},{}
 if raw=="" then return out end
 if raw:sub(1,1)=="," or raw:sub(-1)=="," or raw:find(",,",1,true) then return nil end
 for token in raw:gmatch("[^,]+") do
  local i=unref(token);if not i or seen[i] or #out>=max then return nil end
  seen[i]=true;out[#out+1]=i
 end
 return out
end
local function contains(list,i) for _,v in ipairs(list) do if v==i then return true end end return false end
function B:catalogLoad()
 if self.catalogMap==self.map then return end
 self.catalogMap=self.map;self.catTag=self.tag.."_catalog_v2";self.catDirty=false;self.catTick=nil
 self.favorites={};self.recent={};self.positions={};self.cat=1;self.query="";self.cursor=1;self.lastIndex=nil
 local ok,raw=getstore(self.catTag);self.catDisk=raw;self.catWritable=ok
 if not ok then return end
 if raw=="AT18SC1" then
  local legacyOk,legacy=getstore(self.tag.."_catalog_v1")
  if not legacyOk or legacy=="AT18SC1" then return end
  raw=legacy -- copy on next real preference save, leave old key unchanged
 end
 if #raw>8192 then self.catWritable=false;return end
 local c,selected,fav,rec,positions=raw:match("^AT18CAT1;(%d+);([^;]*);([^;]*);([^;]*);([^;]*)$")
 c=tonumber(c)
 local f=fav and listDecode(fav,64);local r=rec and listDecode(rec,20)
 local last=selected and selected~="" and unref(selected) or nil
 local posmap={}
 if positions then
  for token in positions:gmatch("[^,]+") do
   local k,v=token:match("^(%d+)=(.+)$");k=tonumber(k);v=v and unref(v)
   if not k or k<1 or k>#categories or not v or posmap[k] then positions=nil;break end
   posmap[k]=v
  end
 end
 if not c or c<1 or c>#categories or not f or not r or not positions or (selected~="" and not last) then
  self.catWritable=false;log("CATALOG preferences invalid or catalog changed; left intact");return
 end
 self.cat=c;self.lastIndex=last;self.favorites=f;self.recent=r;self.positions=posmap
end
function B:catalogSave()
 if not self.catDirty or not self.catWritable or self.catalogMap~=A:level() or self.legacyRecords~=A.records then return end
 local positions={}
 for k=1,#categories do local i=self.positions[k];if i then positions[#positions+1]=k.."="..ref(i) end end
 local raw=table.concat({"AT18CAT1",self.cat,self.lastIndex and ref(self.lastIndex) or "",listEncode(self.favorites),listEncode(self.recent),table.concat(positions,",")},";")
 local ok,old=getstore(self.catTag)
 if not ok or old~=self.catDisk then self.catWritable=false;log("CATALOG preferences changed externally; left intact");return end
 if raw~=old and not putstore(self.catTag,raw) then
  self.catWritable=false;log("CATALOG preferences save refused; scene unaffected");return
 end
 self.catDisk=raw;self.catDirty=false
end
function B:remember()
 local i=self.matches and self.matches[self.cursor]
 if i and self.query=="" then self.positions[self.cat]=i end
 self.catDirty=true
end
function B:search(preferred)
 self.matches={}
 local candidates=self.cat==15 and self.favorites or self.cat==16 and self.recent or self.catalog
 local query=self.query:lower()
 for _,i in ipairs(candidates) do local info=self.catalogInfo[i]
  if info and (self.cat==1 or self.cat==15 or self.cat==16 or self.cat==info.cat or (self.cat==17 and info.bush) or (self.cat==18 and info.stone) or (self.cat==19 and info.path)) and
    info.search:find(query,1,true) then self.matches[#self.matches+1]=i end
 end
 self.cursor=math.max(1,math.min(self.cursor,#self.matches))
 if preferred then for j,i in ipairs(self.matches) do if i==preferred then self.cursor=j;break end end end
end
function B:changeCategory(arg)
 self:remember()
 self.cat=arg>=101 and math.max(1,math.min(#categories,arg-100)) or (self.cat-1+(arg<0 and -1 or 1))%#categories+1
 self.cursor=1;self:search(self.positions[self.cat]);self:remember()
end
function B:favorite()
 local i=self.matches[self.cursor];if not i then return false end
 for j,v in ipairs(self.favorites) do if v==i then table.remove(self.favorites,j);self:search(i);self:remember();return true end end
 if #self.favorites>=64 then log("Favorites limit 64");return false end
 table.insert(self.favorites,1,i);self:search(i);self:remember();return true
end
function B:recentChoice(i)
 for j,v in ipairs(self.recent) do if v==i then table.remove(self.recent,j);break end end
 table.insert(self.recent,1,i);if #self.recent>20 then table.remove(self.recent) end
 self:remember()
end
function B:resetPlacement()
 self.group=nil;self.groupSelection={};self.scatter=0;self.scatterRadius=self.scatterRadius or 4
 self.shown=nil;self.browseShown=nil;self.previewKey=nil
 self.anchor=nil;self.moving=nil;self.line=false
end
function B:select(i)
 if not modelok(i) then return false end
 if self.lastIndex~=i then self.catDirty=true end
 self:resetPlacement();self.lastIndex=i;self.index=i;self.yaw=0;self.offset=0
 log("SELECT "..i.." "..A.catalog[i][1]);return true
end
function B:step(d)
 for j,i in ipairs(self.catalog) do if i==self.index then return self:select(self.catalog[(j-1+d)%#self.catalog+1]) end end
end
function B:stop()
 if self.active then self:catalogSave() end
 self.catalogOpen=false;self.browseShown=nil;self.previewBuildTick=nil;self.failedGhost=nil;self.previewReason=0
 self.waitRemoval=nil;self.cancelJob=nil;self.pendingAck=nil;self.shown=nil;self.aimUid=0;self.previewState=0;self.group=nil;self.groupSelection={};self.scatter=0;self.pathGeometry={}
 -- Old ASI has no protocol CVar; this is just feature negotiation.
 if cv("protocol")~=nil then set("protocol",0) end
 local wasActive=self.active
 if self.active then
  self.savedYaw=self.yaw;self.savedOffset=self.offset;self.savedLine=self.line
  self.active=false;
  if A.spec==self.spec then pcall(A.stop,A) end
  A.nativeActive=false
  self.spec=nil;self.ghostKey=nil;self.anchor=nil;self.moving=nil;self.line=false
  log("Editor closed")
 end
 if wasActive then set("preview",0);set("preview_reason",0);set("aim_uid",0);set("ready",0) end
end
function B:start(epoch)
 if not self.loaded or self.locked or not player or not mercenaries or mercenaries.ActivePlacement or mercenaries.WallBuildActive or (mercenaries.BL and mercenaries.BL.placing) then return false end
 self.catalog=catalog();if #self.catalog==0 then return false end
 self.catalogInfo={}
 for _,i in ipairs(self.catalog) do local c=A.catalog[i];self.catalogInfo[i]={cat=category(i),search=(c[1].." "..c[4].." "..c[2]):lower(),bush=bush(c),stone=stone(c),path=straightpath(c)} end
 local resume=epoch and epoch>0 and epoch==self.editEpoch
 self:catalogLoad();self:search(self.query=="" and self.positions[self.cat] or nil)
 local preferred
 for _,i in ipairs(self.catalog) do if A.catalog[i][6]=="building12" and A.catalog[i][1]=="house_1s_2r_a" then preferred=i;break end end
 self:select(modelok(self.lastIndex or 0) and self.lastIndex or preferred or self.catalog[1])
 if resume then self.yaw=self.savedYaw or 0;self.offset=self.savedOffset or 0;self.line=self.savedLine or false end
 self.hiddenGhost=false;self.active=true;A.nativeActive=true;self.previewBuildTick=nil;self.browseShown=nil;self.previewReason=0
 self.shown=nil;self.ghostKey=nil;self.previewKey=nil;self.aimUid=0;self.previewState=0;set("preview",0);set("aim_uid",0);set("preview_reason",0);set("preview_cpu_ms",-1);set("preview_build_serial",self.buildSerial or 0)
 A:installInputGuard()
 self.spec={parts={},info={already="Architect18",cancelled="",raised="",aim="",blocked="",limit=""},atMax=function() return false end,
   confirm=function() end,onCancel=function() B:stop() end}
 A.spec=self.spec;mercenaries.ActivePlacement=self.spec
 A:ensureHUD()
 if not A.hudId then self:stop();log("HUD missing; construction refused");return false end
 if cv("protocol")~=nil then set("protocol",19) end
 log("Editor ready, catalog="..#self.catalog);return true
end
local function ray(p,d,n,flags,ghost)
 local hits={}
 local ignore=ghost and mercenaries.GhostParts and mercenaries.GhostParts[1] and mercenaries.GhostParts[1].ent
 -- Ghost is the old nonphysical preview; pass its ID as secondary skip when available.
 local ok,count=pcall(Physics.RayWorldIntersection,p,d,n,flags,player.id,ignore and ignore.id or nil,hits)
 if ok and type(count)=="number" and count>0 then return hits[1] end
end
local function ground(p)
 local h=ray(pos(p.x,p.y,p.z+12),pos(0,0,-40),1,ent_terrain or 1)
 if h and h.pos and finite(h.pos.z) then return h.pos.z end
end
local function snap(p,step)
 if step==0 then return p end
 return pos(math.floor(p.x/step+.5)*step,math.floor(p.y/step+.5)*step,p.z)
end
function B:target(w)
 if w.valid~=1 then return nil end
 local p=snap(pos(w.x/1000,w.y/1000,w.z/1000),self.grid)
 local z=ground(p);if not z or math.abs(z-p.z)>5 then return nil end
 p.z=z;return p
end
-- Exact intersections against the same measured boxes used to build the
-- Estate colliders. No guess at a house radius and no deletion of legacy IDs.
local function boxhit(p,d,b)
 local lo,hi=0,60
 for i,k in ipairs({"x","y","z"}) do
  local h=b[i+3]/2+.003; local q=p[k]-b[i];local v=d[k]
  if math.abs(v)<1e-8 then if math.abs(q)>h then return nil end
  else
   local a,c=(-h-q)/v,(h-q)/v;if a>c then a,c=c,a end
   lo=math.max(lo,a);hi=math.min(hi,c);if lo>hi then return nil end
  end
 end
 return lo
end
function B:aim(w)
 local p=pos(w.px/1000,w.py/1000,w.pz/1000)
 local d=pos(w.dx/1000000,w.dy/1000000,w.dz/1000000)
 local len=math.sqrt(d.x*d.x+d.y*d.y+d.z*d.z)
 if len<.98 or len>1.02 then return nil end
 local h=ray(p,pos(d.x*60,d.y*60,d.z*60),1,7,true)
 local e=h and h.entity
 local id=e
 if type(e)=="table" or type(e)=="userdata" then
  local ok,value=pcall(function() return e.id end);id=ok and value or e
 end
 if not id and h then id=h.entityId or h.entityid end
 if id then
  for _,r in ipairs(self.rows) do
   if r.owned and r.owned[id] then
    if self:live(r) then return r end
    log("Target changed: assembly not fully live");return nil
   end
  end
 end
 -- Respect a nearer physical obstacle. If the engine returned a hit but
 -- no position, do not bypass it. Without any hit, measured owned boxes
 -- can still identify collision proxies whose entity field was not exposed.
 local limit=60
 if h then
  if not h.pos or not finite(h.pos.x) or not finite(h.pos.y) or not finite(h.pos.z) then return nil end
  limit=math.min(60,(h.pos.x-p.x)*d.x+(h.pos.y-p.y)*d.y+(h.pos.z-p.z)*d.z+.06)
 end
 local best,dist=nil,limit
 for _,r in ipairs(self.rows) do
  local c=A.catalog[r.i];local data=c and arch14Data and arch14Data[c[1]]
  local parts=c and (A.buildingParts or {})[r.i];local v=parts and parts[1]
  if data and v and #((r.hidden) or {})>0 and (r.x-p.x)^2+(r.y-p.y)^2+(r.z-p.z)^2<100^2 then
   local ca,sa=math.cos(r.a),math.sin(r.a)
   local ox,oy,oz=r.x+ca*v[2]-sa*v[3],r.y+sa*v[2]+ca*v[3],r.z+v[4]
   local a=r.a+v[7];ca,sa=math.cos(a),math.sin(a)
   local q=pos(ca*(p.x-ox)+sa*(p.y-oy),-sa*(p.x-ox)+ca*(p.y-oy),p.z-oz)
   local u=pos(ca*d.x+sa*d.y,-sa*d.x+ca*d.y,d.z)
   local nearest=dist
   for _,box in ipairs(data.boxes) do
    local t=boxhit(q,u,box);if t and t<nearest then nearest=t end
   end
   if nearest<dist and self:live(r) then best,dist=r,nearest end
  end
 end
 return best
end
local function norm(a) return (a+math.pi)%(2*math.pi)-math.pi end
local GROUP_MAX=8
local GROUP_SPAN=32
local GROUP_COST=480
local function inworld(x,y) return finite(x) and finite(y) and x>=0 and x<4096 and y>=0 and y<4096 end
function B:groupToggle(w)
 if w.action~=5 or w.panel==1 or w.grass==1 or not self.loaded or self.locked or next(self.retiring) then return false end
 local r=self:aim(w)
 if not r or w.arg~=r.uid then log("Target changed: group selection");return false end
 self.groupSelection=self.groupSelection or {}
 for j,q in ipairs(self.groupSelection) do if q.uid==r.uid then table.remove(self.groupSelection,j);log("Group selected="..#self.groupSelection);return true end end
 if #self.groupSelection>=GROUP_MAX then log("Group limit 8");return false end
 self.group=nil;self.moving=nil;self.line=false;self.anchor=nil;self.scatter=0;self.shown=nil;self.previewKey=nil
 self.groupSelection[#self.groupSelection+1]=clone(r);log("Group selected="..#self.groupSelection);return true
end
function B:prepareGroup(move)
 if not self.loaded or self.locked or next(self.retiring) or #((self.groupSelection) or {})<1 then log("Select group objects first");return false end
 local items={};local pivot=self.groupSelection[1];local base=ground(pos(pivot.x,pivot.y,pivot.z))
 if not base then log("Group ground unavailable");return false end
 local parts,estimated=0,0
 for _,r in ipairs(self.groupSelection) do
  local live
  for _,q in ipairs(self.rows) do if q.uid==r.uid then live=q;break end end
  if not eq(live,r) or not self:live(live) then log("Target changed: group source");return false end
  local z=ground(pos(r.x,r.y,r.z))
  if not z or math.abs(r.z-pivot.z)>16 or (r.x-pivot.x)^2+(r.y-pivot.y)^2>GROUP_SPAN^2 then log("Group limit: span or ground");return false end
  parts=parts+#((A.buildingParts or {})[r.i] or {1})
  estimated=estimated+cost(r)
  if parts>128 or estimated>GROUP_COST then log("Group preview / entity budget limit");return false end
  local path=straightpath(A.catalog[r.i]);local bbox=path and live.pathBox or nil
  if path and not bbox then log("Path bounds unavailable; group refused");return false end
  items[#items+1]={record=clone(r),dx=r.x-pivot.x,dy=r.y-pivot.y,dz=r.z-pivot.z,groundDelta=z-base,pathBox=bbox}

 end
 self:resetPlacement()
 self.group={items=items,move=move,zOffset=pivot.z-base};self.yaw=0;self.offset=0
 log((move and "Group move" or "Group copy").." ready count="..#items);return true
end
local function pathGroundOk(geo,x,y,z,a)
 local bx,by=x+geo.cx*math.cos(a)-geo.cy*math.sin(a),y+geo.cx*math.sin(a)+geo.cy*math.cos(a)
 local angle=a+geo.axis
 for _,sign in ipairs({-1,1}) do for _,side in ipairs({-1,1}) do
  local along=sign*geo.length*.48;local cross=side*math.min(geo.hx,geo.hy)*.9
  local gx,gy=bx+along*math.cos(angle)-cross*math.sin(angle),by+along*math.sin(angle)+cross*math.cos(angle)
  if not inworld(gx,gy) then return false end
  local gz=ground(pos(gx,gy,z));if not gz or math.abs(gz-z)>.30 then return false end
 end end
 return true
end
local function groupPoses(self,p)
 local g=self.group;local out={};local ca,sa=math.cos(self.yaw),math.sin(self.yaw)
 for _,v in ipairs(g.items) do
  local x,y=p.x+v.dx*ca-v.dy*sa,p.y+v.dx*sa+v.dy*ca
  local z=p.z+g.zOffset+v.dz+self.offset
  if not inworld(x,y) then return {} end
  -- Exact rigid relative XYZ, not individual re-snapping. Reject dissimilar
  -- destination ground rather than burying/floating parts or breaking floors.
  local groundZ=ground(pos(x,y,p.z+v.groundDelta))
  if not groundZ or math.abs(groundZ-(p.z+v.groundDelta))>.75 then return {} end
  local a=norm(v.record.a+self.yaw)
  if v.pathBox and (math.abs(z-groundZ)>.30 or not pathGroundOk(v.pathBox,x,y,groundZ,a)) then return {} end
  out[#out+1]={i=v.record.i,x=x,y=y,z=z,a=a}
 end
 return out
end
local function scatterPoses(self,p,c)
 local out={};local n=self.scatter;local radius=self.scatterRadius or 4
 if not vegetation(c) or (n~=3 and n~=5 and n~=7) then return {} end
 for j=1,n do
  local a=self.yaw+(j-2)*2*math.pi/(n-1)
  local r=j==1 and 0 or radius
  local x,y=p.x+r*math.cos(a),p.y+r*math.sin(a)
  if not inworld(x,y) then return {} end
  local z=ground(pos(x,y,p.z));if not z or math.abs(z-p.z)>3 then return {} end
  out[#out+1]={i=self.index,x=x,y=y,z=z+(c[3] or 0)+self.offset,a=norm(a+j*1.61803398875)}
 end
 return out
end
function B:poses(p)
 local c=A.catalog[self.index];if not c or not p then return {} end
 if self.group then return groupPoses(self,p) end
 if (self.scatter or 0)>0 then return scatterPoses(self,p,c) end
 if self.line and self.anchor then
  -- Use the measured ghost bbox axis/length from the old builder. Each segment
  -- is individually snapped to terrain; fail the entire line on an unknown height.
  local dx,dy=p.x-self.anchor.x,p.y-self.anchor.y
  local len=math.sqrt(dx*dx+dy*dy)
  A.index=self.index;A.lineGap=0
  local path=straightpath(c)
  local geo=path and (self.pathGeometry or {})[self.index] or (not path and A:lineGeometry(mercenaries,c) or nil)
  if path and not geo then return {} end
  local step=geo and geo.length or 2
  if c[6]=="short" then step=1 elseif c[6]=="wall" then step=2 end
  if not finite(step) or step<.15 or len<step*.85 or len>step*24 then return {} end
  local n=math.min(24,math.floor(len/step+.00001));if n<1 then return {} end
  local a=norm(math.atan2(dy,dx)-(geo and geo.axis or 0)+(path and 0 or self.yaw))
  local out={}
  for j=1,n do
   local t=(j-.5)*step/len
   local x,y=self.anchor.x+dx*t,self.anchor.y+dy*t
   if geo and geo.length then x=x-geo.cx*math.cos(a)+geo.cy*math.sin(a);y=y-geo.cx*math.sin(a)-geo.cy*math.cos(a) end
   local z=ground(pos(x,y,self.anchor.z+(p.z-self.anchor.z)*t));if not z then return {} end
   if path then
    if not inworld(x,y) or math.abs(self.offset)>.3 then return {} end
    if not pathGroundOk(geo,x,y,z,a) then return {} end
   end
   out[#out+1]={i=self.index,x=x,y=y,z=z+(c[3] or 0)+self.offset,a=a}
  end
  return out
 end
 return {{i=self.index,x=p.x,y=p.y,z=p.z+(c[3] or 0)+self.offset,a=norm(self.yaw)}}
end
-- GhostBuild is the existing nonphysical Mercenaries preview mechanism.
-- Match the committed assembly's local transforms, including doors/parts.
local function previewParts(poses)
 local list,transforms={},{}
 for _,r in ipairs(poses) do
  local c=A.catalog[r.i];local parts=(A.buildingParts or {})[r.i] or {{c[2],0,0,0,0,0,0,1,1,1}}
  local ca,sa=math.cos(r.a),math.sin(r.a)
  for _,v in ipairs(parts) do
   list[#list+1]={model=v[1],x=0,y=0,z=0}
   transforms[#transforms+1]={p=pos(r.x+ca*v[2]-sa*v[3],r.y+sa*v[2]+ca*v[3],r.z+v[4]),a=pos(v[5],v[6],r.a+v[7])}
  end
 end
 return list,transforms
end
function B:hidePreview()
 local m=mercenaries
 self.shown=nil;self.browseShown=nil
 m.PlacePos=nil;m.PlaceValid=false;pcall(m.GhostSetValid,m,false)
 for _,g in ipairs(m.GhostParts or {}) do if g.ent then pcall(g.ent.DrawSlot,g.ent,0,0) end end
 self.shown=nil;self.browseShown=nil
end
-- Browsing is display-only: do not change the selected placement index, offsets,
-- line anchors, owned rows, or placement-valid flag. Same proven ghost backend.
function B:preview(p,panel,browse,tick)
 if not self.active or not A:isBuilding() then return false,0 end
 local m=mercenaries;local index=browse or self.index
 local c=A.catalog[index]
 local poses=not panel and p and c and (browse and {{i=index,x=p.x,y=p.y,z=p.z+(c[3] or 0),a=0}} or self:poses(p)) or {}
 if #poses==0 then self:hidePreview();return false,panel and 0 or (p and 2 or 1) end
 local parts,transforms=previewParts(poses)
 local ids={};for _,r in ipairs(poses) do ids[#ids+1]=r.i end
 local key=table.concat(ids,",")..":"..#parts
 if tick and self.failedGhost==key and self.failedTick and tick>=self.failedTick and tick-self.failedTick<20 then
  self:hidePreview();return false,self.failedReason or 3
 end
 if self.ghostKey~=key or #(m.GhostParts or {})~=#parts then
  -- Latest highlight wins; never build a series of intermediate heavy models.
  if browse and tick and self.previewBuildTick and tick>=self.previewBuildTick and tick-self.previewBuildTick<3 then
   self:hidePreview();return false,5
  end
  self.spec.parts=parts;m.PlaceValid=false;m._ghostValid=nil
  self.previewBuildTick=tick;self.shown=nil;self.browseShown=nil
  local clock=os and os.clock
  local clockOk,begin=pcall(clock);if not clockOk then begin=nil end
  local built,err=pcall(m.GhostBuild,m,parts)
  if not built or err==false then self.failedGhost=key;self.failedTick=tick;self.failedReason=4;self.ghostKey=nil;self:hidePreview();log("PREVIEW build exception: "..tostring(err));return false,4 end
  self.ghostKey=key
  local clockEnd,ended=pcall(clock)
  local ms=begin and clockEnd and math.floor(math.max(0,ended-begin)*1000+.5) or -1
  self.buildSerial=(self.buildSerial or 0)%16000000+1
  set("preview_cpu_ms",math.min(16000000,ms));set("preview_build_serial",self.buildSerial)
  log("PREVIEW build model="..index.." parts="..#parts.." browse="..(browse and 1 or 0).." cpu_ms="..ms)
 end
 local yaw=browse and 0 or self.yaw;local offset=browse and 0 or self.offset
 m.PlacePos=p;m.PlaceAngle=yaw;m.PlaceValid=true
 if m.GhostMove then pcall(m.GhostMove,m,p,yaw,(c[3] or 0)+offset) end
 if not self.shown and not self.browseShown then m._ghostValid=nil end
 m:GhostSetValid(true)
 for j,t in ipairs(transforms) do
  local g=m.GhostParts and m.GhostParts[j]
  if not(g and g.ent) or System.GetEntity(g.ent.id)~=g.ent then self.ghostKey=nil;self.failedGhost=key;self.failedTick=tick;self.failedReason=3;self:hidePreview();return false,3 end
  g.ent:DrawSlot(0,1);g.ent:SetPos(t.p);g.ent:SetAngles(t.a)
 end
 -- Measure only the current, single model ghost (never a stale/other ghost).
 if not browse and #poses==1 and not (self.line and self.anchor) and straightpath(c) and not self.group and (self.scatter or 0)==0 then
  self.pathGeometry=self.pathGeometry or {};local g=m.GhostParts[1]
  self.pathGeometry[index]=pathbox(g and g.ent)
 end
 self.failedGhost=nil
 if browse then self.shown=nil;self.browseShown=poses;m.PlaceValid=false;m.PlacePos=nil
 else self.shown=poses;self.browseShown=nil end
 return true,0
end
local function samePreview(a,b)
 if not a or #a~=#b or #b==0 then return false end
 for i,r in ipairs(a) do local q=b[i]
  if r.i~=q.i or math.abs(r.a-q.a)>.001 or (r.x-q.x)^2+(r.y-q.y)^2+(r.z-q.z)^2>.04 then return false end
 end
 return true
end
local function round(v,n) return tonumber(string.format(n,v)) end
function B:place(p)
 if not p then log("No verified ground target");return false end
 if self.line and not self.anchor then self.anchor=p;self.previewKey=nil;self.shown=nil;log("Line start set");return true end
 local rows=self:poses(p);local gm=self.group and self.group.move
 local removed=gm and #self.group.items or (self.moving and 1 or 0)
 if #rows==0 or #self.rows+#rows-removed>MAX then return false end
 local before={}
 local playerPos=player and player:GetWorldPos()
 if not playerPos then return false end
 for j,r in ipairs(rows) do
  local c=A.catalog[r.i];local safety=(c[6]=="building12" or c[6]=="home" or c[6]=="empty") and 10 or 3
  if (r.x-playerPos.x)^2+(r.y-playerPos.y)^2<safety*safety then log("Too close to player");return false end
  r.uid=gm and self.group.items[j].record.uid or (self.moving and self.moving.uid or self.nextId+j-1)
  r.x=round(r.x,"%.5f");r.y=round(r.y,"%.5f");r.z=round(r.z,"%.5f");r.a=round(r.a,"%.6f")
 end
 if gm then for _,v in ipairs(self.group.items) do before[#before+1]=clone(v.record) end
 elseif self.moving then before={clone(self.moving)} end
 local expectedPath=self.line and straightpath(A.catalog[self.index]) and (self.pathGeometry or {})[self.index] or nil
 if self.group then
  expectedPath={};for j,v in ipairs(self.group.items) do if v.pathBox then expectedPath[rows[j].uid]=v.pathBox end end
 end
 if not self:commit(before,rows,expectedPath) then return false end
 if not gm and not self.moving then self.nextId=self.nextId+#rows end
 if gm then self.group=nil;self.shown=nil;self.previewKey=nil end
 self.moving=nil;self.anchor=nil;return true
end
function B:command(w)
 self.receipt=0
 local op,arg=w.op,w.arg or 0
 if (op>=13 and op<=17) or (op>=22 and op<=24) then
  if w.panel~=1 or (w.catalog~=nil and w.catalog~=1) then return false end
  if op==13 and arg>=32 and arg<=126 and #self.query<40 then self.query=self.query..string.char(arg);self.cursor=1;self:search()
  elseif op==14 then self.query=self.query:sub(1,-2);self.cursor=1;self:search()
  elseif op==15 then self.query="";self.cursor=1;self:search(self.positions[self.cat])
  elseif op==16 then
   local i=self.matches[self.cursor];if not i or not self:select(i) then return false end
   self:recentChoice(i);self:catalogSave();return true
  elseif op==17 then self.cursor=math.max(1,math.min(#self.matches,self.cursor+math.max(-24,math.min(24,arg))))
  elseif op==22 then self:changeCategory(arg)
  elseif op==23 then return self:favorite()
  elseif op==24 then
   local j=math.floor((self.cursor-1)/8)*8+arg
   if arg<1 or arg>8 or not self.matches[j] then return false end
   self.cursor=j
  end
  self:remember();return true
 end
 -- No scene command may be triggered by a catalog click or stale browse target.
 if w.catalog==1 then log("Catalog open: choose model first");return false end
 if op==20 then return self:cancelEdit(w.epoch) end
 if op==25 then return self:groupToggle(w) end
 if op==26 or op==27 then
  if w.grass==1 then return false end
  return self:prepareGroup(op==27)
 end
 if op==28 or op==29 then
  if w.grass==1 or not vegetation(A.catalog[self.index]) then log("Select a tree or bush model");return false end
  if op==28 then local n=({[0]=3,[3]=5,[5]=7,[7]=0})[self.scatter or 0];self:resetPlacement();self.scatter=n
  else if (self.scatter or 0)==0 then log("Activate planting first");return false end;self.scatterRadius=math.max(3,math.min(12,(self.scatterRadius or 4)+(arg<0 and -1 or 1))) end
  self.previewKey=nil;self.shown=nil;return true
 end
 -- Selection/rotation/grid/history are safe while pointer is over toolbar.
 if w.panel==1 and (op==1 or op==8 or op==9 or op==18 or op==19 or op==21) then return false end
 if op==18 or op==19 then if w.grass~=1 then return false end;return self:grassStroke(w,op==19) end
 if op==1 then
  local p=self:target(w)
  if not p or not samePreview(self.shown,self:poses(p)) then log("Preview not ready at this target");return false end
  return self:place(p)
 elseif op==2 then local line=self.line;self:resetPlacement();self.line=line;self.ghostKey=nil;return true
 elseif op==3 or op==4 then return self:step(op==3 and 1 or -1)
 elseif op==5 then self.yaw=norm(self.yaw+(arg<0 and -1 or 1)*math.pi/12);return true
 elseif op==6 then self.grid=({[0]=.5,[.5]=1,[1]=2,[2]=0})[self.grid];self.anchor=nil;return true
 elseif op==7 then local c=A.catalog[self.index];if self.moving or self.group or (self.scatter or 0)>0 or not (c[4]=="Fences" or c[6]=="wall" or c[6]=="short" or c[6]=="fence" or straightpath(c)) then log("Line: select fence or straight path");return false end
  if straightpath(c) and not ((self.pathGeometry or {})[self.index]) then log("Path bounds unavailable; preview straight segment first");return false end
  self.line=not self.line;self.anchor=nil;self.previewKey=nil;self.shown=nil;return true
 elseif op==8 or op==9 or op==21 then
  local r=self:aim(w);if not r or (arg>0 and arg~=r.uid) then log("Aim at your Alpha18 object: target changed");return false end
  if op==9 then self.moving=nil;return self:commit({clone(r)},{}) end
  self:select(r.i);self.moving=op==8 and r or nil;self.yaw=r.a
  local base=ground(pos(r.x,r.y,r.z));if base then self.offset=math.max(-3,math.min(3,r.z-base-(A.catalog[r.i][3] or 0))) end
  return true
 elseif op==10 or op==11 then self.group=nil;self.groupSelection={};self.moving=nil;self.anchor=nil;self.shown=nil;self.previewKey=nil;return self:history(op==11,arg)
 elseif op==12 then self.offset=math.max(-3,math.min(3,self.offset+(arg<0 and -.1 or .1)));return true
 end
 return false
end
local function wire()
 if cv("active")~=1 then return nil end
 local w={}
 for _,k in ipairs({"active","session","tick","seq","op","arg","x","y","z","px","py","pz","dx","dy","dz","valid","panel","grass"}) do w[k]=cv(k);if not w[k] or w[k]%1~=0 or math.abs(w[k])>1000000000 then return nil end end
 w.action=cv("action") or 0;w.epoch=cv("epoch") or 0;w.catalog=cv("catalog") or 0
 return w
end
function B:poll()
 self:drain()
 -- A new legacy record table is also a load boundary if the event router
 -- cached the previous OnGameplayStarted callback.
 if self.loaded and (not A.ready or self.legacyRecords~=A.records) then
  self:stop()
  local lingering=false
  for _,r in ipairs(self.rows) do for id,e in pairs(r.owned or {}) do
   if System.GetEntity(id)==e then pcall(System.RemoveEntity,id);if System.GetEntity(id)==e then lingering=true end end
  end end
  self.retiring={};self.rows={};self.undo={};self.redo={};self.grassRows={};self.grassDirty=true;self.grassApplied=false;self.loaded=false;self.catalogMap=nil;self.locked=lingering;self.disk=nil;self.session=0;self.editEpoch=nil;self.sessionRows=nil;self.sessionGrass=nil;self.lastTick=-1
 end
 -- Old Architect restore is preserved, new scene is separate. Retry only
 -- until old map is ready; malformed/failed scene locks until reload.
 self:load()
 local grassOk,grassError=pcall(self.grassPoll,self)
 if not grassOk then
  self.grassApplied=false;self.grassDirty=true;self.grassTransfer=nil;self.grassBackoff=8
  self:grassStatus(-25);log("GRASS exception: "..tostring(grassError))
 end
 if self.loaded and A:level()~=self.map then self.locked=true;self:stop();return end
 local w=wire()
 if not w or w.active~=1 or self.locked then self:stop();return end
 if w.tick==self.lastTick then self.quiet=self.quiet+1 else self.quiet=0;self.lastTick=w.tick end
 if self.quiet>=6 then self:stop();return end
 if self.session~=w.session or not self.active then
  local resumed=self.session==w.session
  self:stop();self.session=w.session;self.seen=w.seq
  if not self:ack(self.seen,resumed and -1 or 0,resumed and 7 or 0,0) then self:stop();return end
  if self:start(w.epoch) then self:beginEdit(w.epoch);if not set("ready",self.session) then self:stop() end end
  return
 end
 if not A:isBuilding() then self:stop();return end
 self:beginEdit(w.epoch)
 if self.pendingAck then
  local a=self.pendingAck
  if a.seq~=w.seq or a.tries>=6 then self:stop();return end
  if not self:ack(a.seq,a.result,a.reason,a.receipt) then return end
 end
 local wasCatalog=self.catalogOpen
 self.panel=w.panel==1;self.catalogOpen=w.catalog==1;self.grassMode=w.grass==1;self.action=w.action or 0
 if wasCatalog and not self.catalogOpen then self:catalogSave();self:hidePreview();self.previewKey=nil end
 if self.catDirty and self.catalogOpen then
  self.catTick=self.catTick or w.tick
  if w.tick<self.catTick or w.tick-self.catTick>=30 then self:catalogSave();self.catTick=w.tick end
 else self.catTick=nil end
 if self.waitRemoval then
  if next(self.retiring) then return end
  if self.waitRemoval==w.seq then self:ack(self.waitRemoval,self.locked and -1 or 1,self.locked and 8 or 0,self.receipt) end
  self.waitRemoval=nil;if self.pendingAck then return end
 end
 if self.cancelJob then
  local job=self.cancelJob
  if job.seq~=w.seq or job.epoch~=w.epoch then self:stop();return end
  local ok,res=pcall(self.cancelEdit,self,job.epoch)
  if ok and res==nil then return end -- next owned assembly after native removal
  self.cancelJob=nil
  if not ok then self.locked=true;log("SESSION rollback exception: "..tostring(res)) end
  self:ack(job.seq,ok and res and 1 or -1,ok and res and 0 or 9,0)
  return
 end
 if w.seq>self.seen then
  self.seen=w.seq
  if w.op==20 then self.cancelJob={seq=w.seq,epoch=w.epoch};return end
  self.note=nil
  local ok,res=pcall(self.command,self,w)
  if not ok then self.locked=true;log("COMMAND exception: "..tostring(res)) end
  local reason=0;local detail=self.note or "condition refused"
  if not ok then reason=8
  elseif not res then
   if detail:find("History empty",1,true) or detail:find("History identity changed",1,true) then reason=1
   elseif detail:find("SAVE",1,true) or detail:find("save",1,true) or detail:find("profile",1,true) then reason=3
   elseif detail:find("Target changed",1,true) or detail:find("Aim at",1,true) then reason=4
   elseif detail:find("limit",1,true) or detail:find("budget",1,true) or detail:find("capacity",1,true) then reason=5
   elseif detail:find("Line: select fence",1,true) then reason=10
   elseif detail:find("Path bounds unavailable",1,true) or detail:find("Path actual bounds differ",1,true) then reason=14
   elseif detail:find("Select group objects first",1,true) or detail:find("Group ground unavailable",1,true) then reason=15
   elseif detail:find("Select a tree or bush",1,true) or detail:find("Activate planting first",1,true) then reason=16
   elseif detail:find("Preview not ready",1,true) then reason=11
   elseif detail:find("Too close to player",1,true) then reason=12
   elseif detail:find("Catalog open",1,true) then reason=13
   elseif w.valid~=1 and (w.op==1 or w.op==8 or w.op==9 or w.op==18 or w.op==19) then reason=2
   else reason=9 end
  end
  log("CMD session="..w.session.." seq="..w.seq.." op="..w.op.." result="..(ok and res and "1" or "-1").." reason="..reason.." detail="..detail)
  if ok and res and next(self.retiring) then self.waitRemoval=self.seen;return end
  self:ack(self.seen,ok and res and 1 or -1,reason,self.receipt or 0)
  if self.locked or self.pendingAck then return end
 end
 local browse=self.catalogOpen and self.matches[self.cursor] or nil
 local hide=(self.panel and not self.catalogOpen) or self.grassMode or (self.action>0 and not self.catalogOpen) or (self.catalogOpen and not browse)
 local uid=0
 if not self.panel and (self.action==1 or self.action==2 or self.action==4 or self.action==5) then
  local r=self:aim(w);uid=r and r.uid or 0;self.aimName=r and A.catalog[r.i][1] or nil;self.aimSelected=false;if r then for _,q in ipairs(self.groupSelection or {}) do if q.uid==r.uid then self.aimSelected=true end end end
 end
 if uid~=self.aimUid and set("aim_uid",uid) then self.aimUid=uid end
 if hide and self.hiddenGhost then return end
 self.hiddenGhost=hide
 local anchor=self.anchor
 local key=table.concat({hide and 1 or 0,w.valid,math.floor(w.x/20),math.floor(w.y/20),math.floor(w.z/20),browse or self.index,self.catalogOpen and 1 or 0,self.grid,self.yaw,self.offset,self.line and 1 or 0,anchor and anchor.x or 0,anchor and anchor.y or 0},":")
 if key==self.previewKey and self.previewReason~=5 and self.previewTick and w.tick>=self.previewTick and w.tick-self.previewTick<4 then return end
 self.previewKey=key;self.previewTick=w.tick
 local ok,shown,reason=pcall(function() return self:preview(not hide and self:target(w) or nil,hide,browse,w.tick) end)
 local state=hide and 0 or (ok and shown and (browse and 2 or 1) or -1)
 reason=ok and (reason or 0) or 4
 if not ok then
  self.shown=nil;self.browseShown=nil;self.ghostKey=nil;pcall(self.hidePreview,self);log("PREVIEW failed: "..tostring(shown))
 end
 if state~=self.previewState or reason~=self.previewReason then
  self.previewState=state;self.previewReason=reason;log("PREVIEW state="..state.." reason="..reason)
 end
 set("preview_reason",reason);set("preview",state)
end
function B:draw()
 if not self.active or not A:isBuilding() then return end
 local function row(i,s,on)
  System.DrawText(32,62+i*24,s,2,on and 1 or .8,on and .88 or .9,on and .45 or 1,1)
 end
 if self.action==3 and not self.catalogOpen then return end
 if self.grassMode and not self.panel then return end
 local c=A.catalog[self.index]
 if not self.panel then
  if self.action==1 or self.action==2 or self.action==4 or self.action==5 then row(0,self.aimName and ("Target: "..self.aimName.." #"..self.aimUid) or "Aim at an owned Architect object",self.aimUid>0) end
  if self.action==5 then row(1,"Group: "..#(self.groupSelection or {}).."/8   "..(self.aimSelected and "Selected - click to remove" or "Click to select").."  |  Tab: Copy / Move group",true) end
  if self.action==0 then
   local name=self.group and ((self.group.move and "MOVE GROUP " or "COPY GROUP ")..#self.group.items) or c[1]
   local extra=self.line and (self.anchor and "LINE B" or "LINE A") or ((self.scatter or 0)>0 and ("PLANT "..self.scatter.." / "..self.scatterRadius.."m") or "")
   row(0,string.format("%s   %.0f°   grid %.1f   Z %+.1f   %s",name,self.yaw*180/math.pi,self.grid,self.offset,extra),true)
  end
  return
 end
 if self.catalogOpen then
  System.DrawText(32,86,"< Category",2,1,.88,.45,1)
  System.DrawText(180,86,categories[self.cat],2,1,.88,.45,1)
  System.DrawText(340,86,"Category >",2,1,.88,.45,1)
  System.DrawText(32,110,"All",2,.8,.9,1,1)
  System.DrawText(120,110,"Houses",2,.8,.9,1,1)
  System.DrawText(220,110,"Barrels",2,.8,.9,1,1)
  System.DrawText(320,110,"Chests",2,.8,.9,1,1)
  System.DrawText(410,110,"Fav",2,.8,.9,1,1)
  System.DrawText(510,110,"Recent",2,.8,.9,1,1)
  row(3,"Search: "..self.query.."  |  Del = clear",true)
  local first=math.floor((self.cursor-1)/8)*8+1
  for j=first,math.min(first+7,#self.matches) do local k=self.matches[j];local v=A.catalog[k]
   row(4+j-first,(j==self.cursor and "> " or "  ")..(contains(self.favorites,k) and "* " or "  ")..v[1]:sub(1,38).." | "..v[4],j==self.cursor)
  end
  if #self.matches==0 then row(4,"No entries") end
  row(12,string.format("%d/%d   |   Wheel / Up / Down    PgUp/PgDn",#self.matches>0 and self.cursor or 0,#self.matches))
  System.DrawText(32,374,"[ Choose / Enter ]",2,1,.88,.45,1)
  System.DrawText(310,374,"[ Toggle favorite ]",2,1,.88,.45,1)
  row(14,self.previewState==2 and "Preview on right - Tab to close" or self.previewReason==5 and "Loading latest preview..." or "Aim camera at ground on right (hold RMB)",false)
 end
end
-- Route only Alpha18 input. Keep the existing builder's legacy hotkeys
-- inactive when the bridge controls it. The original code and old records
-- remain installed, and are restored on uninstall.
local oldFrame=A.frame
function A:frame(dt) if B.active then return B:draw() end;return oldFrame(self,dt) end
local oldKey=A.key
function A:key(c) if B.active then return end;return oldKey(self,c) end
-- NativeTimer calls NativePoll dynamically; reuse its known 50 ms game-thread timer.
function A:NativePoll() B:poll() end
local oldGameplay=A.OnGameplayStarted
function A:OnGameplayStarted(...)
 B:stop()
 -- Clean up only still-identical owned entities (some save loads retain live entities).
 local lingering=false
 for _,r in ipairs(B.rows) do for id,e in pairs(r.owned or {}) do if System.GetEntity(id)==e then pcall(System.RemoveEntity,id);if System.GetEntity(id)==e then lingering=true end end end end
 -- Never remove reused IDs from a prior world.
 B.retiring={};B.rows={};B.undo={};B.redo={};B.grassRows={};B.grassDirty=true;B.grassApplied=false;B.loaded=false;B.catalogMap=nil;B.locked=lingering;B.disk=nil;B.session=0;B.editEpoch=nil;B.sessionRows=nil;B.sessionGrass=nil;B.lastTick=-1;B.quiet=0
 return oldGameplay(self,...)
end
-- Ensure registration uses overridden method (existing listener uses method name).
A:armNative()
log("Alpha18 bridge loaded")
end
