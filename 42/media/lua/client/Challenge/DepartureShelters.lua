require "Moveables/ISMoveableSpriteProps"
local remotePlans = require "Challenge/RemoteShelterPlans"

local Shelters = {}

local crate = "carpentry_01_16"
local redLamp = "lighting_indoor_01_10"
local shagRug = "floors_rugs_02_6"
local mattressHead = "carpentry_02_79"
local mattressFoot = "carpentry_02_78"
local steelCounter = "fixtures_counters_01_35"

local plans = {
    ["doe-valley"] = {
        -- Keep the original bed, cooker, sink and center aisle.
        furniture = {
            { x = 5576, y = 9364, sprite = shagRug },
            { x = 5577, y = 9364, sprite = redLamp, surface = "furniture_tables_high_01_33" },
            { x = 5575, y = 9374, sprite = crate, replaces = "furniture_shelving_01_25" },
            { x = 5575, y = 9375, sprite = crate, replaces = "furniture_shelving_01_24" },
        },
        stock = {
            { x = 5577, y = 9368, sprite = "furniture_shelving_01_30", kind = "metal_shelves", kit = "smallPantry" },
            { x = 5577, y = 9369, sprite = "furniture_shelving_01_30", kind = "metal_shelves", kit = "kitchen" },
            { x = 5575, y = 9374, sprite = crate, kind = "crate", kit = "repair" },
            { x = 5575, y = 9375, sprite = crate, kind = "crate", kit = "emergency" },
        },
    },
    riverside = {
        -- Mattress in the locker room, kitchen in the office, gear in the gym.
        furniture = {
            { x = 6086, y = 5224, sprite = mattressHead },
            { x = 6086, y = 5225, sprite = mattressFoot },
            { x = 6085, y = 5225, sprite = shagRug },
            { x = 6091, y = 5221, sprite = steelCounter },
            { x = 6092, y = 5220, sprite = crate },
            { x = 6092, y = 5220, sprite = redLamp, surface = crate },
            { x = 6095, y = 5220, sprite = "appliances_cooking_01_14" },
            { x = 6095, y = 5221, sprite = "appliances_refrigeration_01_11" },
            { x = 6093, y = 5227, sprite = crate },
            { x = 6095, y = 5226, sprite = crate },
        },
        stock = {
            { x = 6092, y = 5220, sprite = crate, kind = "crate", kit = "pantry" },
            { x = 6091, y = 5221, sprite = steelCounter, kind = "counter", kit = "kitchen" },
            { x = 6093, y = 5227, sprite = crate, kind = "crate", kit = "repair" },
            { x = 6095, y = 5226, sprite = crate, kind = "crate", kit = "emergency" },
        },
    },
    rosewood = {
        -- The bakery appliances stay in place. The former break room is the sleeping area.
        furniture = {
            { x = 8056, y = 11552, sprite = mattressHead },
            { x = 8056, y = 11553, sprite = mattressFoot },
            { x = 8055, y = 11552, sprite = shagRug },
            { x = 8054, y = 11552, sprite = redLamp, surface = "furniture_tables_high_01_22" },
            { x = 8059, y = 11564, sprite = "appliances_com_01_11", surface = "fixtures_counters_01_39",
                item = "Base.HamRadio2" },
            { x = 8055, y = 11561, sprite = crate },
        },
        stock = {
            { x = 8053, y = 11554, sprite = "furniture_shelving_01_25", kind = "metal_shelves", kit = "pantry" },
            { x = 8059, y = 11564, sprite = "fixtures_counters_01_39", kind = "counter", kit = "kitchen" },
            { x = 8055, y = 11554, sprite = crate, kind = "crate", kit = "repair" },
            { x = 8055, y = 11561, sprite = crate, kind = "crate", kit = "emergency" },
        },
    },
}
for id, plan in pairs(remotePlans) do
    plans[id] = plan
end

-- Finite starter supplies for working households and the trip outside.
local kitItems = {
    smallPantry = {
        { "Macaroni", 1 }, { "CannedBolognese", 1 }, { "TinnedBeans", 2 }, { "TunaTin", 1 },
        { "Salt", 1 }, { "TinOpener", 1 },
    },
    pantry = {
        { "Pasta", 1 }, { "Macaroni", 1 }, { "DriedLentils", 1 }, { "CannedBolognese", 2 },
        { "TinnedBeans", 2 }, { "TunaTin", 2 }, { "CannedCornedBeef", 1 },
        { "OilOlive", 1 }, { "Salt", 1 }, { "BouillonCube", 2 }, { "TinOpener", 1 },
    },
    kitchen = {
        { "Bowl", 2 }, { "Pot", 1 }, { "Pan", 1 }, { "Saucepan", 1 }, { "KitchenKnife", 1 },
        { "Fork", 1 }, { "Spoon", 1 }, { "WaterBottle", 2 },
    },
    repair = {
        { "Hammer", 1 }, { "Saw", 1 }, { "Screwdriver", 1 }, { "Wrench", 1 }, { "Pliers", 1 },
        { "NailsBox", 2 }, { "Woodglue", 1 }, { "DuctTape", 2 }, { "Rope", 1 },
        { "LugWrench", 1 }, { "TirePump", 1 },
    },
    emergency = {
        { "Bag_ALICEpack_Army", 1 }, { "Extinguisher", 1 }, { "HandTorch", 1 }, { "Battery", 3 },
    },
    goBag = {
        { "WaterBottle", 1 }, { "CannedCornedBeef", 1 }, { "TunaTin", 1 }, { "TinOpener", 1 },
        { "Bandage", 3 }, { "Disinfectant", 1 }, { "Pills", 1 }, { "HandTorch", 1 },
        { "Battery", 2 }, { "Matches", 1 }, { "Crowbar", 1 },
    },
    farmPantry = {
        { "Pasta", 1 }, { "DriedBlackBeans", 1 }, { "CannedPeas", 2 },
        { "TinnedBeans", 2 }, { "TunaTin", 1 }, { "OilVegetable", 1 },
        { "Salt", 1 }, { "Coffee2", 1 }, { "TinOpener", 1 },
    },
    woodsPantry = {
        { "Rice", 1 }, { "DriedLentils", 1 }, { "CannedBolognese", 2 },
        { "CannedCornedBeef", 2 }, { "TunaTin", 2 }, { "Teabag2", 2 },
        { "Salt", 1 }, { "BouillonCube", 2 }, { "TinOpener", 1 },
    },
    linens = {
        { "Sheet", 2 }, { "BathTowel", 1 }, { "Thread", 1 }, { "Needle", 1 },
    },
    building = {
        { "Plank", 3 }, { "NailsBox", 1 }, { "Twine", 1 }, { "Rope", 1 },
    },
    textiles = {
        { "WoolRaw", 3 }, { "FlaxHeckled", 2 }, { "KnittingNeedles", 1 },
        { "Scissors", 1 }, { "RippedSheets", 3 }, { "Thread", 1 },
    },
    claywork = {
        { "Clay", 4 }, { "Plank", 2 }, { "Twine", 1 }, { "BucketEmpty", 1 },
    },
    utility = {
        { "WaterBottle", 3 }, { "Soap2", 1 }, { "CleaningLiquid2", 1 },
        { "DishCloth", 2 }, { "BucketEmpty", 1 },
    },
}

