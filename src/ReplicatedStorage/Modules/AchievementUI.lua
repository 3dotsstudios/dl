--[[
    AchievementUI.lua
    ==================
    Achievement display and notification system.

    Features:
    - Achievement unlock notifications
    - Achievement list view
    - Progress tracking display

    Location: ReplicatedStorage/Modules/AchievementUI.lua
]]

local AchievementUI = {}
AchievementUI.__index = AchievementUI

-- Services
local TweenService = game:GetService("TweenService")

--============================================================================
-- THEME
--============================================================================

local Theme = {
    Background = Color3.fromRGB(30, 30, 40),
    BackgroundSecondary = Color3.fromRGB(40, 42, 54),
    Surface = Color3.fromRGB(50, 52, 64),
    TextPrimary = Color3.fromRGB(248, 248, 242),
    TextSecondary = Color3.fromRGB(189, 147, 249),
    TextMuted = Color3.fromRGB(108, 112, 134),
    Gold = Color3.fromRGB(255, 215, 0),
    Success = Color3.fromRGB(80, 250, 123),
    Primary = Color3.fromRGB(139, 233, 253),
    UIFont = Enum.Font.GothamMedium,
    TitleFont = Enum.Font.GothamBold,
}

--============================================================================
-- ACHIEVEMENT DEFINITIONS
--============================================================================

local Achievements = {
    first_code = {
        name = "Hello, World!",
        description = "Run your first line of code",
        icon = "🎉",
        rarity = "common",
    },
    first_stage = {
        name = "Getting Started",
        description = "Complete Stage 0",
        icon = "⭐",
        rarity = "common",
    },
    stage_1_complete = {
        name = "Command Master",
        description = "Complete Stage 1",
        icon = "🎮",
        rarity = "common",
    },
    stage_2_complete = {
        name = "Variable Virtuoso",
        description = "Complete Stage 2",
        icon = "📦",
        rarity = "uncommon",
    },
    stage_3_complete = {
        name = "Decision Maker",
        description = "Complete Stage 3",
        icon = "🔀",
        rarity = "uncommon",
    },
    stage_4_complete = {
        name = "Loop Legend",
        description = "Complete Stage 4",
        icon = "🔄",
        rarity = "uncommon",
    },
    stage_5_complete = {
        name = "Function Fanatic",
        description = "Complete Stage 5",
        icon = "📝",
        rarity = "rare",
    },
    stage_6_complete = {
        name = "Data Wizard",
        description = "Complete Stage 6",
        icon = "📊",
        rarity = "rare",
    },
    stage_7_complete = {
        name = "Project Pro",
        description = "Complete Stage 7",
        icon = "🏗️",
        rarity = "epic",
    },
    stage_8_complete = {
        name = "Python Master",
        description = "Complete Stage 8",
        icon = "🐍",
        rarity = "legendary",
    },
    loop_master = {
        name = "Loop Master",
        description = "Use a loop to repeat 10+ times",
        icon = "🔁",
        rarity = "uncommon",
    },
    function_creator = {
        name = "Function Creator",
        description = "Define your first function",
        icon = "⚙️",
        rarity = "uncommon",
    },
    bug_hunter = {
        name = "Bug Hunter",
        description = "Fix 10 errors",
        icon = "🐛",
        rarity = "uncommon",
    },
    speed_coder = {
        name = "Speed Coder",
        description = "Complete a level in under 30 seconds",
        icon = "⚡",
        rarity = "rare",
    },
    perfectionist = {
        name = "Perfectionist",
        description = "Complete a level with optimal code length",
        icon = "💎",
        rarity = "rare",
    },
    collector = {
        name = "Collector",
        description = "Collect 50 items total",
        icon = "🧲",
        rarity = "uncommon",
    },
    marathon = {
        name = "Marathon Coder",
        description = "Play for 1 hour total",
        icon = "🏃",
        rarity = "uncommon",
    },
    dedicated = {
        name = "Dedicated Learner",
        description = "Complete 25 levels",
        icon = "📚",
        rarity = "rare",
    },
    all_stars = {
        name = "Star Collector",
        description = "Get 3 stars on 10 levels",
        icon = "⭐",
        rarity = "epic",
    },
}

