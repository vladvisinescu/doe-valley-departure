-- Run from the repository root with Lua 5.1+ and no game process.
package.path = "42/media/lua/client/?.lua;" .. package.path
package.loaded["OptionScreens/ChallengeList"] = true
package.loaded["Moveables/ISMoveableSpriteProps"] = true

local function upvalue(fn, key)
    for i = 1, 100 do
        local name, value = debug.getupvalue(fn, i)
        if name == key then return value end
    end
    error("No upvalue " .. key)
end

local function event()
    local e = {}
    e.Add = function(fn) e.fire = fn end
    e.Remove = function(fn) assert(e.fire == fn) e.fire = nil end
    return e
end

Events = { OnNewGame = event(), OnGameStart = event(), EveryOneMinute = event(), OnChallengeQuery = event() }
NewGameScreen = { clickPlay = function() end }
local challenge, state, active, player, loaded, world, created
local blocked, attempts, rejected, parked
function addChallenge(c) challenge = c end
function getCore()
    return { isChallenge = function() return active end, getChallengeID = function() return challenge.id end }
end
function getSpecificPlayer() return player end
local vehicles = {}
function getCell()
    return { getVehicles = function()
        return { size = function() return #vehicles end, get = function(_, i) return vehicles[i+1] end }
    end }
end
ModData = { getOrCreate = function() return state end }

local function container()
    local box = { items = {} }
    function box:isHasBeenLooted() return false end
    function box:getContentsWeight() return 0 end
    function box:getCapacity() return 60 end
    function box:AddItem(item)
        table.insert(self.items, item)
        return item
    end
    function box:setExplored(value) self.explored = value end
    return box
end

FluidType = { Water = "water" }
function instanceItem(id)
    assert(id:sub(1,5) == "Base.")
    local item = { name = id:sub(6), uses = 0, water = 0 }
    table.insert(created, item)
    function item:getInventory() return self.bag end
    if item.name == "Bag_ALICEpack_Army" then item.bag = container() end
    function item:getMaxUses() return 100 end
    function item:setCurrentUses(n) self.uses = n end
    function item:getUnequippedWeight() return 1 end
    function item:getFluidContainer() return self end
    function item:removeFluid() self.water = 0 end
    function item:getCapacity() return self.name == "WaterDispenserBottle" and 15 or 1 end
    function item:addFluid(kind, n) assert(kind == FluidType.Water) self.water = n end
    return item
end

local function addObject(sq, sprite)
    local obj = { sprite = sprite, data = {}, box = container() }
    function obj:getSpriteName() return self.sprite end
    function obj:getContainerByType() return self.box end
    function obj:getModData() return self.data end
    function obj:getObjectIndex() return 0 end
    table.insert(sq.objects, obj)
    return obj
end
function getSquare(x, y, z)
    if not loaded and z == 0 then return nil end
    local key = x .. "/" .. y .. "/" .. z
    if world[key] then return world[key] end
    local sq = { objects = {}, locked = true, keyed = true }
    function sq:getRoom() return true end
    function sq:getFloor() return true end
    function sq:isFree() return true end
    function sq:isOutside() return z == 0 end
    function sq:isVehicleIntersecting() return blocked end
    function sq:getIsoDoor() return self end
    function sq:setLocked(v) self.locked = v end
    function sq:setLockedByKey(v) self.keyed = v end
    function sq:getObjects()
        return { size = function() return #self.objects end, get = function(_, i) return self.objects[i+1] end }
    end
    function sq:RemoveTileObject(obj)
        for i, o in ipairs(self.objects) do
            if o == obj then table.remove(self.objects, i) return end
        end
        error("Missing fixture")
    end
    world[key] = sq
    return sq
end
function getSprite(name) return name end
ISMoveableSpriteProps = { new = function()
    return { placeMoveableInternal = function(_, _, sq, _, sprite) return addObject(sq, sprite) end }
end }

require "Challenge/DoeValleyDeparture"
-- Exercise the challenge's Play button, including the map passed to doChallenge.
local interiorAvailable, selectedMap, createdMap
function getMapInfo(name)
    if name == "vehicle_interior_basements" and interiorAvailable then
        return { dir = "media/maps/vehicle_interior_basements" }
    end
end
local function noop() end
function getText(key) return key end
function ZombRand() return 1 end
local spawner = {}
function spawner:addVehicle(x, y, z, direction, _, script)
    assert(script == "Base.85chevyStepVanTheCompleteRepair" and z == 0 and not parked)
    attempts = attempts + 1
    if attempts <= rejected then return { getSqlId = function() return -1 end } end
    parked = { x = x, y = y, direction = direction, key = {} }
    function parked:getSqlId() return 42 end
    function parked:repair() self.repaired = true end
    function parked:getPartById(name) assert(name == "GasTank") return self end
    function parked:getContainerCapacity() return 80 end
    function parked:setContainerContentAmount(amount) self.fuel = amount end
    function parked:setLocked(value) self.locked = value end
    function parked:createVehicleKey() return self.key end
    return parked
end
function getWorld()
    return { setGameMode = noop, setWorld = noop, getRandomizedWorldBase = function() return spawner end }
end
function doChallenge(c) selectedMap = c.world end
function createWorld() createdMap = selectedMap end
ChallengeData = {}
MainScreen = { instance = { setDefaultSandboxVars = noop } }
MapSpawnSelect = { instance = {
    saveGenParams = noop, fillList = noop, recalculateMapSize = noop, setVisible = noop,
    listbox = { clear = noop, addItem = noop },
} }
local function startChallenge(available, expected)
    interiorAvailable, selectedMap, createdMap = available, nil, nil
    Events.OnChallengeQuery.fire()
    NewGameScreen.clickPlay({ selectedItem = { data = { challenge = challenge } }, setVisible = noop })
    assert(createdMap == expected, "Expected " .. expected .. ", got " .. tostring(createdMap))
end
startChallenge(false, "Muldraugh, KY")
startChallenge(true, "vehicle_interior_basements;Muldraugh, KY")
startChallenge(true, "vehicle_interior_basements;Muldraugh, KY")
startChallenge(false, "Muldraugh, KY")
startChallenge(true, "vehicle_interior_basements;Muldraugh, KY")
print("PASS: Nomad Wheels map at world creation and repeated queries")
local prepareStart = upvalue(Events.OnGameStart.fire, "prepareStart")
local starts = upvalue(upvalue(prepareStart, "getStart"), "starts")
local shelters = require "Challenge/DepartureShelters"
local plans = upvalue(shelters.prepare, "plans")
local stock = upvalue(shelters.prepare, "stockFurniture")
local kits = upvalue(upvalue(stock, "fillKit"), "kitItems")
assert(#starts == 5)

-- Build 42 removes the entire large metal shelf when either half is removed.
-- The two crates share that footprint in both versions of the Doe Valley start.
local function testDoeCrates(scenario)
    world, created = {}, {}
    local repair = getSquare(5575, 9374, -1)
    local emergency = getSquare(5575, 9375, -1)
    for _, row in ipairs(plans["doe-valley"].furniture) do
        local sq = getSquare(row.x, row.y, -1)
        if sq ~= repair and sq ~= emergency and (row.replaces or row.surface) then
            addObject(sq, row.replaces or row.surface)
        end
    end
    for y = 9368, 9369 do addObject(getSquare(5577, y, -1), "furniture_shelving_01_30") end
    local north = addObject(repair, "furniture_shelving_01_25")
    local south
    if scenario ~= "absent" then south = addObject(emergency, "furniture_shelving_01_24") end
    local remove = repair.RemoveTileObject
    function repair:RemoveTileObject(obj)
        remove(self, obj)
        if obj == north and south then emergency:RemoveTileObject(south) end
    end
    function emergency:isFree() return scenario ~= "blocked" end
    assert(shelters.prepare({}, "doe-valley"))
    assert(#repair.objects == 1 and repair.objects[1].data.doeValleyDepartureKit == "repair")
    if scenario == "paired" then
        local box = emergency.objects[1]
        assert(#emergency.objects == 1 and box.sprite == "carpentry_01_16", "Missing Doe Valley emergency crate")
        assert(box.data.doeValleyDepartureKit == "emergency" and box.box.explored)
        local contents = {}
        for _, item in ipairs(box.box.items) do contents[item.name] = item end
        assert(contents.Extinguisher and #contents.Bag_ALICEpack_Army.bag.items > 0)
        box.box.items = {}
        assert(shelters.prepare({}, "doe-valley"))
        assert(#emergency.objects == 1 and #box.box.items == 0, "Emergency crate refilled")
    else
        assert(#emergency.objects == 0, "Unexpected placement on " .. scenario .. " tile")
    end
end
testDoeCrates("paired")
testDoeCrates("blocked")
testDoeCrates("absent")
print("PASS: linked shelf removal, emergency kit, blocked and absent replacements, no refill")

-- Build 42.23 reserves these rectangles even before their cars have loaded.
local stalls = {
    { 1913, 9955, 6, 3 }, { 7978, 12334, 5, 3 }, { 7984, 12334, 5, 3 },
    { 6108, 5208, 6, 21 }, { 8061, 11551, 5, 15 },
    { 8037, 11572, 24, 3 }, { 8075, 11572, 15, 3 },
}
function getVehicleZoneAt(x, y, z)
    assert(z == 0)
    for _, rect in ipairs(stalls) do
        if x >= rect[1] and x < rect[1] + rect[3] and y >= rect[2] and y < rect[2] + rect[4] then
            return { getType = function() return "ParkingStall" end }
        end
    end
end

local placeVan = upvalue(prepareStart, "placeVan")
local function vehicleAt(x, y)
    return { getX = function() return x end, getY = function() return y end, getZ = function() return 0 end }
end
local farmhouse = starts[4]
assert(farmhouse.id == "west-farmhouse")
world, loaded, blocked, attempts, rejected = {}, true, false, 0, 0
-- Vehicles may not yet be reported by the square-level intersection check.
local volvo = vehicleAt(1915.9296875, 9956.5078125)
vehicles = { volvo }
local van = assert(placeVan(farmhouse), "West Farmhouse needs a free alternate spot")
assert(math.abs(van.x - volvo:getX()) > 5 or math.abs(van.y - volvo:getY()) > 2.5,
    "West Farmhouse van overlaps the parked Volvo at " .. van.x .. ", " .. van.y)

-- A reserved bay must be skipped even when still empty. A car just outside
-- another candidate's checked tiles can also extend into the van's footprint.
parked, vehicles, attempts = nil, {}, 0
local oldDrive = { x = 1912, y = 9956, facesEast = true }
assert(not placeVan({ parking = { oldDrive } }) and attempts == 0, "Reserved driveway was used")
local testSpot = { x = 100, y = 100, facesEast = true }
vehicles = { vehicleAt(104.5, 100.5) }
assert(not placeVan({ parking = { testSpot } }) and attempts == 0, "Missed a nearby car")
vehicles = { vehicleAt(100.5, 104.5) }
testSpot.facesEast = false
assert(not placeVan({ parking = { testSpot } }) and attempts == 0, "Missed a car on the other axis")
vehicles = {}
for _, start in ipairs(starts) do
    for _, spot in ipairs(start.parking) do
        parked = nil
        assert(placeVan({ parking = { spot } }), "Blocked parking candidate at " .. start.id)
    end
end
print("PASS: reserved bays, overlapping cars and all 15 parking candidates")

for index, start in ipairs(starts) do
    local plan = assert(plans[start.id])
    local inventory = container()
    player = { getX = function() return start.spawn.posX end, getY = function() return start.spawn.posY end,
        getInventory = function() return inventory end }
    state, world, created, loaded, active = {}, {}, {}, false, false
    blocked, attempts, rejected, parked = true, 0, (index - 1) % 3, nil
    local placed = {}
    for _, row in ipairs(plan.furniture) do
        local sq = getSquare(row.x, row.y, -1)
        if row.replaces then addObject(sq, row.replaces) end
        if row.surface and not placed[sq] then addObject(sq, row.surface) end
        placed[sq] = row.sprite
    end
    for _, row in ipairs(plan.stock) do
        local sq = getSquare(row.x, row.y, -1)
        if not placed[sq] then addObject(sq, row.sprite) end
    end
    Events.OnNewGame.fire(player)
    Events.OnGameStart.fire()
    assert(not state.shelterPending and #created == 0)
    active = true
    Events.OnNewGame.fire(player)
    Events.OnGameStart.fire()
    assert(Events.EveryOneMinute.fire and #created == 0)
    loaded = true
    Events.EveryOneMinute.fire()
    assert(Events.EveryOneMinute.fire and not state.shelterPending and state.startId == start.id)
    assert(state.vanPending and attempts == 0)
    for _, door in ipairs(start.doors) do
        local sq = getSquare(door.x, door.y, door.z)
        assert(not sq.locked and not sq.keyed)
    end
    assert(#inventory.items == 1 and inventory.items[1].name == "HandTorch" and inventory.items[1].uses == 100)
    local counts, litres = {}, 0
    for _, item in ipairs(created) do
        counts[item.name] = (counts[item.name] or 0) + 1
        litres = litres + item.water
        if item.name == "Lantern_CraftedElectric" or item.name == "Battery" then assert(item.uses == 100) end
    end
    assert(counts.Mov_AntiqueStove == 1 and counts.WaterDispenserBottle == 4 and litres >= 67)
    assert(counts.DryFirestarterBlock >= 21 and counts.Plank >= 14 and counts.Matches >= 3)
    assert(counts.Lantern_CraftedElectric == 1 and counts.Battery >= 21 and counts.TinOpener >= 2)
    for _, row in ipairs(plan.stock) do
        local sq = getSquare(row.x, row.y, -1)
        local found = false
        for _, obj in ipairs(sq.objects) do
            if obj.data.doeValleyDepartureKit == row.kit then
                local wanted = 0
                for _, pair in ipairs(kits[row.kit]) do wanted = wanted + pair[2] end
                assert(obj.box.explored and #obj.box.items == wanted, row.kit)
                obj.box.items = {}
                found = true
            end
        end
        assert(found, row.kit)
    end
    local total = #created
    blocked = false
    Events.EveryOneMinute.fire()
    local spot = start.parking[rejected + 1]
    assert(parked.x == spot.x + 0.5 and parked.y == spot.y + 0.5)
    assert(parked.direction == (spot.facesEast and 0 or math.pi / 2))
    assert(parked.repaired and parked.fuel == 40 and parked.locked == false)
    assert(not Events.EveryOneMinute.fire and state.vanPlaced and not state.vanPending)
    assert(#inventory.items == 2 and inventory.items[2] == parked.key)
    Events.OnGameStart.fire()
    Events.OnNewGame.fire(player)
    Events.OnGameStart.fire()
    assert(#created == total and #inventory.items == 2 and attempts == rejected + 1)
    -- A save created during the on-foot release has no pending vehicle.
    state = { startId = start.id }
    Events.OnGameStart.fire()
    assert(not Events.EveryOneMinute.fire and not state.vanPlaced and #inventory.items == 2)
    if arg[1] == "--layout" then
        for _, row in ipairs(plan.furniture) do
            print("TILE", start.id, row.x, row.y, row.sprite, row.replaces or "-", row.kit or "-")
        end
    end
end
print("PASS: five shelters, blocked parking, fallback spots, van keys, reload and respawn")
