-- Nexus Menu
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local HttpService = game:GetService("HttpService")
-- ESP State
local ESPEnabled = false
local NameESPEnabled = false
local DistanceESPEnabled = false
local HealthESPEnabled = false
local BoxESPEnabled = false
local TracersEnabled = false
local SkeletonESPEnabled = false
local ChamsEnabled = false
local ESPObjects = {}
local ESPConnection = nil
-- Visuals State
local FullbrightEnabled = false
local FullbrightConnection = nil
local FullbrightIntensity = 2
local NoFogEnabled = false
local NoFogConnection = nil
local NoShadowsEnabled = false
local RainbowESPEnabled = false
local RainbowConnection = nil
local CrosshairEnabled = false
local CrosshairGui = nil
local FPSUnlockerEnabled = false
local StatsOverlayEnabled = false
local StatsOverlayGui = nil
local StatsOverlayConnection = nil
local TotalDamageDealt = 0
local DamageConnections = {}
local PotatoGraphicsEnabled = false
local TimeOfDayEnabled = false
local CurrentTimeOfDay = 14
local SkyboxColorEnabled = false
local CurrentSkyColor = Color3.fromRGB(135, 206, 235)
-- Combat State
local AimbotEnabled = false
local AimbotConnection = nil
local TeleKillEnabled = false
local TeleKillTarget = nil
local TeleKillConnection = nil
local AutoShootEnabled = false
local AutoShootConnection = nil
local VisibleCheckEnabled = false
local WallShotEnabled = false
local WallShotConnection = nil
local HitboxExpanderEnabled = false
local HitboxSize = 10
local OriginalHitboxSizes = {}
local TeleportToPlayerEnabled = false
local TeleportToPlayerConnection = nil
local SelectedTeleportPlayer = nil
-- Misc State
local NoclipEnabled = false
local NoclipConnection = nil
local InfiniteJumpEnabled = false
local InfiniteJumpConnection = nil
local FlyEnabled = false
local FlyConnection = nil
local FlyBodyVelocity = nil
local FlyBodyGyro = nil
local PlayerSpeed = 16
local FlySpeed = 50
local CurrentFOV = 70
local ThirdpersonEnabled = false
local ThirdpersonDistance = 10
local TeamCheckEnabled = false
-- Keybind State
local Keybinds = {}
local WaitingForKeybind = false
local CurrentBindFeature = nil
-- ESP Colors
local ESPColors = {
    PlayerESP = Color3.fromRGB(150, 100, 255),
    NameESP = Color3.fromRGB(200, 150, 255),
    DistanceESP = Color3.fromRGB(180, 160, 200),
    BoxESP = Color3.fromRGB(150, 100, 255),
    Tracers = Color3.fromRGB(150, 100, 255),
    Skeleton = Color3.fromRGB(200, 150, 255),
    Chams = Color3.fromRGB(150, 100, 255)
}
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Nexus"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 200
ScreenGui.Parent = CoreGui
-- Island Indicator
local IslandGui = Instance.new("ScreenGui")
IslandGui.Name = "NexusIsland"
IslandGui.ResetOnSpawn = false
IslandGui.IgnoreGuiInset = true
IslandGui.DisplayOrder = 300
IslandGui.Parent = CoreGui
local IslandFrame = Instance.new("Frame")
IslandFrame.Size = UDim2.new(0, 200, 0, 80)
IslandFrame.Position = UDim2.new(0.5, -100, 0, 15)
IslandFrame.BackgroundColor3 = Color3.fromRGB(30, 25, 45)
IslandFrame.BackgroundTransparency = 0.15
IslandFrame.BorderSizePixel = 0
IslandFrame.Parent = IslandGui
Instance.new("UICorner", IslandFrame).CornerRadius = UDim.new(0, 12)
-- Subtle glow effect
local IslandGlow = Instance.new("ImageLabel")
IslandGlow.Size = UDim2.new(1, 20, 1, 20)
IslandGlow.Position = UDim2.new(0, -10, 0, -10)
IslandGlow.BackgroundTransparency = 1
IslandGlow.Image = "rbxassetid://5028857084"
IslandGlow.ImageColor3 = Color3.fromRGB(150, 100, 255)
IslandGlow.ImageTransparency = 0.7
IslandGlow.ScaleType = Enum.ScaleType.Slice
IslandGlow.SliceCenter = Rect.new(24, 24, 276, 276)
IslandGlow.ZIndex = 0
IslandGlow.Parent = IslandFrame
local IslandTitle = Instance.new("TextLabel")
IslandTitle.Size = UDim2.new(1, 0, 0, 28)
IslandTitle.Position = UDim2.new(0, 0, 0, 6)
IslandTitle.BackgroundTransparency = 1
IslandTitle.Text = "✨ Nexus"
IslandTitle.TextColor3 = Color3.fromRGB(200, 150, 255)
IslandTitle.Font = Enum.Font.GothamBold
IslandTitle.TextSize = 17
IslandTitle.Parent = IslandFrame
local IslandFPS = Instance.new("TextLabel")
IslandFPS.Size = UDim2.new(1, 0, 0, 20)
IslandFPS.Position = UDim2.new(0, 0, 0, 34)
IslandFPS.BackgroundTransparency = 1
IslandFPS.Text = "FPS: 60"
IslandFPS.TextColor3 = Color3.fromRGB(150, 255, 150)
IslandFPS.Font = Enum.Font.GothamBold
IslandFPS.TextSize = 14
IslandFPS.Parent = IslandFrame
local IslandPing = Instance.new("TextLabel")
IslandPing.Size = UDim2.new(1, 0, 0, 20)
IslandPing.Position = UDim2.new(0, 0, 0, 54)
IslandPing.BackgroundTransparency = 1
IslandPing.Text = "Ping: 0"
IslandPing.TextColor3 = Color3.fromRGB(150, 200, 255)
IslandPing.Font = Enum.Font.GothamBold
IslandPing.TextSize = 14
IslandPing.Parent = IslandFrame
local lastIslandTime = tick()
local lastIslandUpdate = 0
local currentIslandFPS = 60
local IslandFPSConnection = RunService.Heartbeat:Connect(function(deltaTime)
    local now = tick()
    
    -- Calculate FPS every frame for accuracy
    currentIslandFPS = math.floor(1 / math.max(deltaTime, 0.001))
    
    -- Update display only every 0.5 seconds for better performance
    if now - lastIslandUpdate < 0.5 then return end
    lastIslandUpdate = now
    
    IslandFPS.Text = "FPS: " .. currentIslandFPS
    pcall(function()
        local ping = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
        IslandPing.Text = "Ping: " .. math.floor(ping)
    end)
end)
-- Backdrop
local Backdrop = Instance.new("Frame")
Backdrop.Name = "Backdrop"
Backdrop.Size = UDim2.new(1, 0, 1, 0)
Backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Backdrop.BackgroundTransparency = 1
Backdrop.BorderSizePixel = 0
Backdrop.ZIndex = 1
Backdrop.Visible = false
local BackdropGui = Instance.new("ScreenGui")
BackdropGui.Name = "NexusBackdrop"
BackdropGui.ResetOnSpawn = false
BackdropGui.IgnoreGuiInset = true
BackdropGui.DisplayOrder = 100
BackdropGui.Parent = CoreGui
Backdrop.Parent = BackdropGui
local BlurEffect = Instance.new("BlurEffect")
BlurEffect.Size = 0
BlurEffect.Parent = game:GetService("Lighting")
local SnowContainer = Instance.new("Frame")
SnowContainer.Name = "SnowContainer"
SnowContainer.Size = UDim2.new(1, 0, 1, 0)
SnowContainer.BackgroundTransparency = 1
SnowContainer.BorderSizePixel = 0
SnowContainer.ZIndex = 6
SnowContainer.ClipsDescendants = true
SnowContainer.Visible = false
SnowContainer.Parent = BackdropGui
local snowflakes = {}
local snowConnection = nil
local function createSnowflake()
    local sf = Instance.new("TextLabel")
    sf.Size = UDim2.new(0, 27, 0, 27)
    sf.Position = UDim2.new(math.random(), 0, -0.05, 0)
    sf.BackgroundTransparency = 1
    sf.Text = "❄"
    sf.TextColor3 = Color3.fromRGB(255, 255, 255)
    sf.Font = Enum.Font.GothamBold
    sf.TextSize = math.random(13, 29)
    sf.TextTransparency = math.random(0, 3) * 0.15
    sf.ZIndex = 3
    sf.Parent = SnowContainer
    local speed = math.random(60, 160)
    local drift = (math.random() - 0.5) * 80
    table.insert(snowflakes, {label = sf, speed = speed, drift = drift, x = sf.Position.X.Scale})
    return sf
end
local function startSnow()
    for i = 1, 20 do
        local sf = createSnowflake()
        sf.Position = UDim2.new(math.random(), 0, math.random(), 0)
    end
    snowConnection = RunService.Heartbeat:Connect(function(dt)
        local toRemove = {}
        for i, data in ipairs(snowflakes) do
            local lbl = data.label
            if not lbl or not lbl.Parent then
                table.insert(toRemove, i)
            else
                local newY = lbl.Position.Y.Scale + dt * data.speed / 600
                local newX = data.x + math.sin(newY * 3 + i) * data.drift / 1200
                lbl.Position = UDim2.new(newX, 0, newY, 0)
                if newY > 1.05 then
                    lbl:Destroy()
                    table.insert(toRemove, i)
                    local sf = createSnowflake()
                    snowflakes[i] = {label = sf, speed = data.speed, drift = data.drift, x = sf.Position.X.Scale}
                end
            end
        end
    end)
end
local function stopSnow()
    if snowConnection then snowConnection:Disconnect() snowConnection = nil end
    for _, data in ipairs(snowflakes) do
        if data.label and data.label.Parent then data.label:Destroy() end
    end
    snowflakes = {}
end
local MainFrame_Positioned = false
local SavedMenuX = 0
local SavedMenuY = 0

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 650, 0, 480)
MainFrame.Position = UDim2.new(0.5, -325, 0.5, -240)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.BackgroundTransparency = 0.15
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 20)
MainCorner.Parent = MainFrame

-- Glass effect overlay
local GlassEffect = Instance.new("Frame")
GlassEffect.Size = UDim2.new(1, 0, 1, 0)
GlassEffect.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
GlassEffect.BackgroundTransparency = 0.97
GlassEffect.BorderSizePixel = 0
GlassEffect.ZIndex = 1
GlassEffect.Parent = MainFrame
Instance.new("UICorner", GlassEffect).CornerRadius = UDim.new(0, 20)

-- Neon border effect (perfectly fits the menu)
local NeonBorder = Instance.new("UIStroke")
NeonBorder.Color = Color3.fromRGB(150, 100, 255)
NeonBorder.Thickness = 2
NeonBorder.Transparency = 0.2
NeonBorder.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
NeonBorder.Parent = MainFrame


-- Outer glow layer
local GlowLayer1 = Instance.new("Frame")
GlowLayer1.Size = UDim2.new(1, 20, 1, 20)
GlowLayer1.Position = UDim2.new(0, -10, 0, -10)
GlowLayer1.BackgroundTransparency = 1
GlowLayer1.BorderSizePixel = 0
GlowLayer1.ZIndex = 0
GlowLayer1.Parent = MainFrame

local GlowCorner1 = Instance.new("UICorner")
GlowCorner1.CornerRadius = UDim.new(0, 25)
GlowCorner1.Parent = GlowLayer1

local GlowStroke1 = Instance.new("UIStroke")
GlowStroke1.Color = Color3.fromRGB(150, 100, 255)
GlowStroke1.Thickness = 8
GlowStroke1.Transparency = 0.6
GlowStroke1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
GlowStroke1.Parent = GlowLayer1

-- Animated particles container
local ParticlesContainer = Instance.new("Frame")
ParticlesContainer.Size = UDim2.new(1, 0, 1, 0)
ParticlesContainer.BackgroundTransparency = 1
ParticlesContainer.BorderSizePixel = 0
ParticlesContainer.ClipsDescendants = true
ParticlesContainer.ZIndex = 2
ParticlesContainer.Parent = MainFrame
Instance.new("UICorner", ParticlesContainer).CornerRadius = UDim.new(0, 20)

-- Create floating particles (optimized count)
for i = 1, 8 do
    local particle = Instance.new("Frame")
    particle.Size = UDim2.new(0, math.random(2, 4), 0, math.random(2, 4))
    particle.Position = UDim2.new(math.random(), 0, math.random(), 0)
    particle.BackgroundColor3 = Color3.fromRGB(150, 200, 255)
    particle.BackgroundTransparency = math.random(30, 70) / 100
    particle.BorderSizePixel = 0
    particle.ZIndex = 2
    particle.Parent = ParticlesContainer
    
    local particleCorner = Instance.new("UICorner")
    particleCorner.CornerRadius = UDim.new(1, 0)
    particleCorner.Parent = particle
    
    -- Animate particles (optimized)
    spawn(function()
        while wait(0.1) do
            if particle and particle.Parent then
                local newY = particle.Position.Y.Scale - 0.004
                if newY < -0.1 then
                    newY = 1.1
                    particle.Position = UDim2.new(math.random(), 0, newY, 0)
                else
                    particle.Position = UDim2.new(particle.Position.X.Scale + math.sin(tick() * 2 + i) * 0.002, 0, newY, 0)
                end
            end
        end
    end)
end

-- Animated neon pulse and color shift (optimized)
spawn(function()
    while wait(0.1) do
        if NeonBorder and NeonBorder.Parent then
            local time = tick() * 2
            local pulse = 0.15 + math.sin(time) * 0.1
            
            -- Color shift effect
            local hue = (tick() * 20) % 360
            local r = math.floor(127.5 + 127.5 * math.sin(math.rad(hue)))
            local g = math.floor(127.5 + 127.5 * math.sin(math.rad(hue + 120)))
            local b = math.floor(127.5 + 127.5 * math.sin(math.rad(hue + 240)))
            local neonColor = Color3.fromRGB(r, g, b)
            
            NeonBorder.Color = neonColor
            NeonBorder.Transparency = pulse
        end
    end
end)

-- Modern gradient overlay
local GradientOverlay = Instance.new("Frame")
GradientOverlay.Size = UDim2.new(1, 0, 1, 0)
GradientOverlay.BackgroundTransparency = 0.85
GradientOverlay.BorderSizePixel = 0
GradientOverlay.ZIndex = 1
GradientOverlay.Parent = MainFrame
Instance.new("UICorner", GradientOverlay).CornerRadius = UDim.new(0, 20)
local gradient = Instance.new("UIGradient", GradientOverlay)
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 50, 150)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(50, 100, 200)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 50, 150))
})
gradient.Rotation = 45

-- Animated gradient effect (optimized)
spawn(function()
    while wait(0.15) do
        if gradient then
            gradient.Rotation = (gradient.Rotation + 0.9) % 360
        end
    end
end)

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 55)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
TitleBar.BackgroundTransparency = 0.3
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 3
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 20)
TitleCorner.Parent = TitleBar

-- Title bar glass effect
local TitleGlass = Instance.new("Frame")
TitleGlass.Size = UDim2.new(1, 0, 1, 0)
TitleGlass.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TitleGlass.BackgroundTransparency = 0.95
TitleGlass.BorderSizePixel = 0
TitleGlass.ZIndex = 3
TitleGlass.Parent = TitleBar
Instance.new("UICorner", TitleGlass).CornerRadius = UDim.new(0, 20)

-- Animated accent line with rainbow gradient
local TitleSeparator = Instance.new("Frame")
TitleSeparator.Size = UDim2.new(1, 0, 0, 3)
TitleSeparator.Position = UDim2.new(0, 0, 1, -3)
TitleSeparator.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
TitleSeparator.BorderSizePixel = 0
TitleSeparator.ZIndex = 4
TitleSeparator.Parent = TitleBar

local sepGradient = Instance.new("UIGradient", TitleSeparator)
sepGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 150)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 150, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 150))
})

-- Animate separator gradient (optimized)
spawn(function()
    while wait(0.15) do
        if sepGradient and sepGradient.Parent then
            sepGradient.Rotation = (sepGradient.Rotation + 6) % 360
        end
    end
end)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 0, 30)
Title.Position = UDim2.new(0, 20, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = "✨ NEXUS"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 24
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextStrokeTransparency = 0.7
Title.TextStrokeColor3 = Color3.fromRGB(150, 100, 255)
Title.ZIndex = 5
Title.Parent = TitleBar

-- Animated title glow (optimized)
spawn(function()
    while wait(0.15) do
        if Title and Title.Parent then
            local time = tick() * 3
            local glow = 0.5 + math.sin(time) * 0.2
            Title.TextStrokeTransparency = glow
        end
    end
end)

-- Version label with premium badge
local VersionLabel = Instance.new("TextLabel")
VersionLabel.Size = UDim2.new(0, 120, 0, 20)
VersionLabel.Position = UDim2.new(0, 20, 0, 30)
VersionLabel.BackgroundTransparency = 1
VersionLabel.Text = "v2.0 PREMIUM ⚡"
VersionLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
VersionLabel.Font = Enum.Font.GothamBold
VersionLabel.TextSize = 11
VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
VersionLabel.TextStrokeTransparency = 0.8
VersionLabel.ZIndex = 5
VersionLabel.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 38, 0, 38)
CloseBtn.Position = UDim2.new(1, -44, 0, 6)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 80)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 20
CloseBtn.Parent = TitleBar

local CloseBtnCorner = Instance.new("UICorner")
CloseBtnCorner.CornerRadius = UDim.new(0, 10)
CloseBtnCorner.Parent = CloseBtn

-- Hover effect for close button with smooth animation
CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
        BackgroundColor3 = Color3.fromRGB(255, 70, 90),
        Size = UDim2.new(0, 40, 0, 40)
    }):Play()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2), {TextSize = 22}):Play()
end)
CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
        BackgroundColor3 = Color3.fromRGB(220, 60, 80),
        Size = UDim2.new(0, 38, 0, 38)
    }):Play()
    TweenService:Create(CloseBtn, TweenInfo.new(0.2), {TextSize = 20}):Play()
end)

-- Tab Container
local TabContainer = Instance.new("Frame")
TabContainer.Size = UDim2.new(1, -40, 0, 45)
TabContainer.Position = UDim2.new(0, 20, 0, 58)
TabContainer.BackgroundTransparency = 1
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

local tabs = {"Combat", "ESP", "Player", "Settings", "Visuals"}
local tabWidth = 115
local spacing = 6
local totalTabsWidth = #tabs * tabWidth + (#tabs - 1) * spacing
local startX = (650 - 40 - totalTabsWidth) / 2
local tabButtons = {}

for i, tabName in ipairs(tabs) do
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0, tabWidth, 0, 38)
    tab.Position = UDim2.new(0, startX + (i-1) * (tabWidth + spacing), 0, 3)
    tab.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    tab.Text = tabName
    tab.TextColor3 = Color3.fromRGB(255, 255, 255)
    tab.Font = Enum.Font.GothamBold
    tab.TextSize = 14
    tab.TextStrokeTransparency = 0.5
    tab.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    tab.Parent = TabContainer
    tabButtons[tabName] = tab
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 10)
    tabCorner.Parent = tab
    
    -- Active indicator line (top of tab)
    local activeIndicator = Instance.new("Frame")
    activeIndicator.Name = "ActiveIndicator"
    activeIndicator.Size = UDim2.new(1, -10, 0, 2)
    activeIndicator.Position = UDim2.new(0, 5, 0, 2)
    activeIndicator.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
    activeIndicator.BorderSizePixel = 0
    activeIndicator.Visible = false
    activeIndicator.ZIndex = 5
    activeIndicator.Parent = tab
    
    local indicatorCorner = Instance.new("UICorner")
    indicatorCorner.CornerRadius = UDim.new(1, 0)
    indicatorCorner.Parent = activeIndicator
    
    -- Indicator glow
    local indicatorGlow = Instance.new("UIStroke")
    indicatorGlow.Color = Color3.fromRGB(100, 200, 255)
    indicatorGlow.Thickness = 1
    indicatorGlow.Transparency = 0.5
    indicatorGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    indicatorGlow.Parent = activeIndicator
    
    -- Tab gradient overlay
    local tabGradient = Instance.new("UIGradient")
    tabGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 60, 80)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 45, 60))
    })
    tabGradient.Rotation = 90
    tabGradient.Parent = tab
    
    -- Glow effect for tabs
    local tabGlow = Instance.new("ImageLabel")
    tabGlow.Size = UDim2.new(1, 20, 1, 20)
    tabGlow.Position = UDim2.new(0, -10, 0, -10)
    tabGlow.BackgroundTransparency = 1
    tabGlow.Image = "rbxassetid://5028857084"
    tabGlow.ImageColor3 = Color3.fromRGB(100, 150, 255)
    tabGlow.ImageTransparency = 1
    tabGlow.ScaleType = Enum.ScaleType.Slice
    tabGlow.SliceCenter = Rect.new(24, 24, 276, 276)
    tabGlow.ZIndex = 0
    tabGlow.Parent = tab
    
    -- Hover effect with smooth animation and glow
    tab.MouseEnter:Connect(function()
        if CurrentTab ~= tabName then
            TweenService:Create(tab, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
                BackgroundColor3 = Color3.fromRGB(70, 70, 90),
                TextColor3 = Color3.fromRGB(255, 255, 255)
            }):Play()
            TweenService:Create(tabGlow, TweenInfo.new(0.25), {
                ImageTransparency = 0.6
            }):Play()
        end
    end)
    tab.MouseLeave:Connect(function()
        if CurrentTab ~= tabName then
            TweenService:Create(tab, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
                BackgroundColor3 = Color3.fromRGB(45, 45, 60),
                TextColor3 = Color3.fromRGB(255, 255, 255)
            }):Play()
            TweenService:Create(tabGlow, TweenInfo.new(0.25), {
                ImageTransparency = 1
            }):Play()
        end
    end)