local function findObject(square, sprite)
    local objects = square:getObjects()
    for i = 0, objects:size() - 1 do
        local object = objects:get(i)
        if object:getSpriteName() == sprite then
            return object
        end
    end
end

local function fillKit(container, kit)
    local added = 0
    for _, row in ipairs(kitItems[kit]) do
        local name, count = row[1], row[2]
        for _ = 1, count do
            local item = instanceItem("Base." .. name)
            if item then
                if name == "WaterBottle" then
                    local fluid = item:getFluidContainer()
                    fluid:removeFluid()
                    fluid:addFluid(FluidType.Water, fluid:getCapacity())
                elseif name == "Bag_ALICEpack_Army" then
                    fillKit(item:getInventory(), "goBag")
                end
                if container:getContentsWeight() + item:getUnequippedWeight() <= container:getCapacity() - 0.01
                    and container:AddItem(item) then
                    added = added + 1
                else
                    print("[DoeValleyDeparture] Shelter " .. kit .. " has no room for " .. name)
                end
            else
                print("[DoeValleyDeparture] Shelter item is unavailable: " .. name)
            end
        end
    end
    return added
end

local function placeFurniture(player, square, row, placementItem)
    if findObject(square, row.sprite) then
        return true
    end
    local sprite = getSprite(row.sprite)
    local replaced = row.replaces and findObject(square, row.replaces)
    if not sprite or (row.surface and not findObject(square, row.surface))
        or (row.replaces and not replaced) then
        return false
    end
    if not row.surface and not replaced and not square:isFree(false) then
        return false
    end
    local item = row.item and instanceItem(row.item) or placementItem

    local oldIndex = replaced and replaced:getObjectIndex()
    if replaced then
        square:RemoveTileObject(replaced)
    end
    local props = ISMoveableSpriteProps.new(sprite)
    local object = props:placeMoveableInternal(player, square, item, row.sprite)
    if not object and replaced then
        square:AddTileObject(replaced, oldIndex)
    end
    return object ~= nil
end

local function stockFurniture(square, row)
    local object = findObject(square, row.sprite)
    local container = object and object:getContainerByType(row.kind)
    if not container then
        return nil
    end
    local data = object:getModData()
    if data.doeValleyDepartureKit or container:isHasBeenLooted() then
        return 0
    end
    local added = fillKit(container, row.kit)
    container:setExplored(true)
    data.doeValleyDepartureKit = row.kit
    return added
end

function Shelters.prepare(player, startId)
    local plan = plans[startId]
    if not plan then
        return true
    end
    local squares = {}
    local clear = plan.clear or {}
    for _, rows in ipairs({ clear, plan.furniture, plan.stock }) do
        for _, row in ipairs(rows) do
            local square = getSquare(row.x, row.y, -1)
            if not square or not square:getRoom() or not square:getFloor() then
                return false
            end
            squares[row] = square
        end
    end

    -- Only remove the authored list of original furnishings in the selected new shelter.
    for _, row in ipairs(clear) do
        local square = squares[row]
        for _, name in ipairs(row.sprites) do
            local object = findObject(square, name)
            if object then
                square:RemoveTileObject(object)
            end
        end
    end

    local placementItem = instanceItem("Base.Plank")
    local furnished, stocked = 0, 0
    for _, row in ipairs(plan.furniture) do
        if placeFurniture(player, squares[row], row, placementItem) then
            furnished = furnished + 1
        else
            print("[DoeValleyDeparture] Could not place " .. row.sprite .. " at " .. row.x .. ", " .. row.y)
        end
    end
    for _, row in ipairs(plan.stock) do
        local count = stockFurniture(squares[row], row)
        if count then
            stocked = stocked + count
        else
            print("[DoeValleyDeparture] Could not stock " .. row.kit .. " at " .. row.x .. ", " .. row.y)
        end
    end
    print("[DoeValleyDeparture] Shelter " .. startId .. ": " .. furnished .. "/" .. #plan.furniture
        .. " furnishings and " .. stocked .. " supplies")
    return true
end

return Shelters
