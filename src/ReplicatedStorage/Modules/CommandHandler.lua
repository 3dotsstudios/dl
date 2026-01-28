--[[
    CommandHandler.lua
    ===================
    Handles whitelisted Python-like commands and maps them to Roblox game actions.

    This module defines:
    - Command whitelist for each learning stage
    - Command execution logic
    - Character movement and action handlers
    - Command queue processing

    SECURITY: Only commands in the whitelist can execute.

    Location: ReplicatedStorage/Modules/CommandHandler.lua
]]

local CommandHandler = {}
CommandHandler.__index = CommandHandler

-- Services
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

--============================================================================
-- COMMAND DEFINITIONS BY STAGE
--============================================================================

-- Stage 0: Introduction (no commands - observation only)
CommandHandler.Stage0Commands = {}

-- Stage 1: Basic Movement Commands
CommandHandler.Stage1Commands = {
    "move_forward",
    "move_backward",
    "turn_left",
    "turn_right",
    "jump",
    "wait",
}

-- Stage 2: Variables (Stage 1 + print for debugging)
CommandHandler.Stage2Commands = {
    "move_forward",
    "move_backward",
    "turn_left",
    "turn_right",
    "jump",
    "wait",
    "print",  -- For variable output
}

-- Stage 3: Conditions (Stage 2 + sensing commands)
CommandHandler.Stage3Commands = {
    "move_forward",
    "move_backward",
    "turn_left",
    "turn_right",
    "jump",
    "wait",
    "print",
    "is_blocked",      -- Check if path is blocked
    "can_move",        -- Check if can move in direction
    "at_goal",         -- Check if at goal position
    "sense_color",     -- Detect floor color
}

-- Stage 4: Loops (same as Stage 3)
CommandHandler.Stage4Commands = {
    "move_forward",
    "move_backward",
    "turn_left",
    "turn_right",
    "jump",
    "wait",
    "print",
    "is_blocked",
    "can_move",
    "at_goal",
    "sense_color",
}

-- Stage 5: Functions (Stage 4 + interaction)
CommandHandler.Stage5Commands = {
    "move_forward",
    "move_backward",
    "turn_left",
    "turn_right",
    "jump",
    "wait",
    "print",
    "is_blocked",
    "can_move",
    "at_goal",
    "sense_color",
    "pick_up",         -- Pick up item
    "put_down",        -- Put down item
    "use_item",        -- Use held item
    "has_item",        -- Check if holding item
}

-- Stage 6+: Full command set
CommandHandler.FullCommands = {
    "move_forward",
    "move_backward",
    "turn_left",
    "turn_right",
    "jump",
    "wait",
    "print",
    "is_blocked",
    "can_move",
    "at_goal",
    "sense_color",
    "pick_up",
    "put_down",
    "use_item",
    "has_item",
    "get_position",    -- Get current position
    "get_direction",   -- Get facing direction
    "measure_distance", -- Measure distance to object
    "send_message",    -- Communicate (for multiplayer puzzles)
}

--============================================================================
-- COMMAND METADATA (for UI hints and documentation)
--============================================================================

