--[[
    ProgressionSystem.lua
    ======================
    Manages player progression, unlocks, and save data.

    This module:
    - Tracks completed levels and stages
    - Manages skill unlocks
    - Handles save/load with DataStore
    - Provides progression analytics

    Location: ReplicatedStorage/Modules/ProgressionSystem.lua
]]

local ProgressionSystem = {}
ProgressionSystem.__index = ProgressionSystem

-- Services
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

-- Constants
local DATA_STORE_NAME = "PythonLearningProgress_v1"
local AUTO_SAVE_INTERVAL = 60  -- seconds

--============================================================================
-- STAGE DEFINITIONS
--============================================================================

ProgressionSystem.Stages = {
    [0] = {
        name = "Introduction to Code",
        description = "Learn what code is and how it works",
        objectives = {
            "Understand what Python is",
            "See how commands run top-to-bottom",
            "Watch code control a character",
        },
        requiredToComplete = 1,  -- Number of levels to complete
        unlocksCommands = {},    -- No commands (observation only)
        concepts = {"code", "commands", "execution"},
    },
    [1] = {
        name = "Basic Commands",
        description = "Learn to control your character with simple commands",
        objectives = {
            "Use move_forward() to walk",
            "Use turn_left() and turn_right() to change direction",
            "Use jump() to hop over obstacles",
            "Complete a simple path",
        },
        requiredToComplete = 5,
        unlocksCommands = {"move_forward", "move_backward", "turn_left", "turn_right", "jump", "wait"},
        concepts = {"function calls", "parentheses", "sequential execution"},
    },
    [2] = {
        name = "Variables",
        description = "Store and use data with variables",
        objectives = {
            "Create a variable with a number",
            "Use a variable to control repetition",
            "Modify variable values",
        },
        requiredToComplete = 5,
        unlocksCommands = {"print"},
        concepts = {"variables", "assignment", "numbers", "data types"},
    },
    [3] = {
        name = "Conditions",
        description = "Make decisions with if/else statements",
        objectives = {
            "Use if to check a condition",
            "Use else to handle the opposite case",
            "Combine conditions with and/or",
        },
        requiredToComplete = 6,
        unlocksCommands = {"is_blocked", "can_move", "at_goal", "sense_color"},
        concepts = {"if", "else", "elif", "booleans", "comparison operators"},
    },
    [4] = {
        name = "Loops",
        description = "Repeat actions with for and while loops",
        objectives = {
            "Use for loop with range()",
            "Use while loop with a condition",
            "Break out of loops early",
        },
        requiredToComplete = 6,
        unlocksCommands = {},  -- Uses Stage 3 commands
        concepts = {"for", "while", "range", "break", "continue", "iteration"},
    },
    [5] = {
        name = "Functions",
        description = "Create reusable code with functions",
        objectives = {
            "Define a function with def",
            "Use parameters to customize behavior",
            "Return values from functions",
        },
        requiredToComplete = 6,
        unlocksCommands = {"pick_up", "put_down", "use_item", "has_item"},
        concepts = {"def", "parameters", "return", "scope", "abstraction"},
    },
    [6] = {
        name = "Data Structures",
        description = "Work with lists and collections",
        objectives = {
            "Create and use lists",
            "Access elements by index",
            "Loop through list elements",
        },
        requiredToComplete = 6,
        unlocksCommands = {"get_position", "get_direction"},
        concepts = {"lists", "indexing", "len", "append", "iteration"},
    },
    [7] = {
        name = "Mini Projects",
        description = "Apply your skills to solve complex challenges",
        objectives = {
            "Build a maze-solving algorithm",
            "Create an automation script",
            "Solve logic puzzles with code",
        },
        requiredToComplete = 4,
        unlocksCommands = {},
        concepts = {"algorithms", "problem decomposition", "debugging"},
    },
    [8] = {
        name = "Advanced Concepts",
        description = "Master advanced programming techniques",
        objectives = {
            "Use nested loops and conditions",
            "Optimize code for efficiency",
            "Solve complex multi-step problems",
        },
        requiredToComplete = 5,
        unlocksCommands = {"measure_distance", "send_message"},
        concepts = {"optimization", "nested logic", "code design", "efficiency"},
    },
}

