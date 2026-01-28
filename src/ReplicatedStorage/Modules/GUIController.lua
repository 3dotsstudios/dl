--[[
    GUIController.lua
    ==================
    Controls all UI elements for the Python learning game.

    This module creates and manages:
    - Code editor panel with syntax highlighting
    - Run/Reset buttons
    - Error/output console
    - Command picker (for controller users)
    - Tutorial dialogs
    - Level objective display

    Location: ReplicatedStorage/Modules/GUIController.lua
]]

local GUIController = {}
GUIController.__index = GUIController

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

--============================================================================
-- THEME CONFIGURATION
--============================================================================

local Theme = {
    -- Colors
    Background = Color3.fromRGB(30, 30, 40),
    BackgroundSecondary = Color3.fromRGB(40, 42, 54),
    Surface = Color3.fromRGB(50, 52, 64),
    SurfaceHover = Color3.fromRGB(60, 62, 74),

    -- Text colors
    TextPrimary = Color3.fromRGB(248, 248, 242),
    TextSecondary = Color3.fromRGB(189, 147, 249),
    TextMuted = Color3.fromRGB(108, 112, 134),

    -- Syntax highlighting
    SyntaxKeyword = Color3.fromRGB(255, 121, 198),  -- Pink
    SyntaxFunction = Color3.fromRGB(80, 250, 123),   -- Green
    SyntaxString = Color3.fromRGB(241, 250, 140),    -- Yellow
    SyntaxNumber = Color3.fromRGB(189, 147, 249),    -- Purple
    SyntaxComment = Color3.fromRGB(98, 114, 164),    -- Gray
    SyntaxOperator = Color3.fromRGB(255, 184, 108),  -- Orange

    -- Status colors
    Success = Color3.fromRGB(80, 250, 123),
    Error = Color3.fromRGB(255, 85, 85),
    Warning = Color3.fromRGB(255, 184, 108),
    Info = Color3.fromRGB(139, 233, 253),

    -- Accent colors
    Primary = Color3.fromRGB(139, 233, 253),    -- Cyan
    Secondary = Color3.fromRGB(189, 147, 249),  -- Purple

    -- Fonts
    CodeFont = Enum.Font.Code,
    UIFont = Enum.Font.GothamMedium,
    TitleFont = Enum.Font.GothamBold,

    -- Sizes
    BorderRadius = UDim.new(0, 8),
    Padding = UDim.new(0, 12),
    CodeFontSize = 16,
    UIFontSize = 14,
    TitleFontSize = 20,
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function GUIController.new()
    local self = setmetatable({}, GUIController)

    -- UI Elements
    self.screenGui = nil
    self.mainFrame = nil
    self.codeEditor = nil
    self.codeTextBox = nil
    self.lineNumbers = nil
    self.console = nil
    self.consoleOutput = nil
    self.runButton = nil
    self.resetButton = nil
    self.commandPicker = nil
    self.tutorialDialog = nil
    self.objectiveDisplay = nil
    self.controlHints = nil

    -- State
    self.isVisible = true
    self.currentCode = ""
    self.consoleLines = {}
    self.maxConsoleLines = 50
    self.isEditorReadOnly = false
    self.activeLine = 0

    -- Callbacks
    self.onRunCode = nil
    self.onResetCode = nil
    self.onCodeChanged = nil
    self.onCommandSelected = nil

    return self
end

--============================================================================
-- UI CREATION
--============================================================================

function GUIController:initialize(playerGui)
    -- Create main ScreenGui
    self.screenGui = Instance.new("ScreenGui")
    self.screenGui.Name = "PythonLearningUI"
    self.screenGui.ResetOnSpawn = false
    self.screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    self.screenGui.Parent = playerGui

    -- Create main container
    self:createMainFrame()
    self:createCodeEditor()
    self:createConsole()
    self:createButtons()
    self:createCommandPicker()
    self:createObjectiveDisplay()
    self:createControlHints()
    self:createTutorialDialog()

    -- Setup input handling
    self:setupInputHandling()
end

function GUIController:createMainFrame()
    self.mainFrame = Instance.new("Frame")
    self.mainFrame.Name = "MainFrame"
    self.mainFrame.Size = UDim2.new(0.35, 0, 0.85, 0)
    self.mainFrame.Position = UDim2.new(0.02, 0, 0.075, 0)
    self.mainFrame.BackgroundColor3 = Theme.Background
    self.mainFrame.BorderSizePixel = 0
    self.mainFrame.Parent = self.screenGui

    -- Rounded corners
    local corner = Instance.new("UICorner")
    corner.CornerRadius = Theme.BorderRadius
    corner.Parent = self.mainFrame

    -- Drop shadow (optional aesthetic)
    local shadow = Instance.new("ImageLabel")
    shadow.Name = "Shadow"
    shadow.Size = UDim2.new(1, 20, 1, 20)
    shadow.Position = UDim2.new(0, -10, 0, -10)
    shadow.BackgroundTransparency = 1
    shadow.Image = "rbxassetid://5554831957"
    shadow.ImageColor3 = Color3.new(0, 0, 0)
    shadow.ImageTransparency = 0.6
    shadow.ScaleType = Enum.ScaleType.Slice
    shadow.SliceCenter = Rect.new(23, 23, 277, 277)
    shadow.ZIndex = -1
    shadow.Parent = self.mainFrame

    -- Header
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = Theme.BackgroundSecondary
    header.BorderSizePixel = 0
    header.Parent = self.mainFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = Theme.BorderRadius
    headerCorner.Parent = header

    -- Fix bottom corners of header
    local headerFix = Instance.new("Frame")
    headerFix.Size = UDim2.new(1, 0, 0.5, 0)
    headerFix.Position = UDim2.new(0, 0, 0.5, 0)
    headerFix.BackgroundColor3 = Theme.BackgroundSecondary
    headerFix.BorderSizePixel = 0
    headerFix.ZIndex = 0
    headerFix.Parent = header

    local headerTitle = Instance.new("TextLabel")
    headerTitle.Name = "Title"
    headerTitle.Size = UDim2.new(1, -20, 1, 0)
    headerTitle.Position = UDim2.new(0, 10, 0, 0)
    headerTitle.BackgroundTransparency = 1
    headerTitle.Text = "Python Code Editor"
    headerTitle.TextColor3 = Theme.TextPrimary
    headerTitle.Font = Theme.TitleFont
    headerTitle.TextSize = Theme.TitleFontSize
    headerTitle.TextXAlignment = Enum.TextXAlignment.Left
    headerTitle.Parent = header

    return self.mainFrame
end

function GUIController:createCodeEditor()
    local editorContainer = Instance.new("Frame")
    editorContainer.Name = "EditorContainer"
    editorContainer.Size = UDim2.new(1, -16, 0.55, -50)
    editorContainer.Position = UDim2.new(0, 8, 0, 48)
    editorContainer.BackgroundColor3 = Theme.Surface
    editorContainer.BorderSizePixel = 0
    editorContainer.Parent = self.mainFrame

    local editorCorner = Instance.new("UICorner")
    editorCorner.CornerRadius = Theme.BorderRadius
    editorCorner.Parent = editorContainer

    -- Line numbers
    self.lineNumbers = Instance.new("TextLabel")
    self.lineNumbers.Name = "LineNumbers"
    self.lineNumbers.Size = UDim2.new(0, 35, 1, -16)
    self.lineNumbers.Position = UDim2.new(0, 8, 0, 8)
    self.lineNumbers.BackgroundTransparency = 1
    self.lineNumbers.Text = "1"
    self.lineNumbers.TextColor3 = Theme.TextMuted
    self.lineNumbers.Font = Theme.CodeFont
    self.lineNumbers.TextSize = Theme.CodeFontSize
    self.lineNumbers.TextXAlignment = Enum.TextXAlignment.Right
    self.lineNumbers.TextYAlignment = Enum.TextYAlignment.Top
    self.lineNumbers.Parent = editorContainer

    -- Separator line
    local separator = Instance.new("Frame")
    separator.Name = "Separator"
    separator.Size = UDim2.new(0, 1, 1, -16)
    separator.Position = UDim2.new(0, 48, 0, 8)
    separator.BackgroundColor3 = Theme.TextMuted
    separator.BackgroundTransparency = 0.7
    separator.BorderSizePixel = 0
    separator.Parent = editorContainer

    -- Code text box
    self.codeTextBox = Instance.new("TextBox")
    self.codeTextBox.Name = "CodeInput"
    self.codeTextBox.Size = UDim2.new(1, -60, 1, -16)
    self.codeTextBox.Position = UDim2.new(0, 56, 0, 8)
    self.codeTextBox.BackgroundTransparency = 1
    self.codeTextBox.Text = ""
    self.codeTextBox.PlaceholderText = "# Type your Python code here..."
    self.codeTextBox.PlaceholderColor3 = Theme.TextMuted
    self.codeTextBox.TextColor3 = Theme.TextPrimary
    self.codeTextBox.Font = Theme.CodeFont
    self.codeTextBox.TextSize = Theme.CodeFontSize
    self.codeTextBox.TextXAlignment = Enum.TextXAlignment.Left
    self.codeTextBox.TextYAlignment = Enum.TextYAlignment.Top
    self.codeTextBox.ClearTextOnFocus = false
    self.codeTextBox.MultiLine = true
    self.codeTextBox.TextWrapped = false
    self.codeTextBox.Parent = editorContainer

    -- Handle text changes
    self.codeTextBox:GetPropertyChangedSignal("Text"):Connect(function()
        self:onTextChanged()
    end)

    self.codeEditor = editorContainer
    return editorContainer
end

function GUIController:createConsole()
    local consoleContainer = Instance.new("Frame")
    consoleContainer.Name = "ConsoleContainer"
    consoleContainer.Size = UDim2.new(1, -16, 0.3, -8)
    consoleContainer.Position = UDim2.new(0, 8, 0.55, 0)
    consoleContainer.BackgroundColor3 = Theme.Surface
    consoleContainer.BorderSizePixel = 0
    consoleContainer.Parent = self.mainFrame

    local consoleCorner = Instance.new("UICorner")
    consoleCorner.CornerRadius = Theme.BorderRadius
    consoleCorner.Parent = consoleContainer

    -- Console header
    local consoleHeader = Instance.new("TextLabel")
    consoleHeader.Name = "ConsoleHeader"
    consoleHeader.Size = UDim2.new(1, -16, 0, 24)
    consoleHeader.Position = UDim2.new(0, 8, 0, 4)
    consoleHeader.BackgroundTransparency = 1
    consoleHeader.Text = "Output"
    consoleHeader.TextColor3 = Theme.TextSecondary
    consoleHeader.Font = Theme.UIFont
    consoleHeader.TextSize = Theme.UIFontSize
    consoleHeader.TextXAlignment = Enum.TextXAlignment.Left
    consoleHeader.Parent = consoleContainer

    -- Scrolling frame for console output
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Name = "OutputScroll"
    scrollFrame.Size = UDim2.new(1, -16, 1, -32)
    scrollFrame.Position = UDim2.new(0, 8, 0, 28)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.ScrollBarThickness = 4
    scrollFrame.ScrollBarImageColor3 = Theme.TextMuted
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scrollFrame.Parent = consoleContainer

    -- Console output text
    self.consoleOutput = Instance.new("TextLabel")
    self.consoleOutput.Name = "ConsoleOutput"
    self.consoleOutput.Size = UDim2.new(1, 0, 0, 0)
    self.consoleOutput.AutomaticSize = Enum.AutomaticSize.Y
    self.consoleOutput.BackgroundTransparency = 1
    self.consoleOutput.Text = ""
    self.consoleOutput.TextColor3 = Theme.TextPrimary
    self.consoleOutput.Font = Theme.CodeFont
    self.consoleOutput.TextSize = Theme.CodeFontSize - 2
    self.consoleOutput.TextXAlignment = Enum.TextXAlignment.Left
    self.consoleOutput.TextYAlignment = Enum.TextYAlignment.Top
    self.consoleOutput.TextWrapped = true
    self.consoleOutput.RichText = true
    self.consoleOutput.Parent = scrollFrame

    self.console = consoleContainer
    return consoleContainer
end

function GUIController:createButtons()
    local buttonContainer = Instance.new("Frame")
    buttonContainer.Name = "ButtonContainer"
    buttonContainer.Size = UDim2.new(1, -16, 0, 45)
    buttonContainer.Position = UDim2.new(0, 8, 1, -53)
    buttonContainer.BackgroundTransparency = 1
    buttonContainer.Parent = self.mainFrame

    local buttonLayout = Instance.new("UIListLayout")
    buttonLayout.FillDirection = Enum.FillDirection.Horizontal
    buttonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    buttonLayout.Padding = UDim.new(0, 12)
    buttonLayout.Parent = buttonContainer

    -- Run button
    self.runButton = self:createButton("RunButton", "▶ Run", Theme.Success, buttonContainer)
    self.runButton.Size = UDim2.new(0.45, 0, 1, 0)

    -- Reset button
    self.resetButton = self:createButton("ResetButton", "↻ Reset", Theme.Warning, buttonContainer)
    self.resetButton.Size = UDim2.new(0.45, 0, 1, 0)

    -- Button click handlers
    self.runButton.MouseButton1Click:Connect(function()
        if self.onRunCode then
            self.onRunCode(self.currentCode)
        end
    end)

    self.resetButton.MouseButton1Click:Connect(function()
        if self.onResetCode then
            self.onResetCode()
        end
    end)
end

function GUIController:createButton(name, text, color, parent)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(0, 100, 0, 40)
    button.BackgroundColor3 = color
    button.Text = text
    button.TextColor3 = Theme.Background
    button.Font = Theme.UIFont
    button.TextSize = Theme.UIFontSize
    button.AutoButtonColor = true
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    -- Hover effect
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.new(
                math.min(color.R + 0.1, 1),
                math.min(color.G + 0.1, 1),
                math.min(color.B + 0.1, 1)
            )
        }):Play()
    end)

    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {
            BackgroundColor3 = color
        }):Play()
    end)

    return button
