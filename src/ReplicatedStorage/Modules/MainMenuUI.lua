--[[
    MainMenuUI.lua
    ===============
    Main menu interface for the game.

    Features:
    - Play button
    - Level select access
    - Settings
    - Credits

    Location: ReplicatedStorage/Modules/MainMenuUI.lua
]]

local MainMenuUI = {}
MainMenuUI.__index = MainMenuUI

-- Services
local TweenService = game:GetService("TweenService")

--============================================================================
-- THEME
--============================================================================

local Theme = {
    Background = Color3.fromRGB(20, 22, 30),
    BackgroundSecondary = Color3.fromRGB(30, 32, 42),
    Surface = Color3.fromRGB(45, 47, 60),
    TextPrimary = Color3.fromRGB(248, 248, 242),
    TextSecondary = Color3.fromRGB(189, 147, 249),
    TextMuted = Color3.fromRGB(108, 112, 134),
    Primary = Color3.fromRGB(139, 233, 253),
    Secondary = Color3.fromRGB(189, 147, 249),
    Success = Color3.fromRGB(80, 250, 123),
    UIFont = Enum.Font.GothamMedium,
    TitleFont = Enum.Font.GothamBold,
}

--============================================================================
-- CONSTRUCTOR
--============================================================================

function MainMenuUI.new()
    local self = setmetatable({}, MainMenuUI)

    self.screenGui = nil
    self.mainFrame = nil

    -- Callbacks
    self.onPlayPressed = nil
    self.onLevelSelectPressed = nil
    self.onSettingsPressed = nil
    self.onCreditsPressed = nil

    return self
end

--============================================================================
-- INITIALIZATION
--============================================================================

function MainMenuUI:initialize(playerGui)
    self.screenGui = Instance.new("ScreenGui")
    self.screenGui.Name = "MainMenuUI"
    self.screenGui.ResetOnSpawn = false
    self.screenGui.IgnoreGuiInset = true
    self.screenGui.Parent = playerGui

    self:createBackground()
    self:createLogo()
    self:createButtons()
    self:createFooter()

    return self
end

function MainMenuUI:createBackground()
    -- Full screen dark background
    local bg = Instance.new("Frame")
    bg.Name = "Background"
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Theme.Background
    bg.BorderSizePixel = 0
    bg.Parent = self.screenGui

    -- Gradient overlay
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 35, 50)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 17, 25))
    })
    gradient.Rotation = 90
    gradient.Parent = bg

    -- Animated particles/decoration (optional)
    self:createDecorations(bg)

    self.background = bg
end

function MainMenuUI:createDecorations(parent)
    -- Create floating code symbols decoration
    local decorations = Instance.new("Frame")
    decorations.Name = "Decorations"
    decorations.Size = UDim2.new(1, 0, 1, 0)
    decorations.BackgroundTransparency = 1
    decorations.Parent = parent

    local symbols = {"def", "if", "for", "while", "=", "()", "[]", "#", "→", "←", "↑", "↓"}

    for i = 1, 15 do
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0, 50, 0, 30)
        label.Position = UDim2.new(math.random(), 0, math.random(), 0)
        label.BackgroundTransparency = 1
        label.Text = symbols[math.random(1, #symbols)]
        label.TextColor3 = Theme.TextMuted
        label.TextTransparency = 0.8
        label.Font = Enum.Font.Code
        label.TextSize = math.random(14, 24)
        label.Parent = decorations

        -- Slow floating animation
        spawn(function()
            while label.Parent do
                local targetY = label.Position.Y.Scale + (math.random() - 0.5) * 0.1
                TweenService:Create(label, TweenInfo.new(3 + math.random() * 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                    Position = UDim2.new(label.Position.X.Scale, 0, targetY, 0)
                }):Play()
                wait(3 + math.random() * 2)
            end
        end)
    end
end

function MainMenuUI:createLogo()
    local logoContainer = Instance.new("Frame")
    logoContainer.Name = "LogoContainer"
    logoContainer.Size = UDim2.new(0.6, 0, 0.3, 0)
    logoContainer.Position = UDim2.new(0.5, 0, 0.2, 0)
    logoContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    logoContainer.BackgroundTransparency = 1
    logoContainer.Parent = self.screenGui

    -- Python icon
    local pythonIcon = Instance.new("TextLabel")
    pythonIcon.Size = UDim2.new(0, 80, 0, 80)
    pythonIcon.Position = UDim2.new(0.5, 0, 0, 0)
    pythonIcon.AnchorPoint = Vector2.new(0.5, 0)
    pythonIcon.BackgroundTransparency = 1
    pythonIcon.Text = "🐍"
    pythonIcon.TextSize = 60
    pythonIcon.Parent = logoContainer

    -- Game title
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 60)
    title.Position = UDim2.new(0, 0, 0, 90)
    title.BackgroundTransparency = 1
    title.Text = "PYTHON QUEST"
    title.TextColor3 = Theme.Primary
    title.Font = Theme.TitleFont
    title.TextSize = 48
    title.Parent = logoContainer

    -- Subtitle
    local subtitle = Instance.new("TextLabel")
    subtitle.Name = "Subtitle"
    subtitle.Size = UDim2.new(1, 0, 0, 30)
    subtitle.Position = UDim2.new(0, 0, 0, 150)
    subtitle.BackgroundTransparency = 1
    subtitle.Text = "Learn Python Through Adventure"
    subtitle.TextColor3 = Theme.TextSecondary
    subtitle.Font = Theme.UIFont
    subtitle.TextSize = 20
    subtitle.Parent = logoContainer

    self.logoContainer = logoContainer

    -- Animate logo
    self:animateLogo()
end

function MainMenuUI:animateLogo()
    spawn(function()
        while self.logoContainer and self.logoContainer.Parent do
            TweenService:Create(self.logoContainer, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Position = UDim2.new(0.5, 0, 0.2, 10)
            }):Play()
            wait(2)
            TweenService:Create(self.logoContainer, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                Position = UDim2.new(0.5, 0, 0.2, -10)
            }):Play()
            wait(2)
        end
    end)