end

-- Content Area with improved styling
local ContentArea = Instance.new("ScrollingFrame")
ContentArea.Size = UDim2.new(1, -40, 1, -125)
ContentArea.Position = UDim2.new(0, 20, 0, 110)
ContentArea.BackgroundTransparency = 1
ContentArea.BorderSizePixel = 0
ContentArea.ScrollBarThickness = 6
ContentArea.ScrollBarImageColor3 = Color3.fromRGB(100, 150, 255)
ContentArea.ScrollBarImageTransparency = 0.3
ContentArea.Parent = MainFrame

-- Add subtle background to content area
local contentBg = Instance.new("Frame")
contentBg.Size = UDim2.new(1, 0, 1, 0)
contentBg.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
contentBg.BackgroundTransparency = 0.5
contentBg.BorderSizePixel = 0
contentBg.ZIndex = 0
contentBg.Parent = ContentArea

local contentBgCorner = Instance.new("UICorner")
contentBgCorner.CornerRadius = UDim.new(0, 12)
contentBgCorner.Parent = contentBg

-- HSV Color Picker
local ColorPicker = Instance.new("Frame")
ColorPicker.Name = "ColorPicker"
ColorPicker.Size = UDim2.new(0, 220, 0, 240)
ColorPicker.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
ColorPicker.BorderSizePixel = 0
ColorPicker.Visible = false
ColorPicker.ZIndex = 10
ColorPicker.Parent = ScreenGui

local PickerCorner = Instance.new("UICorner")
PickerCorner.CornerRadius = UDim.new(0, 8)
PickerCorner.Parent = ColorPicker

local PickerClose = Instance.new("TextButton")
PickerClose.Size = UDim2.new(0, 30, 0, 25)
PickerClose.Position = UDim2.new(1, -35, 0, 2)
PickerClose.BackgroundColor3 = Color3.fromRGB(80, 60, 100)
PickerClose.Text = "X"
PickerClose.TextColor3 = Color3.fromRGB(255, 255, 255)
PickerClose.Font = Enum.Font.GothamBold
PickerClose.TextSize = 12
PickerClose.ZIndex = 11
PickerClose.Parent = ColorPicker

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = PickerClose

PickerClose.MouseButton1Click:Connect(function()
    ColorPicker.Visible = false
end)

local PickerTitle = Instance.new("TextLabel")
PickerTitle.Size = UDim2.new(1, 0, 0, 30)
PickerTitle.BackgroundTransparency = 1
PickerTitle.Text = "Выбор цвета"
PickerTitle.TextColor3 = Color3.fromRGB(200, 150, 255)
PickerTitle.Font = Enum.Font.GothamBold
PickerTitle.TextSize = 14
PickerTitle.ZIndex = 11
PickerTitle.Parent = ColorPicker

-- HSV values
local pickerH = 0
local pickerS = 1
local pickerV = 1
local currentESPType = nil

-- SV gradient canvas
local SVCanvas = Instance.new("Frame")
SVCanvas.Size = UDim2.new(1, -16, 0, 140)
SVCanvas.Position = UDim2.new(0, 8, 0, 38)
SVCanvas.BackgroundColor3 = Color3.fromRGB(255,0,0)
SVCanvas.BorderSizePixel = 0
SVCanvas.ZIndex = 11
SVCanvas.Parent = ColorPicker
Instance.new("UICorner", SVCanvas).CornerRadius = UDim.new(0, 6)

-- Saturation gradient (white to color)
local SatOverlay = Instance.new("Frame")
SatOverlay.Size = UDim2.new(1, 0, 1, 0)
SatOverlay.BackgroundColor3 = Color3.fromRGB(255,255,255)
SatOverlay.BackgroundTransparency = 0
SatOverlay.BorderSizePixel = 0
SatOverlay.ZIndex = 12
SatOverlay.Parent = SVCanvas

local SatGrad = Instance.new("UIGradient")
SatGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(1, 1)
})
SatGrad.Parent = SatOverlay

-- Value gradient overlay (transparent to black)
local ValOverlay = Instance.new("Frame")
ValOverlay.Size = UDim2.new(1, 0, 1, 0)
ValOverlay.BackgroundColor3 = Color3.fromRGB(0,0,0)
ValOverlay.BackgroundTransparency = 0
ValOverlay.BorderSizePixel = 0
ValOverlay.ZIndex = 13
ValOverlay.Parent = SVCanvas

local ValGrad = Instance.new("UIGradient")
ValGrad.Rotation = 90
ValGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 1),
    NumberSequenceKeypoint.new(1, 0)
})
ValGrad.Parent = ValOverlay

-- Cursor
local SVCursor = Instance.new("Frame")
SVCursor.Size = UDim2.new(0, 12, 0, 12)
SVCursor.AnchorPoint = Vector2.new(0.5, 0.5)
SVCursor.Position = UDim2.new(1, 0, 0, 0)
SVCursor.BackgroundColor3 = Color3.fromRGB(255,255,255)
SVCursor.BorderSizePixel = 2
SVCursor.BorderColor3 = Color3.fromRGB(0,0,0)
SVCursor.ZIndex = 14
SVCursor.Parent = SVCanvas
Instance.new("UICorner", SVCursor).CornerRadius = UDim.new(1, 0)

-- Hue slider
local HueBar = Instance.new("Frame")
HueBar.Size = UDim2.new(1, -16, 0, 16)
HueBar.Position = UDim2.new(0, 8, 0, 186)
HueBar.BackgroundColor3 = Color3.fromRGB(255,255,255)
HueBar.BorderSizePixel = 0
HueBar.ZIndex = 11
HueBar.Parent = ColorPicker
Instance.new("UICorner", HueBar).CornerRadius = UDim.new(0, 8)

-- Hue rainbow gradient
local HueGrad = Instance.new("UIGradient")
HueGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0,    Color3.fromRGB(255,0,0)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255,255,0)),
    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0,255,0)),
    ColorSequenceKeypoint.new(0.5,  Color3.fromRGB(0,255,255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0,0,255)),
    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255,0,255)),
    ColorSequenceKeypoint.new(1,    Color3.fromRGB(255,0,0))
})
HueGrad.Parent = HueBar

-- Hue cursor
local HueCursor = Instance.new("Frame")
HueCursor.Size = UDim2.new(0, 4, 1, 4)
HueCursor.AnchorPoint = Vector2.new(0.5, 0.5)
HueCursor.Position = UDim2.new(0, 0, 0.5, 0)
HueCursor.BackgroundColor3 = Color3.fromRGB(255,255,255)
HueCursor.BorderSizePixel = 2
HueCursor.BorderColor3 = Color3.fromRGB(0,0,0)
HueCursor.ZIndex = 12
HueCursor.Parent = HueBar
Instance.new("UICorner", HueCursor).CornerRadius = UDim.new(1, 0)

-- Color preview
local ColorPreview = Instance.new("Frame")
ColorPreview.Size = UDim2.new(0, 40, 0, 20)
ColorPreview.Position = UDim2.new(1, -48, 0, 210)
ColorPreview.BackgroundColor3 = Color3.fromRGB(255,0,0)
ColorPreview.BorderSizePixel = 1
ColorPreview.BorderColor3 = Color3.fromRGB(100,100,100)
ColorPreview.ZIndex = 11
ColorPreview.Parent = ColorPicker
Instance.new("UICorner", ColorPreview).CornerRadius = UDim.new(0, 4)

-- Hex input
local HexInput = Instance.new("TextBox")
HexInput.Size = UDim2.new(0, 140, 0, 20)
HexInput.Position = UDim2.new(0, 8, 0, 210)
HexInput.BackgroundColor3 = Color3.fromRGB(50, 40, 70)
HexInput.BorderSizePixel = 0
HexInput.Text = "FF0000"
HexInput.TextColor3 = Color3.fromRGB(220, 220, 220)
HexInput.Font = Enum.Font.Code
HexInput.TextSize = 12
HexInput.ZIndex = 11
HexInput.Parent = ColorPicker
Instance.new("UICorner", HexInput).CornerRadius = UDim.new(0, 4)

-- Update function
local function updatePicker()
    local finalColor = Color3.fromHSV(pickerH, pickerS, pickerV)
    ColorPreview.BackgroundColor3 = finalColor
    HexInput.Text = string.format("%02X%02X%02X", 
        math.floor(finalColor.R * 255),
        math.floor(finalColor.G * 255),
        math.floor(finalColor.B * 255))
    
    SVCanvas.BackgroundColor3 = Color3.fromHSV(pickerH, 1, 1)
    SVCursor.Position = UDim2.new(pickerS, 0, 1 - pickerV, 0)
    HueCursor.Position = UDim2.new(pickerH, 0, 0.5, 0)
    
    if currentESPType == "MenuBackground" then
        -- Update background colors
        MainFrame.BackgroundColor3 = finalColor
        local darkerBg = Color3.fromRGB(
            math.floor(finalColor.R * 255 * 1.33),
            math.floor(finalColor.G * 255 * 1.2),
            math.floor(finalColor.B * 255 * 1.33)
        )
        TitleBar.BackgroundColor3 = darkerBg
        TabContainer.BackgroundColor3 = Color3.fromRGB(
            math.floor(finalColor.R * 255 * 1.17),
            math.floor(finalColor.G * 255 * 1.12),
            math.floor(finalColor.B * 255 * 1.17)
        )
        
    elseif currentESPType == "MenuButtons" then
        -- Update button colors
        CloseBtn.BackgroundColor3 = finalColor
        
        for name, btn in pairs(tabButtons) do
            if name == CurrentTab then
                btn.BackgroundColor3 = Color3.fromRGB(
                    math.floor(finalColor.R * 255 * 0.67), 
                    math.floor(finalColor.G * 255 * 0.47), 
                    math.floor(finalColor.B * 255 * 0.93)
                )
            else
                btn.BackgroundColor3 = Color3.fromRGB(
                    math.floor(finalColor.R * 255 * 0.45), 
                    math.floor(finalColor.G * 255 * 0.32), 
                    math.floor(finalColor.B * 255 * 0.65)
                )
            end
        end
        
        -- Update all sliders
        for _, child in pairs(ContentArea:GetChildren()) do
            if child:IsA("Frame") then
                for _, element in pairs(child:GetDescendants()) do
                    if element:IsA("Frame") and element.Name == "SliderFill" then
                        element.BackgroundColor3 = finalColor
                    end
                end
            end
        end
        
    elseif currentESPType == "MenuText" then
        -- Update text colors
        Title.TextColor3 = finalColor
        
        for _, btn in pairs(tabButtons) do
            btn.TextColor3 = finalColor
        end
        
        -- Update all text labels in ContentArea
        for _, child in pairs(ContentArea:GetChildren()) do
            if child:IsA("Frame") then
                for _, element in pairs(child:GetDescendants()) do
                    if element:IsA("TextLabel") and (element.Name == "FeatureName" or element.Font == Enum.Font.GothamBold) then
                        element.TextColor3 = finalColor
                    end
                end
            end
        end
        
    elseif currentESPType == "SkyboxColor" then
        -- Update skybox color
        CurrentSkyColor = finalColor
        SkyboxColorEnabled = true
        local lighting = game:GetService("Lighting")
        
        -- Create or get Sky object
        local sky = lighting:FindFirstChildOfClass("Sky")
        if not sky then
            sky = Instance.new("Sky")
            sky.Parent = lighting
        end
        
        -- Set sky colors directly
        sky.SkyboxBk = ""
        sky.SkyboxDn = ""
        sky.SkyboxFt = ""
        sky.SkyboxLf = ""
        sky.SkyboxRt = ""
        sky.SkyboxUp = ""
        sky.CelestialBodiesShown = false
        sky.SunAngularSize = 0
        sky.MoonAngularSize = 0
        
        -- Use ColorCorrection to tint the sky
        local colorCorrection = lighting:FindFirstChild("NexusSkyColor")
        if not colorCorrection then
            colorCorrection = Instance.new("ColorCorrectionEffect")
            colorCorrection.Name = "NexusSkyColor"
            colorCorrection.Parent = lighting
        end
        
        -- Calculate tint color (shift towards selected color)
        local tintStrength = 0.3
        colorCorrection.TintColor = Color3.fromRGB(
            math.floor(255 - (255 - finalColor.R * 255) * tintStrength),
            math.floor(255 - (255 - finalColor.G * 255) * tintStrength),
            math.floor(255 - (255 - finalColor.B * 255) * tintStrength)
        )
        colorCorrection.Saturation = 0.2
        colorCorrection.Enabled = true
        
        -- Remove atmosphere if exists
        local atmosphere = lighting:FindFirstChildOfClass("Atmosphere")
        if atmosphere then
            atmosphere:Destroy()
        end
        
    elseif currentESPType then
        ESPColors[currentESPType] = finalColor
        
        -- Update existing ESP objects in real-time
        for _, player in pairs(Players:GetPlayers()) do
            if ESPObjects[player] then
                if currentESPType == "PlayerESP" and ESPObjects[player].Highlight then
                    ESPObjects[player].Highlight.FillColor = finalColor
                    ESPObjects[player].Highlight.OutlineColor = finalColor
                elseif currentESPType == "NameESP" and ESPObjects[player].NameBillboard then
                    ESPObjects[player].NameBillboard:FindFirstChildOfClass("TextLabel").TextColor3 = finalColor
                elseif currentESPType == "DistanceESP" and ESPObjects[player].DistanceLabel then
                    ESPObjects[player].DistanceLabel.TextColor3 = finalColor
                elseif currentESPType == "BoxESP" and ESPObjects[player].BoxBillboard then
                    ESPObjects[player].BoxBillboard:FindFirstChildOfClass("Frame"):FindFirstChildOfClass("UIStroke").Color = finalColor
                elseif currentESPType == "Tracers" and ESPObjects[player].TracerBeam then
                    ESPObjects[player].TracerBeam.Color = ColorSequence.new(finalColor)
                elseif currentESPType == "Skeleton" and ESPObjects[player].SkeletonLines then
                    for _, line in pairs(ESPObjects[player].SkeletonLines) do
                        if line.beam then
                            line.beam.Color = ColorSequence.new(finalColor)
                        end
                    end
                elseif currentESPType == "Chams" and ESPObjects[player].Chams then
                    for _, cham in pairs(ESPObjects[player].Chams) do
                        cham.Color3 = finalColor
                    end
                end
            end
        end
        
        -- ESP color changed
    end
end

-- SV drag
local svDrag = false
SVCanvas.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then svDrag = true end
end)
ValOverlay.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then svDrag = true end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then svDrag = false end
end)
UserInputService.InputChanged:Connect(function(i)
    if svDrag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local rel = SVCanvas.AbsolutePosition
        local sz  = SVCanvas.AbsoluteSize
        pickerS = math.clamp((i.Position.X - rel.X) / sz.X, 0, 1)
        pickerV = 1 - math.clamp((i.Position.Y - rel.Y) / sz.Y, 0, 1)
        updatePicker()
    end
end)

-- Hue drag
local hueDrag = false
HueBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then hueDrag = true end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then hueDrag = false end
end)
UserInputService.InputChanged:Connect(function(i)
    if hueDrag and i.UserInputType == Enum.UserInputType.MouseMovement then
        local rel = HueBar.AbsolutePosition
        local sz  = HueBar.AbsoluteSize
        pickerH = math.clamp((i.Position.X - rel.X) / sz.X, 0, 1)
        updatePicker()
    end
end)

-- Hex input handler
HexInput.FocusLost:Connect(function()
    local hex = HexInput.Text:gsub("#", ""):upper()
    if #hex == 6 then
        local r = tonumber(hex:sub(1,2), 16) or 255
        local g = tonumber(hex:sub(3,4), 16) or 0
        local b = tonumber(hex:sub(5,6), 16) or 0
        local color = Color3.fromRGB(r, g, b)
        local h, s, v = color:ToHSV()
        pickerH = h
        pickerS = s
        pickerV = v
        updatePicker()
    end
end)

updatePicker()

-- Keybind Picker (for Combat features)
local KeybindPicker = Instance.new("Frame")
KeybindPicker.Name = "KeybindPicker"
KeybindPicker.Size = UDim2.new(0, 200, 0, 100)
KeybindPicker.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
KeybindPicker.BorderSizePixel = 0
KeybindPicker.Visible = false
KeybindPicker.ZIndex = 10
KeybindPicker.Parent = ScreenGui

local KBPickerCorner = Instance.new("UICorner")
KBPickerCorner.CornerRadius = UDim.new(0, 8)
KBPickerCorner.Parent = KeybindPicker

local KBPickerClose = Instance.new("TextButton")
KBPickerClose.Size = UDim2.new(0, 30, 0, 25)
KBPickerClose.Position = UDim2.new(1, -35, 0, 2)
KBPickerClose.BackgroundColor3 = Color3.fromRGB(80, 60, 100)
KBPickerClose.Text = "X"
KBPickerClose.TextColor3 = Color3.fromRGB(255, 255, 255)
KBPickerClose.Font = Enum.Font.GothamBold
KBPickerClose.TextSize = 12
KBPickerClose.ZIndex = 11
KBPickerClose.Parent = KeybindPicker

local kbCloseCorner = Instance.new("UICorner")
kbCloseCorner.CornerRadius = UDim.new(0, 4)
kbCloseCorner.Parent = KBPickerClose

KBPickerClose.MouseButton1Click:Connect(function()
    KeybindPicker.Visible = false
    WaitingForKeybind = false
end)

local KBPickerTitle = Instance.new("TextLabel")
KBPickerTitle.Size = UDim2.new(1, 0, 0, 30)
KBPickerTitle.BackgroundTransparency = 1
KBPickerTitle.Text = "Назначить клавишу"
KBPickerTitle.TextColor3 = Color3.fromRGB(200, 150, 255)
KBPickerTitle.Font = Enum.Font.GothamBold
KBPickerTitle.TextSize = 14
KBPickerTitle.ZIndex = 11
KBPickerTitle.Parent = KeybindPicker

local KBPickerBtn = Instance.new("TextButton")
KBPickerBtn.Size = UDim2.new(1, -20, 0, 40)
KBPickerBtn.Position = UDim2.new(0, 10, 0, 45)
KBPickerBtn.BackgroundColor3 = Color3.fromRGB(70, 50, 100)
KBPickerBtn.Text = "Нажмите клавишу..."
KBPickerBtn.TextColor3 = Color3.fromRGB(220, 200, 255)
KBPickerBtn.Font = Enum.Font.GothamBold
KBPickerBtn.TextSize = 12
KBPickerBtn.ZIndex = 11
KBPickerBtn.Parent = KeybindPicker

local kbBtnCorner = Instance.new("UICorner")
kbBtnCorner.CornerRadius = UDim.new(0, 6)
kbBtnCorner.Parent = KBPickerBtn

KBPickerBtn.MouseButton1Click:Connect(function()
    WaitingForKeybind = true
    KBPickerBtn.Text = "Нажмите клавишу..."
    KBPickerBtn.BackgroundColor3 = Color3.fromRGB(100, 70, 140)
end)

-- Sound Picker
local SoundPicker = Instance.new("Frame")
SoundPicker.Name = "SoundPicker"
SoundPicker.Size = UDim2.new(0, 200, 0, 180)
SoundPicker.BackgroundColor3 = Color3.fromRGB(40, 30, 60)
SoundPicker.BorderSizePixel = 0
SoundPicker.Visible = false
SoundPicker.ZIndex = 10
SoundPicker.Parent = ScreenGui

local SoundPickerCorner = Instance.new("UICorner")
SoundPickerCorner.CornerRadius = UDim.new(0, 8)
SoundPickerCorner.Parent = SoundPicker

local SoundPickerClose = Instance.new("TextButton")
SoundPickerClose.Size = UDim2.new(0, 30, 0, 25)
SoundPickerClose.Position = UDim2.new(1, -35, 0, 2)
SoundPickerClose.BackgroundColor3 = Color3.fromRGB(80, 60, 100)
SoundPickerClose.Text = "X"
SoundPickerClose.TextColor3 = Color3.fromRGB(255, 255, 255)
SoundPickerClose.Font = Enum.Font.GothamBold
SoundPickerClose.TextSize = 12
SoundPickerClose.ZIndex = 11
SoundPickerClose.Parent = SoundPicker

local soundCloseCorner = Instance.new("UICorner")
soundCloseCorner.CornerRadius = UDim.new(0, 4)
soundCloseCorner.Parent = SoundPickerClose

SoundPickerClose.MouseButton1Click:Connect(function()
    SoundPicker.Visible = false
end)

local SoundPickerTitle = Instance.new("TextLabel")
SoundPickerTitle.Size = UDim2.new(1, 0, 0, 30)
SoundPickerTitle.BackgroundTransparency = 1
SoundPickerTitle.Text = "Выбор звука"
SoundPickerTitle.TextColor3 = Color3.fromRGB(200, 150, 255)
SoundPickerTitle.Font = Enum.Font.GothamBold
SoundPickerTitle.TextSize = 14
SoundPickerTitle.ZIndex = 11
SoundPickerTitle.Parent = SoundPicker

local soundPresets = {
    {name = "Ding", id = "rbxassetid://3601177826"},
    {name = "Minecraft Crit", id = "rbxassetid://4934122862"},
    {name = "Bell", id = "rbxassetid://6026984224"},
    {name = "Pop", id = "rbxassetid://6895079853"}
}