end

function GUIController:createCommandPicker()
    -- Command picker for controller users
    self.commandPicker = Instance.new("Frame")
    self.commandPicker.Name = "CommandPicker"
    self.commandPicker.Size = UDim2.new(0.25, 0, 0.6, 0)
    self.commandPicker.Position = UDim2.new(0.38, 0, 0.2, 0)
    self.commandPicker.BackgroundColor3 = Theme.Background
    self.commandPicker.BorderSizePixel = 0
    self.commandPicker.Visible = false  -- Hidden by default
    self.commandPicker.Parent = self.screenGui

    local pickerCorner = Instance.new("UICorner")
    pickerCorner.CornerRadius = Theme.BorderRadius
    pickerCorner.Parent = self.commandPicker

    -- Header
    local pickerHeader = Instance.new("TextLabel")
    pickerHeader.Name = "PickerHeader"
    pickerHeader.Size = UDim2.new(1, 0, 0, 40)
    pickerHeader.BackgroundColor3 = Theme.BackgroundSecondary
    pickerHeader.Text = "Commands"
    pickerHeader.TextColor3 = Theme.TextPrimary
    pickerHeader.Font = Theme.TitleFont
    pickerHeader.TextSize = Theme.TitleFontSize
    pickerHeader.Parent = self.commandPicker

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = Theme.BorderRadius
    headerCorner.Parent = pickerHeader

    -- Command list
    local commandList = Instance.new("ScrollingFrame")
    commandList.Name = "CommandList"
    commandList.Size = UDim2.new(1, -16, 1, -56)
    commandList.Position = UDim2.new(0, 8, 0, 48)
    commandList.BackgroundTransparency = 1
    commandList.ScrollBarThickness = 4
    commandList.CanvasSize = UDim2.new(0, 0, 0, 0)
    commandList.AutomaticCanvasSize = Enum.AutomaticSize.Y
    commandList.Parent = self.commandPicker

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.Parent = commandList

    self.commandList = commandList