--============================================================================
-- LEVEL DEFINITIONS (for Stages 0-1)
--============================================================================

ProgressionSystem.Levels = {
    -- Stage 0: Introduction
    ["0-1"] = {
        stage = 0,
        name = "What is Code?",
        description = "Watch how code controls a character",
        type = "observation",  -- Player watches, doesn't code
        preWrittenCode = [[
# This is Python code!
# Watch what happens when it runs...

move_forward()
move_forward()
turn_right()
move_forward()
]],
        objectives = {"Watch the character follow the code"},
        hints = {"Just press RUN and observe!"},
    },
    ["0-2"] = {
        stage = 0,
        name = "Code Runs Top to Bottom",
        description = "See how code executes line by line",
        type = "observation",
        preWrittenCode = [[
# Code runs one line at a time
# From top to bottom

move_forward()  # First this runs
turn_left()     # Then this
move_forward()  # Then this
jump()          # Finally this
]],
        objectives = {"Watch the order of execution"},
        hints = {"Notice how each line runs in order"},
    },

    -- Stage 1: Basic Commands
    ["1-1"] = {
        stage = 1,
        name = "Your First Command",
        description = "Make the character move forward",
        type = "guided",
        preWrittenCode = "# Type: move_forward()\n",
        solution = "move_forward()",
        objectives = {"Make the character move one step forward"},
        hints = {
            "Type exactly: move_forward()",
            "Don't forget the parentheses ()",
        },
        gridSize = {5, 5},
        startPosition = {0, 0},
        goalPosition = {1, 0},
    },
    ["1-2"] = {
        stage = 1,
        name = "Keep Moving",
        description = "Use multiple commands to reach the goal",
        type = "guided",
        preWrittenCode = "# Move forward three times\n",
        solution = "move_forward()\nmove_forward()\nmove_forward()",
        objectives = {"Reach the goal 3 steps away"},
        hints = {
            "Use move_forward() three times",
            "Each command goes on its own line",
        },
        gridSize = {5, 5},
        startPosition = {0, 0},
        goalPosition = {3, 0},
    },
    ["1-3"] = {
        stage = 1,
        name = "Turn Around",
        description = "Learn to change direction",
        type = "practice",
        preWrittenCode = "",
        objectives = {"Turn right and reach the goal"},
        hints = {
            "Use turn_right() to face a new direction",
            "Then use move_forward() to walk",
        },
        gridSize = {5, 5},
        startPosition = {0, 0},
        startDirection = "north",
        goalPosition = {0, 2},  -- East of start
    },
    ["1-4"] = {
        stage = 1,
        name = "The L-Path",
        description = "Navigate around a corner",
        type = "practice",
        preWrittenCode = "# Go forward, turn, then forward again\n",
        objectives = {"Navigate the L-shaped path to the goal"},
        hints = {
            "Move forward first",
            "Then turn right",
            "Then move forward again",
        },
        gridSize = {5, 5},
        startPosition = {0, 0},
        goalPosition = {2, 2},
        walls = {{1, 0}, {1, 1}},  -- Walls blocking direct path
    },
    ["1-5"] = {
        stage = 1,
        name = "Jump Over",
        description = "Learn to jump over obstacles",
        type = "practice",
        preWrittenCode = "",
        objectives = {"Jump over the obstacle to reach the goal"},
        hints = {
            "Use jump() to hop over low obstacles",
            "You might need to combine jump with move_forward",
        },
        gridSize = {5, 5},
        startPosition = {0, 0},
        goalPosition = {3, 0},
        obstacles = {{1, 0}},  -- Jumpable obstacle
    },
    ["1-6"] = {
        stage = 1,
        name = "The Maze Begins",
        description = "Navigate a simple maze",
        type = "challenge",
        preWrittenCode = "# Plan your path carefully!\n",
        objectives = {"Find your way through the maze to the goal"},
        hints = {
            "Think about your path before coding",
            "Use turn_left() and turn_right() to navigate",
        },
        gridSize = {7, 7},
        startPosition = {0, 0},
        goalPosition = {6, 6},
        walls = {{1, 0}, {1, 1}, {1, 2}, {3, 2}, {3, 3}, {3, 4}, {5, 4}, {5, 5}},
    },
}