local RarityColors = {
    common = Color3.fromRGB(150, 150, 150),
    uncommon = Color3.fromRGB(80, 250, 123),
    rare = Color3.fromRGB(139, 233, 253),
    epic = Color3.fromRGB(189, 147, 249),
    legendary = Color3.fromRGB(255, 215, 0),
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function AchievementUI.new()
    local self = setmetatable({}, AchievementUI)

    self.screenGui = nil
    self.notificationQueue = {}
    self.isShowingNotification = false

    -- References
    self.listFrame = nil
    self.notificationFrame = nil

    return self
end

--============================================================================
-- INITIALIZATION
--============================================================================

function AchievementUI:initialize(playerGui)
    self.screenGui = Instance.new("ScreenGui")
    self.screenGui.Name = "AchievementUI"
    self.screenGui.ResetOnSpawn = false
    self.screenGui.DisplayOrder = 100  -- Above other UI
    self.screenGui.Parent = playerGui

    self:createNotificationFrame()
    self:createListFrame()

    return self
end

function AchievementUI:createNotificationFrame()
    -- Notification popup (slides in from top)
    self.notificationFrame = Instance.new("Frame")
    self.notificationFrame.Name = "Notification"
    self.notificationFrame.Size = UDim2.new(0, 350, 0, 90)
    self.notificationFrame.Position = UDim2.new(0.5, 0, 0, -100)  -- Start off-screen
    self.notificationFrame.AnchorPoint = Vector2.new(0.5, 0)
    self.notificationFrame.BackgroundColor3 = Theme.BackgroundSecondary
    self.notificationFrame.BorderSizePixel = 0
    self.notificationFrame.Parent = self.screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = self.notificationFrame

    -- Gold accent border for legendary
    local stroke = Instance.new("UIStroke")
    stroke.Color = Theme.Gold
    stroke.Thickness = 2
    stroke.Transparency = 1
    stroke.Parent = self.notificationFrame

    -- Icon
    local icon = Instance.new("TextLabel")
    icon.Name = "Icon"
    icon.Size = UDim2.new(0, 60, 0, 60)
    icon.Position = UDim2.new(0, 15, 0.5, -30)
    icon.BackgroundColor3 = Theme.Surface
    icon.Text = "🏆"
    icon.TextSize = 32
    icon.Parent = self.notificationFrame

    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(0, 8)
    iconCorner.Parent = icon

    -- Title
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.Size = UDim2.new(1, -100, 0, 25)
    titleLabel.Position = UDim2.new(0, 85, 0, 15)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = "Achievement Unlocked!"
    titleLabel.TextColor3 = Theme.Gold
    titleLabel.Font = Theme.TitleFont
    titleLabel.TextSize = 16
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = self.notificationFrame

    -- Achievement name
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "AchievementName"
    nameLabel.Size = UDim2.new(1, -100, 0, 25)
    nameLabel.Position = UDim2.new(0, 85, 0, 38)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = "Achievement Name"
    nameLabel.TextColor3 = Theme.TextPrimary
    nameLabel.Font = Theme.UIFont
    nameLabel.TextSize = 18
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = self.notificationFrame

    -- Description
    local descLabel = Instance.new("TextLabel")
    descLabel.Name = "Description"
    descLabel.Size = UDim2.new(1, -100, 0, 20)
    descLabel.Position = UDim2.new(0, 85, 0, 60)
    descLabel.BackgroundTransparency = 1
    descLabel.Text = "Description"
    descLabel.TextColor3 = Theme.TextMuted
    descLabel.Font = Theme.UIFont
    descLabel.TextSize = 12
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.Parent = self.notificationFrame
end

function AchievementUI:createListFrame()
    -- Full achievement list view
    self.listFrame = Instance.new("Frame")
    self.listFrame.Name = "AchievementList"
    self.listFrame.Size = UDim2.new(0.6, 0, 0.8, 0)
    self.listFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    self.listFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    self.listFrame.BackgroundColor3 = Theme.Background
    self.listFrame.BorderSizePixel = 0
    self.listFrame.Visible = false
    self.listFrame.Parent = self.screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = self.listFrame

    -- Header
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 50)
    header.BackgroundColor3 = Theme.BackgroundSecondary
    header.BorderSizePixel = 0
    header.Parent = self.listFrame

    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 12)
    headerCorner.Parent = header

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -120, 1, 0)
    title.Position = UDim2.new(0, 15, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "🏆 Achievements"
    title.TextColor3 = Theme.TextPrimary
    title.Font = Theme.TitleFont
    title.TextSize = 24
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = header

    -- Close button
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 40, 0, 40)
    closeBtn.Position = UDim2.new(1, -50, 0.5, -20)
    closeBtn.BackgroundColor3 = Theme.Surface
    closeBtn.Text = "✕"
    closeBtn.TextColor3 = Theme.TextPrimary
    closeBtn.Font = Theme.UIFont
    closeBtn.TextSize = 20
    closeBtn.Parent = header

    local closeBtnCorner = Instance.new("UICorner")
    closeBtnCorner.CornerRadius = UDim.new(0, 6)
    closeBtnCorner.Parent = closeBtn

    closeBtn.MouseButton1Click:Connect(function()
        self:hideList()
    end)

    -- Achievement scroll list
    local scroll = Instance.new("ScrollingFrame")
    scroll.Name = "Scroll"
    scroll.Size = UDim2.new(1, -20, 1, -70)
    scroll.Position = UDim2.new(0, 10, 0, 60)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 4
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = self.listFrame

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0.5, -10, 0, 100)
    grid.CellPadding = UDim2.new(0, 10, 0, 10)
    grid.Parent = scroll

    self.achievementScroll = scroll