end

function GUIController:createObjectiveDisplay()
    self.objectiveDisplay = Instance.new("Frame")
    self.objectiveDisplay.Name = "ObjectiveDisplay"
    self.objectiveDisplay.Size = UDim2.new(0.3, 0, 0, 60)
    self.objectiveDisplay.Position = UDim2.new(0.5, 0, 0.02, 0)
    self.objectiveDisplay.AnchorPoint = Vector2.new(0.5, 0)
    self.objectiveDisplay.BackgroundColor3 = Theme.Background
    self.objectiveDisplay.BackgroundTransparency = 0.1
    self.objectiveDisplay.BorderSizePixel = 0
    self.objectiveDisplay.Parent = self.screenGui

    local objCorner = Instance.new("UICorner")
    objCorner.CornerRadius = Theme.BorderRadius
    objCorner.Parent = self.objectiveDisplay

    local objText = Instance.new("TextLabel")
    objText.Name = "ObjectiveText"
    objText.Size = UDim2.new(1, -20, 1, -10)
    objText.Position = UDim2.new(0, 10, 0, 5)
    objText.BackgroundTransparency = 1
    objText.Text = "Objective: Reach the goal!"
    objText.TextColor3 = Theme.TextPrimary
    objText.Font = Theme.UIFont
    objText.TextSize = Theme.UIFontSize
    objText.TextWrapped = true
    objText.Parent = self.objectiveDisplay
