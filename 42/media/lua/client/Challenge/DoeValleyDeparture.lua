require "OptionScreens/ChallengeList"
local Shelters = require "Challenge/DepartureShelters"

local challenge = {
    id = "DoeValleyDeparture",
    gameMode = "Doe Valley Departure",
    image = "media/ui/playstyleIcons/Challenges.png",
    world = "vehicle_interior_basements;Muldraugh, KY",
    hourOfDay = 7,
}

local starts = {
    {
        id = "doe-valley",
        textKey = "DoeValley",
        spawn = { posX = 5576, posY = 9369, posZ = -1 },
        parking = {
            { x = 5576, y = 9383 },
            { x = 5579, y = 9383 },
            { x = 5576, y = 9386 },
        },
        doors = {
            { x = 5576, y = 9372, z = -1 },
            { x = 5576, y = 9375, z = 0 },
        },
    },
    {
        id = "riverside",
        textKey = "Riverside",
        spawn = { posX = 6090, posY = 5224, posZ = -1 },
        parking = {
            { x = 6105, y = 5224 },
            { x = 6105, y = 5219 },
            { x = 6104, y = 5228 },
        },
        doors = {
            { x = 6096, y = 5223, z = 0 },
            { x = 6096, y = 5224, z = 0 },
        },
    },
    {
        id = "rosewood",
        textKey = "Rosewood",
        spawn = { posX = 8058, posY = 11559, posZ = -1 },
        parking = {
            { x = 8064, y = 11574, facesEast = true },
            { x = 8069, y = 11574, facesEast = true },
            { x = 8068, y = 11567 },
        },
        doors = {
            { x = 8059, y = 11569, z = 0 },
        },
    },
    {
        id = "west-farmhouse",
        textKey = "WestFarmhouse",
        spawn = { posX = 1901, posY = 9955, posZ = -1 },
        parking = {
            { x = 1912, y = 9956, facesEast = true },
            { x = 1912, y = 9958, facesEast = true },
            { x = 1911, y = 9953 },
        },
        doors = {
            { x = 1904, y = 9959, z = -1 },
            { x = 1905, y = 9961, z = -1 },
            { x = 1907, y = 9956, z = 0 },
        },
    },
    {
        id = "south-woods",
        textKey = "SouthWoods",
        spawn = { posX = 7971, posY = 12336, posZ = -1 },
        parking = {
            { x = 7976, y = 12335, facesEast = true },
            { x = 7978, y = 12334, facesEast = true },
            { x = 7976, y = 12333, facesEast = true },
        },
        doors = {
            { x = 7971, y = 12335, z = -1 },
            { x = 7973, y = 12334, z = -1 },
            { x = 7973, y = 12337, z = -1 },
            { x = 7972, y = 12339, z = -1 },
            { x = 7970, y = 12335, z = 0 },
        },
    },
}

local stepVanScript = "Base.85chevyStepVanTheCompleteRepair"

function challenge.getSpawnRegion()
    -- Keep stock character recovery on the same fallback as the preceding release.
    return { { name = challenge.name, points = { unemployed = { starts[3].spawn } } } }
end

local function showShelterPicker(picker, joypad)
    -- Initialise the stock list, map and controls before supplying the shelter rows.
    picker:fillList()
    picker.listbox:clear()
    for _, start in ipairs(starts) do
        local key = "Challenge_DoeValleyDeparture_" .. start.textKey
        local name = getText(key .. "_name")
        picker.listbox:addItem(name, {
            name = name,
            desc = getText(key .. "_desc"),
            region = { name = name, points = { unemployed = { start.spawn } } },
            zoomX = start.spawn.posX,
            zoomY = start.spawn.posY,
            zoomS = 13,
        })
    end
    picker.listbox.selected = 1
    picker.selectedRegion = nil
    picker.selectedMapIndex = nil
    picker.previousScreen = "NewGameScreen"
    -- The stock image preview can render before the world tracks explored cells.
    local map = getMapInfo("Muldraugh, KY")
    if map and fileExists(map.dir .. "/pyramid.zip") then
        picker.mapPanel.mapAPI:getStyleAPI():clear()
        picker.mapPanel:setImagePyramid(map.dir .. "/pyramid.zip")
    end
    picker:recalculateMapSize()
    picker:setVisible(true, joypad)
end

