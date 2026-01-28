--[[
    GameClient.client.lua
    ======================
    Client-side game initialization and management.

    This script:
    - Initializes the GameController for the local player
    - Handles client-side input and UI
    - Communicates with server for level changes

    Location: StarterPlayer/StarterPlayerScripts/GameClient.client.lua
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

--============================================================================
-- WAIT FOR MODULES
--============================================================================

-- Wait for ReplicatedStorage modules to be available
local Modules = ReplicatedStorage:WaitForChild("Modules", 30)
if not Modules then
    error("[GameClient] Failed to find Modules folder!")
end

-- Wait for essential modules
local GameController = require(Modules:WaitForChild("GameController", 10))

--============================================================================
-- WAIT FOR SERVER
--============================================================================

-- Wait for game events from server
local GameEvents = ReplicatedStorage:WaitForChild("GameEvents", 30)
if not GameEvents then
    warn("[GameClient] Game events not found, waiting...")
    repeat
        wait(1)
        GameEvents = ReplicatedStorage:FindFirstChild("GameEvents")
    until GameEvents
end

--============================================================================
-- GAME INITIALIZATION
--============================================================================

local gameController = nil

local function initializeGame()
    print("[GameClient] Initializing game for player:", LocalPlayer.Name)

    -- Wait for character
    if not LocalPlayer.Character then
        LocalPlayer.CharacterAdded:Wait()
    end

    -- Create and initialize game controller
    gameController = GameController.create()
    gameController:initialize(LocalPlayer)

    -- Set up state change handler
    gameController.onStateChanged = function(newState, oldState)
        print("[GameClient] State changed:", oldState, "->", newState)
    end

    -- Set up level complete handler
    gameController.onLevelComplete = function(levelId)
        print("[GameClient] Level complete:", levelId)

        -- Notify server
        local levelCompleteEvent = GameEvents:FindFirstChild("LevelComplete")
        if levelCompleteEvent then
            levelCompleteEvent:FireServer(levelId)
        end
    end

    print("[GameClient] Game initialized successfully!")
end

--============================================================================
-- KEYBOARD SHORTCUTS
--============================================================================

local function setupKeyboardShortcuts()
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end

        -- Toggle UI visibility with Tab
        if input.KeyCode == Enum.KeyCode.Tab then
            if gameController and gameController.guiController then
                gameController.guiController:toggle()
            end
        end

        -- Quick reset with R
        if input.KeyCode == Enum.KeyCode.R then
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or
               UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
                if gameController then
                    gameController:resetLevel()
                end
            end
        end
    end)
end

--============================================================================
-- LEVEL LOADING
--============================================================================

local function setupLevelLoading()
    -- Handle level load requests
    local loadLevelEvent = GameEvents:FindFirstChild("LoadLevel")
    if loadLevelEvent then
        loadLevelEvent.OnClientEvent:Connect(function(levelId)
            if gameController then
                gameController:loadLevel(levelId)
            end
        end)
    end
end

--============================================================================
-- CLEANUP
--============================================================================

local function cleanup()
    if gameController then
        gameController:destroy()
        gameController = nil
    end
end

-- Clean up when player leaves
LocalPlayer.AncestryChanged:Connect(function(_, parent)
    if not parent then
        cleanup()
    end
end)

--============================================================================
-- START
--============================================================================

local function start()
    print("[GameClient] Starting...")

    -- Wait a moment for everything to load
    wait(1)

    -- Initialize the game
    local success, err = pcall(initializeGame)
    if not success then
        warn("[GameClient] Failed to initialize:", err)
        return
    end

    -- Set up input handling
    setupKeyboardShortcuts()
    setupLevelLoading()

    print("[GameClient] Ready to play!")
end

-- Start the game
start()
