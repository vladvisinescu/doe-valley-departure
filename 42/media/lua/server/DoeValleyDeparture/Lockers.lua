-- Only the challenge provisions these lockers. A normal world can have the
-- challenge installed without receiving any of its inventory.
if isClient() or isServer() then return end
local loadouts = require 'DoeValleyDeparture/Loadouts'

-- Match the two fixed home layouts across their 5 x 5 basement slots.
-- Check the original furniture as well as the room and tile.
local function lockerSide(square, sprite)
    if not square or square:getZ() ~= -1 then return end
    local room = square:getRoom()
    if not room then return end
    local name = room:getName()
    local x, y = square:getX(), square:getY() - 13825
    if y < 0 or y > 241 then return end
    if name == 'nomad_repair' and sprite == 'location_military_generic_01_23' then
        local dx = x - 26372
        if dx >= 0 and dx <= 240 and dx % 60 == 0 and y % 60 == 1 then return 'armoryB' end
    elseif name == 'nomad_workshop' and sprite == 'location_military_generic_01_22' then
        local dx = x - 25604
        if dx < 0 or dx > 241 or y % 60 ~= 0 then return end
        if dx % 60 == 0 then return 'armoryA' end
        if dx % 60 == 1 then return 'armoryB' end
    end
end

local function fill(_, _, container)
    if not container or not instanceof(container, 'ItemContainer') or container:getType() ~= 'militarylocker' then return end
    local core = getCore()
    if not core:isChallenge() or core:getChallengeID() ~= 'DoeValleyDeparture' then return end
    local object = container:getParent()
    if not object then return end
    local square = object:getSquare()
    local side = lockerSide(square, object:getSpriteName())
    if not side then return end

    local claims = ModData.getOrCreate('DoeValleyDeparture.Lockers')
    local key = square:getX() .. ':' .. square:getY()
    if claims[key] then return end
    claims[key] = true
    if container:isHasBeenLooted() or container:getItems():size() > 0 then return end
    -- Leave room for the game's rounding when a player puts an item back.
    local limit = container:getCapacity() - 0.01
    loadouts.stock(side, function(item)
        if not item or container:getContentsWeight() + item:getUnequippedWeight() > limit + 0.0001 then return false end
        return container:AddItem(item) and true or false
    end)
end

Events.OnFillContainer.Add(fill)