--============================================================================
-- PLAYER DATA STRUCTURE
--============================================================================

local function createDefaultPlayerData()
    return {
        -- Version for migration
        version = 1,

        -- Current progression
        currentStage = 0,
        currentLevel = "0-1",

        -- Completed content
        completedLevels = {},    -- {"0-1": true, "0-2": true, ...}
        completedStages = {},    -- {0: true, 1: true, ...}

        -- Statistics
        totalLevelsCompleted = 0,
        totalCommandsExecuted = 0,
        totalErrors = 0,
        totalPlayTime = 0,  -- seconds

        -- Achievements
        achievements = {},

        -- Settings
        settings = {
            soundEnabled = true,
            musicEnabled = true,
            showHints = true,
            autoIndent = true,
        },

        -- Timestamp
        lastPlayed = os.time(),
        firstPlayed = os.time(),
    }
end

--============================================================================
-- CONSTRUCTOR
--============================================================================

function ProgressionSystem.new()
    local self = setmetatable({}, ProgressionSystem)

    -- State
    self.playerData = {}      -- Player data cache {userId: data}
    self.dataStore = nil      -- DataStore reference
    self.isStudio = RunService:IsStudio()

    -- Callbacks
    self.onLevelComplete = nil
    self.onStageComplete = nil
    self.onAchievementUnlocked = nil

    -- Initialize DataStore
    if not self.isStudio or game:GetService("RunService"):IsRunMode() then
        local success, err = pcall(function()
            self.dataStore = DataStoreService:GetDataStore(DATA_STORE_NAME)
        end)

        if not success then
            warn("Failed to initialize DataStore:", err)
        end
    end

    return self
end

--============================================================================
-- DATA MANAGEMENT
--============================================================================

function ProgressionSystem:loadPlayerData(player)
    local userId = player.UserId
    local data = createDefaultPlayerData()

    if self.dataStore then
        local success, savedData = pcall(function()
            return self.dataStore:GetAsync("Player_" .. userId)
        end)

        if success and savedData then
            -- Merge saved data with defaults (handles new fields)
            for key, value in pairs(savedData) do
                data[key] = value
            end
        end
    end

    self.playerData[userId] = data
    return data
end

function ProgressionSystem:savePlayerData(player)
    local userId = player.UserId
    local data = self.playerData[userId]

    if not data then return false end

    -- Update last played time
    data.lastPlayed = os.time()

    if self.dataStore then
        local success, err = pcall(function()
            self.dataStore:SetAsync("Player_" .. userId, data)
        end)

        if not success then
            warn("Failed to save player data:", err)
            return false
        end
    end

    return true
end

function ProgressionSystem:getPlayerData(player)
    local userId = player.UserId
    if not self.playerData[userId] then
        self:loadPlayerData(player)
    end
    return self.playerData[userId]
end

function ProgressionSystem:clearPlayerData(player)
    local userId = player.UserId
    self.playerData[userId] = createDefaultPlayerData()

    if self.dataStore then
        pcall(function()
            self.dataStore:RemoveAsync("Player_" .. userId)
        end)
    end
end

--============================================================================
-- PROGRESSION LOGIC
--============================================================================

