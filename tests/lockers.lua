local hook, mode, id, client, server
local calls, claims = {}, {}
function isClient() return client end
function isServer() return server end
function instanceof(value, kind) return kind == 'ItemContainer' and value.physical end
function getCore() return {isChallenge=function() return mode end, getChallengeID=function() return id end} end
Events = {OnFillContainer={Add=function(fn) hook=fn end}}
ModData = {getOrCreate=function(key) assert(key=='DoeValleyDeparture.Lockers');return claims end}
package.loaded['DoeValleyDeparture/Loadouts'] = {stock=function(side,add)
    table.insert(calls,side)
    local function item(w) return {getUnequippedWeight=function() return w end} end
    assert(add(item(41.38598)))
    assert(not add(item(8.6135)), 'rounded weight prevents a withdrawn item from returning')
    assert(add(item(8.60)))
end}
local function loadHook()
    hook=nil
    dofile('42/media/lua/server/DoeValleyDeparture/Lockers.lua')
end
local function visit(x,y,opts)
    opts=opts or {}
    local room=opts.room or (x>=26372 and 'nomad_repair' or 'nomad_workshop')
    local sprite=opts.sprite or (x>=26372 and 'location_military_generic_01_23' or 'location_military_generic_01_22')
    local sq={getX=function()return x end,getY=function()return y end,getZ=function()return opts.z or -1 end,
        getRoom=function()return {getName=function()return room end} end}
    local obj={getSquare=function()return sq end,getSpriteName=function()return sprite end}
    local items=opts.items or {}
    local weight=0
    local c={physical=true,getType=function()return opts.kind or 'militarylocker' end,getParent=function()return obj end,
        getContentsWeight=function()return weight end,getCapacity=function()return 50 end,
        getItems=function()return {size=function()return #items end} end,isHasBeenLooted=function()return opts.looted end,
        AddItem=function(_,it)weight=weight+it:getUnequippedWeight();table.insert(items,it);return it end}
    hook(room,c:getType(),c)
    for _,it in ipairs(items) do
        if it.getUnequippedWeight then
            local w=it:getUnequippedWeight()
            assert(math.floor((weight-w)*100+0.5)/100+w<=50)
        end
    end
    return #items
end
client=true;loadHook();assert(not hook)
client=false;server=true;loadHook();assert(not hook)
server=false;loadHook()
mode=false;id='DoeValleyDeparture';visit(26372,13826)
mode=true;id='Other';visit(26372,13826)
id='DoeValleyDeparture'
hook(nil,nil,{})
visit(26372,13826,{z=0});visit(26372,13826,{sprite='replacement'})
visit(26372,13826,{room='livingroom'});visit(26372,13826,{kind='counter'})
visit(26373,13826);visit(25606,13825);visit(26672,13826);visit(25605,14125)
assert(next(claims)==nil and #calls==0)
assert(visit(26372,13826)==2 and calls[1]=='armoryB')
assert(visit(25604,13825)==2 and calls[2]=='armoryA')
assert(visit(25605,13825)==2 and calls[3]=='armoryB')
assert(visit(26612,14066)==2 and visit(25845,14065)==2)
assert(visit(26432,13826,{items={{}}})==1 and visit(26492,13826,{looted=true})==0)
loadHook()
assert(visit(26372,13826)==0 and visit(25604,13825)==0 and visit(25605,13825)==0)
assert(visit(26432,13826)==0 and visit(26492,13826)==0 and #calls==5)
print('PASS: challenge-only lockers, slot identity, player cargo, rounding, reload and no refill')
