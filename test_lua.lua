local savedIO=io
local msgs,files={},{}
System={LogAlways=function(s) msgs[#msgs+1]=s end}
Script={SetTimerForFunction=function() return 1 end,KillTimer=function() end}
UIAction={RegisterEventSystemListener=function() end}
local world='trosecko'
Architect={level=function() return world end}
player={GetWorldPos=function() return {x=2010.5,y=1900.125,z=75.25} end}
io={open=function(name)
 local s=files[name];if not s then return nil end
 return {read=function() return s end,close=function() end}
end}
files['ArchitectTerrainBridge.session.txt']='123456\n'
dofile('lua/architectterrainbridge.lua')
local B=ArchitectTerrainBridge
B:Poll()
assert(msgs[#msgs]=='ARCHT8 Q 123456 1 trosecko 1 2010500 1900125',msgs[#msgs])
files['ArchitectTerrainBridge.response.txt']='AT8R 123456 1 0 1 75123\n'
B:Poll()
assert(not B.pending and msgs[#msgs]:find('Lua reply status=0',1,true))
local value
assert(B:RequestHeights({{x=1.5,y=2.5},{x=3,y=4}},function(st,z) assert(st==0);value=z end))
assert(msgs[#msgs]=='ARCHT8 Q 123456 2 trosecko 2 1500 2500 3000 4000')
files['ArchitectTerrainBridge.response.txt']='AT8R 123456 99 0 2 100 200\n'
B:Poll();assert(not value and B.pending)
files['ArchitectTerrainBridge.response.txt']='AT8R 123456 2 0 2 100 200\n'
B:Poll();assert(value and value[1]==.1 and value[2]==.2)
local ok=B:RequestHeights({{x=4096,y=0}},function() end);assert(not ok)
assert(B:RequestHeights({{x=1,y=1}},function() error('must not callback across reload') end))
B:OnGameplayStarted();assert(not B.pending)
world='kutnohorsko';assert(not B:RequestHeights({{x=1,y=1}},function() end))
world='trosecko';io=nil;B:OnGameplayStarted();B:Poll()
assert(msgs[#msgs]:find('NO_REPLY_CHANNEL',1,true))
local found=false;for _,s in ipairs(msgs) do if s=='ARCHT8 P trosecko 2010500 1900125 75250' then found=true end end
assert(found)
io=savedIO
print('PASS: Lua batch roundtrip, stale reply refusal, map/reload cancellation, no-io fallback')