end

function GUIController:createControlHints()
    self.controlHints = Instance.new("Frame")
    self.controlHints.Name = "ControlHints"
    self.controlHints.Size = UDim2.new(0, 200, 0, 120)
    self.controlHints.Position = UDim2.new(1, -210, 1, -130)
    self.controlHints.BackgroundColor3 = Theme.Background
    self.controlHints.BackgroundTransparency = 0.2
    self.controlHints.BorderSizePixel = 0
    self.controlHints.Parent = self.screenGui

    local hintCorner = Instance.new("UICorner")
    hintCorner.CornerRadius = Theme.BorderRadius
    hintCorner.Parent = self.controlHints

    local hintTitle = Instance.new("TextLabel")
    hintTitle.Name = "HintTitle"
    hintTitle.Size = UDim2.new(1, 0, 0, 24)
    hintTitle.BackgroundTransparency = 1
    hintTitle.Text = "Controls"
    hintTitle.TextColor3 = Theme.TextSecondary
    hintTitle.Font = Theme.UIFont
    hintTitle.TextSize = Theme.UIFontSize
    hintTitle.Parent = self.controlHints

    local hintList = Instance.new("TextLabel")
    hintList.Name = "HintList"
    hintList.Size = UDim2.new(1, -16, 1, -32)
    hintList.Position = UDim2.new(0, 8, 0, 28)
    hintList.BackgroundTransparency = 1
    hintList.Text = "F5: Run Code\nCtrl+Enter: Run\nEsc: Clear"
    hintList.TextColor3 = Theme.TextMuted
    hintList.Font = Theme.CodeFont
    hintList.TextSize = 12
    hintList.TextXAlignment = Enum.TextXAlignment.Left
    hintList.TextYAlignment = Enum.TextYAlignment.Top
    hintList.Parent = self.controlHints