for i, sound in ipairs(soundPresets) do
    local soundBtn = Instance.new("TextButton")
    soundBtn.Size = UDim2.new(1, -20, 0, 30)
    soundBtn.Position = UDim2.new(0, 10, 0, (i-1) * 35 + 35)
    soundBtn.BackgroundColor3 = Color3.fromRGB(70, 50, 100)
    soundBtn.Text = sound.name
    soundBtn.TextColor3 = Color3.fromRGB(220, 200, 255)
    soundBtn.Font = Enum.Font.GothamBold
    soundBtn.TextSize = 12
    soundBtn.ZIndex = 11
    soundBtn.Parent = SoundPicker
    
    local soundBtnCorner = Instance.new("UICorner")
    soundBtnCorner.CornerRadius = UDim.new(0, 6)
    soundBtnCorner.Parent = soundBtn
    
    local function onSoundBtn()
        CurrentHitSound = sound.id
        SoundPicker.Visible = false
        local testSound = Instance.new("Sound")
        testSound.SoundId = sound.id
        testSound.Volume = 0.5
        testSound.Parent = game:GetService("SoundService")
        testSound:Play()
        game:GetService("Debris"):AddItem(testSound, 1)
    end
    soundBtn.MouseButton1Click:Connect(onSoundBtn)
end

-- Current Tab
local CurrentTab = "Combat"

-- Update Checkboxes
function UpdateCheckboxes()
    if not MainFrame.Visible then return end
    LoadTab(CurrentTab)
end

-- Load Tab Content
local isLoadingTab = false
local isFirstLoad = true
function LoadTab(tabName)
    -- Don't reload if already on this tab and not first load
    if CurrentTab == tabName and not isFirstLoad and not isLoadingTab then
        return
    end
    
    if isLoadingTab then
        return
    end
    
    isLoadingTab = true
    
    -- Fade out current content (skip on first load)
    if not isFirstLoad then
        local currentChildren = {}
        for _, child in pairs(ContentArea:GetChildren()) do
            if not child:IsA("UIListLayout") and not child:IsA("UIPadding") and child.Name ~= "ContentBg" then
                table.insert(currentChildren, child)
                TweenService:Create(child, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                    Position = child.Position - UDim2.new(0, 30, 0, 0)
                }):Play()
                if child:IsA("TextLabel") or child:IsA("TextButton") then
                    TweenService:Create(child, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
                end
            end
        end
        
        -- Wait for fade out, then destroy
        task.wait(0.2)
        for _, child in pairs(currentChildren) do
            if child and child.Parent then
                child:Destroy()
            end
        end
    end
    
    isFirstLoad = false
    CurrentTab = tabName
    
    -- Animate tab selection with smooth transitions
    for name, btn in pairs(tabButtons) do
        local indicator = btn:FindFirstChild("ActiveIndicator")
        if name == tabName then
            TweenService:Create(btn, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                BackgroundColor3 = Color3.fromRGB(100, 150, 255),
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 15
            }):Play()
            -- Show active indicator
            if indicator then
                indicator.Visible = true
                indicator.Size = UDim2.new(0, 0, 0, 2)
                TweenService:Create(indicator, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = UDim2.new(1, -10, 0, 2)
                }):Play()
            end
        else
            TweenService:Create(btn, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                BackgroundColor3 = Color3.fromRGB(45, 45, 60),
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 14
            }):Play()
            -- Hide inactive indicator
            if indicator then
                TweenService:Create(indicator, TweenInfo.new(0.2), {
                    Size = UDim2.new(0, 0, 0, 2)
                }):Play()
                task.delay(0.2, function()
                    if indicator then
                        indicator.Visible = false
                    end
                end)
            end
        end
    end
    
    -- Create new content
    if tabName == "Combat" then
        CreateCombatTab()
    elseif tabName == "ESP" then
        CreateESPTab()
    elseif tabName == "Visuals" then
        CreateVisualsTab()
    elseif tabName == "Player" then
        CreatePlayerTab()
    elseif tabName == "Settings" then
        CreateSettingsTab()
    end
    
    -- Fade in new content with faster stagger effect
    local newChildren = {}
    for _, child in pairs(ContentArea:GetChildren()) do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") and child.Name ~= "ContentBg" then
            table.insert(newChildren, child)
        end
    end
    
    for i, child in ipairs(newChildren) do
        spawn(function()
            -- Start invisible and offset to the right
            local originalPos = child.Position
            child.Position = originalPos + UDim2.new(0, 20, 0, 0)
            
            if child:IsA("TextLabel") or child:IsA("TextButton") then
                child.TextTransparency = 1
            end
            
            -- Faster stagger
            task.wait(i * 0.01)
            
            -- Fade in and slide to position
            TweenService:Create(child, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Position = originalPos
            }):Play()
            
            if child:IsA("TextLabel") or child:IsA("TextButton") then
                TweenService:Create(child, TweenInfo.new(0.25), {TextTransparency = 0}):Play()
            end
        end)
    end
    
    -- Reset loading flag after animations start
    task.wait(0.3)
    isLoadingTab = false
end

-- Theme System
local Themes = {
    {name = "Purple",   bg = Color3.fromRGB(30,25,45),   titleBg = Color3.fromRGB(40,30,60),   accent = Color3.fromRGB(150,100,255), text = Color3.fromRGB(200,150,255), sep = Color3.fromRGB(100,80,140)},
    {name = "Red",      bg = Color3.fromRGB(40,20,20),   titleBg = Color3.fromRGB(55,25,25),   accent = Color3.fromRGB(220,60,60),   text = Color3.fromRGB(255,120,120), sep = Color3.fromRGB(150,60,60)},
    {name = "Blue",     bg = Color3.fromRGB(15,25,45),   titleBg = Color3.fromRGB(20,35,65),   accent = Color3.fromRGB(60,120,255),  text = Color3.fromRGB(100,170,255), sep = Color3.fromRGB(60,100,180)},
    {name = "Green",    bg = Color3.fromRGB(15,35,20),   titleBg = Color3.fromRGB(20,50,25),   accent = Color3.fromRGB(50,200,80),   text = Color3.fromRGB(100,230,120), sep = Color3.fromRGB(50,150,70)},
    {name = "Dark",     bg = Color3.fromRGB(15,15,15),   titleBg = Color3.fromRGB(25,25,25),   accent = Color3.fromRGB(180,180,180), text = Color3.fromRGB(220,220,220), sep = Color3.fromRGB(80,80,80)},
    {name = "Gold",     bg = Color3.fromRGB(35,28,10),   titleBg = Color3.fromRGB(50,38,12),   accent = Color3.fromRGB(255,190,30),  text = Color3.fromRGB(255,215,80),  sep = Color3.fromRGB(180,140,30)},
    {name = "Pink",     bg = Color3.fromRGB(40,20,35),   titleBg = Color3.fromRGB(55,25,48),   accent = Color3.fromRGB(255,80,180),  text = Color3.fromRGB(255,140,210), sep = Color3.fromRGB(180,60,140)},
    {name = "Cyan",     bg = Color3.fromRGB(10,35,40),   titleBg = Color3.fromRGB(12,48,55),   accent = Color3.fromRGB(30,210,220),  text = Color3.fromRGB(80,230,240),  sep = Color3.fromRGB(30,160,170)},
}

local CurrentThemeIndex = 1
local CurrentCustomTheme = nil

local function ApplyTheme(t)
    MainFrame.BackgroundColor3 = t.bg
    TitleBar.BackgroundColor3 = t.titleBg
    TitleSeparator.BackgroundColor3 = t.sep
    Title.TextColor3 = t.text
    CloseBtn.BackgroundColor3 = t.accent
    TabContainer.BackgroundColor3 = Color3.fromRGB(
        math.floor(t.bg.R*255+5), 
        math.floor(t.bg.G*255+3), 
        math.floor(t.bg.B*255+5)
    )
    
    -- Update tab buttons
    for name, btn in pairs(tabButtons) do
        if name == CurrentTab then
            btn.BackgroundColor3 = Color3.fromRGB(
                math.floor(t.accent.R*255*0.67), 
                math.floor(t.accent.G*255*0.47), 
                math.floor(t.accent.B*255*0.93)
            )
        else
            btn.BackgroundColor3 = Color3.fromRGB(
                math.floor(t.accent.R*255*0.45), 
                math.floor(t.accent.G*255*0.32), 
                math.floor(t.accent.B*255*0.65)
            )
        end
        btn.TextColor3 = t.text
    end
    
    -- Update ColorPicker
    ColorPicker.BackgroundColor3 = t.titleBg
    PickerTitle.TextColor3 = t.text
    PickerClose.BackgroundColor3 = t.accent
    HexInput.BackgroundColor3 = Color3.fromRGB(
        math.floor(t.bg.R*255*1.67), 
        math.floor(t.bg.G*255*1.6), 
        math.floor(t.bg.B*255*1.4)
    )
    
    -- Update KeybindPicker
    KeybindPicker.BackgroundColor3 = t.titleBg
    KBPickerTitle.TextColor3 = t.text
    KBPickerClose.BackgroundColor3 = t.accent
    KBPickerBtn.BackgroundColor3 = Color3.fromRGB(
        math.floor(t.accent.R*255*0.45), 
        math.floor(t.accent.G*255*0.32), 
        math.floor(t.accent.B*255*0.65)
    )
    KBPickerBtn.TextColor3 = t.text
    
    -- Update SoundPicker
    SoundPicker.BackgroundColor3 = t.titleBg
    SoundPickerTitle.TextColor3 = t.text
    SoundPickerClose.BackgroundColor3 = t.accent
    
    -- Update all elements in ContentArea
    for _, child in pairs(ContentArea:GetChildren()) do
        if child:IsA("Frame") then
            -- Update separators
            if child.Size.Y.Offset == 1 then
                child.BackgroundColor3 = Color3.fromRGB(
                    math.floor(t.bg.R*255*1.67), 
                    math.floor(t.bg.G*255*1.8), 
                    math.floor(t.bg.B*255*1.44)
                )
            end
            
            -- Update all descendants
            for _, element in pairs(child:GetDescendants()) do
                if element:IsA("TextLabel") then
                    if element.Name == "FeatureName" or element.Font == Enum.Font.GothamBold then
                        element.TextColor3 = t.text
                    end
                elseif element:IsA("TextButton") then
                    if element.Name == "Checkbox" then
                        element.BorderColor3 = t.sep
                        if element:FindFirstChildOfClass("TextLabel") and element:FindFirstChildOfClass("TextLabel").Text == "✓" then
                            element.BackgroundColor3 = Color3.fromRGB(
                                math.floor(t.accent.R*255*0.53), 
                                math.floor(t.accent.G*255*0.4), 
                                math.floor(t.accent.B*255*0.8)
                            )
                        end
                    elseif element.Parent == ContentArea then
                        -- Theme buttons or other buttons
                        if element.Text ~= "" and element.Size.Y.Offset >= 30 then
                            element.TextColor3 = t.text
                        end
                    end
                elseif element:IsA("Frame") and element.Name == "SliderFill" then
                    element.BackgroundColor3 = t.accent
                end
            end
        end
    end
end