function ProgressionSystem:completeLevel(player, levelId)
    local data = self:getPlayerData(player)

    -- Already completed?
    if data.completedLevels[levelId] then
        return false, "Already completed"
    end

    -- Mark as completed
    data.completedLevels[levelId] = true
    data.totalLevelsCompleted = data.totalLevelsCompleted + 1

    -- Get level info
    local levelInfo = self.Levels[levelId]
    if not levelInfo then
        return false, "Unknown level"
    end

    -- Check if stage is complete
    local stageNum = levelInfo.stage
    local stageInfo = self.Stages[stageNum]

    if stageInfo then
        local stageLevelsCompleted = 0
        for lid, completed in pairs(data.completedLevels) do
            local lvl = self.Levels[lid]
            if lvl and lvl.stage == stageNum and completed then
                stageLevelsCompleted = stageLevelsCompleted + 1
            end
        end

        if stageLevelsCompleted >= stageInfo.requiredToComplete then
            if not data.completedStages[stageNum] then
                data.completedStages[stageNum] = true

                -- Unlock next stage
                if data.currentStage == stageNum then
                    data.currentStage = stageNum + 1
                end

                -- Callback for stage completion
                if self.onStageComplete then
                    self.onStageComplete(player, stageNum, stageInfo)
                end
            end
        end
    end

    -- Auto-save
    self:savePlayerData(player)

    -- Callback for level completion
    if self.onLevelComplete then
        self.onLevelComplete(player, levelId, levelInfo)
    end

    return true
end

function ProgressionSystem:getCurrentLevel(player)
    local data = self:getPlayerData(player)
    return data.currentLevel, self.Levels[data.currentLevel]
end

function ProgressionSystem:setCurrentLevel(player, levelId)
    local data = self:getPlayerData(player)

    -- Check if level exists and is unlocked
    local levelInfo = self.Levels[levelId]
    if not levelInfo then
        return false, "Unknown level"
    end

    -- Check if stage is unlocked
    if levelInfo.stage > data.currentStage then
        return false, "Stage not unlocked"
    end

    data.currentLevel = levelId
    return true
end

function ProgressionSystem:getNextLevel(player)
    local data = self:getPlayerData(player)
    local currentLevel = data.currentLevel

    -- Parse current level ID (format: "stage-level")
    local stage, level = currentLevel:match("(%d+)-(%d+)")
    stage = tonumber(stage)
    level = tonumber(level)

    if not stage or not level then
        return nil
    end

    -- Try next level in same stage
    local nextLevelId = string.format("%d-%d", stage, level + 1)
    if self.Levels[nextLevelId] then
        return nextLevelId, self.Levels[nextLevelId]
    end

    -- Try first level of next stage
    nextLevelId = string.format("%d-%d", stage + 1, 1)
    if self.Levels[nextLevelId] and data.currentStage > stage then
        return nextLevelId, self.Levels[nextLevelId]
    end

    return nil  -- No more levels
end

function ProgressionSystem:isLevelUnlocked(player, levelId)
    local data = self:getPlayerData(player)
    local levelInfo = self.Levels[levelId]

    if not levelInfo then
        return false
    end

    return levelInfo.stage <= data.currentStage
end

function ProgressionSystem:isStageUnlocked(player, stageNum)
    local data = self:getPlayerData(player)
    return stageNum <= data.currentStage
end

function ProgressionSystem:getUnlockedCommands(player)
    local data = self:getPlayerData(player)
    local commands = {}

    -- Gather all commands from unlocked stages
    for stageNum = 0, data.currentStage do
        local stageInfo = self.Stages[stageNum]
        if stageInfo and stageInfo.unlocksCommands then
            for _, cmd in ipairs(stageInfo.unlocksCommands) do
                table.insert(commands, cmd)
            end
        end
    end

    return commands
end

--============================================================================
-- STATISTICS
--============================================================================

function ProgressionSystem:recordCommandExecution(player, count)
    local data = self:getPlayerData(player)
    data.totalCommandsExecuted = data.totalCommandsExecuted + (count or 1)
end

function ProgressionSystem:recordError(player)
    local data = self:getPlayerData(player)
    data.totalErrors = data.totalErrors + 1
end