end

function GUIController:createTutorialDialog()
    self.tutorialDialog = Instance.new("Frame")
    self.tutorialDialog.Name = "TutorialDialog"
    self.tutorialDialog.Size = UDim2.new(0.4, 0, 0.35, 0)
    self.tutorialDialog.Position = UDim2.new(0.5, 0, 0.5, 0)
    self.tutorialDialog.AnchorPoint = Vector2.new(0.5, 0.5)
    self.tutorialDialog.BackgroundColor3 = Theme.Background
    self.tutorialDialog.BorderSizePixel = 0
    self.tutorialDialog.Visible = false
    self.tutorialDialog.Parent = self.screenGui

    local dialogCorner = Instance.new("UICorner")
    dialogCorner.CornerRadius = Theme.BorderRadius
    dialogCorner.Parent = self.tutorialDialog

    -- Dialog header
    local dialogHeader = Instance.new("Frame")
    dialogHeader.Name = "Header"
    dialogHeader.Size = UDim2.new(1, 0, 0, 50)
    dialogHeader.BackgroundColor3 = Theme.Primary
    dialogHeader.BorderSizePixel = 0
    dialogHeader.Parent = self.tutorialDialog

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = Theme.BorderRadius
    headerCorner.Parent = dialogHeader

    local headerFix = Instance.new("Frame")
    headerFix.Size = UDim2.new(1, 0, 0.5, 0)
    headerFix.Position = UDim2.new(0, 0, 0.5, 0)
    headerFix.BackgroundColor3 = Theme.Primary
    headerFix.BorderSizePixel = 0
    headerFix.Parent = dialogHeader

    local dialogTitle = Instance.new("TextLabel")
    dialogTitle.Name = "Title"
    dialogTitle.Size = UDim2.new(1, -20, 1, 0)
    dialogTitle.Position = UDim2.new(0, 10, 0, 0)
    dialogTitle.BackgroundTransparency = 1
    dialogTitle.Text = "Welcome!"
    dialogTitle.TextColor3 = Theme.Background
    dialogTitle.Font = Theme.TitleFont
    dialogTitle.TextSize = 24
    dialogTitle.TextXAlignment = Enum.TextXAlignment.Left
    dialogTitle.Parent = dialogHeader

    -- Dialog content
    local dialogContent = Instance.new("TextLabel")
    dialogContent.Name = "Content"
    dialogContent.Size = UDim2.new(1, -40, 1, -120)
    dialogContent.Position = UDim2.new(0, 20, 0, 60)
    dialogContent.BackgroundTransparency = 1
    dialogContent.Text = "Tutorial content here..."
    dialogContent.TextColor3 = Theme.TextPrimary
    dialogContent.Font = Theme.UIFont
    dialogContent.TextSize = Theme.UIFontSize
    dialogContent.TextWrapped = true
    dialogContent.TextXAlignment = Enum.TextXAlignment.Left
    dialogContent.TextYAlignment = Enum.TextYAlignment.Top
    dialogContent.Parent = self.tutorialDialog

    -- Continue button
    local continueBtn = self:createButton("ContinueBtn", "Continue", Theme.Primary, self.tutorialDialog)
    continueBtn.Size = UDim2.new(0, 120, 0, 40)
    continueBtn.Position = UDim2.new(0.5, -60, 1, -55)

    continueBtn.MouseButton1Click:Connect(function()
        self:hideTutorialDialog()
    end)

    self.tutorialTitle = dialogTitle
    self.tutorialContent = dialogContent
    self.tutorialContinueBtn = continueBtn