-- Create Combat Tab
function CreateCombatTab()
    local features = {
        {name = "Aimbot", desc = "Автонаведение на игроков.", func = "Aimbot"},
        {name = "Auto Shoot", desc = "Автоматическая стрельба по видимым целям.", func = "AutoShoot"},
        {name = "TeleKill", desc = "Телепортация к игроку для убийства.", func = "TeleKill"},
        {name = "Visible Check", desc = "Aimbot только по видимым игрокам.", func = "VisibleCheck"},
        {name = "Team Check", desc = "Ignore teammates.", func = "TeamCheck"},
        {name = "Hitbox Expander", desc = "Увеличивает хитбоксы игроков.", func = "HitboxExpander"}
    }
    local yPos = 0
    for i, feature in ipairs(features) do
        CreateFeature(feature, i, yPos, "Combat")
        yPos = yPos + 55
    end
    
    -- Hitbox Size Slider
    local separator = Instance.new("Frame")
    separator.Size = UDim2.new(1, -20, 0, 1)
    separator.Position = UDim2.new(0, 10, 0, yPos)
    separator.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    separator.BorderSizePixel = 0
    separator.Parent = ContentArea
    
    local hitboxFrame = Instance.new("Frame")
    hitboxFrame.Size = UDim2.new(1, -10, 0, 55)
    hitboxFrame.Position = UDim2.new(0, 0, 0, yPos + 1)
    hitboxFrame.BackgroundTransparency = 1
    hitboxFrame.Parent = ContentArea
    
    local hitboxLabel = Instance.new("TextLabel")
    hitboxLabel.Size = UDim2.new(1, -20, 0, 20)
    hitboxLabel.Position = UDim2.new(0, 10, 0, 8)
    hitboxLabel.BackgroundTransparency = 1
    hitboxLabel.Text = "Hitbox Size: " .. HitboxSize
    hitboxLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    hitboxLabel.Font = Enum.Font.GothamBold
    hitboxLabel.TextSize = 14
    hitboxLabel.TextXAlignment = Enum.TextXAlignment.Left
    hitboxLabel.Parent = hitboxFrame
    
    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(1, -20, 0, 8)
    sliderBg.Position = UDim2.new(0, 10, 0, 36)
    sliderBg.BackgroundColor3 = Color3.fromRGB(50, 40, 70)
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = hitboxFrame
    local sliderBgCorner = Instance.new("UICorner")
    sliderBgCorner.CornerRadius = UDim.new(0, 4)
    sliderBgCorner.Parent = sliderBg
    local sliderFill = Instance.new("Frame")
    sliderFill.Name = "SliderFill"
    sliderFill.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg
    local sliderFillCorner = Instance.new("UICorner")
    sliderFillCorner.CornerRadius = UDim.new(0, 4)
    sliderFillCorner.Parent = sliderFill
    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1, 0, 1, 0)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.Parent = sliderBg
    local minSize, maxSize = 10, 200
    local function updateHitboxSlider(size)
        size = math.clamp(math.floor(size), minSize, maxSize)
        UpdateHitboxSize(size)
        local pct = (size - minSize) / (maxSize - minSize)
        sliderFill.Size = UDim2.new(pct, 0, 1, 0)
        hitboxLabel.Text = "Hitbox Size: " .. size
    end
    updateHitboxSlider(HitboxSize)
    local dragging = false
    sliderBtn.MouseButton1Down:Connect(function() 
        dragging = true 
        local mousePos = UserInputService:GetMouseLocation()
        local pct = math.clamp((mousePos.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        updateHitboxSlider(minSize + pct * (maxSize - minSize))
    end)
    
    local hitboxInputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then 
            dragging = false 
        end
    end)
    
    local hitboxInputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local pct = math.clamp((mousePos.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            updateHitboxSlider(minSize + pct * (maxSize - minSize))
        end
    end)
    
    ContentArea.CanvasSize = UDim2.new(0, 0, 0, yPos + 56)
end

-- Create ESP Tab
function CreateESPTab()
    local features = {
        {name = "Box ESP", desc = "Рамки вокруг игроков.", func = "BoxESP"},
        {name = "Chams", desc = "Цветная подсветка частей тела.", func = "Chams"},
        {name = "Distance ESP", desc = "Показывает дистанцию до игроков.", func = "DistanceESP"},
        {name = "Health ESP", desc = "Полоска здоровья сбоку персонажа.", func = "HealthESP"},
        {name = "Name ESP", desc = "Отображение имён над головами.", func = "NameESP"},
        {name = "Player ESP", desc = "Подсветка игроков через стены.", func = "PlayerESP"},
        {name = "Skeleton ESP", desc = "Отображение скелета игрока.", func = "SkeletonESP"},
        {name = "Tracers", desc = "Линии от центра экрана к игрокам.", func = "Tracers"},
        {name = "Rainbow ESP", desc = "Rainbow color for ESP.", func = "RainbowESP"}
    }
    local yPos = 0
    for i, feature in ipairs(features) do
        CreateFeature(feature, i, yPos, "ESP")
        yPos = yPos + 55
    end
    ContentArea.CanvasSize = UDim2.new(0, 0, 0, yPos)
end

-- Create Visuals Tab
function CreateVisualsTab()
    local features = {
        {name = "Fullbright", desc = "Remove darkness.", func = "Fullbright"},
        {name = "No Fog", desc = "Remove fog.", func = "NoFog"},
        {name = "No Shadows", desc = "Remove shadows.", func = "NoShadows"},
        {name = "FPS Unlocker", desc = "Unlock FPS limit.", func = "FPSUnlocker"},
        {name = "Potato Graphics", desc = "Low quality graphics for FPS boost.", func = "PotatoGraphics"}
    }
    local yPos = 0
    for i, feature in ipairs(features) do
        CreateFeature(feature, i, yPos, "Visuals")
        yPos = yPos + 55
    end
    
    -- Fullbright Intensity Slider
    local sep0 = Instance.new("Frame")
    sep0.Size = UDim2.new(1, -20, 0, 1)
    sep0.Position = UDim2.new(0, 10, 0, yPos)
    sep0.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    sep0.BorderSizePixel = 0
    sep0.Parent = ContentArea
    
    local brightnessFrame = Instance.new("Frame")
    brightnessFrame.Size = UDim2.new(1, -10, 0, 55)
    brightnessFrame.Position = UDim2.new(0, 0, 0, yPos + 1)
    brightnessFrame.BackgroundTransparency = 1
    brightnessFrame.Parent = ContentArea
    
    local brightnessLabel = Instance.new("TextLabel")
    brightnessLabel.Size = UDim2.new(1, -20, 0, 20)
    brightnessLabel.Position = UDim2.new(0, 10, 0, 8)
    brightnessLabel.BackgroundTransparency = 1
    brightnessLabel.Text = "Fullbright Intensity: " .. FullbrightIntensity
    brightnessLabel.TextColor3 = Color3.fromRGB(220, 200, 255)
    brightnessLabel.Font = Enum.Font.GothamBold
    brightnessLabel.TextSize = 14
    brightnessLabel.TextXAlignment = Enum.TextXAlignment.Left
    brightnessLabel.Parent = brightnessFrame
    
    local sliderBg0 = Instance.new("Frame")
    sliderBg0.Size = UDim2.new(1, -20, 0, 8)
    sliderBg0.Position = UDim2.new(0, 10, 0, 36)
    sliderBg0.BackgroundColor3 = Color3.fromRGB(50, 40, 70)
    sliderBg0.BorderSizePixel = 0
    sliderBg0.Parent = brightnessFrame
    
    local sliderBgCorner0 = Instance.new("UICorner")
    sliderBgCorner0.CornerRadius = UDim.new(0, 4)
    sliderBgCorner0.Parent = sliderBg0
    
    local sliderFill0 = Instance.new("Frame")
    sliderFill0.Name = "SliderFill"
    sliderFill0.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
    sliderFill0.BorderSizePixel = 0
    sliderFill0.Parent = sliderBg0
    
    local sliderFillCorner0 = Instance.new("UICorner")
    sliderFillCorner0.CornerRadius = UDim.new(0, 4)
    sliderFillCorner0.Parent = sliderFill0
    
    local sliderBtn0 = Instance.new("TextButton")
    sliderBtn0.Size = UDim2.new(1, 0, 1, 0)
    sliderBtn0.BackgroundTransparency = 1
    sliderBtn0.Text = ""
    sliderBtn0.Parent = sliderBg0
    
    local minBrightness, maxBrightness = 1, 10
    local function updateBrightnessSlider(brightness)
        brightness = math.clamp(brightness, minBrightness, maxBrightness)
        FullbrightIntensity = brightness
        local pct = (brightness - minBrightness) / (maxBrightness - minBrightness)
        sliderFill0.Size = UDim2.new(pct, 0, 1, 0)
        brightnessLabel.Text = "Fullbright Intensity: " .. string.format("%.1f", brightness)
        if FullbrightEnabled then
            game:GetService("Lighting").Brightness = brightness
        end
    end
    updateBrightnessSlider(FullbrightIntensity)
    
    local dragging0 = false
    sliderBtn0.MouseButton1Down:Connect(function() 
        dragging0 = true 
        local pct = math.clamp((UserInputService:GetMouseLocation().X - sliderBg0.AbsolutePosition.X) / sliderBg0.AbsoluteSize.X, 0, 1)
        updateBrightnessSlider(minBrightness + pct * (maxBrightness - minBrightness))
    end)
    
    local brightnessInputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging0 = false
        end
    end)
    
    local brightnessInputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if dragging0 and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local pct = math.clamp((mousePos.X - sliderBg0.AbsolutePosition.X) / sliderBg0.AbsoluteSize.X, 0, 1)
            updateBrightnessSlider(minBrightness + pct * (maxBrightness - minBrightness))
        end
    end)
    
    yPos = yPos + 56
    
    -- FOV Slider
    local sep = Instance.new("Frame")
    sep.Size = UDim2.new(1, -20, 0, 1)
    sep.Position = UDim2.new(0, 10, 0, yPos)
    sep.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    sep.BorderSizePixel = 0
    sep.Parent = ContentArea
    
    local fovFrame = Instance.new("Frame")
    fovFrame.Size = UDim2.new(1, -10, 0, 55)
    fovFrame.Position = UDim2.new(0, 0, 0, yPos + 1)
    fovFrame.BackgroundTransparency = 1
    fovFrame.Parent = ContentArea
    
    local fovLabel = Instance.new("TextLabel")
    fovLabel.Size = UDim2.new(1, -20, 0, 20)
    fovLabel.Position = UDim2.new(0, 10, 0, 8)
    fovLabel.BackgroundTransparency = 1
    fovLabel.Text = "FOV: " .. math.floor(CurrentFOV)
    fovLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    fovLabel.Font = Enum.Font.GothamBold
    fovLabel.TextSize = 14
    fovLabel.TextXAlignment = Enum.TextXAlignment.Left
    fovLabel.Parent = fovFrame
    
    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(1, -20, 0, 8)
    sliderBg.Position = UDim2.new(0, 10, 0, 36)
    sliderBg.BackgroundColor3 = Color3.fromRGB(50, 40, 70)
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = fovFrame
    
    local sliderBgCorner = Instance.new("UICorner")
    sliderBgCorner.CornerRadius = UDim.new(0, 4)
    sliderBgCorner.Parent = sliderBg
    
    local sliderFill = Instance.new("Frame")
    sliderFill.Name = "SliderFill"
    sliderFill.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg
    
    local sliderFillCorner = Instance.new("UICorner")
    sliderFillCorner.CornerRadius = UDim.new(0, 4)
    sliderFillCorner.Parent = sliderFill
    
    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1, 0, 1, 0)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.ZIndex = 10
    sliderBtn.Parent = sliderBg
    
    local minFOV, maxFOV = 70, 130
    local function updateSlider(fov)
        fov = math.clamp(math.floor(fov), minFOV, maxFOV)
        CurrentFOV = fov
        local pct = (fov - minFOV) / (maxFOV - minFOV)
        
        -- Smooth animation for slider fill
        TweenService:Create(sliderFill, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
            Size = UDim2.new(pct, 0, 1, 0)
        }):Play()
        
        fovLabel.Text = "FOV: " .. fov
        workspace.CurrentCamera.FieldOfView = fov
        print("FOV changed to:", fov)
    end
    updateSlider(CurrentFOV)
    
    local dragging = false
    
    -- Hover effect for slider
    sliderBtn.MouseEnter:Connect(function()
        TweenService:Create(sliderBg, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(60, 50, 80)
        }):Play()
    end)
    sliderBtn.MouseLeave:Connect(function()
        if not dragging then
            TweenService:Create(sliderBg, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(50, 40, 70)
            }):Play()
        end
    end)
    
    sliderBtn.MouseButton1Down:Connect(function()
        dragging = true
        print("FOV slider clicked!")
        
        -- Scale up animation when clicking
        TweenService:Create(sliderFill, TweenInfo.new(0.1), {
            BackgroundColor3 = Color3.fromRGB(180, 120, 255)
        }):Play()
        
        local function updateFromMouse()
            local mousePos = UserInputService:GetMouseLocation()
            local relativeX = mousePos.X - sliderBg.AbsolutePosition.X
            local pct = math.clamp(relativeX / sliderBg.AbsoluteSize.X, 0, 1)
            updateSlider(minFOV + pct * (maxFOV - minFOV))
        end
        
        updateFromMouse()
        
        local moveConnection
        moveConnection = UserInputService.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
                updateFromMouse()
            end
        end)
        
        local releaseConnection
        releaseConnection = UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
                
                -- Return to normal color
                TweenService:Create(sliderFill, TweenInfo.new(0.2), {
                    BackgroundColor3 = Color3.fromRGB(150, 100, 255)
                }):Play()
                TweenService:Create(sliderBg, TweenInfo.new(0.2), {
                    BackgroundColor3 = Color3.fromRGB(50, 40, 70)
                }):Play()
                
                if moveConnection then moveConnection:Disconnect() end
                if releaseConnection then releaseConnection:Disconnect() end
            end
        end)
    end)
    
    yPos = yPos + 56
    
    -- Time of Day Section
    local sep2 = Instance.new("Frame")
    sep2.Size = UDim2.new(1, -20, 0, 1)
    sep2.Position = UDim2.new(0, 10, 0, yPos)
    sep2.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    sep2.BorderSizePixel = 0
    sep2.Parent = ContentArea
    
    local todLabel = Instance.new("TextLabel")
    todLabel.Size = UDim2.new(1, -20, 0, 25)
    todLabel.Position = UDim2.new(0, 10, 0, yPos + 7)
    todLabel.BackgroundTransparency = 1
    todLabel.Text = "Time of Day (Нажмите кнопку чтобы зафиксировать)"
    todLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    todLabel.Font = Enum.Font.GothamBold
    todLabel.TextSize = 12
    todLabel.TextXAlignment = Enum.TextXAlignment.Left
    todLabel.Parent = ContentArea
    
    yPos = yPos + 35
    
    -- Time buttons
    local timePresets = {
        {name = "☀️ День", time = 14},
        {name = "🌙 Ночь", time = 0},
        {name = "🌅 Закат", time = 18},
        {name = "🌄 Восход", time = 6}
    }
    
    local btnW = 125
    local btnH = 30
    local padX = 10
    local cols = 2
    
    for idx, preset in ipairs(timePresets) do
        local col = (idx - 1) % cols
        local row = math.floor((idx - 1) / cols)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0, btnW, 0, btnH)
        btn.Position = UDim2.new(0, padX + col * (btnW + padX), 0, yPos + row * (btnH + 5))
        btn.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
        btn.Text = preset.name
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 13
        btn.BorderSizePixel = 0
        btn.Parent = ContentArea
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
        
        -- Glow effect for button
        local btnGlow = Instance.new("ImageLabel")
        btnGlow.Size = UDim2.new(1, 20, 1, 20)
        btnGlow.Position = UDim2.new(0, -10, 0, -10)
        btnGlow.BackgroundTransparency = 1
        btnGlow.Image = "rbxassetid://5028857084"
        btnGlow.ImageColor3 = Color3.fromRGB(120, 100, 180)
        btnGlow.ImageTransparency = 0.7
        btnGlow.ScaleType = Enum.ScaleType.Slice
        btnGlow.SliceCenter = Rect.new(24, 24, 276, 276)
        btnGlow.ZIndex = 0
        btnGlow.Parent = btn
        
        -- Add gradient to button
        local btnGradient = Instance.new("UIGradient")
        btnGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 65, 110)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 50, 80))
        })
        btnGradient.Rotation = 90
        btnGradient.Parent = btn
        
        -- Hover effect with glow
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                BackgroundColor3 = Color3.fromRGB(100, 80, 140)
            }):Play()
            TweenService:Create(btnGlow, TweenInfo.new(0.2), {
                ImageTransparency = 0.3
            }):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
                BackgroundColor3 = Color3.fromRGB(60, 50, 80)
            }):Play()
            TweenService:Create(btnGlow, TweenInfo.new(0.2), {
                ImageTransparency = 0.7
            }):Play()
        end)
        
        local t = preset.time
        btn.MouseButton1Click:Connect(function()
            -- Press animation - scale down then up
            TweenService:Create(btn, TweenInfo.new(0.1, Enum.EasingStyle.Quad), {
                Size = UDim2.new(0, btnW - 4, 0, btnH - 2)
            }):Play()
            TweenService:Create(btnGlow, TweenInfo.new(0.1), {
                ImageTransparency = 0.1
            }):Play()
            
            task.wait(0.1)
            
            TweenService:Create(btn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, btnW, 0, btnH)
            }):Play()
            TweenService:Create(btnGlow, TweenInfo.new(0.15), {
                ImageTransparency = 0.3
            }):Play()
            
            CurrentTimeOfDay = t
            game:GetService("Lighting").ClockTime = t
            TimeOfDayEnabled = true
        end)
    end
    
    -- Reset time button
    local resetTimeBtn = Instance.new("TextButton")
    resetTimeBtn.Size = UDim2.new(0, 260, 0, 28)
    resetTimeBtn.Position = UDim2.new(0, padX, 0, yPos + math.ceil(#timePresets / cols) * (btnH + 5) + 5)
    resetTimeBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
    resetTimeBtn.Text = "❌ Отключить фиксацию времени"
    resetTimeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    resetTimeBtn.Font = Enum.Font.GothamBold
    resetTimeBtn.TextSize = 12
    resetTimeBtn.BorderSizePixel = 0
    resetTimeBtn.Parent = ContentArea
    Instance.new("UICorner", resetTimeBtn).CornerRadius = UDim.new(0, 6)
    
    -- Hover animation
    resetTimeBtn.MouseEnter:Connect(function()
        TweenService:Create(resetTimeBtn, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(220, 80, 80)
        }):Play()
    end)
    resetTimeBtn.MouseLeave:Connect(function()
        TweenService:Create(resetTimeBtn, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(180, 60, 60)
        }):Play()
    end)
    
    resetTimeBtn.MouseButton1Click:Connect(function()
        -- Press animation
        TweenService:Create(resetTimeBtn, TweenInfo.new(0.1), {
            Size = UDim2.new(0, 256, 0, 26)
        }):Play()
        task.wait(0.1)
        TweenService:Create(resetTimeBtn, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 260, 0, 28)
        }):Play()
        
        TimeOfDayEnabled = false
    end)
    
    yPos = yPos + math.ceil(#timePresets / cols) * (btnH + 5) + 35
    
    -- Skybox Color Section
    local sep3 = Instance.new("Frame")
    sep3.Size = UDim2.new(1, -20, 0, 1)
    sep3.Position = UDim2.new(0, 10, 0, yPos)
    sep3.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    sep3.BorderSizePixel = 0
    sep3.Parent = ContentArea
    
    local skyLabel = Instance.new("TextLabel")
    skyLabel.Size = UDim2.new(1, -20, 0, 25)
    skyLabel.Position = UDim2.new(0, 10, 0, yPos + 7)
    skyLabel.BackgroundTransparency = 1
    skyLabel.Text = "Skybox Color"
    skyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    skyLabel.Font = Enum.Font.GothamBold
    skyLabel.TextSize = 14
    skyLabel.TextXAlignment = Enum.TextXAlignment.Left
    skyLabel.Parent = ContentArea
    
    yPos = yPos + 35
    
    local skyColorBtn = Instance.new("TextButton")
    skyColorBtn.Size = UDim2.new(0, 250, 0, 38)
    skyColorBtn.Position = UDim2.new(0, 10, 0, yPos)
    skyColorBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
    skyColorBtn.Text = "🎨 Изменить цвет неба"
    skyColorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    skyColorBtn.Font = Enum.Font.GothamBold
    skyColorBtn.TextSize = 14
    skyColorBtn.BorderSizePixel = 0
    skyColorBtn.Parent = ContentArea
    Instance.new("UICorner", skyColorBtn).CornerRadius = UDim.new(0, 10)
    
    -- Hover effect
    skyColorBtn.MouseEnter:Connect(function()
        TweenService:Create(skyColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(100, 80, 140)}):Play()
    end)
    skyColorBtn.MouseLeave:Connect(function()
        TweenService:Create(skyColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 50, 80)}):Play()
    end)
    
    skyColorBtn.MouseButton1Click:Connect(function()
        local mousePos = UserInputService:GetMouseLocation()
        currentESPType = "SkyboxColor"
        ColorPicker.Position = UDim2.new(0, mousePos.X - 110, 0, mousePos.Y - 120)
        ColorPicker.Visible = true
        KeybindPicker.Visible = false
        SoundPicker.Visible = false
        
        local h, s, v = CurrentSkyColor:ToHSV()
        pickerH = h
        pickerS = s
        pickerV = v
        updatePicker()
    end)
    
    yPos = yPos + 40
    
    -- Reset sky button
    local resetSkyBtn = Instance.new("TextButton")
    resetSkyBtn.Size = UDim2.new(0, 250, 0, 25)
    resetSkyBtn.Position = UDim2.new(0, 10, 0, yPos)
    resetSkyBtn.BackgroundColor3 = Color3.fromRGB(100, 60, 60)
    resetSkyBtn.Text = "❌ Сбросить цвет неба"
    resetSkyBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
    resetSkyBtn.Font = Enum.Font.GothamBold
    resetSkyBtn.TextSize = 11
    resetSkyBtn.BorderSizePixel = 0
    resetSkyBtn.Parent = ContentArea
    Instance.new("UICorner", resetSkyBtn).CornerRadius = UDim.new(0, 6)
    
    resetSkyBtn.MouseButton1Click:Connect(function()
        SkyboxColorEnabled = false
        local lighting = game:GetService("Lighting")
        
        -- Remove color correction
        local colorCorrection = lighting:FindFirstChild("NexusSkyColor")
        if colorCorrection then
            colorCorrection:Destroy()
        end
        
        -- Restore default sky if it was removed
        local sky = lighting:FindFirstChildOfClass("Sky")
        if sky and sky.SkyboxBk == "" then
            sky:Destroy()
        end
        
    end)
    
    yPos = yPos + 35
    
    ContentArea.CanvasSize = UDim2.new(0, 0, 0, yPos)
end

-- Create Player Tab
function CreatePlayerTab()
    local features = {
        {name = "Noclip", desc = "Проходить сквозь стены.", func = "Noclip"},
        {name = "Infinite Jump", desc = "Прыгать бесконечно в воздухе.", func = "InfiniteJump"},
        {name = "Fly", desc = "Полёт (WASD + Space/Shift).", func = "Fly"},
        {name = "Teleport to Player", desc = "Телепортация к ближайшему игроку.", func = "TeleportToPlayer"}
    }
    local yPos = 0
    for i, feature in ipairs(features) do
        CreateFeature(feature, i, yPos, "Misc")
        yPos = yPos + 55
    end
    
    -- Speed Slider
    local separator = Instance.new("Frame")
    separator.Size = UDim2.new(1, -20, 0, 1)
    separator.Position = UDim2.new(0, 10, 0, yPos)
    separator.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    separator.BorderSizePixel = 0
    separator.Parent = ContentArea
    
    local speedFrame = Instance.new("Frame")
    speedFrame.Size = UDim2.new(1, -10, 0, 55)
    speedFrame.Position = UDim2.new(0, 0, 0, yPos + 1)
    speedFrame.BackgroundTransparency = 1
    speedFrame.Parent = ContentArea
    
    local speedLabel = Instance.new("TextLabel")
    speedLabel.Size = UDim2.new(1, -20, 0, 20)
    speedLabel.Position = UDim2.new(0, 10, 0, 8)
    speedLabel.BackgroundTransparency = 1
    speedLabel.Text = "Walk Speed: " .. PlayerSpeed
    speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedLabel.Font = Enum.Font.GothamBold
    speedLabel.TextSize = 14
    speedLabel.TextXAlignment = Enum.TextXAlignment.Left
    speedLabel.Parent = speedFrame
    
    local sliderBg = Instance.new("Frame")
    sliderBg.Size = UDim2.new(1, -20, 0, 8)
    sliderBg.Position = UDim2.new(0, 10, 0, 36)
    sliderBg.BackgroundColor3 = Color3.fromRGB(50, 40, 70)
    sliderBg.BorderSizePixel = 0
    sliderBg.Parent = speedFrame
    local sliderBgCorner = Instance.new("UICorner")
    sliderBgCorner.CornerRadius = UDim.new(0, 4)
    sliderBgCorner.Parent = sliderBg
    local sliderFill = Instance.new("Frame")
    sliderFill.Name = "SliderFill"
    sliderFill.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderBg
    local sliderFillCorner = Instance.new("UICorner")
    sliderFillCorner.CornerRadius = UDim.new(0, 4)
    sliderFillCorner.Parent = sliderFill
    local sliderBtn = Instance.new("TextButton")
    sliderBtn.Size = UDim2.new(1, 0, 1, 0)
    sliderBtn.BackgroundTransparency = 1
    sliderBtn.Text = ""
    sliderBtn.Parent = sliderBg
    local minSpeed, maxSpeed = 16, 150
    local function updateSpeedSlider(speed)
        speed = math.clamp(math.floor(speed), minSpeed, maxSpeed)
        PlayerSpeed = speed
        local pct = (speed - minSpeed) / (maxSpeed - minSpeed)
        sliderFill.Size = UDim2.new(pct, 0, 1, 0)
        speedLabel.Text = "Walk Speed: " .. speed
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.WalkSpeed = speed
        end
    end
    updateSpeedSlider(PlayerSpeed)
    local dragging = false
    sliderBtn.MouseButton1Down:Connect(function() 
        dragging = true 
        local mousePos = UserInputService:GetMouseLocation()
        local pct = math.clamp((mousePos.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
        updateSpeedSlider(minSpeed + pct * (maxSpeed - minSpeed))
    end)
    
    local speedInputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then 
            dragging = false 
        end
    end)
    
    local speedInputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local pct = math.clamp((mousePos.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            updateSpeedSlider(minSpeed + pct * (maxSpeed - minSpeed))
        end
    end)
    
    yPos = yPos + 56
    
    -- Fly Speed Slider
    local separator2 = Instance.new("Frame")
    separator2.Size = UDim2.new(1, -20, 0, 1)
    separator2.Position = UDim2.new(0, 10, 0, yPos)
    separator2.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    separator2.BorderSizePixel = 0
    separator2.Parent = ContentArea
    
    local flySpeedFrame = Instance.new("Frame")
    flySpeedFrame.Size = UDim2.new(1, -10, 0, 55)
    flySpeedFrame.Position = UDim2.new(0, 0, 0, yPos + 1)
    flySpeedFrame.BackgroundTransparency = 1
    flySpeedFrame.Parent = ContentArea
    
    local flySpeedLabel = Instance.new("TextLabel")
    flySpeedLabel.Size = UDim2.new(1, -20, 0, 20)
    flySpeedLabel.Position = UDim2.new(0, 10, 0, 8)
    flySpeedLabel.BackgroundTransparency = 1
    flySpeedLabel.Text = "Fly Speed: " .. FlySpeed
    flySpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    flySpeedLabel.Font = Enum.Font.GothamBold
    flySpeedLabel.TextSize = 14
    flySpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
    flySpeedLabel.Parent = flySpeedFrame
    
    local flySliderBg = Instance.new("Frame")
    flySliderBg.Size = UDim2.new(1, -20, 0, 8)
    flySliderBg.Position = UDim2.new(0, 10, 0, 36)
    flySliderBg.BackgroundColor3 = Color3.fromRGB(50, 40, 70)
    flySliderBg.BorderSizePixel = 0
    flySliderBg.Parent = flySpeedFrame
    local flySliderBgCorner = Instance.new("UICorner")
    flySliderBgCorner.CornerRadius = UDim.new(0, 4)
    flySliderBgCorner.Parent = flySliderBg
    local flySliderFill = Instance.new("Frame")
    flySliderFill.Name = "SliderFill"
    flySliderFill.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
    flySliderFill.BorderSizePixel = 0
    flySliderFill.Parent = flySliderBg
    local flySliderFillCorner = Instance.new("UICorner")
    flySliderFillCorner.CornerRadius = UDim.new(0, 4)
    flySliderFillCorner.Parent = flySliderFill
    local flySliderBtn = Instance.new("TextButton")
    flySliderBtn.Size = UDim2.new(1, 0, 1, 0)
    flySliderBtn.BackgroundTransparency = 1
    flySliderBtn.Text = ""
    flySliderBtn.Parent = flySliderBg
    local minFlySpeed, maxFlySpeed = 10, 200
    local function updateFlySpeedSlider(speed)
        speed = math.clamp(math.floor(speed), minFlySpeed, maxFlySpeed)
        FlySpeed = speed
        local pct = (speed - minFlySpeed) / (maxFlySpeed - minFlySpeed)
        flySliderFill.Size = UDim2.new(pct, 0, 1, 0)
        flySpeedLabel.Text = "Fly Speed: " .. speed
    end
    updateFlySpeedSlider(FlySpeed)
    local flyDragging = false
    flySliderBtn.MouseButton1Down:Connect(function() 
        flyDragging = true 
        local mousePos = UserInputService:GetMouseLocation()
        local pct = math.clamp((mousePos.X - flySliderBg.AbsolutePosition.X) / flySliderBg.AbsoluteSize.X, 0, 1)
        updateFlySpeedSlider(minFlySpeed + pct * (maxFlySpeed - minFlySpeed))
    end)
    
    local flySpeedInputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then 
            flyDragging = false 
        end
    end)
    
    local flySpeedInputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if flyDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local pct = math.clamp((mousePos.X - flySliderBg.AbsolutePosition.X) / flySliderBg.AbsoluteSize.X, 0, 1)
            updateFlySpeedSlider(minFlySpeed + pct * (maxFlySpeed - minFlySpeed))
        end
    end)
    
    yPos = yPos + 56
    
    -- FOV Slider
    local separator3 = Instance.new("Frame")
    separator3.Size = UDim2.new(1, -20, 0, 1)
    separator3.Position = UDim2.new(0, 10, 0, yPos)
    separator3.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    separator3.BorderSizePixel = 0
    separator3.Parent = ContentArea
    
    local fovFrame = Instance.new("Frame")
    fovFrame.Size = UDim2.new(1, -10, 0, 55)
    fovFrame.Position = UDim2.new(0, 0, 0, yPos + 1)
    fovFrame.BackgroundTransparency = 1
    fovFrame.Parent = ContentArea
    
    local fovLabel = Instance.new("TextLabel")
    fovLabel.Size = UDim2.new(1, -20, 0, 20)
    fovLabel.Position = UDim2.new(0, 10, 0, 8)
    fovLabel.BackgroundTransparency = 1
    fovLabel.Text = "FOV: " .. CurrentFOV
    fovLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    fovLabel.Font = Enum.Font.GothamBold
    fovLabel.TextSize = 14
    fovLabel.TextXAlignment = Enum.TextXAlignment.Left
    fovLabel.Parent = fovFrame
    
    local fovSliderBg = Instance.new("Frame")
    fovSliderBg.Size = UDim2.new(1, -20, 0, 8)
    fovSliderBg.Position = UDim2.new(0, 10, 0, 36)
    fovSliderBg.BackgroundColor3 = Color3.fromRGB(50, 40, 70)
    fovSliderBg.BorderSizePixel = 0
    fovSliderBg.Parent = fovFrame
    local fovSliderBgCorner = Instance.new("UICorner")
    fovSliderBgCorner.CornerRadius = UDim.new(0, 4)
    fovSliderBgCorner.Parent = fovSliderBg
    local fovSliderFill = Instance.new("Frame")
    fovSliderFill.Name = "SliderFill"
    fovSliderFill.BackgroundColor3 = Color3.fromRGB(150, 100, 255)
    fovSliderFill.BorderSizePixel = 0
    fovSliderFill.Parent = fovSliderBg
    local fovSliderFillCorner = Instance.new("UICorner")
    fovSliderFillCorner.CornerRadius = UDim.new(0, 4)
    fovSliderFillCorner.Parent = fovSliderFill
    local fovSliderBtn = Instance.new("TextButton")
    fovSliderBtn.Size = UDim2.new(1, 0, 1, 0)
    fovSliderBtn.BackgroundTransparency = 1
    fovSliderBtn.Text = ""
    fovSliderBtn.Parent = fovSliderBg
    local minFOV, maxFOV = 70, 120
    local function updateFOVSlider(fov)
        fov = math.clamp(math.floor(fov), minFOV, maxFOV)
        CurrentFOV = fov
        local pct = (fov - minFOV) / (maxFOV - minFOV)
        fovSliderFill.Size = UDim2.new(pct, 0, 1, 0)
        fovLabel.Text = "FOV: " .. fov
        -- Применяем FOV немедленно
        pcall(function()
            workspace.CurrentCamera.FieldOfView = fov
        end)
    end
    updateFOVSlider(CurrentFOV)
    local fovDragging = false
    fovSliderBtn.MouseButton1Down:Connect(function() 
        fovDragging = true 
        local mousePos = UserInputService:GetMouseLocation()
        local pct = math.clamp((mousePos.X - fovSliderBg.AbsolutePosition.X) / fovSliderBg.AbsoluteSize.X, 0, 1)
        updateFOVSlider(minFOV + pct * (maxFOV - minFOV))
    end)
    
    local fovInputEndedConn = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then 
            fovDragging = false 
        end
    end)
    
    local fovInputChangedConn = UserInputService.InputChanged:Connect(function(input)
        if fovDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local pct = math.clamp((mousePos.X - fovSliderBg.AbsolutePosition.X) / fovSliderBg.AbsoluteSize.X, 0, 1)
            updateFOVSlider(minFOV + pct * (maxFOV - minFOV))
        end
    end)
    
    yPos = yPos + 56
    
    ContentArea.CanvasSize = UDim2.new(0, 0, 0, yPos)
