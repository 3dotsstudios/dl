--[[
    LevelSelectUI.lua
    ==================
    Level and stage selection interface.

    Features:
    - Stage selection with unlock states
    - Level grid within each stage
    - Progress indicators
    - Star ratings for completed levels

    Location: ReplicatedStorage/Modules/LevelSelectUI.lua
]]

local LevelSelectUI = {}
LevelSelectUI.__index = LevelSelectUI

-- Services
local TweenService = game:GetService("TweenService")

--============================================================================
-- THEME (Import from GUIController if available)
--============================================================================

local Theme = {
    Background = Color3.fromRGB(30, 30, 40),
    BackgroundSecondary = Color3.fromRGB(40, 42, 54),
    Surface = Color3.fromRGB(50, 52, 64),
    SurfaceHover = Color3.fromRGB(60, 62, 74),
    TextPrimary = Color3.fromRGB(248, 248, 242),
    TextSecondary = Color3.fromRGB(189, 147, 249),
    TextMuted = Color3.fromRGB(108, 112, 134),
    Success = Color3.fromRGB(80, 250, 123),
    Error = Color3.fromRGB(255, 85, 85),
    Warning = Color3.fromRGB(255, 184, 108),
    Primary = Color3.fromRGB(139, 233, 253),
    Secondary = Color3.fromRGB(189, 147, 249),
    Locked = Color3.fromRGB(80, 80, 90),
    Gold = Color3.fromRGB(255, 215, 0),
    UIFont = Enum.Font.GothamMedium,
    TitleFont = Enum.Font.GothamBold,
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function LevelSelectUI.new()
    local self = setmetatable({}, LevelSelectUI)

    self.screenGui = nil
    self.mainFrame = nil
    self.stageContainer = nil
    self.levelContainer = nil
    self.currentStage = nil

    -- Data
    self.stages = {}
    self.levels = {}
    self.playerProgress = nil

    -- Callbacks
    self.onLevelSelected = nil
    self.onBackPressed = nil

    return self
end

--============================================================================
-- INITIALIZATION
--============================================================================

function LevelSelectUI:initialize(playerGui, progressionSystem, player)
    self.progressionSystem = progressionSystem
    self.player = player
    self.playerProgress = progressionSystem:getPlayerData(player)

    -- Create main UI
    self.screenGui = Instance.new("ScreenGui")
    self.screenGui.Name = "LevelSelectUI"
    self.screenGui.ResetOnSpawn = false
    self.screenGui.Enabled = false
    self.screenGui.Parent = playerGui

    self:createMainFrame()
    self:createStageList()
    self:createLevelGrid()
    self:createHeader()

    return self
end

function LevelSelectUI:createMainFrame()
    self.mainFrame = Instance.new("Frame")
    self.mainFrame.Name = "LevelSelectFrame"
    self.mainFrame.Size = UDim2.new(0.8, 0, 0.85, 0)
    self.mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    self.mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    self.mainFrame.BackgroundColor3 = Theme.Background
    self.mainFrame.BorderSizePixel = 0
    self.mainFrame.Parent = self.screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = self.mainFrame
end

function LevelSelectUI:createHeader()
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.Size = UDim2.new(1, 0, 0, 60)
    header.BackgroundColor3 = Theme.BackgroundSecondary
    header.BorderSizePixel = 0
    header.Parent = self.mainFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 12)
    headerCorner.Parent = header

    -- Fix bottom corners
    local fix = Instance.new("Frame")
    fix.Size = UDim2.new(1, 0, 0.5, 0)
    fix.Position = UDim2.new(0, 0, 0.5, 0)
    fix.BackgroundColor3 = Theme.BackgroundSecondary
    fix.BorderSizePixel = 0
    fix.Parent = header

    -- Title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(0.7, 0, 1, 0)
    title.Position = UDim2.new(0.15, 0, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Select Level"
    title.TextColor3 = Theme.TextPrimary
    title.Font = Theme.TitleFont
    title.TextSize = 28
    title.Parent = header

    -- Back button
    local backBtn = Instance.new("TextButton")
    backBtn.Name = "BackButton"
    backBtn.Size = UDim2.new(0, 100, 0, 40)
    backBtn.Position = UDim2.new(0, 15, 0.5, -20)
    backBtn.BackgroundColor3 = Theme.Surface
    backBtn.Text = "← Back"
    backBtn.TextColor3 = Theme.TextPrimary
    backBtn.Font = Theme.UIFont
    backBtn.TextSize = 16
    backBtn.Parent = header

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = backBtn

    backBtn.MouseButton1Click:Connect(function()
        if self.onBackPressed then
            self.onBackPressed()
        end
        self:hide()
    end)

    -- Progress label
    local progress = Instance.new("TextLabel")
    progress.Name = "Progress"
    progress.Size = UDim2.new(0, 200, 0, 30)
    progress.Position = UDim2.new(1, -215, 0.5, -15)
    progress.BackgroundTransparency = 1
    progress.Text = "Progress: 0/50"
    progress.TextColor3 = Theme.TextMuted
    progress.Font = Theme.UIFont
    progress.TextSize = 14
    progress.TextXAlignment = Enum.TextXAlignment.Right
    progress.Parent = header

    self.progressLabel = progress
end

function LevelSelectUI:createStageList()
    self.stageContainer = Instance.new("ScrollingFrame")
    self.stageContainer.Name = "StageContainer"
    self.stageContainer.Size = UDim2.new(0.25, -10, 1, -80)
    self.stageContainer.Position = UDim2.new(0, 10, 0, 70)
    self.stageContainer.BackgroundColor3 = Theme.Surface
    self.stageContainer.BorderSizePixel = 0
    self.stageContainer.ScrollBarThickness = 4
    self.stageContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.stageContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.stageContainer.Parent = self.mainFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = self.stageContainer

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = self.stageContainer

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 8)
    padding.PaddingBottom = UDim.new(0, 8)
    padding.PaddingLeft = UDim.new(0, 8)
    padding.PaddingRight = UDim.new(0, 8)
    padding.Parent = self.stageContainer