end

--============================================================================
-- TEXT HANDLING
--============================================================================

function GUIController:onTextChanged()
    self.currentCode = self.codeTextBox.Text
    self:updateLineNumbers()

    if self.onCodeChanged then
        self.onCodeChanged(self.currentCode)
    end
end

function GUIController:updateLineNumbers()
    local lines = 1
    for _ in self.currentCode:gmatch("\n") do
        lines = lines + 1
    end

    local lineNumberText = ""
    for i = 1, math.max(lines, 10) do
        lineNumberText = lineNumberText .. tostring(i) .. "\n"
    end

    self.lineNumbers.Text = lineNumberText
end

function GUIController:setCode(code)
    self.currentCode = code or ""
    self.codeTextBox.Text = self.currentCode
    self:updateLineNumbers()
end

function GUIController:getCode()
    return self.currentCode
end

function GUIController:clearCode()
    self:setCode("")
end

function GUIController:setReadOnly(isReadOnly)
    self.isEditorReadOnly = isReadOnly
    self.codeTextBox.TextEditable = not isReadOnly

    if isReadOnly then
        self.codeTextBox.TextColor3 = Theme.TextMuted
    else
        self.codeTextBox.TextColor3 = Theme.TextPrimary
    end
end

--============================================================================
-- CONSOLE OUTPUT
--============================================================================

function GUIController:appendConsole(text, color)
    color = color or Theme.TextPrimary

    -- Convert color to rich text format
    local colorHex = string.format("#%02X%02X%02X",
        math.floor(color.R * 255),
        math.floor(color.G * 255),
        math.floor(color.B * 255)
    )

    table.insert(self.consoleLines, string.format('<font color="%s">%s</font>', colorHex, text))

    -- Limit console lines
    while #self.consoleLines > self.maxConsoleLines do
        table.remove(self.consoleLines, 1)
    end

    self.consoleOutput.Text = table.concat(self.consoleLines, "\n")
end

function GUIController:appendError(text)
    self:appendConsole("Error: " .. text, Theme.Error)
end

function GUIController:appendSuccess(text)
    self:appendConsole(text, Theme.Success)
end

function GUIController:appendInfo(text)
    self:appendConsole(text, Theme.Info)
end

function GUIController:clearConsole()
    self.consoleLines = {}
    self.consoleOutput.Text = ""
end