end

-- Create Settings Tab
function CreateSettingsTab()
    local features = {
        {name = "Unload", desc = "Unload cheat.", func = "Unload"}
    }
    local yPos = 0
    for i, feature in ipairs(features) do
        CreateFeature(feature, i, yPos, "Settings")
        yPos = yPos + 55
    end
    
    -- Theme customization section
    local sep = Instance.new("Frame")
    sep.Size = UDim2.new(1, -20, 0, 1)
    sep.Position = UDim2.new(0, 10, 0, yPos + 5)
    sep.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
    sep.BorderSizePixel = 0
    sep.Parent = ContentArea
    
    local themeLabel = Instance.new("TextLabel")
    themeLabel.Size = UDim2.new(1, -20, 0, 25)
    themeLabel.Position = UDim2.new(0, 10, 0, yPos + 12)
    themeLabel.BackgroundTransparency = 1
    themeLabel.Text = "Theme Customization"
    themeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    themeLabel.Font = Enum.Font.GothamBold
    themeLabel.TextSize = 14
    themeLabel.TextXAlignment = Enum.TextXAlignment.Left
    themeLabel.Parent = ContentArea
    
    yPos = yPos + 42
    
    -- Background Color Button
    local bgColorBtn = Instance.new("TextButton")
    bgColorBtn.Size = UDim2.new(0, 250, 0, 38)
    bgColorBtn.Position = UDim2.new(0, 10, 0, yPos)
    bgColorBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
    bgColorBtn.Text = "🎨 Цвет фона меню"
    bgColorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    bgColorBtn.Font = Enum.Font.GothamBold
    bgColorBtn.TextSize = 14
    bgColorBtn.BorderSizePixel = 0
    bgColorBtn.Parent = ContentArea
    Instance.new("UICorner", bgColorBtn).CornerRadius = UDim.new(0, 10)
    
    -- Hover effect
    bgColorBtn.MouseEnter:Connect(function()
        TweenService:Create(bgColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(100, 80, 140)}):Play()
    end)
    bgColorBtn.MouseLeave:Connect(function()
        TweenService:Create(bgColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 50, 80)}):Play()
    end)
    
    bgColorBtn.MouseButton1Click:Connect(function()
        local mousePos = UserInputService:GetMouseLocation()
        currentESPType = "MenuBackground"
        ColorPicker.Position = UDim2.new(0, mousePos.X - 110, 0, mousePos.Y - 120)
        ColorPicker.Visible = true
        KeybindPicker.Visible = false
        SoundPicker.Visible = false
        
        local h, s, v = MainFrame.BackgroundColor3:ToHSV()
        pickerH = h
        pickerS = s
        pickerV = v
        updatePicker()
    end)
    
    yPos = yPos + 45
    
    -- Button Color Button
    local btnColorBtn = Instance.new("TextButton")
    btnColorBtn.Size = UDim2.new(0, 250, 0, 38)
    btnColorBtn.Position = UDim2.new(0, 10, 0, yPos)
    btnColorBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
    btnColorBtn.Text = "🎨 Цвет кнопок"
    btnColorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btnColorBtn.Font = Enum.Font.GothamBold
    btnColorBtn.TextSize = 14
    btnColorBtn.BorderSizePixel = 0
    btnColorBtn.Parent = ContentArea
    Instance.new("UICorner", btnColorBtn).CornerRadius = UDim.new(0, 10)
    
    -- Hover effect
    btnColorBtn.MouseEnter:Connect(function()
        TweenService:Create(btnColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(100, 80, 140)}):Play()
    end)
    btnColorBtn.MouseLeave:Connect(function()
        TweenService:Create(btnColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 50, 80)}):Play()
    end)
    
    btnColorBtn.MouseButton1Click:Connect(function()
        local mousePos = UserInputService:GetMouseLocation()
        currentESPType = "MenuButtons"
        ColorPicker.Position = UDim2.new(0, mousePos.X - 110, 0, mousePos.Y - 120)
        ColorPicker.Visible = true
        KeybindPicker.Visible = false
        SoundPicker.Visible = false
        
        local h, s, v = CloseBtn.BackgroundColor3:ToHSV()
        pickerH = h
        pickerS = s
        pickerV = v
        updatePicker()
    end)
    
    yPos = yPos + 40
    
    -- Text Color Button
    local textColorBtn = Instance.new("TextButton")
    textColorBtn.Size = UDim2.new(0, 250, 0, 38)
    textColorBtn.Position = UDim2.new(0, 10, 0, yPos)
    textColorBtn.BackgroundColor3 = Color3.fromRGB(60, 50, 80)
    textColorBtn.Text = "🎨 Цвет текста"
    textColorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    textColorBtn.Font = Enum.Font.GothamBold
    textColorBtn.TextSize = 14
    textColorBtn.BorderSizePixel = 0
    textColorBtn.Parent = ContentArea
    Instance.new("UICorner", textColorBtn).CornerRadius = UDim.new(0, 10)
    
    -- Hover effect
    textColorBtn.MouseEnter:Connect(function()
        TweenService:Create(textColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(100, 80, 140)}):Play()
    end)
    textColorBtn.MouseLeave:Connect(function()
        TweenService:Create(textColorBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60, 50, 80)}):Play()
    end)
    
    textColorBtn.MouseButton1Click:Connect(function()
        local mousePos = UserInputService:GetMouseLocation()
        currentESPType = "MenuText"
        ColorPicker.Position = UDim2.new(0, mousePos.X - 110, 0, mousePos.Y - 120)
        ColorPicker.Visible = true
        KeybindPicker.Visible = false
        SoundPicker.Visible = false
        
        local h, s, v = Title.TextColor3:ToHSV()
        pickerH = h
        pickerS = s
        pickerV = v
        updatePicker()
    end)
    
    yPos = yPos + 45
    
    ContentArea.CanvasSize = UDim2.new(0, 0, 0, yPos)
end

-- Create Feature Item
function CreateFeature(feature, index, yPos, category)
    local featureFrame = Instance.new("Frame")
    featureFrame.Size = UDim2.new(1, -10, 0, 55)
    featureFrame.Position = UDim2.new(0, 0, 0, yPos)
    featureFrame.BackgroundTransparency = 1
    featureFrame.Parent = ContentArea
    
    if index > 1 then
        local separator = Instance.new("Frame")
        separator.Size = UDim2.new(1, -20, 0, 1)
        separator.Position = UDim2.new(0, 10, 0, 0)
        separator.BackgroundColor3 = Color3.fromRGB(50, 45, 65)
        separator.BorderSizePixel = 0
        separator.Parent = featureFrame
    end
    
    -- State map - определяем в начале
    local stateMap = {
        Aimbot = function() return AimbotEnabled end,
        AutoShoot = function() return AutoShootEnabled end,
        WallShot = function() return WallShotEnabled end,
        TeleKill = function() return TeleKillEnabled end,
        VisibleCheck = function() return VisibleCheckEnabled end,
        HitboxExpander = function() return HitboxExpanderEnabled end,
        TeleportToPlayer = function() return TeleportToPlayerEnabled end,
        PlayerESP = function() return ESPEnabled end,
        NameESP = function() return NameESPEnabled end,
        DistanceESP = function() return DistanceESPEnabled end,
        HealthESP = function() return HealthESPEnabled end,
        BoxESP = function() return BoxESPEnabled end,
        Tracers = function() return TracersEnabled end,
        SkeletonESP = function() return SkeletonESPEnabled end,
        Chams = function() return ChamsEnabled end,
        Noclip = function() return NoclipEnabled end,
        InfiniteJump = function() return InfiniteJumpEnabled end,
        Fly = function() return FlyEnabled end,
        TeamCheck = function() return TeamCheckEnabled end,
        Fullbright = function() return FullbrightEnabled end,
        NoFog = function() return NoFogEnabled end,
        NoShadows = function() return NoShadowsEnabled end,
        RainbowESP = function() return RainbowESPEnabled end,
        Crosshair = function() return CrosshairEnabled end,
        FPSUnlocker = function() return FPSUnlockerEnabled end,
        StatsOverlay = function() return StatsOverlayEnabled end,
        PotatoGraphics = function() return PotatoGraphicsEnabled end,
    }
    
    -- Toggle Switch (modern slider)
    local toggleBg = Instance.new("TextButton")
    toggleBg.Name = "ToggleSwitch"
    toggleBg.Size = UDim2.new(0, 46, 0, 24)
    toggleBg.Position = UDim2.new(0, 12, 0, 16)
    toggleBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    toggleBg.BorderSizePixel = 0
    toggleBg.Text = ""
    toggleBg.ZIndex = 3
    toggleBg.Parent = featureFrame
    
    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(1, 0)
    toggleCorner.Parent = toggleBg
    
    -- Glow effect for toggle
    local toggleGlow = Instance.new("ImageLabel")
    toggleGlow.Size = UDim2.new(1, 20, 1, 20)
    toggleGlow.Position = UDim2.new(0, -10, 0, -10)
    toggleGlow.BackgroundTransparency = 1
    toggleGlow.Image = "rbxassetid://5028857084"
    toggleGlow.ImageColor3 = Color3.fromRGB(100, 150, 255)
    toggleGlow.ImageTransparency = 1
    toggleGlow.ScaleType = Enum.ScaleType.Slice
    toggleGlow.SliceCenter = Rect.new(24, 24, 276, 276)
    toggleGlow.ZIndex = 2
    toggleGlow.Parent = toggleBg
    
    -- Toggle slider (the moving circle)
    local toggleSlider = Instance.new("Frame")
    toggleSlider.Name = "Slider"
    toggleSlider.Size = UDim2.new(0, 18, 0, 18)
    toggleSlider.Position = UDim2.new(0, 3, 0.5, -9)
    toggleSlider.BackgroundColor3 = Color3.fromRGB(200, 200, 210)
    toggleSlider.BorderSizePixel = 0
    toggleSlider.ZIndex = 4
    toggleSlider.Parent = toggleBg
    
    local sliderCorner = Instance.new("UICorner")
    sliderCorner.CornerRadius = UDim.new(1, 0)
    sliderCorner.Parent = toggleSlider
    
    -- Slider glow effect
    local sliderGlow = Instance.new("ImageLabel")
    sliderGlow.Size = UDim2.new(1, 12, 1, 12)
    sliderGlow.Position = UDim2.new(0, -6, 0, -6)
    sliderGlow.BackgroundTransparency = 1
    sliderGlow.Image = "rbxassetid://5028857084"
    sliderGlow.ImageColor3 = Color3.fromRGB(255, 255, 255)
    sliderGlow.ImageTransparency = 0.7
    sliderGlow.ScaleType = Enum.ScaleType.Slice
    sliderGlow.SliceCenter = Rect.new(24, 24, 276, 276)
    sliderGlow.ZIndex = 3
    sliderGlow.Parent = toggleSlider
    
    -- Function to refresh toggle visual state
    local function refreshToggle()
        if stateMap[feature.func] then
            local state = stateMap[feature.func]()
            
            -- Animate toggle switch
            local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            
            if state then
                -- ON state
                TweenService:Create(toggleSlider, tweenInfo, {
                    Position = UDim2.new(1, -21, 0.5, -9),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                }):Play()
                TweenService:Create(toggleBg, tweenInfo, {
                    BackgroundColor3 = Color3.fromRGB(100, 200, 100)
                }):Play()
                toggleGlow.ImageColor3 = Color3.fromRGB(100, 255, 150)
                toggleGlow.ImageTransparency = 0.5
            else
                -- OFF state
                TweenService:Create(toggleSlider, tweenInfo, {
                    Position = UDim2.new(0, 3, 0.5, -9),
                    BackgroundColor3 = Color3.fromRGB(200, 200, 210)
                }):Play()
                TweenService:Create(toggleBg, tweenInfo, {
                    BackgroundColor3 = Color3.fromRGB(40, 40, 50)
                }):Play()
                toggleGlow.ImageColor3 = Color3.fromRGB(100, 150, 255)
                toggleGlow.ImageTransparency = 1
            end
        end
    end
    
    -- Set initial state
    refreshToggle()
    
    -- Hover effect for toggle
    toggleBg.MouseEnter:Connect(function()
        local isChecked = stateMap[feature.func] and stateMap[feature.func]()
        TweenService:Create(toggleGlow, TweenInfo.new(0.2), {
            ImageTransparency = 0.4
        }):Play()
        TweenService:Create(sliderGlow, TweenInfo.new(0.2), {
            ImageTransparency = 0.3
        }):Play()
        if not isChecked then
            TweenService:Create(toggleBg, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(50, 50, 60)
            }):Play()
        end
    end)
    toggleBg.MouseLeave:Connect(function()
        local isChecked = stateMap[feature.func] and stateMap[feature.func]()
        TweenService:Create(toggleGlow, TweenInfo.new(0.2), {
            ImageTransparency = isChecked and 0.5 or 1
        }):Play()
        TweenService:Create(sliderGlow, TweenInfo.new(0.2), {
            ImageTransparency = 0.7
        }):Play()
        if not isChecked then
            TweenService:Create(toggleBg, TweenInfo.new(0.2), {
                BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            }):Play()
        end
    end)
    
    local featureName = Instance.new("TextLabel")
    featureName.Name = "FeatureName"
    featureName.Size = UDim2.new(1, -75, 0, 22)
    featureName.Position = UDim2.new(0, 66, 0, 10)
    featureName.BackgroundTransparency = 1
    featureName.Text = feature.name
    featureName.TextColor3 = Color3.fromRGB(255, 255, 255)
    featureName.Font = Enum.Font.GothamBold
    featureName.TextSize = 15
    featureName.TextXAlignment = Enum.TextXAlignment.Left
    featureName.Parent = featureFrame
    
    local featureDesc = Instance.new("TextLabel")
    featureDesc.Size = UDim2.new(1, -75, 0, 18)
    featureDesc.Position = UDim2.new(0, 66, 0, 32)
    featureDesc.BackgroundTransparency = 1
    featureDesc.Text = feature.desc
    featureDesc.TextColor3 = Color3.fromRGB(160, 150, 180)
    featureDesc.Font = Enum.Font.Gotham
    featureDesc.TextSize = 12
    featureDesc.TextXAlignment = Enum.TextXAlignment.Left
    featureDesc.Parent = featureFrame
    
    local clickDetector = Instance.new("TextButton")
    clickDetector.Size = UDim2.new(1, -60, 1, 0)
    clickDetector.Position = UDim2.new(0, 60, 0, 0)
    clickDetector.BackgroundTransparency = 1
    clickDetector.Text = ""
    clickDetector.ZIndex = 1
    clickDetector.Parent = featureFrame
    
    clickDetector.MouseButton2Click:Connect(function()
        local mousePos = UserInputService:GetMouseLocation()
        if category == "ESP" then
            currentESPType = feature.func
            if currentESPType and currentESPType ~= "HealthESP" and currentESPType ~= "RainbowESP" then
                ColorPicker.Position = UDim2.new(0, mousePos.X - 110, 0, mousePos.Y - 120)
                ColorPicker.Visible = true
                KeybindPicker.Visible = false
                SoundPicker.Visible = false
                local currentColor = ESPColors[currentESPType]
                if currentColor then
                    local h, s, v = currentColor:ToHSV()
                    pickerH = h
                    pickerS = s
                    pickerV = v
                    updatePicker()
                end
            else
                CurrentBindFeature = feature.func
                KeybindPicker.Position = UDim2.new(0, mousePos.X - 100, 0, mousePos.Y - 50)
                KeybindPicker.Visible = true
                ColorPicker.Visible = false
                SoundPicker.Visible = false
                KBPickerBtn.Text = Keybinds[feature.func] and "Клавиша: " .. Keybinds[feature.func].Name or "Нажмите клавишу..."
                KBPickerBtn.BackgroundColor3 = Color3.fromRGB(70, 50, 100)
            end
        elseif category == "Combat" then
            CurrentBindFeature = feature.func
            KeybindPicker.Position = UDim2.new(0, mousePos.X - 100, 0, mousePos.Y - 50)
            KeybindPicker.Visible = true
            ColorPicker.Visible = false
            SoundPicker.Visible = false
            KBPickerBtn.Text = Keybinds[feature.func] and "Клавиша: " .. Keybinds[feature.func].Name or "Нажмите клавишу..."
            KBPickerBtn.BackgroundColor3 = Color3.fromRGB(70, 50, 100)
        elseif category == "Visuals" then
            CurrentBindFeature = feature.func
            KeybindPicker.Position = UDim2.new(0, mousePos.X - 100, 0, mousePos.Y - 50)
            KeybindPicker.Visible = true
            ColorPicker.Visible = false
            SoundPicker.Visible = false
            KBPickerBtn.Text = Keybinds[feature.func] and "Клавиша: " .. Keybinds[feature.func].Name or "Нажмите клавишу..."
            KBPickerBtn.BackgroundColor3 = Color3.fromRGB(70, 50, 100)
        elseif category == "Misc" then
            -- No right-click menu for Misc
        end
    end)
    
    local toggleMap = {
        Aimbot = function() ToggleAimbot() end,
        AutoShoot = function() ToggleAutoShoot() end,
        WallShot = function() ToggleWallShot() end,
        TeleKill = function() ToggleTeleKill() end,
        VisibleCheck = function() ToggleVisibleCheck() end,
        HitboxExpander = function() ToggleHitboxExpander() end,
        TeleportToPlayer = function() ToggleTeleportToPlayer() end,
        PlayerESP = function() TogglePlayerESP() end,
        NameESP = function() ToggleNameESP() end,
        DistanceESP = function() ToggleDistanceESP() end,
        HealthESP = function() ToggleHealthESP() end,
        BoxESP = function() ToggleBoxESP() end,
        Tracers = function() ToggleTracers() end,
        SkeletonESP = function() ToggleSkeletonESP() end,
        Chams = function() ToggleChams() end,
        Noclip = function() ToggleNoclip() end,
        InfiniteJump = function() ToggleInfiniteJump() end,
        Fly = function() ToggleFly() end,
        Unload = function() UnloadCheat() end,
        TeamCheck = function() ToggleTeamCheck() end,
        Fullbright = function() ToggleFullbright() end,
        NoFog = function() ToggleNoFog() end,
        NoShadows = function() ToggleNoShadows() end,
        RainbowESP = function() ToggleRainbowESP() end,
        Crosshair = function() ToggleCrosshair() end,
        FPSUnlocker = function() ToggleFPSUnlocker() end,
        StatsOverlay = function() ToggleStatsOverlay() end,
        PotatoGraphics = function() TogglePotatoGraphics() end,
    }
    
    local function onToggleClick()
        if feature.func == "Unload" then
            UnloadCheat()
            return
        end
        
        local fn = toggleMap[feature.func]
        if fn then
            -- Получаем текущее состояние
            local currentState = stateMap[feature.func] and stateMap[feature.func]() or false
            local newState = not currentState
            
            -- Мгновенно обновляем визуал на основе ПРЕДПОЛАГАЕМОГО нового состояния
            local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            
            if newState then
                -- ON state
                TweenService:Create(toggleSlider, tweenInfo, {
                    Position = UDim2.new(1, -21, 0.5, -9),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                }):Play()
                TweenService:Create(toggleBg, tweenInfo, {
                    BackgroundColor3 = Color3.fromRGB(100, 200, 100)
                }):Play()
                toggleGlow.ImageColor3 = Color3.fromRGB(100, 255, 150)
                toggleGlow.ImageTransparency = 0.5
            else
                -- OFF state
                TweenService:Create(toggleSlider, tweenInfo, {
                    Position = UDim2.new(0, 3, 0.5, -9),
                    BackgroundColor3 = Color3.fromRGB(200, 200, 210)
                }):Play()
                TweenService:Create(toggleBg, tweenInfo, {
                    BackgroundColor3 = Color3.fromRGB(40, 40, 50)
                }):Play()
                toggleGlow.ImageColor3 = Color3.fromRGB(100, 150, 255)
                toggleGlow.ImageTransparency = 1
            end
            
            -- Выполняем toggle функцию асинхронно
            task.spawn(function()
                pcall(fn)
            end)
        end
    end
    toggleBg.MouseButton1Click:Connect(onToggleClick)
