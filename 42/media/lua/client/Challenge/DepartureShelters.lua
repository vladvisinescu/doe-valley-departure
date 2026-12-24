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
            { x = 5575, y = 9370, sprite = "appliances_cooking_01_16", item = "Base.Mov_AntiqueStove", replaces = "furniture_shelving_01_25" },
            { x = 5577, y = 9367, sprite = crate, kit = "rations", replaces = "trashcontainers_01_17" },
            { x = 5575, y = 9371, sprite = crate, kit = "fuel", replaces = "furniture_shelving_01_24" },
            { x = 5575, y = 9372, sprite = crate, kit = "water", replaces = "furniture_shelving_01_25" },
            { x = 5575, y = 9373, sprite = crate, kit = "water", replaces = "furniture_shelving_01_24" },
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
            -- Leave the office doorway at x=6093 and the path to the stairs open.
            { x = 6090, y = 5223, sprite = crate, kit = "water" },
            { x = 6092, y = 5223, sprite = crate, kit = "water" },
            { x = 6094, y = 5223, sprite = crate, kit = "rations" },
            { x = 6090, y = 5225, sprite = crate, kit = "fuel" },
            { x = 6095, y = 5225, sprite = "appliances_cooking_01_19", item = "Base.Mov_AntiqueStove", replaces = "furniture_tables_low_01_16" },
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
            { x = 8055, y = 11555, sprite = crate, kit = "rations", replaces = "trashcontainers_01_25" },
            { x = 8053, y = 11556, sprite = crate, kit = "water", replaces = "furniture_shelving_01_25" },
            { x = 8053, y = 11557, sprite = crate, kit = "water", replaces = "furniture_shelving_01_24" },
            { x = 8053, y = 11562, sprite = crate, kit = "fuel", replaces = "furniture_shelving_01_24" },
            { x = 8053, y = 11561, sprite = "appliances_cooking_01_16", item = "Base.Mov_AntiqueStove", replaces = "furniture_shelving_01_25" },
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

-- New reserve crates define their contents at the point of placement.
for _, plan in pairs(plans) do
    for _, row in ipairs(plan.furniture) do
        if row.kit then
            table.insert(plan.stock, { x = row.x, y = row.y, sprite = row.sprite, kind = "crate", kit = row.kit })
        end
    end
end

-- Finite starter supplies for working households and the trip outside.
local kitItems = {
    -- Keep the three-week reserve edible even when the stove is out.
    rations = {
        { "TinOpener", 2 }, { "Cereal", 10 }, { "CannedCornedBeef", 10 }, { "TunaTin", 12 },
        { "CannedBolognese", 6 }, { "CannedPeaches", 6 }, { "CannedCorn", 6 }, { "TinnedSoup", 6 },
        { "BeefJerky", 12 }, { "Chocolate", 8 }, { "DriedApricots", 12 }, { "GranolaBar", 10 },
    },
    -- Each full jug weighs 17. Split the four jugs between two crates.
    water = {
        { "WaterDispenserBottle", 2 }, { "WaterBottle", 2 }, { "Soap2", 1 }, { "BathTowel", 1 },
    },
    fuel = {
        { "Plank", 14 }, { "DryFirestarterBlock", 24 }, { "Lighter", 1 }, { "Matches", 3 },
    },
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
        { "Thread", 2 }, { "Needle", 1 }, { "RippedSheets", 4 },
    },
    emergency = {
        { "Bag_ALICEpack_Army", 1 }, { "Extinguisher", 1 }, { "Lantern_CraftedElectric", 1 }, { "Battery", 24 },
        { "Bandage", 6 }, { "Disinfectant", 1 }, { "Tweezers", 1 }, { "Pills", 1 },
        { "Book", 3 }, { "Magazine", 4 }, { "Sheet", 2 }, { "Socks_Long", 2 }, { "Tshirt_DefaultTEXTURE_TINT", 1 },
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

local function chargedItem(name)
    local item = instanceItem("Base." .. name)
    if item then
        item:setCurrentUses(item:getMaxUses())
    end
    return item
end

function Shelters.giveLight(player)
    local light = chargedItem("HandTorch")
    if light then
        player:getInventory():AddItem(light)
    end
end

local powered = { HandTorch = true, Lantern_CraftedElectric = true, Battery = true, Lighter = true, Matches = true }

local function fillKit(container, kit, square)
    local added = 0
    for _, row in ipairs(kitItems[kit]) do
        local name, count = row[1], row[2]
        for _ = 1, count do
            local item
            if powered[name] then
                item = chargedItem(name)
            else
                item = instanceItem("Base." .. name)
            end
            if item then
                if name == "WaterBottle" or name == "WaterDispenserBottle" then
                    local fluid = item:getFluidContainer()
                    fluid:removeFluid()
                    fluid:addFluid(FluidType.Water, fluid:getCapacity())
                elseif name == "Bag_ALICEpack_Army" then
                    fillKit(item:getInventory(), "goBag", square)
                end
                if container:getContentsWeight() + item:getUnequippedWeight() <= container:getCapacity() - 0.01
                    and container:AddItem(item) then
                    added = added + 1
                else
                    -- Existing furniture can already contain world loot.
                    square:AddWorldInventoryItem(item, 0.5, 0.5, 0)
                    print("[DoeValleyDeparture] Overflow from " .. kit .. " placed on floor: " .. name)
                end
            else
                print("[DoeValleyDeparture] Shelter item is unavailable: " .. name)
            end
        end
    end
    return added
end

local function placeFurniture(player, square, row, placementItem, matchedBefore)
    if findObject(square, row.sprite) then
        return true
    end
    local sprite = getSprite(row.sprite)
    local replaced = row.replaces and findObject(square, row.replaces)
    if not sprite or (row.surface and not findObject(square, row.surface))
        or (row.replaces and not replaced and not matchedBefore) then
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
    local added = fillKit(container, row.kit, square)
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

    -- Removing one half of a multi-tile shelf can clear its other half.
    -- Verify the original sprites before the first replacement. A vacated
    -- square must still pass the normal free-space check at placement time.
    local matched = {}
    for _, row in ipairs(plan.furniture) do
        if row.replaces then
            matched[row] = findObject(squares[row], row.replaces) ~= nil
        end
    end

    local placementItem = instanceItem("Base.Plank")
    local furnished, stocked = 0, 0
    for _, row in ipairs(plan.furniture) do
        if placeFurniture(player, squares[row], row, placementItem, matched[row]) then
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