CommandHandler.CommandInfo = {
    move_forward = {
        description = "Move one step forward in the direction you're facing",
        syntax = "move_forward()",
        parameters = {},
        example = "move_forward()  # Walk forward one step",
        category = "movement",
    },
    move_backward = {
        description = "Move one step backward",
        syntax = "move_backward()",
        parameters = {},
        example = "move_backward()  # Walk backward one step",
        category = "movement",
    },
    turn_left = {
        description = "Turn 90 degrees to the left",
        syntax = "turn_left()",
        parameters = {},
        example = "turn_left()  # Face left",
        category = "movement",
    },
    turn_right = {
        description = "Turn 90 degrees to the right",
        syntax = "turn_right()",
        parameters = {},
        example = "turn_right()  # Face right",
        category = "movement",
    },
    jump = {
        description = "Jump up",
        syntax = "jump()",
        parameters = {},
        example = "jump()  # Jump once",
        category = "movement",
    },
    wait = {
        description = "Wait for a number of seconds",
        syntax = "wait(seconds)",
        parameters = {
            {name = "seconds", type = "number", description = "How long to wait (default: 1)"}
        },
        example = "wait(2)  # Wait for 2 seconds",
        category = "timing",
    },
    is_blocked = {
        description = "Check if the path ahead is blocked",
        syntax = "is_blocked()",
        parameters = {},
        returns = "boolean",
        example = "if is_blocked():\n    turn_left()",
        category = "sensing",
    },
    can_move = {
        description = "Check if you can move in a direction",
        syntax = "can_move(direction)",
        parameters = {
            {name = "direction", type = "string", description = "'forward', 'backward', 'left', 'right'"}
        },
        returns = "boolean",
        example = "if can_move('forward'):\n    move_forward()",
        category = "sensing",
    },
    at_goal = {
        description = "Check if you've reached the goal",
        syntax = "at_goal()",
        parameters = {},
        returns = "boolean",
        example = "while not at_goal():\n    move_forward()",
        category = "sensing",
    },
    sense_color = {
        description = "Detect the color of the floor below you",
        syntax = "sense_color()",
        parameters = {},
        returns = "string",
        example = "color = sense_color()\nif color == 'red':\n    jump()",
        category = "sensing",
    },
    pick_up = {
        description = "Pick up an item in front of you",
        syntax = "pick_up()",
        parameters = {},
        returns = "boolean",
        example = "if pick_up():\n    print('Got it!')",
        category = "interaction",
    },
    put_down = {
        description = "Put down the item you're holding",
        syntax = "put_down()",
        parameters = {},
        returns = "boolean",
        example = "put_down()  # Place item on the ground",
        category = "interaction",
    },
    use_item = {
        description = "Use the item you're holding",
        syntax = "use_item()",
        parameters = {},
        returns = "boolean",
        example = "use_item()  # Activate the held item",
        category = "interaction",
    },
    has_item = {
        description = "Check if you're holding an item",
        syntax = "has_item()",
        parameters = {},
        returns = "boolean",
        example = "if has_item():\n    use_item()",
        category = "sensing",
    },
    get_position = {
        description = "Get your current grid position",
        syntax = "get_position()",
        parameters = {},
        returns = "table",
        example = "pos = get_position()\nprint(pos[0], pos[1])",
        category = "sensing",
    },
    get_direction = {
        description = "Get the direction you're facing",
        syntax = "get_direction()",
        parameters = {},
        returns = "string",
        example = "dir = get_direction()  # 'north', 'south', 'east', 'west'",
        category = "sensing",
    },
}

--============================================================================
-- MOVEMENT CONFIGURATION
--============================================================================