end

-- Tab Switching
for tabName, btn in pairs(tabButtons) do
    local name = tabName
    local function onTabClick() LoadTab(name) end
    btn.MouseButton1Click:Connect(onTabClick)
end

local function onCloseBtn()
    if isAnimating then return end
    isAnimating = true
    
    ColorPicker.Visible = false
    KeybindPicker.Visible = false
    SoundPicker.Visible = false
    
    local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    local tween2 = TweenService:Create(MainFrame, tweenInfo, {
        Size = UDim2.new(0, 600, 0, 0),
        Position = UDim2.new(0.5, -300, 0.5, 0),
        BackgroundTransparency = 1
    })
    TweenService:Create(Backdrop, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
    TweenService:Create(BlurEffect, TweenInfo.new(0.5), {Size = 0}):Play()
    
    -- Show Island indicator with animation
    TweenService:Create(IslandFrame, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, -100, 0, 15),
        BackgroundTransparency = 0.15
    }):Play()
    TweenService:Create(IslandTitle, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
    TweenService:Create(IslandFPS, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
    TweenService:Create(IslandPing, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
    if IslandGlow then
        TweenService:Create(IslandGlow, TweenInfo.new(0.6), {ImageTransparency = 0.7}):Play()
    end
    
    tween2:Play()
    tween2.Completed:Wait()
    MainFrame.Visible = false
    
    -- Hide snow immediately, fade out backdrop and blur
    stopSnow()
    SnowContainer.Visible = false
    TweenService:Create(Backdrop, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
    TweenService:Create(BlurEffect, TweenInfo.new(0.3), {Size = 0}):Play()
    task.wait(0.3)
    
    Backdrop.Visible = false
    
    isAnimating = false
end

-- Draggable menu
local menuDragging = false
local menuDragStart, menuStartPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        menuDragging = true
        menuDragStart = input.Position
        menuStartPos = MainFrame.Position
        MainFrame_Positioned = true
    end
end)

TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        menuDragging = false
        SavedMenuX = MainFrame.Position.X.Offset
        SavedMenuY = MainFrame.Position.Y.Offset
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if menuDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - menuDragStart
        MainFrame.Position = UDim2.new(
            menuStartPos.X.Scale, menuStartPos.X.Offset + delta.X,
            menuStartPos.Y.Scale, menuStartPos.Y.Offset + delta.Y
        )
    end
end)

CloseBtn.MouseButton1Click:Connect(onCloseBtn)

-- Toggle menu
local isAnimating = false
local function toggleMenu()
    if not ScreenGui or not ScreenGui.Parent then
        return
    end
    
    if isAnimating then return end
    isAnimating = true
    
    if not MainFrame.Visible then
        -- Open menu with scale and fade animation
        MainFrame.Visible = true
        MainFrame.BackgroundTransparency = 1
        MainFrame.Size = UDim2.new(0, 100, 0, 100)
        
        -- Show backdrop, blur and snow
        Backdrop.Visible = true
        Backdrop.BackgroundTransparency = 1
        TweenService:Create(Backdrop, TweenInfo.new(0.5), {BackgroundTransparency = 0.3}):Play()
        TweenService:Create(BlurEffect, TweenInfo.new(0.5), {Size = 15}):Play()
        
        SnowContainer.Visible = true
        startSnow()
        
        -- Hide island indicator
        if IslandFrame then
            TweenService:Create(IslandFrame, TweenInfo.new(0.3), {
                Position = UDim2.new(0.5, -100, 0, -100)
            }):Play()
            task.delay(0.3, function()
                if IslandFrame then
                    IslandFrame.Visible = false
                end
            end)
        end
        
        -- Restore saved position or use default center
        local targetPos
        if MainFrame_Positioned then
            local sw = workspace.CurrentCamera.ViewportSize.X
            local sh = workspace.CurrentCamera.ViewportSize.Y
            local cx = math.clamp(SavedMenuX, 0, sw - 650)
            local cy = math.clamp(SavedMenuY, 0, sh - 480)
            targetPos = UDim2.new(0, cx, 0, cy)
            MainFrame.Position = UDim2.new(0, cx + 275, 0, cy + 190)
        else
            targetPos = UDim2.new(0.5, -325, 0.5, -240)
            MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        end
        
        -- Scale up animation with bounce
        local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        
        local tween1 = TweenService:Create(MainFrame, tweenInfo, {
            Size = UDim2.new(0, 650, 0, 480),
            Position = targetPos,
            BackgroundTransparency = 0.15
        })
        
        tween1:Play()
        
        -- Fade in title bar elements
        spawn(function()
            task.wait(0.2)
            if Title then
                Title.TextTransparency = 1
                TweenService:Create(Title, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
            end
            if VersionLabel then
                VersionLabel.TextTransparency = 1
                TweenService:Create(VersionLabel, TweenInfo.new(0.3), {TextTransparency = 0}):Play()
            end
            if CloseBtn then
                CloseBtn.BackgroundTransparency = 1
                CloseBtn.TextTransparency = 1
                TweenService:Create(CloseBtn, TweenInfo.new(0.3), {BackgroundTransparency = 0, TextTransparency = 0}):Play()
            end
        end)
        
        -- Animate tabs appearing
        spawn(function()
            task.wait(0.3)
            for i, tabName in ipairs({"Combat", "ESP", "Player", "Settings", "Visuals"}) do
                local tab = tabButtons[tabName]
                if tab then
                    tab.BackgroundTransparency = 1
                    tab.TextTransparency = 1
                    task.wait(0.05)
                    TweenService:Create(tab, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
                        BackgroundTransparency = 0,
                        TextTransparency = 0
                    }):Play()
                end
            end
        end)
        
        tween1.Completed:Wait()
        
        -- Load current tab content after menu is fully opened
        LoadTab(CurrentTab)
        
        isAnimating = false
    else
        -- Close menu with scale and fade animation
        
        -- Save current position BEFORE any animations (while menu is full size)
        SavedMenuX = MainFrame.AbsolutePosition.X
        SavedMenuY = MainFrame.AbsolutePosition.Y
        MainFrame_Positioned = true
        
        -- Calculate center position for shrinking animation
        local centerX = SavedMenuX + 325
        local centerY = SavedMenuY + 240
        
        -- Fade out tabs first
        for _, tab in pairs(tabButtons) do
            TweenService:Create(tab, TweenInfo.new(0.2), {
                BackgroundTransparency = 1,
                TextTransparency = 1
            }):Play()
        end
        
        -- Fade out title elements
        if Title then
            TweenService:Create(Title, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
        end
        if VersionLabel then
            TweenService:Create(VersionLabel, TweenInfo.new(0.2), {TextTransparency = 1}):Play()
        end
        if CloseBtn then
            TweenService:Create(CloseBtn, TweenInfo.new(0.2), {BackgroundTransparency = 1, TextTransparency = 1}):Play()
        end
        
        task.wait(0.15)
        
        -- Scale down animation to center of current position
        local tweenInfo = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        
        local tween2 = TweenService:Create(MainFrame, tweenInfo, {
            Size = UDim2.new(0, 100, 0, 100),
            Position = UDim2.new(0, centerX - 50, 0, centerY - 50),
            BackgroundTransparency = 1
        })
        
        tween2:Play()
        tween2.Completed:Wait()
        MainFrame.Visible = false
        
        -- Hide snow immediately, fade out backdrop and blur
        stopSnow()
        SnowContainer.Visible = false
        TweenService:Create(Backdrop, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
        TweenService:Create(BlurEffect, TweenInfo.new(0.3), {Size = 0}):Play()
        task.wait(0.3)
        
        Backdrop.Visible = false
        
        -- Show island indicator again
        if IslandFrame then
            IslandFrame.Visible = true
            IslandFrame.Position = UDim2.new(0.5, -100, 0, -100)
            TweenService:Create(IslandFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0.5, -100, 0, 15)
            }):Play()
        end
        
        isAnimating = false
    end
end

-- Keybind Handler
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
        return
    end
    
    if WaitingForKeybind and input.UserInputType == Enum.UserInputType.Keyboard then
        if CurrentBindFeature then
            Keybinds[CurrentBindFeature] = input.KeyCode
            
            if ColorPicker.Visible then
                -- No keybind button in HSV picker
            elseif KeybindPicker.Visible then
                KBPickerBtn.Text = "Клавиша: " .. input.KeyCode.Name
                KBPickerBtn.BackgroundColor3 = Color3.fromRGB(70, 50, 100)
            end
            
            WaitingForKeybind = false
        end
        return
    end
    
    if gameProcessed then return end
    
    for feature, keyCode in pairs(Keybinds) do
        if input.KeyCode == keyCode then
            if feature == "Aimbot" then
                ToggleAimbot()
                UpdateCheckboxes()
            elseif feature == "AutoShoot" then
                ToggleAutoShoot()
                UpdateCheckboxes()
            elseif feature == "TeleKill" then
                ToggleTeleKill()
                UpdateCheckboxes()
            elseif feature == "VisibleCheck" then
                ToggleVisibleCheck()
                UpdateCheckboxes()
            elseif feature == "PlayerESP" then
                TogglePlayerESP()
                UpdateCheckboxes()
            elseif feature == "NameESP" then
                ToggleNameESP()
                UpdateCheckboxes()
            elseif feature == "DistanceESP" then
                ToggleDistanceESP()
                UpdateCheckboxes()
            elseif feature == "HealthESP" then
                ToggleHealthESP()
                UpdateCheckboxes()
            elseif feature == "BoxESP" then
                ToggleBoxESP()
                UpdateCheckboxes()
            elseif feature == "Tracers" then
                ToggleTracers()
                UpdateCheckboxes()
            elseif feature == "SkeletonESP" then
                ToggleSkeletonESP()
                UpdateCheckboxes()
            elseif feature == "Chams" then
                ToggleChams()
                UpdateCheckboxes()
            end
        end
    end
    
end)

-- Misc Functions
function ToggleNoclip()
    NoclipEnabled = not NoclipEnabled
    if NoclipEnabled then
        NoclipConnection = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if not char then return end
            local skipParts = {
                ["Left Leg"] = true, ["Right Leg"] = true,
                ["LeftLowerLeg"] = true, ["RightLowerLeg"] = true,
                ["LeftFoot"] = true, ["RightFoot"] = true,
            }
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") and not skipParts[part.Name] then
                    part.CanCollide = false
                end
            end
        end)
    else
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
        local char = LocalPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end
    end
end

function ToggleInfiniteJump()
    InfiniteJumpEnabled = not InfiniteJumpEnabled
    if InfiniteJumpEnabled then
        InfiniteJumpConnection = UserInputService.JumpRequest:Connect(function()
            local char = LocalPlayer.Character
            if not char then return end
            
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if not humanoid then return end
            
            -- Проверяем что персонаж не в воде и не сидит
            if humanoid:GetState() ~= Enum.HumanoidStateType.Swimming and 
               humanoid:GetState() ~= Enum.HumanoidStateType.Seated then
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        if InfiniteJumpConnection then
            InfiniteJumpConnection:Disconnect()
            InfiniteJumpConnection = nil
        end
    end
end

function ToggleFly()
    FlyEnabled = not FlyEnabled
    local char = LocalPlayer.Character
    if not char then FlyEnabled = false return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then FlyEnabled = false return end
    
    if FlyEnabled then
        humanoid.PlatformStand = true
        if FlyBodyVelocity then FlyBodyVelocity:Destroy() end
        if FlyBodyGyro then FlyBodyGyro:Destroy() end
        
        FlyBodyVelocity = Instance.new("BodyVelocity")
        FlyBodyVelocity.Velocity = Vector3.zero
        FlyBodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        FlyBodyVelocity.Parent = hrp
        
        FlyBodyGyro = Instance.new("BodyGyro")
        FlyBodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        FlyBodyGyro.P = 1e4
        FlyBodyGyro.CFrame = hrp.CFrame
        FlyBodyGyro.Parent = hrp
        
        FlyConnection = RunService.RenderStepped:Connect(function()
            -- Проверяем что персонаж еще существует
            local currentChar = LocalPlayer.Character
            if not currentChar then return end
            
            local currentHrp = currentChar:FindFirstChild("HumanoidRootPart")
            local currentHumanoid = currentChar:FindFirstChildOfClass("Humanoid")
            if not currentHrp or not currentHumanoid then return end
            
            if not FlyBodyVelocity or not FlyBodyVelocity.Parent then
                FlyBodyVelocity = Instance.new("BodyVelocity")
                FlyBodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                FlyBodyVelocity.Parent = currentHrp
            end
            if not FlyBodyGyro or not FlyBodyGyro.Parent then
                FlyBodyGyro = Instance.new("BodyGyro")
                FlyBodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
                FlyBodyGyro.P = 1e4
                FlyBodyGyro.Parent = currentHrp
            end
            if not currentHumanoid.PlatformStand then
                currentHumanoid.PlatformStand = true
            end
            
            local cam = workspace.CurrentCamera
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
            
            FlyBodyVelocity.Velocity = dir.Magnitude > 0 and dir.Unit * FlySpeed or Vector3.zero
            FlyBodyGyro.CFrame = cam.CFrame
        end)
    else
        if FlyConnection then FlyConnection:Disconnect() FlyConnection = nil end
        if FlyBodyVelocity then FlyBodyVelocity:Destroy() FlyBodyVelocity = nil end
        if FlyBodyGyro then FlyBodyGyro:Destroy() FlyBodyGyro = nil end
        local currentChar = LocalPlayer.Character
        if currentChar then
            local currentHumanoid = currentChar:FindFirstChildOfClass("Humanoid")
            if currentHumanoid then
                currentHumanoid.PlatformStand = false
            end
        end
    end
end

-- Combat Functions
function IsPlayerVisible(player)
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("Head") then
        return false
    end
    if not player.Character then return false end
    
    local camera = workspace.CurrentCamera
    local origin = camera.CFrame.Position
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, camera}
    
    local checkParts = {"Head", "UpperTorso", "Torso", "HumanoidRootPart"}
    for _, partName in pairs(checkParts) do
        local part = player.Character:FindFirstChild(partName)
        if part then
            local direction = (part.Position - origin)
            local result = workspace:Raycast(origin, direction, raycastParams)
            
            -- Проверяем что луч попал именно в персонажа цели, а не в препятствие
            if result then
                if result.Instance:IsDescendantOf(player.Character) then
                    return true
                end
            else
                -- Если raycast ничего не нашел, значит путь свободен
                return true
            end
        end
    end
    return false
end

function GetNearestVisiblePlayer()
    local nearestPlayer = nil
    local shortestDistance = math.huge
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        return nil
    end
    local myPos = LocalPlayer.Character.HumanoidRootPart.Position
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and IsValidTarget(player) and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            if IsPlayerVisible(player) then
                local distance = (player.Character.HumanoidRootPart.Position - myPos).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    nearestPlayer = player
                end
            end
        end
    end
    return nearestPlayer
end

function IsValidTarget(player)
    if TeamCheckEnabled then
        local myTeam = LocalPlayer.Team
        if myTeam and player.Team == myTeam then
            return false
        end
    end
    return true
end

function ToggleTeamCheck()
    TeamCheckEnabled = not TeamCheckEnabled
end

function GetNearestPlayer()
    local nearestPlayer = nil
    local shortestDistance = math.huge
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        return nil
    end
    local myPos = LocalPlayer.Character.HumanoidRootPart.Position
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and IsValidTarget(player) and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = player.Character:FindFirstChild("Humanoid")
            
            -- More flexible check - only require HumanoidRootPart OR Head
            if (hrp or player.Character:FindFirstChild("Head")) and (not humanoid or humanoid.Health > 0) then
                local targetPos = hrp and hrp.Position or player.Character.Head.Position
                local distance = (targetPos - myPos).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    nearestPlayer = player
                end
            end
        end
    end
    return nearestPlayer
end

function ToggleAimbot()
    AimbotEnabled = not AimbotEnabled
    if AimbotEnabled then
        AimbotConnection = RunService.RenderStepped:Connect(function()
            local target
            if VisibleCheckEnabled then
                target = GetNearestVisiblePlayer()
            else
                target = GetNearestPlayer()
            end
            if target and target.Character and target.Character:FindFirstChild("Head") then
                local camera = workspace.CurrentCamera
                local char = LocalPlayer.Character
                
                -- Поворачиваем камеру
                camera.CFrame = CFrame.new(camera.CFrame.Position, target.Character.Head.Position)
                
                -- Поворачиваем тело персонажа
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local hrp = char.HumanoidRootPart
                    local targetPos = target.Character.Head.Position
                    local lookVector = (targetPos - hrp.Position).Unit
                    
                    -- Создаем новый CFrame с поворотом только по Y оси (горизонтальный поворот)
                    local newCFrame = CFrame.new(hrp.Position, hrp.Position + Vector3.new(lookVector.X, 0, lookVector.Z))
                    hrp.CFrame = newCFrame
                end
            end
        end)
    else
        if AimbotConnection then
            AimbotConnection:Disconnect()
            AimbotConnection = nil
        end
    end
end

function ToggleVisibleCheck()
    VisibleCheckEnabled = not VisibleCheckEnabled
end

function ToggleAutoShoot()
    AutoShootEnabled = not AutoShootEnabled
    if AutoShootEnabled then
        local lastTarget = nil
        local lastShootTime = 0
        local shootDelay = 0.1 -- Задержка между выстрелами
        
        AutoShootConnection = RunService.Heartbeat:Connect(function()
            -- Проверки перед стрельбой
            if MainFrame and MainFrame.Visible then return end
            
            local guiService = game:GetService("GuiService")
            if guiService.MenuIsOpen then return end
            
            if UserInputService:GetFocusedTextBox() then return end
            
            -- Получаем персонажа
            local char = LocalPlayer.Character
            if not char then return end
            
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            if not hrp or not head then return end
            
            -- Проверяем наличие оружия
            local tool = char:FindFirstChildOfClass("Tool")
            if not tool then 
                lastTarget = nil
                return 
            end
            
            -- Ищем ближайшую ВИДИМУЮ И ЖИВУЮ цель
            local nearestTarget = nil
            local shortestDistance = math.huge
            local foundValidTarget = false
            
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
                    local targetHead = player.Character:FindFirstChild("Head")
                    local targetHumanoid = player.Character:FindFirstChild("Humanoid")
                    
                    -- СТРОГАЯ проверка здоровья - цель должна быть жива
                    if targetHRP and targetHead and targetHumanoid then
                        -- Проверяем что здоровье больше 0 И гуманоид не в состоянии смерти
                        if targetHumanoid.Health > 0 and targetHumanoid:GetState() ~= Enum.HumanoidStateType.Dead then
                            -- Проверка команды
                            if TeamCheckEnabled and LocalPlayer.Team and player.Team == LocalPlayer.Team then
                                continue
                            end
                            
                            -- Проверка видимости через raycast (проверяем несколько точек)
                            local rayOrigin = head.Position
                            local isVisible = false
                            
                            -- Проверяем видимость головы, торса и центра
                            local checkPoints = {targetHead.Position, targetHRP.Position}
                            local torso = player.Character:FindFirstChild("Torso") or player.Character:FindFirstChild("UpperTorso")
                            if torso then
                                table.insert(checkPoints, torso.Position)
                            end
                            
                            for _, targetPos in ipairs(checkPoints) do
                                local rayDirection = (targetPos - rayOrigin)
                                
                                local raycastParams = RaycastParams.new()
                                raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                                raycastParams.FilterDescendantsInstances = {char}
                                raycastParams.IgnoreWater = true
                                
                                local rayResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
                                
                                -- Если луч попал в персонажа цели - цель видима
                                if rayResult then
                                    if rayResult.Instance:IsDescendantOf(player.Character) then
                                        isVisible = true
                                        break
                                    end
                                else
                                    -- Если raycast ничего не нашел - путь свободен
                                    isVisible = true
                                    break
                                end
                            end
                            
                            if isVisible then
                                foundValidTarget = true
                                local distance = (targetHRP.Position - hrp.Position).Magnitude
                                if distance < shortestDistance then
                                    shortestDistance = distance
                                    nearestTarget = player
                                end
                            end
                        end
                    end
                end
            end
            
            -- Если нет валидной цели - деактивируем оружие и выходим
            if not foundValidTarget or not nearestTarget then
                lastTarget = nil
                pcall(function()
                    if tool then
                        tool:Deactivate()
                    end
                end)
                return
            end
            
            -- Если цель найдена - проверяем её ещё раз перед выстрелом
            if nearestTarget and nearestTarget.Character then
                local targetHumanoid = nearestTarget.Character:FindFirstChild("Humanoid")
                
                -- ФИНАЛЬНАЯ проверка перед выстрелом
                if targetHumanoid and targetHumanoid.Health > 0 and targetHumanoid:GetState() ~= Enum.HumanoidStateType.Dead then
                    -- Проверяем задержку между выстрелами
                    local currentTime = tick()
                    if currentTime - lastShootTime >= shootDelay then
                        lastTarget = nearestTarget
                        lastShootTime = currentTime
                        
                        pcall(function()
                            tool:Activate()
                        end)
                    end
                else
                    -- Цель мертва - деактивируем оружие
                    lastTarget = nil
                    pcall(function()
                        tool:Deactivate()
                    end)
                end
            else
                -- Нет цели - деактивируем оружие
                lastTarget = nil
                pcall(function()
                    tool:Deactivate()
                end)
            end
        end)
    else
        if AutoShootConnection then
            AutoShootConnection:Disconnect()
            AutoShootConnection = nil
        end
        
        -- Деактивируем оружие при выключении
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                local tool = char:FindFirstChildOfClass("Tool")
                if tool then
                    tool:Deactivate()
                end
            end
        end)
    end