function ProgressionSystem:updatePlayTime(player, seconds)
    local data = self:getPlayerData(player)
    data.totalPlayTime = data.totalPlayTime + seconds
end

function ProgressionSystem:getStatistics(player)
    local data = self:getPlayerData(player)
    return {
        levelsCompleted = data.totalLevelsCompleted,
        stagesCompleted = 0,  -- Count from completedStages
        commandsExecuted = data.totalCommandsExecuted,
        errors = data.totalErrors,
        playTime = data.totalPlayTime,
        firstPlayed = data.firstPlayed,
        lastPlayed = data.lastPlayed,
    }
end

--============================================================================
-- ACHIEVEMENTS
--============================================================================

ProgressionSystem.Achievements = {
    first_code = {
        name = "Hello, World!",
        description = "Run your first line of code",
        icon = "🎉",
    },
    first_stage = {
        name = "Getting Started",
        description = "Complete Stage 0",
        icon = "⭐",
    },
    loop_master = {
        name = "Loop Master",
        description = "Use a loop to repeat 10+ times",
        icon = "🔄",
    },
    function_creator = {
        name = "Function Creator",
        description = "Define your first function",
        icon = "📦",
    },
    bug_hunter = {
        name = "Bug Hunter",
        description = "Fix 10 errors",
        icon = "🐛",
    },
    speed_coder = {
        name = "Speed Coder",
        description = "Complete a level in under 30 seconds",
        icon = "⚡",
    },
    perfectionist = {
        name = "Perfectionist",
        description = "Complete a level with optimal code length",
        icon = "💎",
    },
    python_master = {
        name = "Python Master",
        description = "Complete all stages",
        icon = "🐍",
    },
}

function ProgressionSystem:unlockAchievement(player, achievementId)
    local data = self:getPlayerData(player)

    if data.achievements[achievementId] then
        return false  -- Already unlocked
    end

    local achievement = self.Achievements[achievementId]
    if not achievement then
        return false
    end

    data.achievements[achievementId] = {
        unlockedAt = os.time(),
    }

    -- Callback
    if self.onAchievementUnlocked then
        self.onAchievementUnlocked(player, achievementId, achievement)
    end

    self:savePlayerData(player)
    return true
end

function ProgressionSystem:hasAchievement(player, achievementId)
    local data = self:getPlayerData(player)
    return data.achievements[achievementId] ~= nil
end

--============================================================================
-- SETTINGS
--============================================================================

function ProgressionSystem:getSetting(player, settingName)
    local data = self:getPlayerData(player)
    return data.settings[settingName]
end

function ProgressionSystem:setSetting(player, settingName, value)
    local data = self:getPlayerData(player)
    data.settings[settingName] = value
    self:savePlayerData(player)
end

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function ProgressionSystem:getStageInfo(stageNum)
    return self.Stages[stageNum]
end

function ProgressionSystem:getLevelInfo(levelId)
    return self.Levels[levelId]
end

function ProgressionSystem:getAllLevelsForStage(stageNum)
    local levels = {}
    for levelId, levelInfo in pairs(self.Levels) do
        if levelInfo.stage == stageNum then
            table.insert(levels, {id = levelId, info = levelInfo})
        end
    end
    -- Sort by level number
    table.sort(levels, function(a, b)
        local aNum = tonumber(a.id:match("%-(%d+)$"))
        local bNum = tonumber(b.id:match("%-(%d+)$"))
        return (aNum or 0) < (bNum or 0)
    end)
    return levels
end

function ProgressionSystem:getTotalLevelCount()
    local count = 0
    for _ in pairs(self.Levels) do
        count = count + 1
    end
    return count
end

function ProgressionSystem:getTotalStageCount()
    local count = 0
    for _ in pairs(self.Stages) do
        count = count + 1
    end
    return count
end

--============================================================================
-- PUBLIC API
--============================================================================

function ProgressionSystem.create()
    return ProgressionSystem.new()
end

return ProgressionSystem