local MOVEMENT_CONFIG = {
    stepDistance = 4,        -- Distance per step (studs)
    turnAngle = 90,          -- Degrees per turn
    moveDuration = 0.4,      -- Time for one move (seconds)
    turnDuration = 0.25,     -- Time for one turn (seconds)
    jumpHeight = 8,          -- Jump height (studs)
    jumpDuration = 0.5,      -- Time for jump (seconds)
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function CommandHandler.new()
    local self = setmetatable({}, CommandHandler)

    -- State
    self.character = nil          -- The player's character
    self.currentStage = 1         -- Current learning stage
    self.allowedCommands = {}     -- Commands allowed at current stage
    self.isExecuting = false      -- Whether commands are being executed
    self.commandQueue = {}        -- Queue of commands to execute
    self.heldItem = nil           -- Currently held item
    self.gridPosition = {x = 0, z = 0}  -- Position on grid
    self.facing = "north"         -- Current facing direction

    -- Callbacks
    self.onCommandStart = nil     -- Called when command starts
    self.onCommandEnd = nil       -- Called when command ends
    self.onError = nil            -- Called on command error

    -- Initialize with Stage 1 commands
    self:setStage(1)

    return self
end

--============================================================================
-- STAGE MANAGEMENT
--============================================================================

function CommandHandler:setStage(stageNumber)
    self.currentStage = stageNumber

    local stageCommands = {
        [0] = CommandHandler.Stage0Commands,
        [1] = CommandHandler.Stage1Commands,
        [2] = CommandHandler.Stage2Commands,
        [3] = CommandHandler.Stage3Commands,
        [4] = CommandHandler.Stage4Commands,
        [5] = CommandHandler.Stage5Commands,
    }

    self.allowedCommands = stageCommands[stageNumber] or CommandHandler.FullCommands
end

function CommandHandler:getCommandList()
    return self.allowedCommands
end

function CommandHandler:getCommandInfo(commandName)
    return CommandHandler.CommandInfo[commandName]
end

function CommandHandler:isCommandAllowed(commandName)
    for _, cmd in ipairs(self.allowedCommands) do
        if cmd == commandName then
            return true
        end
    end
    return false
end

--============================================================================
-- CHARACTER MANAGEMENT
--============================================================================

function CommandHandler:setCharacter(character)
    self.character = character

    -- Initialize grid position from character position
    if character then
        local rootPart = character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            self.gridPosition = {
                x = math.floor(rootPart.Position.X / MOVEMENT_CONFIG.stepDistance + 0.5),
                z = math.floor(rootPart.Position.Z / MOVEMENT_CONFIG.stepDistance + 0.5)
            }
        end
    end
end

function CommandHandler:getCharacter()
    return self.character
end

--============================================================================
-- COMMAND EXECUTION
--============================================================================

function CommandHandler:executeQueue(commands)
    if self.isExecuting then
        return false, "Already executing commands"
    end

    self.isExecuting = true
    self.commandQueue = commands

    -- Execute commands sequentially
    spawn(function()
        for i, cmd in ipairs(self.commandQueue) do
            if not self.isExecuting then
                break  -- Execution was stopped
            end

            -- Notify command start
            if self.onCommandStart then
                self.onCommandStart(cmd, i)
            end

            -- Execute the command
            local success, result = self:executeCommand(cmd)

            -- Notify command end
            if self.onCommandEnd then
                self.onCommandEnd(cmd, i, success, result)
            end

            if not success and self.onError then
                self.onError(cmd, result)
            end
        end

        self.isExecuting = false
    end)

    return true
end

function CommandHandler:stopExecution()
    self.isExecuting = false
    self.commandQueue = {}
end

function CommandHandler:executeCommand(cmd)
    local commandName = cmd.command
    local args = cmd.arguments or {}

    -- Check if command is allowed
    if not self:isCommandAllowed(commandName) then
        return false, "Command '" .. commandName .. "' is not available at this stage"
    end

    -- Get the command handler
    local handler = self.commandHandlers[commandName]
    if not handler then
        return false, "Unknown command: " .. commandName
    end

    -- Execute the command
    local success, result = pcall(function()
        return handler(self, table.unpack(args))
    end)

    if not success then
        return false, result
    end

    return true, result
end

--============================================================================
-- COMMAND HANDLERS
--============================================================================

CommandHandler.commandHandlers = {}

-- Movement: move_forward()
CommandHandler.commandHandlers.move_forward = function(self, steps)
    steps = steps or 1

    if not self.character then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    local humanoid = self.character:FindFirstChild("Humanoid")

    if not rootPart or not humanoid then
        return false
    end

    for i = 1, steps do
        -- Get forward direction based on current facing
        local direction = self:getFacingVector()

        -- Calculate target position
        local targetPosition = rootPart.Position + (direction * MOVEMENT_CONFIG.stepDistance)

        -- Check if movement is valid
        if not self:canMoveTo(targetPosition) then
            return false
        end

        -- Perform the movement with tween
        local tweenInfo = TweenInfo.new(
            MOVEMENT_CONFIG.moveDuration,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        )

        local targetCFrame = CFrame.new(targetPosition) * CFrame.Angles(0, math.rad(self:getFacingAngle()), 0)
        local tween = TweenService:Create(rootPart, tweenInfo, {CFrame = targetCFrame})
        tween:Play()
        tween.Completed:Wait()

        -- Update grid position
        self:updateGridPosition(direction)

        -- Small delay between steps
        if i < steps then
            wait(0.1)
        end
    end

    return true
end

-- Movement: move_backward()
CommandHandler.commandHandlers.move_backward = function(self, steps)
    steps = steps or 1

    if not self.character then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")

    if not rootPart then
        return false
    end

    for i = 1, steps do
        -- Get backward direction (opposite of facing)
        local direction = self:getFacingVector() * -1

        -- Calculate target position
        local targetPosition = rootPart.Position + (direction * MOVEMENT_CONFIG.stepDistance)

        -- Check if movement is valid
        if not self:canMoveTo(targetPosition) then
            return false
        end

        -- Perform the movement with tween
        local tweenInfo = TweenInfo.new(
            MOVEMENT_CONFIG.moveDuration,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out
        )

        local targetCFrame = CFrame.new(targetPosition) * CFrame.Angles(0, math.rad(self:getFacingAngle()), 0)
        local tween = TweenService:Create(rootPart, tweenInfo, {CFrame = targetCFrame})
        tween:Play()
        tween.Completed:Wait()

        -- Update grid position
        self:updateGridPosition(direction)

        if i < steps then
            wait(0.1)
        end
    end

    return true
end

-- Movement: turn_left()
CommandHandler.commandHandlers.turn_left = function(self)
    if not self.character then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")

    if not rootPart then
        return false
    end

    -- Update facing direction
    local directions = {"north", "west", "south", "east"}
    local currentIndex = 1
    for i, dir in ipairs(directions) do
        if dir == self.facing then
            currentIndex = i
            break
        end
    end
    self.facing = directions[(currentIndex % 4) + 1]

    -- Animate the turn
    local tweenInfo = TweenInfo.new(
        MOVEMENT_CONFIG.turnDuration,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )

    local targetCFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, math.rad(self:getFacingAngle()), 0)
    local tween = TweenService:Create(rootPart, tweenInfo, {CFrame = targetCFrame})
    tween:Play()
    tween.Completed:Wait()

    return true