end

function ToggleTeleKill()
    TeleKillEnabled = not TeleKillEnabled
    if TeleKillEnabled then
        TeleKillConnection = RunService.RenderStepped:Connect(function()
            if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                return
            end
            local target = GetNearestPlayer()
            if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and target.Character:FindFirstChild("Humanoid") and target.Character.Humanoid.Health > 0 then
                local targetPos = target.Character.HumanoidRootPart.Position
                LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(targetPos - Vector3.new(0, 1, 0))
            end
        end)
    else
        if TeleKillConnection then
            TeleKillConnection:Disconnect()
            TeleKillConnection = nil
        end
    end
end

function ToggleWallShot()
    -- Функция удалена
end

function ToggleHitboxExpander()
    HitboxExpanderEnabled = not HitboxExpanderEnabled
    
    if HitboxExpanderEnabled then
        -- Применяем увеличение хитбоксов ко всем игрокам
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    -- Сохраняем оригинальный размер
                    if not OriginalHitboxSizes[player] then
                        OriginalHitboxSizes[player] = hrp.Size
                    end
                    
                    -- Увеличиваем хитбокс
                    hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
                    hrp.Transparency = 0.7
                    hrp.CanCollide = false
                    
                    -- Делаем хитбокс видимым (опционально)
                    if not hrp:FindFirstChild("HitboxVisual") then
                        local visual = Instance.new("SelectionBox")
                        visual.Name = "HitboxVisual"
                        visual.Adornee = hrp
                        visual.Color3 = Color3.fromRGB(255, 0, 0)
                        visual.LineThickness = 0.03
                        visual.Transparency = 0.7
                        visual.Parent = hrp
                    end
                end
            end
        end
        
        -- Следим за новыми игроками
        Players.PlayerAdded:Connect(function(player)
            if not HitboxExpanderEnabled then return end
            player.CharacterAdded:Connect(function(character)
                if not HitboxExpanderEnabled then return end
                task.wait(0.5)
                local hrp = character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    if not OriginalHitboxSizes[player] then
                        OriginalHitboxSizes[player] = hrp.Size
                    end
                    hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
                    hrp.Transparency = 0.7
                    hrp.CanCollide = false
                    
                    if not hrp:FindFirstChild("HitboxVisual") then
                        local visual = Instance.new("SelectionBox")
                        visual.Name = "HitboxVisual"
                        visual.Adornee = hrp
                        visual.Color3 = Color3.fromRGB(255, 0, 0)
                        visual.LineThickness = 0.03
                        visual.Transparency = 0.7
                        visual.Parent = hrp
                    end
                end
            end)
        end)
    else
        -- Восстанавливаем оригинальные размеры
        for player, originalSize in pairs(OriginalHitboxSizes) do
            if player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = originalSize
                    hrp.Transparency = 1
                    hrp.CanCollide = true
                    
                    local visual = hrp:FindFirstChild("HitboxVisual")
                    if visual then
                        visual:Destroy()
                    end
                end
            end
        end
        OriginalHitboxSizes = {}
    end
end

function UpdateHitboxSize(newSize)
    HitboxSize = newSize
    
    -- Если функция включена, обновляем все хитбоксы
    if HitboxExpanderEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Size = Vector3.new(HitboxSize, HitboxSize, HitboxSize)
                end
            end
        end
    end
end

function ToggleTeleportToPlayer()
    TeleportToPlayerEnabled = not TeleportToPlayerEnabled
    
    if TeleportToPlayerEnabled then
        TeleportToPlayerConnection = RunService.Heartbeat:Connect(function()
            if not SelectedTeleportPlayer or not SelectedTeleportPlayer.Character then
                -- Выбираем ближайшего игрока
                SelectedTeleportPlayer = GetNearestPlayer()
            end
            
            if SelectedTeleportPlayer and SelectedTeleportPlayer.Character then
                local targetHrp = SelectedTeleportPlayer.Character:FindFirstChild("HumanoidRootPart")
                local char = LocalPlayer.Character
                
                if char and targetHrp then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        -- Телепортируемся за спину игрока
                        local offset = targetHrp.CFrame.LookVector * -3
                        hrp.CFrame = targetHrp.CFrame + offset + Vector3.new(0, 0, 0)
                    end
                end
            end
        end)
    else
        if TeleportToPlayerConnection then
            TeleportToPlayerConnection:Disconnect()
            TeleportToPlayerConnection = nil
        end
        SelectedTeleportPlayer = nil
    end
end

function UnloadCheat()
    print("[Nexus] Unloading cheat...")
    
    -- Disable all features first (with pcall to prevent errors)
    pcall(function() if AimbotEnabled then ToggleAimbot() end end)
    pcall(function() if AutoShootEnabled then ToggleAutoShoot() end end)
    pcall(function() if TeleKillEnabled then ToggleTeleKill() end end)
    pcall(function() if HitboxExpanderEnabled then ToggleHitboxExpander() end end)
    pcall(function() if TeleportToPlayerEnabled then ToggleTeleportToPlayer() end end)
    pcall(function() if ESPEnabled then TogglePlayerESP() end end)
    pcall(function() if NameESPEnabled then ToggleNameESP() end end)
    pcall(function() if DistanceESPEnabled then ToggleDistanceESP() end end)
    pcall(function() if HealthESPEnabled then ToggleHealthESP() end end)
    pcall(function() if BoxESPEnabled then ToggleBoxESP() end end)
    pcall(function() if TracersEnabled then ToggleTracers() end end)
    pcall(function() if SkeletonESPEnabled then ToggleSkeletonESP() end end)
    pcall(function() if ChamsEnabled then ToggleChams() end end)
    pcall(function() if NoclipEnabled then ToggleNoclip() end end)
    pcall(function() if InfiniteJumpEnabled then ToggleInfiniteJump() end end)
    pcall(function() if FlyEnabled then ToggleFly() end end)
    pcall(function() if FullbrightEnabled then ToggleFullbright() end end)
    pcall(function() if NoFogEnabled then ToggleNoFog() end end)
    pcall(function() if NoShadowsEnabled then ToggleNoShadows() end end)
    pcall(function() if RainbowESPEnabled then ToggleRainbowESP() end end)
    pcall(function() if CrosshairEnabled then ToggleCrosshair() end end)
    pcall(function() if StatsOverlayEnabled then ToggleStatsOverlay() end end)
    pcall(function() if PotatoGraphicsEnabled then TogglePotatoGraphics() end end)
    
    -- Disconnect global loop
    pcall(function()
        if GlobalLoop then 
            GlobalLoop:Disconnect() 
            GlobalLoop = nil
        end
    end)
    
    -- Disconnect lighting loop
    pcall(function()
        if LightingLoop then 
            LightingLoop:Disconnect() 
            LightingLoop = nil
        end
    end)
    
    -- Disconnect Island FPS counter
    pcall(function()
        if IslandFPSConnection then
            IslandFPSConnection:Disconnect()
            IslandFPSConnection = nil
        end
    end)
    
    -- Disconnect ESP player handlers
    pcall(function()
        if ESPPlayerConnections and type(ESPPlayerConnections) == "table" then
            for player, conn in pairs(ESPPlayerConnections) do
                if conn and conn.Disconnect then
                    conn:Disconnect()
                end
            end
        end
        ESPPlayerConnections = {}
    end)
    
    -- Clear all keybinds
    pcall(function()
        Keybinds = {}
    end)
    
    -- Reset player settings
    pcall(function()
        PlayerSpeed = 16
        local char = LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            char.Humanoid.WalkSpeed = 16
        end
        CurrentFOV = 70
        workspace.CurrentCamera.FieldOfView = 70
    end)
    
    -- Reset lighting completely
    pcall(function()
        TimeOfDayEnabled = false
        SkyboxColorEnabled = false
        local lighting = game:GetService("Lighting")
        lighting.Brightness = 1
        lighting.GlobalShadows = true
        lighting.Ambient = Color3.fromRGB(70, 70, 70)
        lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        lighting.FogEnd = 100000
        lighting.FogStart = 0
        
        -- Remove all custom lighting effects
        for _, effect in pairs(lighting:GetChildren()) do
            if effect.Name == "NexusSkyColor" or (effect:IsA("Sky") and effect.SkyboxBk == "") then
                effect:Destroy()
            end
        end
    end)
    
    -- Reset graphics quality
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
    end)
    
    -- Reset FPS cap
    pcall(function()
        if setfpscap then
            setfpscap(60)
        end
    end)
    
    -- Clear ESP
    pcall(function()
        if ClearESP then
            ClearESP()
        end
    end)
    
    -- Clean up ESP connections and objects
    pcall(function()
        if ESPObjects and type(ESPObjects) == "table" then
            for player, objects in pairs(ESPObjects) do
                if type(objects) == "table" then
                    if objects.TracerConnection then pcall(function() objects.TracerConnection:Disconnect() end) end
                    if objects.HealthConnection then pcall(function() objects.HealthConnection:Disconnect() end) end
                    for _, obj in pairs(objects) do
                        if typeof(obj) == "Instance" then
                            pcall(function() obj:Destroy() end)
                        end
                    end
                end
            end
        end
        ESPObjects = {}
    end)
    
    -- Clean up damage connections
    pcall(function()
        if DamageConnections and type(DamageConnections) == "table" then
            for _, conn in pairs(DamageConnections) do
                if conn and conn.Disconnect then
                    conn:Disconnect()
                end
            end
        end
        DamageConnections = {}
    end)
    
    -- Stop snow
    pcall(function()
        if stopSnow then
            stopSnow()
        end
    end)
    
    -- Destroy blur effect
    pcall(function() 
        if BlurEffect and BlurEffect.Parent then
            BlurEffect:Destroy()
        end
    end)
    
    -- Destroy all GUI containers
    pcall(function()
        if BackdropGui and BackdropGui.Parent then 
            BackdropGui:Destroy()
        end
    end)
    
    pcall(function()
        if IslandGui and IslandGui.Parent then 
            IslandGui:Destroy()
        end
    end)
    
    pcall(function()
        if ScreenGui and ScreenGui.Parent then
            ScreenGui:Destroy()
        end
    end)
    
    pcall(function()
        if CrosshairGui and CrosshairGui.Parent then
            CrosshairGui:Destroy()
        end
    end)
    
    pcall(function()
        if StatsOverlayGui and StatsOverlayGui.Parent then
            StatsOverlayGui:Destroy()
        end
    end)
    
    -- Final cleanup - remove any remaining Nexus GUIs from CoreGui
    task.wait(0.1)
    pcall(function()
        for _, gui in ipairs(CoreGui:GetChildren()) do
            if gui:IsA("ScreenGui") and (gui.Name:match("Nexus") or gui.Name == "Nexus") then
                gui:Destroy()
            end
        end
    end)
    
    -- Clean up any remaining objects in workspace
    pcall(function()
        for _, obj in ipairs(workspace:GetChildren()) do
            if obj.Name == "TracerCenter" or (obj:IsA("Part") and obj.Transparency == 1 and obj.Size == Vector3.new(0.1, 0.1, 0.1)) then
                obj:Destroy()
            end
        end
    end)
    
    -- Clean up all ESP visuals from all players
    pcall(function()
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                -- Remove Highlights
                for _, obj in pairs(player.Character:GetChildren()) do
                    if obj:IsA("Highlight") then
                        obj:Destroy()
                    end
                end
                
                -- Remove BillboardGuis and other ESP elements
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, obj in pairs(hrp:GetChildren()) do
                        if obj:IsA("BillboardGui") or obj:IsA("Beam") or obj:IsA("Attachment") then
                            obj:Destroy()
                        end
                    end
                end
                
                -- Remove BoxHandleAdornments (Chams)
                for _, part in pairs(player.Character:GetDescendants()) do
                    if part:IsA("BoxHandleAdornment") then
                        part:Destroy()
                    end
                end
            end
        end
    end)
    
    print("[Nexus] Cheat fully unloaded from Roblox!")
    
    -- Destroy the script itself
    pcall(function()
        script:Destroy()
    end)
end

-- ESP Functions
function ClearESP()
    for _, objects in pairs(ESPObjects) do
        if objects then
            for _, obj in pairs(objects) do
                if obj and obj.Destroy then
                    obj:Destroy()
                end
            end
        end
    end
    ESPObjects = {}
end

