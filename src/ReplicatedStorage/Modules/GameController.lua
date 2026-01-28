--[[
    GameController.lua
    ====================
    Main controller that orchestrates all game systems.

    This module:
    - Initializes all sub-modules
    - Manages game state and flow
    - Handles level loading/transitions
    - Coordinates between UI, interpreter, and commands

    Location: ReplicatedStorage/Modules/GameController.lua
]]

local GameController = {}
GameController.__index = GameController

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Module imports (will be required at runtime)
local PythonInterpreter
local CommandHandler
local InputController
local GUIController
local ProgressionSystem

--============================================================================
-- GAME STATES
--============================================================================

local GameState = {
    LOADING = "Loading",
    TUTORIAL = "Tutorial",
    PLAYING = "Playing",
    EXECUTING = "Executing",
    SUCCESS = "Success",
    FAILED = "Failed",
    PAUSED = "Paused",
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function GameController.new()
    local self = setmetatable({}, GameController)

    -- Core modules
    self.interpreter = nil
    self.commandHandler = nil
    self.inputController = nil
    self.guiController = nil
    self.progressionSystem = nil

    -- State
    self.currentState = GameState.LOADING
    self.currentLevel = nil
    self.currentLevelData = nil
    self.player = nil
    self.character = nil

    -- Level state
    self.startPosition = Vector3.new(0, 5, 0)
    self.startRotation = 0
    self.goalPosition = Vector3.new(0, 5, 0)

    -- Execution state
    self.executionCoroutine = nil
    self.commandIndex = 0
    self.totalCommands = 0

    -- Callbacks
    self.onStateChanged = nil
    self.onLevelComplete = nil
    self.onLevelFailed = nil

    return self
end

--============================================================================
-- INITIALIZATION
--============================================================================

function GameController:initialize(player)
    self.player = player

    -- Import modules
    local Modules = ReplicatedStorage:WaitForChild("Modules")

    PythonInterpreter = require(Modules:WaitForChild("PythonInterpreter"))
    CommandHandler = require(Modules:WaitForChild("CommandHandler"))
    InputController = require(Modules:WaitForChild("InputController"))
    GUIController = require(Modules:WaitForChild("GUIController"))
    ProgressionSystem = require(Modules:WaitForChild("ProgressionSystem"))

    -- Create module instances
    self.interpreter = PythonInterpreter.create()
    self.commandHandler = CommandHandler.create()
    self.inputController = InputController.create()
    self.guiController = GUIController.create()
    self.progressionSystem = ProgressionSystem.create()

    -- Initialize GUI
    local playerGui = player:WaitForChild("PlayerGui")
    self.guiController:initialize(playerGui)

    -- Load player data
    self.progressionSystem:loadPlayerData(player)

    -- Set up callbacks
    self:setupCallbacks()

    -- Wait for character
    self:setupCharacter()

    -- Load current level
    local levelId = self.progressionSystem:getPlayerData(player).currentLevel
    self:loadLevel(levelId)

    -- Set state to playing
    self:setState(GameState.PLAYING)

    return self
end

function GameController:setupCharacter()
    local function onCharacterAdded(character)
        self.character = character
        self.commandHandler:setCharacter(character)

        -- Reset position when respawning
        if self.currentLevelData then
            self:resetPlayerPosition()
        end
    end

    if self.player.Character then
        onCharacterAdded(self.player.Character)
    end

    self.player.CharacterAdded:Connect(onCharacterAdded)
end

function GameController:setupCallbacks()
    -- GUI callbacks
    self.guiController.onRunCode = function(code)
        self:runCode(code)
    end

    self.guiController.onResetCode = function()
        self:resetLevel()
    end

    self.guiController.onCodeChanged = function(code)
        self.inputController:setCode(code)
    end

    -- Input controller callbacks
    self.inputController.onCodeChanged = function(code)
        self.guiController:setCode(code)
    end

    self.inputController.onRunRequested = function()
        self:runCode(self.inputController:getCode())
    end

    self.inputController.onResetRequested = function()
        self:resetLevel()
    end

    self.inputController.onCommandSelected = function(command)
        self.guiController:appendInfo("Added: " .. command .. "()")
    end

    -- Input type change callback
    self.inputController.onInputTypeChanged = function(newType, oldType)
        self:handleInputTypeChange(newType)
    end

    -- Command handler callbacks
    self.commandHandler.onCommandStart = function(cmd, index)
        self.commandIndex = index
        self.guiController:highlightLine(cmd.line or index)
        self.guiController:appendInfo("Executing: " .. cmd.command .. "()")
    end

    self.commandHandler.onCommandEnd = function(cmd, index, success, result)
        if not success then
            self.guiController:appendError("Command failed: " .. tostring(result))
        end
    end

    self.commandHandler.onError = function(cmd, errorMsg)
        self.guiController:appendError(errorMsg)
    end

    -- Progression callbacks
    self.progressionSystem.onLevelComplete = function(player, levelId, levelInfo)
        self:handleLevelComplete(levelId, levelInfo)
    end

    self.progressionSystem.onStageComplete = function(player, stageNum, stageInfo)
        self:handleStageComplete(stageNum, stageInfo)
    end

    self.progressionSystem.onAchievementUnlocked = function(player, achievementId, achievement)
        self:handleAchievementUnlocked(achievementId, achievement)
    end
end

function GameController:handleInputTypeChange(inputType)
    if inputType == InputController.InputType.GAMEPAD then
        -- Show command picker for controller users
        local commands = self.progressionSystem:getUnlockedCommands(self.player)
        self.inputController:setAvailableCommands(commands)
        self.guiController:showCommandPicker()
        self.guiController:updateCommandPicker(commands, 1)
        self.guiController:updateControlHints(self.inputController:getControlHints())
    else
        self.guiController:hideCommandPicker()
        self.guiController:updateControlHints(self.inputController:getControlHints())
    end
end

--============================================================================
-- LEVEL MANAGEMENT
--============================================================================

function GameController:loadLevel(levelId)
    local levelData = self.progressionSystem:getLevelInfo(levelId)

    if not levelData then
        warn("Level not found:", levelId)
        return false
    end

    self.currentLevel = levelId
    self.currentLevelData = levelData

    -- Set up interpreter with stage-appropriate commands
    local stageNum = levelData.stage
    self.commandHandler:setStage(stageNum)
    self.interpreter:setAllowedCommands(self.commandHandler:getCommandList())

    -- Update available commands for input controller
    local commands = self.commandHandler:getCommandList()
    self.inputController:setAvailableCommands(commands)

    -- Update GUI
    self.guiController:clearConsole()
    self.guiController:setObjective("Level: " .. levelData.name .. "\n" .. levelData.description)

    -- Set pre-written code if any
    if levelData.preWrittenCode then
        self.guiController:setCode(levelData.preWrittenCode)
        self.inputController:setCode(levelData.preWrittenCode)
    else
        self.guiController:clearCode()
        self.inputController:clearCode()
    end

    -- Set read-only for observation levels
    self.guiController:setReadOnly(levelData.type == "observation")

    -- Reset player position
    self:resetPlayerPosition()

    -- Show tutorial for Stage 0
    if stageNum == 0 then
        self:showStage0Tutorial(levelData)
    end

    -- Show level intro
    self:showLevelIntro(levelData)

    return true
end

function GameController:resetLevel()
    self.commandHandler:stopExecution()
    self:resetPlayerPosition()
    self.guiController:clearConsole()
    self.guiController:appendInfo("Level reset!")

    -- Restore pre-written code
    if self.currentLevelData and self.currentLevelData.preWrittenCode then
        self.guiController:setCode(self.currentLevelData.preWrittenCode)
    end

    self:setState(GameState.PLAYING)
end

function GameController:resetPlayerPosition()
    if not self.character then return end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end

    -- Calculate position from level data
    local levelData = self.currentLevelData
    if not levelData then return end

    local gridSize = levelData.gridSize or {5, 5}
    local startPos = levelData.startPosition or {0, 0}
    local stepDistance = 4  -- Same as CommandHandler

    local worldX = startPos[1] * stepDistance
    local worldZ = startPos[2] * stepDistance

    rootPart.CFrame = CFrame.new(worldX, 5, worldZ)

    -- Reset command handler state
    self.commandHandler:resetPosition()

    -- Set facing direction
    local startDir = levelData.startDirection or "north"
    self.commandHandler.facing = startDir
end

function GameController:nextLevel()
    local nextLevelId, nextLevelData = self.progressionSystem:getNextLevel(self.player)

    if nextLevelId then
        self.progressionSystem:setCurrentLevel(self.player, nextLevelId)
        self:loadLevel(nextLevelId)
        return true
    end

    return false  -- No more levels
end

--============================================================================
-- CODE EXECUTION
--============================================================================

function GameController:runCode(code)
    if self.currentState == GameState.EXECUTING then
        self.guiController:appendError("Already running! Wait for execution to complete.")
        return
    end

    self:setState(GameState.EXECUTING)
    self.guiController:clearConsole()
    self.guiController:appendInfo("Running code...")

    -- Execute the code through the interpreter
    local success, result, output = self.interpreter:execute(code)

    if not success then
        -- Display errors
        local errors = self.interpreter:getFormattedErrors()
        for _, err in ipairs(errors) do
            self.guiController:appendError(err)
        end
        self.progressionSystem:recordError(self.player)
        self:setState(GameState.FAILED)
        return
    end

    -- Display print output
    if output then
        for _, line in ipairs(output) do
            self.guiController:appendConsole(line)
        end
    end

    -- Execute game commands
    local commands = result  -- result contains the command queue
    if commands and #commands > 0 then
        self.totalCommands = #commands
        self.commandIndex = 0

        -- Record statistics
        self.progressionSystem:recordCommandExecution(self.player, #commands)

        -- Execute commands
        self.commandHandler:executeQueue(commands)

        -- Wait for execution to complete, then check goal
        spawn(function()
            while self.commandHandler.isExecuting do
                wait(0.1)
            end
            self:checkLevelComplete()
        end)
    else
        -- No commands to execute
        self.guiController:appendInfo("No commands to execute!")
        self:setState(GameState.PLAYING)
    end

    -- First code achievement
    if not self.progressionSystem:hasAchievement(self.player, "first_code") then
        self.progressionSystem:unlockAchievement(self.player, "first_code")
    end
end

function GameController:checkLevelComplete()
    -- Check if player reached the goal
    local atGoal = self.commandHandler.commandHandlers.at_goal(self.commandHandler)

    if atGoal then
        self:setState(GameState.SUCCESS)
        self.guiController:appendSuccess("Level Complete!")

        -- Mark level as complete
        self.progressionSystem:completeLevel(self.player, self.currentLevel)

        -- Show success dialog
        self.guiController:showTutorialDialog(
            "Success!",
            "You completed the level!\n\nYou used " .. self.totalCommands .. " commands.",
            "Next Level"
        )
    else
        self:setState(GameState.FAILED)
        self.guiController:appendError("You didn't reach the goal. Try again!")

        -- Show hint
        if self.currentLevelData and self.currentLevelData.hints then
            local hint = self.currentLevelData.hints[1]
            self.guiController:appendInfo("Hint: " .. hint)
        end
    end
end

--============================================================================
-- TUTORIALS
--============================================================================

function GameController:showStage0Tutorial(levelData)
    local tutorials = {
        ["0-1"] = {
            title = "Welcome to Python Learning!",
            content = [[
This game will teach you how to code in Python!

Python is a programming language - a way to give instructions to computers.

In this first level, just watch what happens when code runs.
The code on the left will control the character on the right.

Press the green RUN button to see the code in action!]],
        },
        ["0-2"] = {
            title = "Code Runs Top to Bottom",
            content = [[
Here's an important concept:

Code runs ONE LINE AT A TIME, from TOP to BOTTOM.

The computer reads the first line, does what it says,
then moves to the next line, and so on.

Watch carefully as each line executes in order!]],
        },
    }

    local tutorial = tutorials[self.currentLevel]
    if tutorial then
        self.guiController:showTutorialDialog(tutorial.title, tutorial.content, "Got it!")
    end
end

function GameController:showLevelIntro(levelData)
    if levelData.stage > 0 then
        -- Show objectives for non-intro levels
        local objectiveText = "Objectives:\n"
        for i, obj in ipairs(levelData.objectives or {}) do
            objectiveText = objectiveText .. "• " .. obj .. "\n"
        end
        self.guiController:setObjective(levelData.name .. "\n\n" .. objectiveText)
    end
end

--============================================================================
-- EVENT HANDLERS
--============================================================================

function GameController:handleLevelComplete(levelId, levelInfo)
    -- Additional completion handling
    self.guiController:appendSuccess("★ Level '" .. levelInfo.name .. "' completed!")
end

function GameController:handleStageComplete(stageNum, stageInfo)
    self.guiController:showTutorialDialog(
        "Stage Complete!",
        "Congratulations!\n\nYou've completed: " .. stageInfo.name .. "\n\n" ..
        "You've learned: " .. table.concat(stageInfo.concepts, ", ") .. "\n\n" ..
        "New commands are now available!",
        "Continue"
    )

    -- First stage achievement
    if stageNum == 0 and not self.progressionSystem:hasAchievement(self.player, "first_stage") then
        self.progressionSystem:unlockAchievement(self.player, "first_stage")
    end
end

function GameController:handleAchievementUnlocked(achievementId, achievement)
    self.guiController:appendSuccess(
        achievement.icon .. " Achievement Unlocked: " .. achievement.name
    )
end

--============================================================================
-- STATE MANAGEMENT
--============================================================================

function GameController:setState(newState)
    local oldState = self.currentState
    self.currentState = newState

    if self.onStateChanged then
        self.onStateChanged(newState, oldState)
    end

    -- Update UI based on state
    if newState == GameState.EXECUTING then
        self.guiController.runButton.Text = "Running..."
        self.guiController:setReadOnly(true)
    elseif newState == GameState.PLAYING then
        self.guiController.runButton.Text = "▶ Run"
        local isObservation = self.currentLevelData and self.currentLevelData.type == "observation"
        self.guiController:setReadOnly(isObservation)
    elseif newState == GameState.SUCCESS then
        self.guiController.runButton.Text = "▶ Run"
    elseif newState == GameState.FAILED then
        self.guiController.runButton.Text = "▶ Try Again"
    end
end

function GameController:getState()
    return self.currentState
end

--============================================================================
-- CLEANUP
--============================================================================

function GameController:destroy()
    if self.commandHandler then
        self.commandHandler:stopExecution()
    end

    if self.inputController then
        self.inputController:destroy()
    end

    if self.guiController then
        self.guiController:destroy()
    end

    if self.progressionSystem then
        self.progressionSystem:savePlayerData(self.player)
    end
end

--============================================================================
-- PUBLIC API
--============================================================================

function GameController.create()
    return GameController.new()
end

-- Export GameState enum
GameController.GameState = GameState

return GameController