--============================================================================
-- COMMAND PICKER
--============================================================================

function GUIController:showCommandPicker()
    self.commandPicker.Visible = true
end

function GUIController:hideCommandPicker()
    self.commandPicker.Visible = false
end

function GUIController:updateCommandPicker(commands, selectedIndex)
    -- Clear existing command buttons
    for _, child in pairs(self.commandList:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    -- Create command buttons
    for i, cmd in ipairs(commands) do
        local cmdButton = Instance.new("TextButton")
        cmdButton.Name = "Cmd_" .. cmd
        cmdButton.Size = UDim2.new(1, 0, 0, 36)
        cmdButton.BackgroundColor3 = (i == selectedIndex) and Theme.Primary or Theme.Surface
        cmdButton.Text = cmd .. "()"
        cmdButton.TextColor3 = (i == selectedIndex) and Theme.Background or Theme.TextPrimary
        cmdButton.Font = Theme.CodeFont
        cmdButton.TextSize = Theme.CodeFontSize
        cmdButton.Parent = self.commandList

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 4)
        btnCorner.Parent = cmdButton

        cmdButton.MouseButton1Click:Connect(function()
            if self.onCommandSelected then
                self.onCommandSelected(cmd)
            end
        end)
    end
end

--============================================================================
-- TUTORIAL DIALOG
--============================================================================

function GUIController:showTutorialDialog(title, content, buttonText)
    self.tutorialTitle.Text = title or "Tutorial"
    self.tutorialContent.Text = content or ""
    self.tutorialContinueBtn.Text = buttonText or "Continue"
    self.tutorialDialog.Visible = true

    -- Animate in
    self.tutorialDialog.Position = UDim2.new(0.5, 0, 0.6, 0)
    TweenService:Create(self.tutorialDialog, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()
end

function GUIController:hideTutorialDialog()
    TweenService:Create(self.tutorialDialog, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Position = UDim2.new(0.5, 0, 0.6, 0)
    }):Play()

    task.delay(0.2, function()
        self.tutorialDialog.Visible = false
    end)
end

--============================================================================
-- OBJECTIVE DISPLAY
--============================================================================

function GUIController:setObjective(text)
    local objText = self.objectiveDisplay:FindFirstChild("ObjectiveText")
    if objText then
        objText.Text = text
    end
end

function GUIController:showObjective()
    self.objectiveDisplay.Visible = true
end

function GUIController:hideObjective()
    self.objectiveDisplay.Visible = false
end

--============================================================================
-- CONTROL HINTS
--============================================================================

function GUIController:updateControlHints(hints)
    local hintList = self.controlHints:FindFirstChild("HintList")
    if hintList then
        local hintText = ""
        for _, hint in ipairs(hints) do
            hintText = hintText .. hint.button .. ": " .. hint.action .. "\n"
        end
        hintList.Text = hintText
    end
end

--============================================================================
-- HIGHLIGHT ACTIVE LINE
--============================================================================

function GUIController:highlightLine(lineNumber)
    self.activeLine = lineNumber
    -- Visual highlighting would be implemented here
    -- For now, we update line numbers to show current position
end

--============================================================================
-- VISIBILITY CONTROLS
--============================================================================

function GUIController:show()
    self.isVisible = true
    self.screenGui.Enabled = true
end

function GUIController:hide()
    self.isVisible = false
    self.screenGui.Enabled = false
end

function GUIController:toggle()
    if self.isVisible then
        self:hide()
    else
        self:show()
    end
end

--============================================================================
-- INPUT HANDLING
--============================================================================

function GUIController:setupInputHandling()
    -- F5 to run code
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end

        if input.KeyCode == Enum.KeyCode.F5 then
            if self.onRunCode then
                self.onRunCode(self.currentCode)
            end
        elseif input.KeyCode == Enum.KeyCode.Escape then
            self:clearCode()
        end
    end)
end

--============================================================================
-- CLEANUP
--============================================================================

function GUIController:destroy()
    if self.screenGui then
        self.screenGui:Destroy()
        self.screenGui = nil
    end
end

--============================================================================
-- PUBLIC API
--============================================================================

function GUIController.create()
    return GUIController.new()
end

-- Export Theme for external use
GUIController.Theme = Theme

return GUIController