function ApplyESPToCharacter(player, character)
    if not ESPObjects[player] then
        ESPObjects[player] = {}
    end
    
    local hrp = character:WaitForChild("HumanoidRootPart", 5)
    if not hrp then return end
    
    if ESPEnabled then
        local highlight = Instance.new("Highlight")
        highlight.FillColor = ESPColors.PlayerESP
        highlight.OutlineColor = ESPColors.PlayerESP
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.Parent = character
        ESPObjects[player].Highlight = highlight
    end
    
    if NameESPEnabled then
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 200, 0, 50)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = hrp
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 1, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = ESPColors.NameESP
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 16
        nameLabel.TextStrokeTransparency = 0.5
        nameLabel.Parent = billboard
        ESPObjects[player].NameBillboard = billboard
    end
    
    if DistanceESPEnabled then
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 200, 0, 50)
        billboard.StudsOffset = Vector3.new(0, -3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = hrp
        
        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 1, 0)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = "0m"
        distLabel.TextColor3 = ESPColors.DistanceESP
        distLabel.Font = Enum.Font.Gotham
        distLabel.TextSize = 14
        distLabel.TextStrokeTransparency = 0.5
        distLabel.Parent = billboard
        ESPObjects[player].DistanceBillboard = billboard
        ESPObjects[player].DistanceLabel = distLabel
    end
    
    if HealthESPEnabled then
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 3, 0, 35)
        billboard.StudsOffset = Vector3.new(-2, 0, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = hrp
        
        local bgFrame = Instance.new("Frame")
        bgFrame.Size = UDim2.new(1, 0, 1, 0)
        bgFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        bgFrame.BorderSizePixel = 0
        bgFrame.Parent = billboard
        
        local healthBar = Instance.new("Frame")
        healthBar.Size = UDim2.new(1, 0, 1, 0)
        healthBar.Position = UDim2.new(0, 0, 1, 0)
        healthBar.AnchorPoint = Vector2.new(0, 1)
        healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        healthBar.BorderSizePixel = 0
        healthBar.Parent = bgFrame
        ESPObjects[player].HealthBillboard = billboard
        ESPObjects[player].HealthBar = healthBar
        
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            local function updateHealth()
                local healthPercent = humanoid.Health / humanoid.MaxHealth
                healthBar.Size = UDim2.new(1, 0, healthPercent, 0)
                if healthPercent > 0.5 then
                    healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                elseif healthPercent > 0.25 then
                    healthBar.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
                else
                    healthBar.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                end
            end
            updateHealth()
            ESPObjects[player].HealthConnection = humanoid:GetPropertyChangedSignal("Health"):Connect(updateHealth)
        end
    end
    
    if BoxESPEnabled then
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(4, 0, 6, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = hrp
        
        local box = Instance.new("Frame")
        box.Size = UDim2.new(1, 0, 1, 0)
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Parent = billboard
        
        local stroke = Instance.new("UIStroke")
        stroke.Color = ESPColors.BoxESP
        stroke.Thickness = 2
        stroke.Parent = box
        ESPObjects[player].BoxBillboard = billboard
    end
    
    if TracersEnabled then
        if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            return
        end
        
        local camera = workspace.CurrentCamera
        local screenCenter = camera.ViewportSize / 2
        local centerWorldPos = camera:ScreenPointToRay(screenCenter.X, screenCenter.Y).Origin + camera.CFrame.LookVector * 5
        
        local centerPart = Instance.new("Part")
        centerPart.Size = Vector3.new(0.1, 0.1, 0.1)
        centerPart.Transparency = 1
        centerPart.CanCollide = false
        centerPart.Anchored = true
        centerPart.CFrame = CFrame.new(centerWorldPos)
        centerPart.Parent = workspace.CurrentCamera
        
        local attachment = Instance.new("Attachment")
        attachment.Parent = hrp
        
        local centerAttachment = Instance.new("Attachment")
        centerAttachment.Parent = centerPart
        
        local beam = Instance.new("Beam")
        beam.Color = ColorSequence.new(ESPColors.Tracers)
        beam.Width0 = 0.1
        beam.Width1 = 0.1
        beam.FaceCamera = true
        beam.Attachment0 = centerAttachment
        beam.Attachment1 = attachment
        beam.Parent = centerPart
        
        ESPObjects[player].TracerBeam = beam
        ESPObjects[player].TracerAttachment = attachment
        ESPObjects[player].TracerCenterPart = centerPart
        ESPObjects[player].TracerCenterAttachment = centerAttachment
        
        -- Update tracer position continuously (optimized with throttling)
        if not ESPObjects[player].TracerConnection then
            local lastTracerUpdate = 0
            ESPObjects[player].TracerConnection = RunService.Heartbeat:Connect(function()
                local now = tick()
                if now - lastTracerUpdate < 0.05 then return end
                lastTracerUpdate = now
                
                if centerPart and centerPart.Parent then
                    local cam = workspace.CurrentCamera
                    local screenCtr = cam.ViewportSize / 2
                    local worldPos = cam:ScreenPointToRay(screenCtr.X, screenCtr.Y).Origin + cam.CFrame.LookVector * 5
                    centerPart.CFrame = CFrame.new(worldPos)
                end
            end)
        end
    end
    
    if SkeletonESPEnabled then
        local function createLine(from, to)
            local attachment0 = Instance.new("Attachment")
            attachment0.Parent = from
            local attachment1 = Instance.new("Attachment")
            attachment1.Parent = to
            local beam = Instance.new("Beam")
            beam.Color = ColorSequence.new(ESPColors.Skeleton)
            beam.Width0 = 0.1
            beam.Width1 = 0.1
            beam.FaceCamera = true
            beam.Attachment0 = attachment0
            beam.Attachment1 = attachment1
            beam.Parent = from
            return {beam = beam, att0 = attachment0, att1 = attachment1}
        end
        
        ESPObjects[player].SkeletonLines = {}
        local head = character:FindFirstChild("Head")
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        local leftArm = character:FindFirstChild("Left Arm") or character:FindFirstChild("LeftUpperArm")
        local rightArm = character:FindFirstChild("Right Arm") or character:FindFirstChild("RightUpperArm")
        local leftLeg = character:FindFirstChild("Left Leg") or character:FindFirstChild("LeftUpperLeg")
        local rightLeg = character:FindFirstChild("Right Leg") or character:FindFirstChild("RightUpperLeg")
        
        if head and torso then
            table.insert(ESPObjects[player].SkeletonLines, createLine(head, torso))
        end
        if torso and leftArm then
            table.insert(ESPObjects[player].SkeletonLines, createLine(torso, leftArm))
        end
        if torso and rightArm then
            table.insert(ESPObjects[player].SkeletonLines, createLine(torso, rightArm))
        end
        if torso and leftLeg then
            table.insert(ESPObjects[player].SkeletonLines, createLine(torso, leftLeg))
        end
        if torso and rightLeg then
            table.insert(ESPObjects[player].SkeletonLines, createLine(torso, rightLeg))
        end
    end
    
    if ChamsEnabled then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                local box = Instance.new("BoxHandleAdornment")
                box.Size = part.Size
                box.Adornee = part
                box.Color3 = ESPColors.Chams
                box.Transparency = 0.5
                box.AlwaysOnTop = true
                box.ZIndex = 1
                box.Parent = part
                if not ESPObjects[player].Chams then
                    ESPObjects[player].Chams = {}
                end
                table.insert(ESPObjects[player].Chams, box)
            end
        end
    end
end

function RemoveESPFromPlayer(player)
    if ESPObjects[player] then
        for _, obj in pairs(ESPObjects[player]) do
            if type(obj) == "table" then
                for _, subObj in pairs(obj) do
                    if subObj and subObj.Destroy then
                        subObj:Destroy()
                    end
                end
            elseif obj and obj.Destroy then
                obj:Destroy()
            end
        end
        ESPObjects[player] = nil
    end
end

function TogglePlayerESP()
    ESPEnabled = not ESPEnabled
    if ESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
    else
        -- Принудительно удаляем все Highlight из всех персонажей
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                for _, child in ipairs(player.Character:GetChildren()) do
                    if child:IsA("Highlight") then
                        child:Destroy()
                    end
                end
            end
            if ESPObjects[player] then
                ESPObjects[player].Highlight = nil
            end
        end
        
        -- Дополнительно ищем в workspace
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("Humanoid") then
                for _, child in ipairs(model:GetChildren()) do
                    if child:IsA("Highlight") then
                        child:Destroy()
                    end
                end
            end
        end
    end
end

function ToggleNameESP()
    NameESPEnabled = not NameESPEnabled
    if NameESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
    else
        -- Принудительно удаляем все Name BillboardGui
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, child in ipairs(hrp:GetChildren()) do
                        if child:IsA("BillboardGui") and child.StudsOffset == Vector3.new(0, 3, 0) then
                            child:Destroy()
                        end
                    end
                end
            end
            if ESPObjects[player] then
                ESPObjects[player].NameBillboard = nil
            end
        end
        
        -- Дополнительно ищем в workspace
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                local hrp = model.HumanoidRootPart
                for _, child in ipairs(hrp:GetChildren()) do
                    if child:IsA("BillboardGui") and child.StudsOffset == Vector3.new(0, 3, 0) then
                        child:Destroy()
                    end
                end
            end
        end
    end
end

function ToggleDistanceESP()
    DistanceESPEnabled = not DistanceESPEnabled
    if DistanceESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
        ESPConnection = RunService.Heartbeat:Connect(function()
            if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                return
            end
            local myPos = LocalPlayer.Character.HumanoidRootPart.Position
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and ESPObjects[player] and ESPObjects[player].DistanceLabel then
                    if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                        local distance = (player.Character.HumanoidRootPart.Position - myPos).Magnitude
                        ESPObjects[player].DistanceLabel.Text = string.format("%.0fm", distance)
                    end
                end
            end
        end)
    else
        if ESPConnection then
            ESPConnection:Disconnect()
            ESPConnection = nil
        end
        
        -- Принудительно удаляем все distance элементы
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, child in ipairs(hrp:GetChildren()) do
                        if child:IsA("BillboardGui") and child.StudsOffset == Vector3.new(0, -3, 0) then
                            child:Destroy()
                        end
                    end
                end
            end
            
            if ESPObjects[player] then
                ESPObjects[player].DistanceBillboard = nil
                ESPObjects[player].DistanceLabel = nil
            end
        end
        
        -- Дополнительно ищем в workspace
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                local hrp = model.HumanoidRootPart
                for _, child in ipairs(hrp:GetChildren()) do
                    if child:IsA("BillboardGui") and child.StudsOffset == Vector3.new(0, -3, 0) then
                        child:Destroy()
                    end
                end
            end
        end
    end
end

function ToggleHealthESP()
    HealthESPEnabled = not HealthESPEnabled
    if HealthESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
    else
        -- Принудительно удаляем все Health BillboardGui
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, child in ipairs(hrp:GetChildren()) do
                        if child:IsA("BillboardGui") and child.StudsOffset == Vector3.new(-2, 0, 0) then
                            child:Destroy()
                        end
                    end
                end
            end
            
            if ESPObjects[player] then
                if ESPObjects[player].HealthConnection then
                    ESPObjects[player].HealthConnection:Disconnect()
                    ESPObjects[player].HealthConnection = nil
                end
                ESPObjects[player].HealthBillboard = nil
                ESPObjects[player].HealthBar = nil
            end
        end
        
        -- Дополнительно ищем в workspace
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                local hrp = model.HumanoidRootPart
                for _, child in ipairs(hrp:GetChildren()) do
                    if child:IsA("BillboardGui") and child.StudsOffset == Vector3.new(-2, 0, 0) then
                        child:Destroy()
                    end
                end
            end
        end
    end
end

function ToggleBoxESP()
    BoxESPEnabled = not BoxESPEnabled
    if BoxESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
    else
        -- Принудительно удаляем все box элементы
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, child in ipairs(hrp:GetChildren()) do
                        if child:IsA("BillboardGui") and child:FindFirstChild("Frame") then
                            local frame = child:FindFirstChild("Frame")
                            if frame and frame:FindFirstChild("UIStroke") then
                                child:Destroy()
                            end
                        end
                    end
                end
            end
            
            if ESPObjects[player] then
                ESPObjects[player].BoxBillboard = nil
            end
        end
        
        -- Дополнительно ищем в workspace
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                local hrp = model.HumanoidRootPart
                for _, child in ipairs(hrp:GetChildren()) do
                    if child:IsA("BillboardGui") and child:FindFirstChild("Frame") then
                        local frame = child:FindFirstChild("Frame")
                        if frame and frame:FindFirstChild("UIStroke") then
                            child:Destroy()
                        end
                    end
                end
            end
        end
    end
end

function ToggleTracers()
    TracersEnabled = not TracersEnabled
    if TracersEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
    else
        -- Принудительно удаляем все Tracer элементы
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, child in ipairs(hrp:GetChildren()) do
                        if child:IsA("Beam") or child:IsA("Attachment") then
                            child:Destroy()
                        end
                    end
                end
            end
            
            if ESPObjects[player] then
                if ESPObjects[player].TracerConnection then
                    ESPObjects[player].TracerConnection:Disconnect()
                    ESPObjects[player].TracerConnection = nil
                end
                ESPObjects[player].TracerBeam = nil
                ESPObjects[player].TracerAttachment = nil
                ESPObjects[player].TracerCenterPart = nil
                ESPObjects[player].TracerCenterAttachment = nil
            end
        end
        
        -- Удаляем центральную часть и ищем в workspace
        if workspace:FindFirstChild("TracerCenter") then
            workspace.TracerCenter:Destroy()
        end
        
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                local hrp = model.HumanoidRootPart
                for _, child in ipairs(hrp:GetChildren()) do
                    if child:IsA("Beam") or child:IsA("Attachment") then
                        child:Destroy()
                    end
                end
            end
        end
    end
end

function ToggleSkeletonESP()
    SkeletonESPEnabled = not SkeletonESPEnabled
    if SkeletonESPEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
    else
        -- Принудительно удаляем все Skeleton элементы
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                for _, part in ipairs(player.Character:GetDescendants()) do
                    if part:IsA("Beam") and part.Name:match("SkeletonBeam") then
                        part:Destroy()
                    end
                    if part:IsA("Attachment") and part.Name:match("SkeletonAtt") then
                        part:Destroy()
                    end
                end
            end
            
            if ESPObjects[player] and ESPObjects[player].SkeletonLines then
                for _, line in pairs(ESPObjects[player].SkeletonLines) do
                    if line.beam then pcall(function() line.beam:Destroy() end) end
                    if line.att0 then pcall(function() line.att0:Destroy() end) end
                    if line.att1 then pcall(function() line.att1:Destroy() end) end
                end
                ESPObjects[player].SkeletonLines = nil
            end
        end
        
        -- Дополнительно ищем в workspace
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") then
                for _, part in ipairs(model:GetDescendants()) do
                    if part:IsA("Beam") and part.Name:match("SkeletonBeam") then
                        part:Destroy()
                    end
                    if part:IsA("Attachment") and part.Name:match("SkeletonAtt") then
                        part:Destroy()
                    end
                end
            end
        end
    end
end

function ToggleChams()
    ChamsEnabled = not ChamsEnabled
    if ChamsEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                ApplyESPToCharacter(player, player.Character)
            end
        end
    else
        -- Принудительно удаляем все Chams
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                for _, part in ipairs(player.Character:GetDescendants()) do
                    if part:IsA("SurfaceAppearance") and part.Name == "ChamsSurface" then
                        part:Destroy()
                    end
                end
            end
            
            if ESPObjects[player] and ESPObjects[player].Chams then
                for _, cham in pairs(ESPObjects[player].Chams) do
                    pcall(function() cham:Destroy() end)
                end
                ESPObjects[player].Chams = nil
            end
        end
        
        -- Дополнительно ищем в workspace
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") then
                for _, part in ipairs(model:GetDescendants()) do
                    if part:IsA("SurfaceAppearance") and part.Name == "ChamsSurface" then
                        part:Destroy()
                    end
                end
            end
        end
    end
end

-- Visuals Functions
function ToggleFullbright()
    FullbrightEnabled = not FullbrightEnabled
    local lighting = game:GetService("Lighting")
    if FullbrightEnabled then
        FullbrightConnection = RunService.Heartbeat:Connect(function()
            lighting.Brightness = FullbrightIntensity
            lighting.ClockTime = 14
            lighting.FogEnd = 100000
            lighting.GlobalShadows = false
            lighting.Ambient = Color3.fromRGB(255,255,255)
            lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
        end)
    else
        if FullbrightConnection then FullbrightConnection:Disconnect() FullbrightConnection = nil end
        lighting.Brightness = 1
        lighting.GlobalShadows = true
        lighting.Ambient = Color3.fromRGB(70,70,70)
        lighting.OutdoorAmbient = Color3.fromRGB(128,128,128)
    end
end

function ToggleNoFog()
    NoFogEnabled = not NoFogEnabled
    local lighting = game:GetService("Lighting")
    if NoFogEnabled then
        NoFogConnection = RunService.Heartbeat:Connect(function()
            lighting.FogEnd = 100000
            lighting.FogStart = 99999
        end)
    else
        if NoFogConnection then NoFogConnection:Disconnect() NoFogConnection = nil end
        lighting.FogEnd = 100000
        lighting.FogStart = 0
    end
end

function ToggleNoShadows()
    NoShadowsEnabled = not NoShadowsEnabled
    local lighting = game:GetService("Lighting")
    lighting.GlobalShadows = not NoShadowsEnabled
end

function ToggleRainbowESP()
    RainbowESPEnabled = not RainbowESPEnabled
    if RainbowESPEnabled then
        local hue = 0
        RainbowConnection = RunService.Heartbeat:Connect(function(dt)
            hue = (hue + dt * 0.3) % 1
            local rainbow = Color3.fromHSV(hue, 1, 1)
            ESPColors.PlayerESP = rainbow
            ESPColors.NameESP = rainbow
            ESPColors.BoxESP = rainbow
            ESPColors.Tracers = rainbow
            ESPColors.Skeleton = rainbow
            ESPColors.Chams = rainbow
        end)
    else
        if RainbowConnection then RainbowConnection:Disconnect() RainbowConnection = nil end
        ESPColors.PlayerESP = Color3.fromRGB(150,100,255)
        ESPColors.NameESP = Color3.fromRGB(200,150,255)
        ESPColors.BoxESP = Color3.fromRGB(150,100,255)
        ESPColors.Tracers = Color3.fromRGB(150,100,255)
        ESPColors.Skeleton = Color3.fromRGB(200,150,255)
        ESPColors.Chams = Color3.fromRGB(150,100,255)
    end
end

function ToggleCrosshair()
    CrosshairEnabled = not CrosshairEnabled
    if CrosshairEnabled then
        CrosshairGui = Instance.new("ScreenGui")
        CrosshairGui.Name = "NexusCrosshair"
        CrosshairGui.ResetOnSpawn = false
        CrosshairGui.Parent = game:GetService("CoreGui")
        
        local cx = Instance.new("Frame")
        cx.Size = UDim2.new(0,14,0,2)
        cx.Position = UDim2.new(0.5,-7,0.5,-1)
        cx.BackgroundColor3 = Color3.fromRGB(255,255,255)
        cx.BorderSizePixel = 0
        cx.Parent = CrosshairGui
        
        local cy = Instance.new("Frame")
        cy.Size = UDim2.new(0,2,0,14)
        cy.Position = UDim2.new(0.5,-1,0.5,-7)
        cy.BackgroundColor3 = Color3.fromRGB(255,255,255)
        cy.BorderSizePixel = 0
        cy.Parent = CrosshairGui
    else
        if CrosshairGui then CrosshairGui:Destroy() CrosshairGui = nil end
    end
end

function ToggleFPSUnlocker()
    FPSUnlockerEnabled = not FPSUnlockerEnabled
    if FPSUnlockerEnabled then
        setfpscap(0)
    else
        setfpscap(60)
    end
end

function ToggleStatsOverlay()
    StatsOverlayEnabled = not StatsOverlayEnabled
    if StatsOverlayEnabled then
        StatsOverlayGui = Instance.new("ScreenGui")
        StatsOverlayGui.Name = "NexusStats"
        StatsOverlayGui.ResetOnSpawn = false
        StatsOverlayGui.Parent = game:GetService("CoreGui")
        
        local bg = Instance.new("Frame")
        bg.Size = UDim2.new(0,160,0,70)
        bg.Position = UDim2.new(0,10,0,10)
        bg.BackgroundColor3 = Color3.fromRGB(20,15,35)
        bg.BackgroundTransparency = 0.3
        bg.BorderSizePixel = 0
        bg.Parent = StatsOverlayGui
        Instance.new("UICorner", bg).CornerRadius = UDim.new(0,8)
        
        local fpsLabel = Instance.new("TextLabel")
        fpsLabel.Size = UDim2.new(1,0,0,20)
        fpsLabel.Position = UDim2.new(0,0,0,5)
        fpsLabel.BackgroundTransparency = 1
        fpsLabel.TextColor3 = Color3.fromRGB(150,255,150)
        fpsLabel.Font = Enum.Font.GothamBold
        fpsLabel.TextSize = 13
        fpsLabel.Parent = bg
        
        local pingLabel = Instance.new("TextLabel")
        pingLabel.Size = UDim2.new(1,0,0,20)
        pingLabel.Position = UDim2.new(0,0,0,25)
        pingLabel.BackgroundTransparency = 1
        pingLabel.TextColor3 = Color3.fromRGB(150,200,255)
        pingLabel.Font = Enum.Font.GothamBold
        pingLabel.TextSize = 13
        pingLabel.Parent = bg
        
        local dmgLabel = Instance.new("TextLabel")
        dmgLabel.Size = UDim2.new(1,0,0,20)
        dmgLabel.Position = UDim2.new(0,0,0,45)
        dmgLabel.BackgroundTransparency = 1
        dmgLabel.TextColor3 = Color3.fromRGB(255,150,150)
        dmgLabel.Font = Enum.Font.GothamBold
        dmgLabel.TextSize = 13
        dmgLabel.Parent = bg
        
        TotalDamageDealt = 0
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    local lastHp = hum.Health
                    DamageConnections[player] = hum:GetPropertyChangedSignal("Health"):Connect(function()
                        local diff = lastHp - hum.Health
                        if diff > 0 then TotalDamageDealt = TotalDamageDealt + diff end
                        lastHp = hum.Health
                    end)
                end
            end
        end
        
        local statsService = game:GetService("Stats")
        local lastUpdate = 0
        local currentFPS = 60
        StatsOverlayConnection = RunService.Heartbeat:Connect(function(deltaTime)
            -- Calculate FPS every frame for accuracy
            currentFPS = math.floor(1 / math.max(deltaTime, 0.001))
            
            local now = tick()
            -- Update display only every 0.2 seconds for better performance
            if now - lastUpdate < 0.2 then return end
            lastUpdate = now
            
            local ping = statsService.Network.ServerStatsItem["Data Ping"]:GetValue()
            fpsLabel.Text = "  FPS: " .. tostring(currentFPS)
            pingLabel.Text = "  Ping: " .. tostring(math.floor(ping)) .. " ms"
            dmgLabel.Text = "  Dmg: " .. tostring(math.floor(TotalDamageDealt))
        end)
    else
        if StatsOverlayConnection then StatsOverlayConnection:Disconnect() StatsOverlayConnection = nil end
        for _, conn in pairs(DamageConnections) do conn:Disconnect() end
        DamageConnections = {}
        if StatsOverlayGui then StatsOverlayGui:Destroy() StatsOverlayGui = nil end
    end
end

function TogglePotatoGraphics()
    PotatoGraphicsEnabled = not PotatoGraphicsEnabled
    local lighting = game:GetService("Lighting")
    local workspace = game:GetService("Workspace")
    
    if PotatoGraphicsEnabled then
        -- Максимально упрощаем графику
        lighting.GlobalShadows = false
        lighting.FogEnd = 100000
        lighting.Brightness = 2
        lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
        lighting.Ambient = Color3.fromRGB(128, 128, 128)
        
        -- Удаляем все эффекты освещения
        for _, effect in pairs(lighting:GetChildren()) do
            if effect:IsA("PostEffect") or effect:IsA("Sky") or effect:IsA("Atmosphere") then
                effect:Destroy()
            end
        end
        
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        
        -- Функция для применения серого цвета ко всем частям
        local function makeGray(obj)
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
                obj.CastShadow = false
                
                -- Делаем текстуру серой
                obj.Color = Color3.fromRGB(140, 140, 140)
                
                -- Удаляем все текстуры, декали и материалы
                for _, child in pairs(obj:GetChildren()) do
                    if child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance") then
                        child:Destroy()
                    end
                end
            elseif obj:IsA("MeshPart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
                obj.CastShadow = false
                obj.Color = Color3.fromRGB(140, 140, 140)
                obj.TextureID = ""
                
                for _, child in pairs(obj:GetChildren()) do
                    if child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance") then
                        child:Destroy()
                    end
                end
            elseif obj:IsA("SpecialMesh") then
                obj.TextureId = ""
            elseif obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("SurfaceAppearance") then
                obj:Destroy()
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
                obj.Enabled = false
            end
        end
        
        -- Применяем ко всем существующим объектам
        for _, v in pairs(workspace:GetDescendants()) do
            makeGray(v)
        end
        
        -- Применяем к персонажам игроков
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                for _, part in pairs(player.Character:GetDescendants()) do
                    makeGray(part)
                end
            end
        end
        
        -- Следим за новыми объектами
        workspace.DescendantAdded:Connect(function(v)
            if not PotatoGraphicsEnabled then return end
            task.wait()
            makeGray(v)
        end)
        
        -- Следим за новыми персонажами
        for _, player in pairs(Players:GetPlayers()) do
            player.CharacterAdded:Connect(function(character)
                if not PotatoGraphicsEnabled then return end
                task.wait(0.1)
                for _, part in pairs(character:GetDescendants()) do
                    makeGray(part)
                end
            end)
        end
        
        print("🥔 Potato Graphics: ON - All textures are now gray!")
    else
        lighting.GlobalShadows = true
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        end)
        print("🥔 Potato Graphics: OFF")
    end
end

-- Player Events
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        task.wait(0.1)
        if player ~= LocalPlayer then
            ApplyESPToCharacter(player, character)
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    RemoveESPFromPlayer(player)
end)

for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        if player.Character then
            ApplyESPToCharacter(player, player.Character)
        end
        player.CharacterAdded:Connect(function(character)
            task.wait(0.1)
            ApplyESPToCharacter(player, character)
        end)
    end
end

-- FOV loop + Speed loop + Time + Sky (optimized)
local GlobalLoop = RunService.RenderStepped:Connect(function()
    -- FOV - обновляем каждый кадр с максимальным приоритетом
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            if cam.FieldOfView ~= CurrentFOV then
                cam.FieldOfView = CurrentFOV
            end
        end
    end)
    
    -- Speed - обновляем каждый кадр
    if PlayerSpeed ~= 16 then
        pcall(function()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.WalkSpeed = PlayerSpeed
                end
            end
        end)
    end
end)

-- Separate loop for lighting (can be slower)
local LightingLoop = RunService.Heartbeat:Connect(function()
    -- Keep time of day locked
    if TimeOfDayEnabled then
        pcall(function()
            local lighting = game:GetService("Lighting")
            lighting.ClockTime = CurrentTimeOfDay
        end)
    end
    
    -- Keep skybox color locked
    if SkyboxColorEnabled then
        pcall(function()
            local lighting = game:GetService("Lighting")
            
            local colorCorrection = lighting:FindFirstChild("NexusSkyColor")
            if colorCorrection then
                local tintStrength = 0.3
                local targetTint = Color3.fromRGB(
                    math.floor(255 - (255 - CurrentSkyColor.R * 255) * tintStrength),
                    math.floor(255 - (255 - CurrentSkyColor.G * 255) * tintStrength),
                    math.floor(255 - (255 - CurrentSkyColor.B * 255) * tintStrength)
                )
                colorCorrection.TintColor = targetTint
                colorCorrection.Saturation = 0.2
                colorCorrection.Enabled = true
            end
            
            local sky = lighting:FindFirstChildOfClass("Sky")
            if sky then
                sky.CelestialBodiesShown = false
                sky.SunAngularSize = 0
                sky.MoonAngularSize = 0
            end
        end)
    end
end)

-- Additional FOV enforcement on camera changes
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait()
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = CurrentFOV
        end
    end)
end)

-- FOV enforcement when camera FieldOfView changes
local function setupCameraFOV()
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = CurrentFOV
            
            -- Listen for FOV changes and override them
            cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
                if cam.FieldOfView ~= CurrentFOV then
                    cam.FieldOfView = CurrentFOV
                end
            end)
        end
    end)
end

setupCameraFOV()

-- Re-setup on camera change
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    task.wait(0.1)
    setupCameraFOV()
end)

-- Restore speed on respawn
LocalPlayer.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if hum then
        hum.WalkSpeed = PlayerSpeed
    end
end)

-- ESP Handlers for new players and characters
local ESPPlayerConnections = {}

Players.PlayerAdded:Connect(function(player)
    local conn = player.CharacterAdded:Connect(function(character)
        task.wait(0.5) -- Wait for character to fully load
        if ESPEnabled or NameESPEnabled or DistanceESPEnabled or HealthESPEnabled or BoxESPEnabled or TracersEnabled or SkeletonESPEnabled or ChamsEnabled then
            ApplyESPToCharacter(player, character)
        end
    end)
    ESPPlayerConnections[player] = conn
end)

-- Apply ESP to existing players when they respawn
for _, player in pairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        local conn = player.CharacterAdded:Connect(function(character)
            task.wait(0.5) -- Wait for character to fully load
            if ESPEnabled or NameESPEnabled or DistanceESPEnabled or HealthESPEnabled or BoxESPEnabled or TracersEnabled or SkeletonESPEnabled or ChamsEnabled then
                ApplyESPToCharacter(player, character)
            end
        end)
        ESPPlayerConnections[player] = conn
    end
end
-- Initialize (LoadTab will be called on first menu open)