end

function LevelSelectUI:createLevelGrid()
    self.levelContainer = Instance.new("ScrollingFrame")
    self.levelContainer.Name = "LevelContainer"
    self.levelContainer.Size = UDim2.new(0.75, -20, 1, -80)
    self.levelContainer.Position = UDim2.new(0.25, 10, 0, 70)
    self.levelContainer.BackgroundColor3 = Theme.Surface
    self.levelContainer.BorderSizePixel = 0
    self.levelContainer.ScrollBarThickness = 4
    self.levelContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
    self.levelContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
    self.levelContainer.Parent = self.mainFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = self.levelContainer

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 120, 0, 140)
    grid.CellPadding = UDim2.new(0, 15, 0, 15)
    grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
    grid.Parent = self.levelContainer

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 15)
    padding.PaddingBottom = UDim.new(0, 15)
    padding.Parent = self.levelContainer
end

--============================================================================
-- STAGE BUTTONS
--============================================================================

function LevelSelectUI:populateStages(stageData)
    -- Clear existing
    for _, child in pairs(self.stageContainer:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    for stageNum, info in pairs(stageData) do
        self:createStageButton(stageNum, info)
    end
end

function LevelSelectUI:createStageButton(stageNum, info)
    local isUnlocked = self.progressionSystem:isStageUnlocked(self.player, stageNum)
    local isCompleted = self.playerProgress.completedStages[stageNum]

    local btn = Instance.new("TextButton")
    btn.Name = "Stage_" .. stageNum
    btn.Size = UDim2.new(1, 0, 0, 70)
    btn.BackgroundColor3 = isUnlocked and Theme.Surface or Theme.Locked
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.Parent = self.stageContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    -- Stage number
    local numLabel = Instance.new("TextLabel")
    numLabel.Size = UDim2.new(0, 30, 0, 30)
    numLabel.Position = UDim2.new(0, 10, 0, 10)
    numLabel.BackgroundColor3 = isCompleted and Theme.Success or Theme.Primary
    numLabel.Text = tostring(stageNum)
    numLabel.TextColor3 = Theme.Background
    numLabel.Font = Theme.TitleFont
    numLabel.TextSize = 18
    numLabel.Parent = btn

    local numCorner = Instance.new("UICorner")
    numCorner.CornerRadius = UDim.new(0.5, 0)
    numCorner.Parent = numLabel

    -- Stage name
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -50, 0, 20)
    nameLabel.Position = UDim2.new(0, 45, 0, 10)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = info.name
    nameLabel.TextColor3 = isUnlocked and Theme.TextPrimary or Theme.TextMuted
    nameLabel.Font = Theme.UIFont
    nameLabel.TextSize = 14
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    nameLabel.Parent = btn

    -- Status
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, -20, 0, 20)
    statusLabel.Position = UDim2.new(0, 10, 0, 40)
    statusLabel.BackgroundTransparency = 1
    statusLabel.TextColor3 = Theme.TextMuted
    statusLabel.Font = Theme.UIFont
    statusLabel.TextSize = 12
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = btn

    if not isUnlocked then
        statusLabel.Text = "🔒 Locked"
    elseif isCompleted then
        statusLabel.Text = "✓ Completed"
        statusLabel.TextColor3 = Theme.Success
    else
        statusLabel.Text = "In Progress"
        statusLabel.TextColor3 = Theme.Warning
    end

    -- Click handler
    if isUnlocked then
        btn.MouseButton1Click:Connect(function()
            self:selectStage(stageNum)
        end)

        -- Hover effect
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Theme.SurfaceHover
            }):Play()
        end)

        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {
                BackgroundColor3 = Theme.Surface
            }):Play()
        end)
    end
end

--============================================================================
-- LEVEL BUTTONS
--============================================================================