end

--============================================================================
-- NOTIFICATIONS
--============================================================================

function AchievementUI:showUnlockNotification(achievementId)
    local achievement = Achievements[achievementId]
    if not achievement then return end

    -- Add to queue
    table.insert(self.notificationQueue, {id = achievementId, data = achievement})

    -- Process queue if not already showing
    if not self.isShowingNotification then
        self:processNotificationQueue()
    end
end

function AchievementUI:processNotificationQueue()
    if #self.notificationQueue == 0 then
        self.isShowingNotification = false
        return
    end

    self.isShowingNotification = true
    local notification = table.remove(self.notificationQueue, 1)
    local achievement = notification.data

    -- Update notification content
    local icon = self.notificationFrame:FindFirstChild("Icon")
    local name = self.notificationFrame:FindFirstChild("AchievementName")
    local desc = self.notificationFrame:FindFirstChild("Description")
    local stroke = self.notificationFrame:FindFirstChildOfClass("UIStroke")

    icon.Text = achievement.icon
    name.Text = achievement.name
    desc.Text = achievement.description

    -- Set rarity color
    local rarityColor = RarityColors[achievement.rarity] or Theme.TextMuted
    icon.BackgroundColor3 = rarityColor
    stroke.Color = rarityColor
    stroke.Transparency = achievement.rarity == "legendary" and 0 or 1

    -- Animate in
    self.notificationFrame.Position = UDim2.new(0.5, 0, 0, -100)

    TweenService:Create(self.notificationFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0, 20)
    }):Play()

    -- Wait and animate out
    task.delay(3, function()
        TweenService:Create(self.notificationFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Position = UDim2.new(0.5, 0, 0, -100)
        }):Play()

        task.delay(0.3, function()
            self:processNotificationQueue()
        end)
    end)