end

-- Movement: turn_right()
CommandHandler.commandHandlers.turn_right = function(self)
    if not self.character then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")

    if not rootPart then
        return false
    end

    -- Update facing direction
    local directions = {"north", "east", "south", "west"}
    local currentIndex = 1
    for i, dir in ipairs(directions) do
        if dir == self.facing then
            currentIndex = i
            break
        end
    end
    self.facing = directions[(currentIndex % 4) + 1]

    -- Animate the turn
    local tweenInfo = TweenInfo.new(
        MOVEMENT_CONFIG.turnDuration,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )

    local targetCFrame = CFrame.new(rootPart.Position) * CFrame.Angles(0, math.rad(self:getFacingAngle()), 0)
    local tween = TweenService:Create(rootPart, tweenInfo, {CFrame = targetCFrame})
    tween:Play()
    tween.Completed:Wait()

    return true
end

-- Movement: jump()
CommandHandler.commandHandlers.jump = function(self)
    if not self.character then
        return false
    end

    local humanoid = self.character:FindFirstChild("Humanoid")

    if not humanoid then
        return false
    end

    -- Trigger jump
    humanoid.Jump = true

    -- Wait for jump to complete
    wait(MOVEMENT_CONFIG.jumpDuration)

    return true
end

-- Timing: wait()
CommandHandler.commandHandlers.wait = function(self, seconds)
    seconds = seconds or 1
    seconds = math.min(seconds, 10)  -- Cap at 10 seconds for safety
    wait(seconds)
    return true
end

-- Sensing: is_blocked()
CommandHandler.commandHandlers.is_blocked = function(self)
    if not self.character then
        return true
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return true
    end

    local direction = self:getFacingVector()
    local targetPosition = rootPart.Position + (direction * MOVEMENT_CONFIG.stepDistance)

    return not self:canMoveTo(targetPosition)
end

-- Sensing: can_move()
CommandHandler.commandHandlers.can_move = function(self, direction)
    if not self.character then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return false
    end

    local moveVector

    if direction == "forward" then
        moveVector = self:getFacingVector()
    elseif direction == "backward" then
        moveVector = self:getFacingVector() * -1
    elseif direction == "left" then
        moveVector = self:getLeftVector()
    elseif direction == "right" then
        moveVector = self:getLeftVector() * -1
    else
        return false
    end

    local targetPosition = rootPart.Position + (moveVector * MOVEMENT_CONFIG.stepDistance)
    return self:canMoveTo(targetPosition)
end

-- Sensing: at_goal()
CommandHandler.commandHandlers.at_goal = function(self)
    if not self.character then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return false
    end

    -- Check for goal zone
    local goalZones = workspace:FindFirstChild("GoalZones")
    if not goalZones then
        return false
    end

    for _, goal in pairs(goalZones:GetChildren()) do
        if goal:IsA("BasePart") then
            local goalPos = goal.Position
            local distance = (rootPart.Position - goalPos).Magnitude
            if distance < goal.Size.X / 2 + 2 then
                return true
            end
        end
    end

    return false
end

-- Sensing: sense_color()
CommandHandler.commandHandlers.sense_color = function(self)
    if not self.character then
        return "unknown"
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return "unknown"
    end

    -- Raycast downward to detect floor
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {self.character}

    local result = workspace:Raycast(rootPart.Position, Vector3.new(0, -10, 0), rayParams)

    if result and result.Instance then
        local color = result.Instance.BrickColor.Name
        return color:lower()
    end

    return "unknown"
end