function LevelSelectUI:selectStage(stageNum)
    self.currentStage = stageNum

    -- Clear existing level buttons
    for _, child in pairs(self.levelContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    -- Get levels for this stage
    local levels = self.progressionSystem:getAllLevelsForStage(stageNum)

    for _, levelData in ipairs(levels) do
        self:createLevelButton(levelData.id, levelData.info)
    end
end

function LevelSelectUI:createLevelButton(levelId, info)
    local isUnlocked = self.progressionSystem:isLevelUnlocked(self.player, levelId)
    local isCompleted = self.playerProgress.completedLevels[levelId]

    local frame = Instance.new("Frame")
    frame.Name = "Level_" .. levelId
    frame.Size = UDim2.new(0, 120, 0, 140)
    frame.BackgroundColor3 = isUnlocked and Theme.BackgroundSecondary or Theme.Locked
    frame.BorderSizePixel = 0
    frame.Parent = self.levelContainer

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    -- Level number (large)
    local levelNum = levelId:match("%-(%d+)$") or "?"
    local numLabel = Instance.new("TextLabel")
    numLabel.Size = UDim2.new(1, 0, 0, 50)
    numLabel.Position = UDim2.new(0, 0, 0, 15)
    numLabel.BackgroundTransparency = 1
    numLabel.Text = levelNum
    numLabel.TextColor3 = isUnlocked and Theme.TextPrimary or Theme.TextMuted
    numLabel.Font = Theme.TitleFont
    numLabel.TextSize = 36
    numLabel.Parent = frame

    -- Level name
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -10, 0, 35)
    nameLabel.Position = UDim2.new(0, 5, 0, 65)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = info.name or "Level"
    nameLabel.TextColor3 = isUnlocked and Theme.TextPrimary or Theme.TextMuted
    nameLabel.Font = Theme.UIFont
    nameLabel.TextSize = 12
    nameLabel.TextWrapped = true
    nameLabel.Parent = frame

    -- Stars (if completed)
    local starsFrame = Instance.new("Frame")
    starsFrame.Size = UDim2.new(1, 0, 0, 20)
    starsFrame.Position = UDim2.new(0, 0, 1, -30)
    starsFrame.BackgroundTransparency = 1
    starsFrame.Parent = frame

    local starsLabel = Instance.new("TextLabel")
    starsLabel.Size = UDim2.new(1, 0, 1, 0)
    starsLabel.BackgroundTransparency = 1
    starsLabel.Font = Theme.UIFont
    starsLabel.TextSize = 16
    starsLabel.Parent = starsFrame

    if not isUnlocked then
        starsLabel.Text = "🔒"
        starsLabel.TextColor3 = Theme.TextMuted
    elseif isCompleted then
        starsLabel.Text = "⭐⭐⭐"
        starsLabel.TextColor3 = Theme.Gold
    else
        starsLabel.Text = "☆☆☆"
        starsLabel.TextColor3 = Theme.TextMuted
    end

    -- Click handler
    if isUnlocked then
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.Parent = frame

        btn.MouseButton1Click:Connect(function()
            if self.onLevelSelected then
                self.onLevelSelected(levelId, info)
            end
            self:hide()
        end)

        btn.MouseEnter:Connect(function()
            TweenService:Create(frame, TweenInfo.new(0.15), {
                BackgroundColor3 = Theme.Surface
            }):Play()
        end)

        btn.MouseLeave:Connect(function()
            TweenService:Create(frame, TweenInfo.new(0.15), {
                BackgroundColor3 = Theme.BackgroundSecondary
            }):Play()
        end)
    end
end

--============================================================================
-- VISIBILITY
--============================================================================

function LevelSelectUI:show()
    self.screenGui.Enabled = true
    self:refresh()

    -- Animate in
    self.mainFrame.Position = UDim2.new(0.5, 0, 0.6, 0)
    TweenService:Create(self.mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()
end

function LevelSelectUI:hide()
    TweenService:Create(self.mainFrame, TweenInfo.new(0.2), {
        Position = UDim2.new(0.5, 0, 0.6, 0)
    }):Play()

    task.delay(0.2, function()
        self.screenGui.Enabled = false
    end)
end

function LevelSelectUI:toggle()
    if self.screenGui.Enabled then
        self:hide()
    else
        self:show()
    end
end

function LevelSelectUI:refresh()
    self.playerProgress = self.progressionSystem:getPlayerData(self.player)

    -- Update progress label
    local total = self.progressionSystem:getTotalLevelCount()
    local completed = self.playerProgress.totalLevelsCompleted
    self.progressLabel.Text = string.format("Progress: %d/%d", completed, total)

    -- Repopulate stages
    self:populateStages(self.progressionSystem.Stages)

    -- Select first unlocked stage
    if not self.currentStage then
        self:selectStage(self.playerProgress.currentStage)
    else
        self:selectStage(self.currentStage)
    end
end

--============================================================================
-- CLEANUP
--============================================================================

function LevelSelectUI:destroy()
    if self.screenGui then
        self.screenGui:Destroy()
    end
end

--============================================================================
-- PUBLIC API
--============================================================================

function LevelSelectUI.create()
    return LevelSelectUI.new()
end

return LevelSelectUI
