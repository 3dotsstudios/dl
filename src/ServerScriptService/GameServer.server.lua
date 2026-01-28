--[[
    GameServer.server.lua
    ======================
    Server-side game initialization and management.

    This script:
    - Initializes the game world
    - Creates level geometry
    - Handles player spawning
    - Manages server-side game state

    Location: ServerScriptService/GameServer.server.lua
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

--============================================================================
-- CONFIGURATION
--============================================================================

local GRID_SIZE = 4        -- Size of each grid cell in studs
local FLOOR_HEIGHT = 0.5   -- Height of floor tiles
local WALL_HEIGHT = 6      -- Height of walls
local SPAWN_HEIGHT = 5     -- Height to spawn player above floor

--============================================================================
-- LEVEL BUILDER
--============================================================================

local LevelBuilder = {}

function LevelBuilder.createFloor(parent, x, z, color)
    local floor = Instance.new("Part")
    floor.Name = "Floor_" .. x .. "_" .. z
    floor.Size = Vector3.new(GRID_SIZE - 0.1, FLOOR_HEIGHT, GRID_SIZE - 0.1)
    floor.Position = Vector3.new(x * GRID_SIZE, 0, z * GRID_SIZE)
    floor.Anchored = true
    floor.BrickColor = color or BrickColor.new("Medium stone grey")
    floor.Material = Enum.Material.SmoothPlastic
    floor.Parent = parent

    return floor
end

function LevelBuilder.createWall(parent, x, z)
    local wall = Instance.new("Part")
    wall.Name = "Wall_" .. x .. "_" .. z
    wall.Size = Vector3.new(GRID_SIZE, WALL_HEIGHT, GRID_SIZE)
    wall.Position = Vector3.new(x * GRID_SIZE, WALL_HEIGHT / 2, z * GRID_SIZE)
    wall.Anchored = true
    wall.BrickColor = BrickColor.new("Dark stone grey")
    wall.Material = Enum.Material.Brick
    wall.Parent = parent

    -- Set as blocking
    wall:SetAttribute("IsWall", true)
    wall:SetAttribute("Blocking", true)

    return wall
end

function LevelBuilder.createGoal(parent, x, z)
    local goal = Instance.new("Part")
    goal.Name = "Goal"
    goal.Size = Vector3.new(GRID_SIZE - 0.5, 0.2, GRID_SIZE - 0.5)
    goal.Position = Vector3.new(x * GRID_SIZE, 0.4, z * GRID_SIZE)
    goal.Anchored = true
    goal.BrickColor = BrickColor.new("Bright green")
    goal.Material = Enum.Material.Neon
    goal.Transparency = 0.3
    goal.CanCollide = false
    goal.Parent = parent

    -- Goal marker (beam of light)
    local beam = Instance.new("Part")
    beam.Name = "GoalBeam"
    beam.Size = Vector3.new(1, 20, 1)
    beam.Position = Vector3.new(x * GRID_SIZE, 10, z * GRID_SIZE)
    beam.Anchored = true
    beam.BrickColor = BrickColor.new("Bright green")
    beam.Material = Enum.Material.Neon
    beam.Transparency = 0.7
    beam.CanCollide = false
    beam.Parent = parent

    return goal
end

function LevelBuilder.createSpawnPoint(parent, x, z)
    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "SpawnPoint"
    spawn.Size = Vector3.new(GRID_SIZE - 0.5, 0.2, GRID_SIZE - 0.5)
    spawn.Position = Vector3.new(x * GRID_SIZE, 0.4, z * GRID_SIZE)
    spawn.Anchored = true
    spawn.BrickColor = BrickColor.new("Bright blue")
    spawn.Material = Enum.Material.Neon
    spawn.Transparency = 0.5
    spawn.CanCollide = false
    spawn.Neutral = true
    spawn.Parent = parent

    return spawn
end

function LevelBuilder.createObstacle(parent, x, z)
    local obstacle = Instance.new("Part")
    obstacle.Name = "Obstacle_" .. x .. "_" .. z
    obstacle.Size = Vector3.new(GRID_SIZE - 0.2, 2, GRID_SIZE - 0.2)
    obstacle.Position = Vector3.new(x * GRID_SIZE, 1, z * GRID_SIZE)
    obstacle.Anchored = true
    obstacle.BrickColor = BrickColor.new("Bright orange")
    obstacle.Material = Enum.Material.SmoothPlastic
    obstacle.Parent = parent

    -- Jumpable obstacle
    obstacle:SetAttribute("Jumpable", true)

    return obstacle
end

--============================================================================
-- LEVEL DEFINITIONS
--============================================================================

-- Level 1-1: Simple forward movement
local Level1_1 = {
    gridSize = {5, 5},
    floors = {},  -- Will be filled
    walls = {},
    goals = {{1, 0}},  -- Goal position
    spawns = {{0, 0}}, -- Spawn position
    obstacles = {},
}

-- Level 1-2: Three steps forward
local Level1_2 = {
    gridSize = {5, 5},
    floors = {},
    walls = {},
    goals = {{3, 0}},
    spawns = {{0, 0}},
    obstacles = {},
}

-- Level 1-3: Turn and move
local Level1_3 = {
    gridSize = {5, 5},
    floors = {},
    walls = {},
    goals = {{0, 2}},
    spawns = {{0, 0}},
    obstacles = {},
}

-- Level 1-4: L-shaped path
local Level1_4 = {
    gridSize = {5, 5},
    floors = {},
    walls = {{1, 0}, {1, 1}},
    goals = {{2, 2}},
    spawns = {{0, 0}},
    obstacles = {},
}

-- Level 1-5: Jump over obstacle
local Level1_5 = {
    gridSize = {5, 5},
    floors = {},
    walls = {},
    goals = {{3, 0}},
    spawns = {{0, 0}},
    obstacles = {{1, 0}},
}

-- Level 1-6: Simple maze
local Level1_6 = {
    gridSize = {7, 7},
    floors = {},
    walls = {{1, 0}, {1, 1}, {1, 2}, {3, 2}, {3, 3}, {3, 4}, {5, 4}, {5, 5}},
    goals = {{6, 6}},
    spawns = {{0, 0}},
    obstacles = {},
}

local Levels = {
    ["1-1"] = Level1_1,
    ["1-2"] = Level1_2,
    ["1-3"] = Level1_3,
    ["1-4"] = Level1_4,
    ["1-5"] = Level1_5,
    ["1-6"] = Level1_6,
}

--============================================================================
-- WORLD SETUP
--============================================================================

local function setupWorld()
    -- Create folder structure
    local levelFolder = Instance.new("Folder")
    levelFolder.Name = "CurrentLevel"
    levelFolder.Parent = workspace

    local floorsFolder = Instance.new("Folder")
    floorsFolder.Name = "Floors"
    floorsFolder.Parent = levelFolder

    local wallsFolder = Instance.new("Folder")
    wallsFolder.Name = "Walls"
    wallsFolder.Parent = levelFolder

    local goalsFolder = Instance.new("Folder")
    goalsFolder.Name = "GoalZones"
    goalsFolder.Parent = workspace

    local obstaclesFolder = Instance.new("Folder")
    obstaclesFolder.Name = "Obstacles"
    obstaclesFolder.Parent = levelFolder

    local pickablesFolder = Instance.new("Folder")
    pickablesFolder.Name = "Pickables"
    pickablesFolder.Parent = workspace

    return levelFolder, floorsFolder, wallsFolder, goalsFolder, obstaclesFolder
end

local function buildLevel(levelId)
    local levelData = Levels[levelId]
    if not levelData then
        -- Default to level 1-1
        levelData = Level1_1
    end

    -- Clear existing level
    local existingLevel = workspace:FindFirstChild("CurrentLevel")
    if existingLevel then
        existingLevel:Destroy()
    end

    local existingGoals = workspace:FindFirstChild("GoalZones")
    if existingGoals then
        existingGoals:Destroy()
    end

    -- Create new level structure
    local levelFolder, floorsFolder, wallsFolder, goalsFolder, obstaclesFolder = setupWorld()

    local gridWidth = levelData.gridSize[1]
    local gridHeight = levelData.gridSize[2]

    -- Build walls lookup for floor coloring
    local wallLookup = {}
    for _, wall in ipairs(levelData.walls) do
        wallLookup[wall[1] .. "_" .. wall[2]] = true
    end

    -- Create floor tiles
    for x = 0, gridWidth - 1 do
        for z = 0, gridHeight - 1 do
            if not wallLookup[x .. "_" .. z] then
                local color = BrickColor.new("Medium stone grey")

                -- Checkerboard pattern
                if (x + z) % 2 == 0 then
                    color = BrickColor.new("Dark stone grey")
                end

                LevelBuilder.createFloor(floorsFolder, x, z, color)
            end
        end
    end

    -- Create boundary walls
    for x = -1, gridWidth do
        LevelBuilder.createWall(wallsFolder, x, -1)
        LevelBuilder.createWall(wallsFolder, x, gridHeight)
    end
    for z = 0, gridHeight - 1 do
        LevelBuilder.createWall(wallsFolder, -1, z)
        LevelBuilder.createWall(wallsFolder, gridWidth, z)
    end

    -- Create interior walls
    for _, wall in ipairs(levelData.walls) do
        LevelBuilder.createWall(wallsFolder, wall[1], wall[2])
    end

    -- Create goals
    for _, goal in ipairs(levelData.goals) do
        LevelBuilder.createGoal(goalsFolder, goal[1], goal[2])
    end

    -- Create spawn points
    for _, spawn in ipairs(levelData.spawns) do
        LevelBuilder.createSpawnPoint(levelFolder, spawn[1], spawn[2])
    end

    -- Create obstacles
    for _, obstacle in ipairs(levelData.obstacles) do
        LevelBuilder.createObstacle(obstaclesFolder, obstacle[1], obstacle[2])
    end

    -- Create skybox / environment
    local lighting = game:GetService("Lighting")
    lighting.Ambient = Color3.fromRGB(150, 150, 170)
    lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 170)
    lighting.Brightness = 2
    lighting.ClockTime = 14
    lighting.FogEnd = 1000

    print("[GameServer] Built level:", levelId)
end

--============================================================================
-- REMOTE EVENTS
--============================================================================

local function setupRemoteEvents()
    local eventsFolder = Instance.new("Folder")
    eventsFolder.Name = "GameEvents"
    eventsFolder.Parent = ReplicatedStorage

    -- Level change event
    local loadLevelEvent = Instance.new("RemoteEvent")
    loadLevelEvent.Name = "LoadLevel"
    loadLevelEvent.Parent = eventsFolder

    loadLevelEvent.OnServerEvent:Connect(function(player, levelId)
        print("[GameServer] Player", player.Name, "requested level:", levelId)
        buildLevel(levelId)
    end)

    -- Player ready event
    local playerReadyEvent = Instance.new("RemoteEvent")
    playerReadyEvent.Name = "PlayerReady"
    playerReadyEvent.Parent = eventsFolder

    -- Level complete event
    local levelCompleteEvent = Instance.new("RemoteEvent")
    levelCompleteEvent.Name = "LevelComplete"
    levelCompleteEvent.Parent = eventsFolder

    return eventsFolder
end

--============================================================================
-- PLAYER HANDLING
--============================================================================

local function onPlayerAdded(player)
    print("[GameServer] Player joined:", player.Name)

    -- Set up player data
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local stage = Instance.new("IntValue")
    stage.Name = "Stage"
    stage.Value = 0
    stage.Parent = leaderstats

    local level = Instance.new("StringValue")
    level.Name = "Level"
    level.Value = "1-1"
    level.Parent = leaderstats

    -- Build initial level when first player joins
    if #Players:GetPlayers() == 1 then
        buildLevel("1-1")
    end
end

local function onPlayerRemoving(player)
    print("[GameServer] Player left:", player.Name)
    -- Save data is handled by ProgressionSystem
end

--============================================================================
-- INITIALIZATION
--============================================================================

local function initialize()
    print("[GameServer] Initializing...")

    -- Set up remote events
    setupRemoteEvents()

    -- Connect player events
    Players.PlayerAdded:Connect(onPlayerAdded)
    Players.PlayerRemoving:Connect(onPlayerRemoving)

    -- Handle players already in game (for studio testing)
    for _, player in ipairs(Players:GetPlayers()) do
        onPlayerAdded(player)
    end

    print("[GameServer] Initialization complete!")
end

-- Start
initialize()