end

--============================================================================
-- ACHIEVEMENT LIST
--============================================================================

function AchievementUI:showList(unlockedAchievements)
    self.listFrame.Visible = true

    -- Clear existing items
    for _, child in pairs(self.achievementScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    -- Populate achievements
    for achievementId, achievement in pairs(Achievements) do
        local isUnlocked = unlockedAchievements and unlockedAchievements[achievementId]
        self:createAchievementCard(achievementId, achievement, isUnlocked)
    end

    -- Animate in
    self.listFrame.Position = UDim2.new(0.5, 0, 0.6, 0)
    TweenService:Create(self.listFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.5, 0)
    }):Play()
end

function AchievementUI:hideList()
    TweenService:Create(self.listFrame, TweenInfo.new(0.2), {
        Position = UDim2.new(0.5, 0, 0.6, 0)
    }):Play()

    task.delay(0.2, function()
        self.listFrame.Visible = false
    end)
end

function AchievementUI:createAchievementCard(achievementId, achievement, isUnlocked)
    local card = Instance.new("Frame")
    card.Name = achievementId
    card.BackgroundColor3 = isUnlocked and Theme.Surface or Theme.BackgroundSecondary
    card.BorderSizePixel = 0
    card.Parent = self.achievementScroll

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 8)
    cardCorner.Parent = card

    -- Icon
    local icon = Instance.new("TextLabel")
    icon.Size = UDim2.new(0, 50, 0, 50)
    icon.Position = UDim2.new(0, 10, 0, 10)
    icon.BackgroundColor3 = isUnlocked and RarityColors[achievement.rarity] or Theme.Locked
    icon.Text = isUnlocked and achievement.icon or "?"
    icon.TextSize = 28
    icon.TextColor3 = Theme.TextPrimary
    icon.Parent = card

    local iconCorner = Instance.new("UICorner")
    iconCorner.CornerRadius = UDim.new(0, 6)
    iconCorner.Parent = icon

    -- Name
    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(1, -80, 0, 25)
    name.Position = UDim2.new(0, 70, 0, 10)
    name.BackgroundTransparency = 1
    name.Text = isUnlocked and achievement.name or "???"
    name.TextColor3 = isUnlocked and Theme.TextPrimary or Theme.TextMuted
    name.Font = Theme.UIFont
    name.TextSize = 14
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.TextTruncate = Enum.TextTruncate.AtEnd
    name.Parent = card

    -- Description
    local desc = Instance.new("TextLabel")
    desc.Size = UDim2.new(1, -80, 0, 35)
    desc.Position = UDim2.new(0, 70, 0, 35)
    desc.BackgroundTransparency = 1
    desc.Text = achievement.description
    desc.TextColor3 = Theme.TextMuted
    desc.Font = Theme.UIFont
    desc.TextSize = 11
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.TextWrapped = true
    desc.Parent = card

    -- Rarity label
    local rarity = Instance.new("TextLabel")
    rarity.Size = UDim2.new(0, 80, 0, 20)
    rarity.Position = UDim2.new(1, -90, 1, -25)
    rarity.BackgroundTransparency = 1
    rarity.Text = achievement.rarity:upper()
    rarity.TextColor3 = RarityColors[achievement.rarity]
    rarity.Font = Theme.UIFont
    rarity.TextSize = 10
    rarity.TextXAlignment = Enum.TextXAlignment.Right
    rarity.Parent = card
end

--============================================================================
-- CLEANUP
--============================================================================

function AchievementUI:destroy()
    if self.screenGui then
        self.screenGui:Destroy()
    end
end

--============================================================================
-- PUBLIC API
--============================================================================

function AchievementUI.create()
    return AchievementUI.new()
end

-- Export achievements list
AchievementUI.Achievements = Achievements

return AchievementUI