-- Interaction: pick_up()
CommandHandler.commandHandlers.pick_up = function(self)
    if not self.character or self.heldItem then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return false
    end

    -- Look for pickable items in front of the character
    local direction = self:getFacingVector()
    local checkPosition = rootPart.Position + (direction * MOVEMENT_CONFIG.stepDistance)

    local pickables = workspace:FindFirstChild("Pickables")
    if not pickables then
        return false
    end

    for _, item in pairs(pickables:GetChildren()) do
        if item:IsA("BasePart") or item:IsA("Model") then
            local itemPos = item:IsA("Model") and item:GetPivot().Position or item.Position
            local distance = (checkPosition - itemPos).Magnitude

            if distance < 3 then
                self.heldItem = item
                item.Parent = self.character
                if item:IsA("BasePart") then
                    item.CFrame = rootPart.CFrame * CFrame.new(0, 2, -2)
                end
                return true
            end
        end
    end

    return false
end

-- Interaction: put_down()
CommandHandler.commandHandlers.put_down = function(self)
    if not self.character or not self.heldItem then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return false
    end

    local direction = self:getFacingVector()
    local dropPosition = rootPart.Position + (direction * MOVEMENT_CONFIG.stepDistance)

    local pickables = workspace:FindFirstChild("Pickables")
    if pickables then
        self.heldItem.Parent = pickables
        if self.heldItem:IsA("BasePart") then
            self.heldItem.CFrame = CFrame.new(dropPosition)
        end
    end

    self.heldItem = nil
    return true
end

-- Interaction: use_item()
CommandHandler.commandHandlers.use_item = function(self)
    if not self.heldItem then
        return false
    end

    -- Fire a BindableEvent for custom item behavior
    local itemScript = self.heldItem:FindFirstChild("OnUse")
    if itemScript and itemScript:IsA("BindableEvent") then
        itemScript:Fire(self.character)
        return true
    end

    return false
end

-- Sensing: has_item()
CommandHandler.commandHandlers.has_item = function(self)
    return self.heldItem ~= nil
end

-- Sensing: get_position()
CommandHandler.commandHandlers.get_position = function(self)
    return {self.gridPosition.x, self.gridPosition.z}
end

-- Sensing: get_direction()
CommandHandler.commandHandlers.get_direction = function(self)
    return self.facing
end

--============================================================================
-- HELPER FUNCTIONS
--============================================================================

function CommandHandler:getFacingVector()
    local facingVectors = {
        north = Vector3.new(0, 0, -1),
        south = Vector3.new(0, 0, 1),
        east = Vector3.new(1, 0, 0),
        west = Vector3.new(-1, 0, 0),
    }
    return facingVectors[self.facing] or Vector3.new(0, 0, -1)
end

function CommandHandler:getLeftVector()
    local leftVectors = {
        north = Vector3.new(-1, 0, 0),
        south = Vector3.new(1, 0, 0),
        east = Vector3.new(0, 0, -1),
        west = Vector3.new(0, 0, 1),
    }
    return leftVectors[self.facing] or Vector3.new(-1, 0, 0)
end

function CommandHandler:getFacingAngle()
    local angles = {
        north = 0,
        west = 90,
        south = 180,
        east = 270,
    }
    return angles[self.facing] or 0
end

function CommandHandler:updateGridPosition(direction)
    self.gridPosition.x = self.gridPosition.x + direction.X
    self.gridPosition.z = self.gridPosition.z + direction.Z
end

function CommandHandler:canMoveTo(targetPosition)
    if not self.character then
        return false
    end

    local rootPart = self.character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return false
    end

    -- Check for walls/obstacles using raycast
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.FilterDescendantsInstances = {self.character}

    local direction = (targetPosition - rootPart.Position).Unit
    local distance = (targetPosition - rootPart.Position).Magnitude

    local result = workspace:Raycast(rootPart.Position, direction * distance, rayParams)

    if result then
        local hitPart = result.Instance
        -- Check if it's a wall (tagged or in Walls folder)
        local walls = workspace:FindFirstChild("Walls")
        if walls and hitPart:IsDescendantOf(walls) then
            return false
        end
        if hitPart:GetAttribute("IsWall") or hitPart:GetAttribute("Blocking") then
            return false
        end
    end

    -- Check for floor using downward raycast
    local floorRay = workspace:Raycast(targetPosition + Vector3.new(0, 5, 0), Vector3.new(0, -20, 0), rayParams)
    if not floorRay then
        return false  -- No floor at target position
    end

    return true
end

function CommandHandler:resetPosition()
    self.gridPosition = {x = 0, z = 0}
    self.facing = "north"
    self.heldItem = nil
end

--============================================================================
-- PUBLIC API
--============================================================================

function CommandHandler.create()
    return CommandHandler.new()
end

return CommandHandler
