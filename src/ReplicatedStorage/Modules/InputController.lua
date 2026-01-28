--[[
    InputController.lua
    ====================
    Handles input detection and management for keyboard and controller.

    This module:
    - Detects current input method (keyboard/mouse, gamepad, touch)
    - Provides unified input handling for both methods
    - Manages command selection UI for controller users
    - NEVER disables keyboard input

    Design Philosophy:
    - Keyboard users can type freely
    - Controller users use command picker
    - Both produce the same internal code

    Location: ReplicatedStorage/Modules/InputController.lua
]]

local InputController = {}
InputController.__index = InputController

-- Services
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

--============================================================================
-- INPUT TYPES
--============================================================================

local InputType = {
    KEYBOARD = "Keyboard",
    GAMEPAD = "Gamepad",
    TOUCH = "Touch",
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function InputController.new()
    local self = setmetatable({}, InputController)

    -- State
    self.currentInputType = InputType.KEYBOARD
    self.lastInputType = InputType.KEYBOARD
    self.isGamepadConnected = false
    self.keyboardEnabled = true  -- ALWAYS true per requirements

    -- Command selection state (for controller)
    self.selectedCommandIndex = 1
    self.availableCommands = {}
    self.commandPickerOpen = false

    -- Code editing state
    self.currentCode = ""
    self.cursorPosition = 1
    self.selectedLineIndex = 1

    -- Callbacks
    self.onInputTypeChanged = nil
    self.onCommandSelected = nil
    self.onCodeChanged = nil
    self.onRunRequested = nil
    self.onResetRequested = nil

    -- UI references
    self.codeEditor = nil
    self.commandPicker = nil

    -- Initialize input detection
    self:initializeInputDetection()

    return self
end

--============================================================================
-- INPUT DETECTION
--============================================================================

function InputController:initializeInputDetection()
    -- Detect initial input state
    self.isGamepadConnected = UserInputService.GamepadEnabled

    -- Check for initial input type based on platform
    if GuiService:IsTenFootInterface() then
        self.currentInputType = InputType.GAMEPAD
    elseif UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        self.currentInputType = InputType.TOUCH
    else
        self.currentInputType = InputType.KEYBOARD
    end

    self.lastInputType = self.currentInputType

    -- Listen for input type changes
    UserInputService.LastInputTypeChanged:Connect(function(inputType)
        self:handleInputTypeChange(inputType)
    end)

    -- Listen for gamepad connections
    UserInputService.GamepadConnected:Connect(function(gamepadNum)
        self.isGamepadConnected = true
    end)

    UserInputService.GamepadDisconnected:Connect(function(gamepadNum)
        self.isGamepadConnected = #UserInputService:GetConnectedGamepads() > 0
    end)

    -- Set up gamepad bindings
    self:setupGamepadBindings()
end

function InputController:handleInputTypeChange(inputType)
    local newInputType = self:categorizeInputType(inputType)

    -- Store last input type for UI adaptation
    if newInputType ~= self.currentInputType then
        self.lastInputType = self.currentInputType
        self.currentInputType = newInputType

        -- Notify listeners
        if self.onInputTypeChanged then
            self.onInputTypeChanged(newInputType, self.lastInputType)
        end
    end
end

function InputController:categorizeInputType(inputType)
    -- Keyboard/Mouse inputs
    if inputType == Enum.UserInputType.Keyboard or
       inputType == Enum.UserInputType.MouseButton1 or
       inputType == Enum.UserInputType.MouseButton2 or
       inputType == Enum.UserInputType.MouseButton3 or
       inputType == Enum.UserInputType.MouseMovement or
       inputType == Enum.UserInputType.MouseWheel then
        return InputType.KEYBOARD
    end

    -- Gamepad inputs
    if inputType == Enum.UserInputType.Gamepad1 or
       inputType == Enum.UserInputType.Gamepad2 or
       inputType == Enum.UserInputType.Gamepad3 or
       inputType == Enum.UserInputType.Gamepad4 then
        return InputType.GAMEPAD
    end

    -- Touch inputs
    if inputType == Enum.UserInputType.Touch then
        return InputType.TOUCH
    end

    -- Default to keyboard
    return InputType.KEYBOARD
end

function InputController:getCurrentInputType()
    return self.currentInputType
end

function InputController:isUsingGamepad()
    return self.currentInputType == InputType.GAMEPAD
end

function InputController:isUsingKeyboard()
    return self.currentInputType == InputType.KEYBOARD
end

function InputController:isUsingTouch()
    return self.currentInputType == InputType.TOUCH
end

--============================================================================
-- GAMEPAD BINDINGS
--============================================================================

function InputController:setupGamepadBindings()
    -- Command navigation (D-Pad)
    ContextActionService:BindAction("CommandUp", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            self:navigateCommands(-1)
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.DPadUp)

    ContextActionService:BindAction("CommandDown", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            self:navigateCommands(1)
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.DPadDown)

    -- Select command (A button)
    ContextActionService:BindAction("SelectCommand", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            self:selectCurrentCommand()
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.ButtonA)

    -- Run code (Start/Menu button)
    ContextActionService:BindAction("RunCode", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            if self.onRunRequested then
                self.onRunRequested()
            end
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.ButtonStart)

    -- Reset (Select/Back button)
    ContextActionService:BindAction("ResetCode", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            if self.onResetRequested then
                self.onResetRequested()
            end
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.ButtonSelect)

    -- Delete last command (B button)
    ContextActionService:BindAction("DeleteCommand", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            self:deleteLastLine()
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.ButtonB)

    -- Toggle command picker (Y button)
    ContextActionService:BindAction("TogglePicker", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            self:toggleCommandPicker()
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.ButtonY)

    -- Adjust numeric values (triggers)
    ContextActionService:BindAction("IncreaseValue", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            self:adjustNumericValue(1)
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.ButtonR1)

    ContextActionService:BindAction("DecreaseValue", function(actionName, inputState, inputObject)
        if inputState == Enum.UserInputState.Begin then
            self:adjustNumericValue(-1)
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.KeyCode.ButtonL1)
end

--============================================================================
-- COMMAND PICKER (Controller UI)
--============================================================================

function InputController:setAvailableCommands(commands)
    self.availableCommands = commands
    self.selectedCommandIndex = 1
end

function InputController:navigateCommands(direction)
    if not self.commandPickerOpen or #self.availableCommands == 0 then
        return
    end

    self.selectedCommandIndex = self.selectedCommandIndex + direction

    -- Wrap around
    if self.selectedCommandIndex < 1 then
        self.selectedCommandIndex = #self.availableCommands
    elseif self.selectedCommandIndex > #self.availableCommands then
        self.selectedCommandIndex = 1
    end

    -- Update UI
    self:updateCommandPickerUI()
end

function InputController:selectCurrentCommand()
    if not self.commandPickerOpen or #self.availableCommands == 0 then
        return
    end

    local selectedCommand = self.availableCommands[self.selectedCommandIndex]

    if selectedCommand and self.onCommandSelected then
        self.onCommandSelected(selectedCommand)
    end

    -- Insert command into code
    self:insertCommand(selectedCommand)
end

function InputController:insertCommand(command)
    if not command then return end

    local commandText = command .. "()"

    -- Add to code
    if self.currentCode == "" then
        self.currentCode = commandText
    else
        self.currentCode = self.currentCode .. "\n" .. commandText
    end

    -- Notify listeners
    if self.onCodeChanged then
        self.onCodeChanged(self.currentCode)
    end
end

function InputController:toggleCommandPicker()
    self.commandPickerOpen = not self.commandPickerOpen

    -- Update UI visibility
    if self.commandPicker then
        self.commandPicker.Visible = self.commandPickerOpen
    end
end

function InputController:updateCommandPickerUI()
    -- This will be called by GUI controller to update the visual selection
    if self.onPickerSelectionChanged then
        self.onPickerSelectionChanged(self.selectedCommandIndex, self.availableCommands[self.selectedCommandIndex])
    end
end

--============================================================================
-- CODE EDITING
--============================================================================

function InputController:setCode(code)
    self.currentCode = code or ""
    if self.onCodeChanged then
        self.onCodeChanged(self.currentCode)
    end
end

function InputController:getCode()
    return self.currentCode
end

function InputController:clearCode()
    self.currentCode = ""
    self.selectedLineIndex = 1
    if self.onCodeChanged then
        self.onCodeChanged(self.currentCode)
    end
end

function InputController:getLines()
    if self.currentCode == "" then
        return {}
    end

    local lines = {}
    for line in self.currentCode:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end

    return lines
end

function InputController:deleteLastLine()
    local lines = self:getLines()
    if #lines > 0 then
        table.remove(lines)
        self.currentCode = table.concat(lines, "\n")

        if self.onCodeChanged then
            self.onCodeChanged(self.currentCode)
        end
    end
end

function InputController:adjustNumericValue(delta)
    -- Find and adjust numbers in the current line
    local lines = self:getLines()
    if #lines == 0 then return end

    local currentLine = lines[self.selectedLineIndex] or lines[#lines]

    -- Find the first number in the line and adjust it
    local newLine = currentLine:gsub("(%d+)", function(num)
        local value = tonumber(num) + delta
        return tostring(math.max(0, value))
    end, 1)  -- Only replace first occurrence

    -- Update the line
    lines[self.selectedLineIndex or #lines] = newLine
    self.currentCode = table.concat(lines, "\n")

    if self.onCodeChanged then
        self.onCodeChanged(self.currentCode)
    end
end

--============================================================================
-- UI REFERENCES
--============================================================================

function InputController:setCodeEditor(editor)
    self.codeEditor = editor
end

function InputController:setCommandPicker(picker)
    self.commandPicker = picker
end

--============================================================================
-- KEYBOARD HELPERS
--============================================================================

-- These functions help with keyboard-based code editing
-- IMPORTANT: Keyboard input is NEVER disabled

function InputController:getSyntaxHints(code)
    -- Provide syntax hints based on current code
    local hints = {}

    -- Check for common issues
    if code:find("%(") and not code:find("%)") then
        table.insert(hints, "Don't forget to close the parenthesis with )")
    end

    if code:find(":$") then
        table.insert(hints, "After a colon, indent the next line with 4 spaces")
    end

    if code:find("if ") or code:find("for ") or code:find("while ") then
        if not code:find(":") then
            table.insert(hints, "Control statements need a colon at the end")
        end
    end

    return hints
end

function InputController:getAutoComplete(partialCommand)
    -- Return matching commands for autocomplete
    local matches = {}

    for _, cmd in ipairs(self.availableCommands) do
        if cmd:sub(1, #partialCommand):lower() == partialCommand:lower() then
            table.insert(matches, cmd)
        end
    end

    return matches
end

--============================================================================
-- INPUT TYPE INDICATOR
--============================================================================

function InputController:getInputTypeIcon()
    if self.currentInputType == InputType.GAMEPAD then
        return "🎮"  -- Gamepad icon
    elseif self.currentInputType == InputType.TOUCH then
        return "📱"  -- Touch icon
    else
        return "⌨️"  -- Keyboard icon
    end
end

function InputController:getControlHints()
    if self.currentInputType == InputType.GAMEPAD then
        return {
            {button = "A", action = "Select Command"},
            {button = "B", action = "Delete Last"},
            {button = "Y", action = "Command Menu"},
            {button = "Start", action = "Run Code"},
            {button = "D-Pad", action = "Navigate"},
            {button = "L1/R1", action = "Adjust Values"},
        }
    else
        return {
            {button = "Type", action = "Enter Code"},
            {button = "Enter", action = "New Line"},
            {button = "F5", action = "Run Code"},
            {button = "Ctrl+Backspace", action = "Clear"},
            {button = "Tab", action = "Autocomplete"},
        }
    end
end

--============================================================================
-- CLEANUP
--============================================================================

function InputController:destroy()
    -- Unbind all context actions
    ContextActionService:UnbindAction("CommandUp")
    ContextActionService:UnbindAction("CommandDown")
    ContextActionService:UnbindAction("SelectCommand")
    ContextActionService:UnbindAction("RunCode")
    ContextActionService:UnbindAction("ResetCode")
    ContextActionService:UnbindAction("DeleteCommand")
    ContextActionService:UnbindAction("TogglePicker")
    ContextActionService:UnbindAction("IncreaseValue")
    ContextActionService:UnbindAction("DecreaseValue")
end

--============================================================================
-- PUBLIC API
--============================================================================

function InputController.create()
    return InputController.new()
end

-- Export InputType enum
InputController.InputType = InputType

return InputController