end

function MainMenuUI:createButtons()
    local buttonContainer = Instance.new("Frame")
    buttonContainer.Name = "ButtonContainer"
    buttonContainer.Size = UDim2.new(0, 300, 0, 250)
    buttonContainer.Position = UDim2.new(0.5, 0, 0.6, 0)
    buttonContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    buttonContainer.BackgroundTransparency = 1
    buttonContainer.Parent = self.screenGui

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 15)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = buttonContainer

    -- Play button (large, primary)
    local playBtn = self:createButton("Play", Theme.Success, true)
    playBtn.Parent = buttonContainer
    playBtn.MouseButton1Click:Connect(function()
        if self.onPlayPressed then
            self.onPlayPressed()
        end
        self:hide()
    end)

    -- Level Select button
    local levelBtn = self:createButton("Level Select", Theme.Primary, false)
    levelBtn.Parent = buttonContainer
    levelBtn.MouseButton1Click:Connect(function()
        if self.onLevelSelectPressed then
            self.onLevelSelectPressed()
        end
    end)

    -- Settings button
    local settingsBtn = self:createButton("Settings", Theme.Surface, false)
    settingsBtn.Parent = buttonContainer
    settingsBtn.MouseButton1Click:Connect(function()
        if self.onSettingsPressed then
            self.onSettingsPressed()
        end
    end)

    self.buttonContainer = buttonContainer
end

function MainMenuUI:createButton(text, color, isPrimary)
    local btn = Instance.new("TextButton")
    btn.Name = text .. "Button"
    btn.Size = isPrimary and UDim2.new(1, 0, 0, 55) or UDim2.new(1, 0, 0, 45)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = isPrimary and Theme.Background or Theme.TextPrimary
    btn.Font = isPrimary and Theme.TitleFont or Theme.UIFont
    btn.TextSize = isPrimary and 22 or 18
    btn.AutoButtonColor = false

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn

    -- Hover effects
    local originalColor = color
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.new(
                math.min(color.R + 0.1, 1),
                math.min(color.G + 0.1, 1),
                math.min(color.B + 0.1, 1)
            ),
            Size = btn.Size + UDim2.new(0, 10, 0, 5)
        }):Play()
    end)

    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {
            BackgroundColor3 = originalColor,
            Size = isPrimary and UDim2.new(1, 0, 0, 55) or UDim2.new(1, 0, 0, 45)
        }):Play()
    end)

    return btn
end

function MainMenuUI:createFooter()
    local footer = Instance.new("TextLabel")
    footer.Name = "Footer"
    footer.Size = UDim2.new(1, 0, 0, 30)
    footer.Position = UDim2.new(0, 0, 1, -40)
    footer.BackgroundTransparency = 1
    footer.Text = "v1.0 | Learn Python • Think Like a Programmer"
    footer.TextColor3 = Theme.TextMuted
    footer.Font = Theme.UIFont
    footer.TextSize = 12
    footer.Parent = self.screenGui
end

--============================================================================
-- VISIBILITY
--============================================================================

function MainMenuUI:show()
    self.screenGui.Enabled = true

    -- Animate in
    self.logoContainer.Position = UDim2.new(0.5, 0, 0.1, 0)
    self.buttonContainer.Position = UDim2.new(0.5, 0, 0.7, 0)

    TweenService:Create(self.logoContainer, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.2, 0)
    }):Play()

    TweenService:Create(self.buttonContainer, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.6, 0)
    }):Play()
end

function MainMenuUI:hide()
    TweenService:Create(self.logoContainer, TweenInfo.new(0.3), {
        Position = UDim2.new(0.5, 0, 0.1, 0)
    }):Play()

    TweenService:Create(self.buttonContainer, TweenInfo.new(0.3), {
        Position = UDim2.new(0.5, 0, 0.7, 0)
    }):Play()

    task.delay(0.3, function()
        self.screenGui.Enabled = false
    end)
end

function MainMenuUI:toggle()
    if self.screenGui.Enabled then
        self:hide()
    else
        self:show()
    end
end

--============================================================================
-- CLEANUP
--============================================================================

function MainMenuUI:destroy()
    if self.screenGui then
        self.screenGui:Destroy()
    end
end

--============================================================================
-- PUBLIC API
--============================================================================

function MainMenuUI.create()
    return MainMenuUI.new()
end

return MainMenuUI
