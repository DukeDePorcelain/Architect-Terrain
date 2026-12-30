-- Architect Terrain Alpha 8 independent read-only Lua bridge.
-- Never overrides Architect methods, controls, camera, physics, or saves.
ArchitectTerrainBridge = ArchitectTerrainBridge or {}
local B=ArchitectTerrainBridge
B.seq=B.seq or 0
local function finite(v) return type(v)=='number' and v==v and math.abs(v)<=20000 end
local function mm(v) return string.format('%d',math.floor(v*1000+.5)) end
local function log(s) System.LogAlways('[ArchitectTerrainBridge] '..s) end
local function readSmall(name)
 if not io or type(io.open)~='function' then return nil end
 local ok,s=pcall(function()
  local f=io.open(name,'rb');if not f then return nil end
  local v=f:read(4097);f:close()
  if type(v)=='string' and #v<=4096 then return v end
 end)
 if ok then return s end
end
local function map()
 if not Architect or type(Architect.level)~='function' then return 'unknown' end
 local ok,k=pcall(Architect.level,Architect)
 if ok and (k=='trosecko' or k=='kutnohorsko') then return k end
 return 'unknown'
end
local function playerPos()
 if not player or type(player.GetWorldPos)~='function' then return nil end
 local ok,p=pcall(player.GetWorldPos,player)
 if ok and type(p)=='table' and finite(p.x) and finite(p.y) and finite(p.z) then return p end
end
local function parseReply()
 local s=readSmall('ArchitectTerrainBridge.response.txt')
 if not s then return nil end
 local t={}
 for v in s:gmatch('%S+') do t[#t+1]=v end
 if t[1]~='AT8R' or not t[2] or not t[2]:match('^%d+$') then return nil end
 local seq,st,n=tonumber(t[3]),tonumber(t[4]),tonumber(t[5])
 if not seq or seq<1 or seq>2000000000 or seq%1~=0 or not st or st<0 or st>10 or st%1~=0 or not n or n<0 or n>32 or n%1~=0 or #t~=5+n then return nil end
 if (st==0 and n==0) or (st~=0 and n~=0) then return nil end
 local z={}
 for i=1,n do
  local raw=t[5+i]
  if not raw:match('^%-?%d+$') then return nil end
  local v=tonumber(raw)
  if not v or math.abs(v)>10000000 then return nil end
  z[i]=v/1000
 end
 return {session=t[2],seq=seq,status=st,count=n,heights=z}
end
function B:RequestHeights(points,callback)
 if self.pending then return false,'BUSY' end
 if type(points)~='table' or #points<1 or #points>32 or type(callback)~='function' then return false,'BAD_ARGUMENT' end
 if map()~='trosecko' then return false,'UNSUPPORTED_MAP' end
 local ss=readSmall('ArchitectTerrainBridge.session.txt')
 local session=ss and ss:match('^%s*(%d+)%s*$')
 if not session then return false,'NO_REPLY_CHANNEL' end
 if self.session~=session then self.session=session;self.seq=0 end
 local previous=parseReply()
 if previous and previous.session==session then self.seq=math.max(self.seq,previous.seq) end
 if self.seq>=2000000000 then return false,'SEQ_LIMIT' end
 local row={}
 for i=1,#points do local p=points[i]
  if type(p)~='table' or not finite(p.x) or not finite(p.y) or p.x<0 or p.y<0 or p.x>=4096 or p.y>=4096 then return false,'OUTSIDE' end
  row[#row+1]=mm(p.x);row[#row+1]=mm(p.y)
 end
 self.seq=self.seq+1
 self.pending={session=session,seq=self.seq,count=#points,callback=callback,age=0}
 System.LogAlways('ARCHT8 Q '..session..' '..self.seq..' trosecko '..#points..' '..table.concat(row,' '))
 return true
end
function B:Poll()
 local p=playerPos()
 local m=map()
 if p and m~='unknown' then
  self.ticks=(self.ticks or 0)+1
  if self.ticks%4==1 then System.LogAlways('ARCHT8 P '..m..' '..mm(p.x)..' '..mm(p.y)..' '..mm(p.z)) end
 end
 local r=self.pending
 if r then
  r.age=r.age+1
  if m~='trosecko' then self.pending=nil;return end
  local reply=parseReply()
  if reply and reply.session==r.session and reply.seq==r.seq and (reply.status~=0 or reply.count==r.count) then
   self.pending=nil
   pcall(r.callback,reply.status,reply.heights)
  elseif r.age>=16 then self.pending=nil;pcall(r.callback,1,{}) end
 end
 -- Independent, one-off round trip proof on each gameplay activation.
 if p and m=='trosecko' and not self.probeDone and not self.pending then
  self.probeDone=true
  local ok,why=self:RequestHeights({{x=p.x,y=p.y}},function(st,z)
    log('Lua reply status='..st..(st==0 and (' z='..tostring(z[1])) or ''))
  end)
  if not ok then log('reply channel unavailable: '..tostring(why)..'; player log telemetry remains active') end
 end
end
function B.Tick()
 B.timer=Script.SetTimerForFunction(500,'ArchitectTerrainBridge.Tick')
 local ok,e=pcall(B.Poll,B)
 if not ok and not B.reported then B.reported=true;log('poll error: '..tostring(e)) end
end
function B:OnGameplayStarted()
 self.pending=nil;self.probeDone=false;self.ticks=0;self.reported=false
 if self.timer then pcall(Script.KillTimer,self.timer) end
 self.timer=Script.SetTimerForFunction(500,'ArchitectTerrainBridge.Tick')
 log('gameplay timer armed')
end
if UIAction and UIAction.RegisterEventSystemListener and not B.registered then
 local ok=pcall(UIAction.RegisterEventSystemListener,B,'','OnGameplayStarted','OnGameplayStarted')
 B.registered=ok
end
B:OnGameplayStarted()
log('Alpha 8 additive Lua bridge ready')