local vanillaClickPlay
local function clickPlayWithShelterPicker(self)
    local item = self.selectedItem and self.selectedItem.data
    if not item or item.challenge ~= challenge then
        return vanillaClickPlay(self)
    end

    local joypad = self.joyfocus
    self:setVisible(false)
    local menu = MainScreen.instance
    local world = getWorld()
    local picker = MapSpawnSelect.instance
    -- The challenge generates its own save name. The picker only sets a spawn.
    menu.createWorld = false
    world:setGameMode(challenge.gameMode)
    menu:setDefaultSandboxVars()
    ChallengeData.chosenChallenge = challenge
    local worldName = ZombRand(100000) .. ZombRand(100000) .. ZombRand(100000) .. ZombRand(100000)
    doChallenge(challenge)
    world:setWorld(worldName)
    createWorld(worldName)
    picker:saveGenParams()
    showShelterPicker(picker, joypad)
end

local function getStart(state, player)
    if not state.startId then
        local x, y = player:getX(), player:getY()
        for _, start in ipairs(starts) do
            if math.abs(x - start.spawn.posX) <= 24 and math.abs(y - start.spawn.posY) <= 24 then
                state.startId = start.id
                return start
            end
        end
        -- Earlier saves without a placement record could only start in Doe Valley.
        state.startId = starts[1].id
    end

    for _, start in ipairs(starts) do
        if start.id == state.startId then
            return start
        end
    end
end

local function isParkingSpotClear(spot)
    local halfWidth = spot.facesEast and 3 or 1
    local halfHeight = spot.facesEast and 1 or 3
    for x = spot.x - halfWidth, spot.x + halfWidth do
        for y = spot.y - halfHeight, spot.y + halfHeight do
            local square = getSquare(x, y, 0)
            if not square or not square:isOutside() or not square:isFree(false)
                or square:isVehicleIntersecting() then
                return false
            end
        end
    end
    return true
end

local function placeVan(start)
    local worldSpawner = getWorld():getRandomizedWorldBase()
    for _, spot in ipairs(start.parking) do
        if isParkingSpotClear(spot) then
            local direction = spot.facesEast and 0 or math.pi / 2
            local van = worldSpawner:addVehicle(
                spot.x + 0.5, spot.y + 0.5, 0, direction, nil, stepVanScript, nil, nil
            )
            -- A rejected placement returns a vehicle without a save database ID.
            if van and van:getSqlId() ~= -1 then
                van:repair()
                local tank = van:getPartById("GasTank")
                tank:setContainerContentAmount(tank:getContainerCapacity() / 2)
                van:setLocked(false)
                return van, spot
            end
        end
    end
end

local function unlockShelterExit(start)
    for _, position in ipairs(start.doors) do
        local square = getSquare(position.x, position.y, position.z)
        local door = square and square:getIsoDoor()
        if door then
            door:setLocked(false)
            door:setLockedByKey(false)
        end
    end
end

local function isThisChallenge()
    local core = getCore()
    return core:isChallenge() and core:getChallengeID() == challenge.id
end

local function prepareStart()
    if not isThisChallenge() then
        return true
    end

    local state = ModData.getOrCreate(challenge.id)
    if state.vanPlaced and not state.shelterPending then
        return true
    end

    local player = getSpecificPlayer(0)
    if not player then
        return false
    end

    local start = getStart(state, player)
    if not start then
        return true
    end
    if state.shelterPending and Shelters.prepare(player, start.id) then
        state.shelterPending = nil
    end

    if not state.vanPlaced then
        local van, spot = placeVan(start)
        if not van then
            return false
        end
        player:getInventory():AddItem(van:createVehicleKey())
        unlockShelterExit(start)
        state.vanPlaced = true
        print("[DoeValleyDeparture] Starter van placed in " .. start.id .. " at " .. spot.x .. ", " .. spot.y)
    end
    return not state.shelterPending
end

local function retryStart()
    if prepareStart() then
        Events.EveryOneMinute.Remove(retryStart)
    end
end

local function onGameStart()
    if isThisChallenge() and not prepareStart() then
        print("[DoeValleyDeparture] Waiting for the shelter or a clear starter van parking spot")
        Events.EveryOneMinute.Add(retryStart)
    end
end

local function onNewGame(player)
    if player and isThisChallenge() then
        local state = ModData.getOrCreate(challenge.id)
        if not state.startId and not state.vanPlaced then
            state.shelterPending = true
        end
    end
end

function challenge.OnInitWorld()
    SandboxVars.StarterKit = false
end

function challenge.AddPlayer() end
function challenge.RemovePlayer() end
function challenge.Render() end

Events.OnChallengeQuery.Add(function()
    addChallenge(challenge)
    if not vanillaClickPlay then
        vanillaClickPlay = NewGameScreen.clickPlay
        NewGameScreen.clickPlay = clickPlayWithShelterPicker
    end
end)
Events.OnNewGame.Add(onNewGame)
Events.OnGameStart.Add(onGameStart)
