-- ============================================================
--  ETERNITY HUB  •  v1.0.0
--  UI framework + Infinite Stamina
--  Keybind: RightShift = show/hide hub
-- ============================================================

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- ============================================================
--  THEME
-- ============================================================
local Theme = {
    Bg         = Color3.fromRGB(17, 17, 19),
    Sidebar    = Color3.fromRGB(14, 14, 16),
    Card       = Color3.fromRGB(24, 24, 28),
    CardBorder = Color3.fromRGB(42, 42, 48),
    Text       = Color3.fromRGB(238, 238, 242),
    TextDim    = Color3.fromRGB(140, 140, 152),
    Accent     = Color3.fromRGB(92, 162, 255),
    ToggleOff  = Color3.fromRGB(58, 58, 66),
    Green      = Color3.fromRGB(88, 220, 150),
}

local Font     = Enum.Font.Gotham
local FontMed  = Enum.Font.GothamMedium
local FontBold = Enum.Font.GothamBold

-- ============================================================
--  CONFIG — add tabs / sections / options here
--  Option types supported: "toggle", "slider"
--    toggle: { Type="toggle", Id=..., Name=..., Desc=..., Default=false }
--    slider: { Type="slider", Id=..., Name=..., Desc=..., Min=0, Max=100,
--              Step=1, Suffix="", Default=50 }
-- ============================================================
local Config = {
    WindowSize = Vector2.new(620, 420),
    Tabs = {
        {
            Name = "Combat",
            Sections = {},
        },
        {
            Name = "Movement",
            Sections = {
                {
                    Name = "STAMINA",
                    Options = {
                        {
                            Type = "toggle",
                            Id = "InfStamina",
                            Name = "Infinite Stamina",
                            Desc = "Locks your stamina at max value while enabled.",
                            Default = false,
                        },
                    },
                },
            },
        },
        { Name = "Utility",  Sections = {} },
        { Name = "Visuals",  Sections = {} },
        { Name = "Settings", Sections = {} },
    },
}

local WIN_W, WIN_H = Config.WindowSize.X, Config.WindowSize.Y

-- ============================================================
--  PARENT / CLEANUP
-- ============================================================
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EternityHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

local okParent = pcall(function()
    ScreenGui.Parent = parentGui
end)
if not okParent or not ScreenGui.Parent then
    parentGui = LocalPlayer:WaitForChild("PlayerGui")
    ScreenGui.Parent = parentGui
end

-- remove stale copies from previous executions
for _, container in pairs({ parentGui, LocalPlayer:FindFirstChild("PlayerGui") }) do
    if container then
        for _, child in ipairs(container:GetChildren()) do
            if child ~= ScreenGui and child.Name == "EternityHub" and child:IsA("ScreenGui") then
                child:Destroy()
            end
        end
    end
end

-- ============================================================
--  WINDOW
-- ============================================================
local Window = Instance.new("Frame")
Window.Name = "Window"
Window.Size = UDim2.new(0, WIN_W, 0, WIN_H)
Window.Position = UDim2.new(0.5, -WIN_W / 2, 0.5, -WIN_H / 2)
Window.BackgroundColor3 = Theme.Bg
Window.BorderSizePixel = 0
Window.ClipsDescendants = true
Window.Active = true
Window.Parent = ScreenGui

local winCorner = Instance.new("UICorner")
winCorner.CornerRadius = UDim.new(0, 12)
winCorner.Parent = Window

local winStroke = Instance.new("UIStroke")
winStroke.Color = Theme.CardBorder
winStroke.Thickness = 1
winStroke.Transparency = 0.25
winStroke.Parent = Window

-- ============================================================
--  TITLE BAR
-- ============================================================
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 44)
TitleBar.BackgroundColor3 = Theme.Bg
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Window

local titleSep = Instance.new("Frame")
titleSep.Size = UDim2.new(1, 0, 0, 1)
titleSep.Position = UDim2.new(0, 0, 1, -1)
titleSep.BackgroundColor3 = Theme.CardBorder
titleSep.BackgroundTransparency = 0.35
titleSep.BorderSizePixel = 0
titleSep.Parent = TitleBar

local TitleLeft = Instance.new("Frame")
TitleLeft.BackgroundTransparency = 1
TitleLeft.Position = UDim2.new(0, 16, 0, 0)
TitleLeft.Size = UDim2.new(0, 0, 1, 0)
TitleLeft.AutomaticSize = Enum.AutomaticSize.X
TitleLeft.Parent = TitleBar

local titleLeftLayout = Instance.new("UIListLayout")
titleLeftLayout.FillDirection = Enum.FillDirection.Horizontal
titleLeftLayout.VerticalAlignment = Enum.VerticalAlignment.Center
titleLeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
titleLeftLayout.Padding = UDim.new(0, 8)
titleLeftLayout.Parent = TitleLeft

local accentDot = Instance.new("Frame")
accentDot.Size = UDim2.new(0, 8, 0, 8)
accentDot.BackgroundColor3 = Theme.Accent
accentDot.BorderSizePixel = 0
accentDot.LayoutOrder = 1
accentDot.Parent = TitleLeft

local accentDotCorner = Instance.new("UICorner")
accentDotCorner.CornerRadius = UDim.new(1, 0)
accentDotCorner.Parent = accentDot

local HubName = Instance.new("TextLabel")
HubName.BackgroundTransparency = 1
HubName.Size = UDim2.new(0, 0, 1, 0)
HubName.AutomaticSize = Enum.AutomaticSize.X
HubName.Text = "ETERNITY"
HubName.Font = FontBold
HubName.TextSize = 15
HubName.TextColor3 = Theme.Text
HubName.TextXAlignment = Enum.TextXAlignment.Left
HubName.LayoutOrder = 2
HubName.Parent = TitleLeft

-- version pill
local VersionPill = Instance.new("Frame")
VersionPill.Size = UDim2.new(0, 52, 0, 18)
VersionPill.BackgroundColor3 = Theme.Card
VersionPill.BorderSizePixel = 0
VersionPill.LayoutOrder = 3
VersionPill.Parent = TitleLeft

local vpCorner = Instance.new("UICorner")
vpCorner.CornerRadius = UDim.new(0, 6)
vpCorner.Parent = VersionPill

local vpLabel = Instance.new("TextLabel")
vpLabel.Size = UDim2.new(1, 0, 1, 0)
vpLabel.BackgroundTransparency = 1
vpLabel.Text = "v1.0.0"
vpLabel.Font = FontMed
vpLabel.TextSize = 10
vpLabel.TextColor3 = Theme.TextDim
vpLabel.Parent = VersionPill

-- tag pill
local TagPill = Instance.new("Frame")
TagPill.Size = UDim2.new(0, 46, 0, 18)
TagPill.BackgroundColor3 = Color3.fromRGB(28, 38, 54)
TagPill.BorderSizePixel = 0
TagPill.LayoutOrder = 4
TagPill.Parent = TitleLeft

local tpCorner = Instance.new("UICorner")
tpCorner.CornerRadius = UDim.new(0, 6)
tpCorner.Parent = TagPill

local tpLabel = Instance.new("TextLabel")
tpLabel.Size = UDim2.new(1, 0, 1, 0)
tpLabel.BackgroundTransparency = 1
tpLabel.Text = "LOCAL"
tpLabel.Font = FontMed
tpLabel.TextSize = 10
tpLabel.TextColor3 = Theme.Accent
tpLabel.Parent = TagPill

-- window controls
local WindowControls = Instance.new("Frame")
WindowControls.BackgroundTransparency = 1
WindowControls.AnchorPoint = Vector2.new(1, 0)
WindowControls.Position = UDim2.new(1, -10, 0, 0)
WindowControls.Size = UDim2.new(0, 64, 1, 0)
WindowControls.Parent = TitleBar

local wcLayout = Instance.new("UIListLayout")
wcLayout.FillDirection = Enum.FillDirection.Horizontal
wcLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
wcLayout.VerticalAlignment = Enum.VerticalAlignment.Center
wcLayout.SortOrder = Enum.SortOrder.LayoutOrder
wcLayout.Padding = UDim.new(0, 4)
wcLayout.Parent = WindowControls

local function CreateTitleButton(text, order)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 26, 0, 26)
    btn.BackgroundColor3 = Theme.Card
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = text
    btn.Font = FontMed
    btn.TextSize = 13
    btn.TextColor3 = Theme.TextDim
    btn.LayoutOrder = order
    btn.Parent = WindowControls

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 0,
            TextColor3 = Theme.Text,
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 1,
            TextColor3 = Theme.TextDim,
        }):Play()
    end)

    return btn
end

local MinimizeBtn = CreateTitleButton("-", 1)
local CloseBtn    = CreateTitleButton("X", 2)

-- ============================================================
--  BODY
-- ============================================================
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Position = UDim2.new(0, 0, 0, 44)
Body.Size = UDim2.new(1, 0, 1, -44)
Body.BackgroundTransparency = 1
Body.Parent = Window

-- ============================================================
--  STATUS BAR
-- ============================================================
local StatusBar = Instance.new("Frame")
StatusBar.Name = "StatusBar"
StatusBar.Position = UDim2.new(0, 0, 1, -24)
StatusBar.Size = UDim2.new(1, 0, 0, 24)
StatusBar.BackgroundColor3 = Theme.Bg
StatusBar.BorderSizePixel = 0
StatusBar.Parent = Body

local statusSep = Instance.new("Frame")
statusSep.Size = UDim2.new(1, 0, 0, 1)
statusSep.BackgroundColor3 = Theme.CardBorder
statusSep.BackgroundTransparency = 0.5
statusSep.BorderSizePixel = 0
statusSep.Parent = StatusBar

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 6, 0, 6)
statusDot.Position = UDim2.new(0, 12, 0.5, 0)
statusDot.AnchorPoint = Vector2.new(0, 0.5)
statusDot.BackgroundColor3 = Theme.Green
statusDot.BorderSizePixel = 0
statusDot.Parent = StatusBar

local statusDotCorner = Instance.new("UICorner")
statusDotCorner.CornerRadius = UDim.new(1, 0)
statusDotCorner.Parent = statusDot

local StatusLabel = Instance.new("TextLabel")
StatusLabel.BackgroundTransparency = 1
StatusLabel.Position = UDim2.new(0, 24, 0, 0)
StatusLabel.Size = UDim2.new(0, 200, 1, 0)
StatusLabel.Text = "Eternity Ready"
StatusLabel.Font = FontMed
StatusLabel.TextSize = 11
StatusLabel.TextColor3 = Theme.TextDim
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = StatusBar

local ActiveLabel = Instance.new("TextLabel")
ActiveLabel.BackgroundTransparency = 1
ActiveLabel.AnchorPoint = Vector2.new(1, 0)
ActiveLabel.Position = UDim2.new(1, -12, 0, 0)
ActiveLabel.Size = UDim2.new(0, 120, 1, 0)
ActiveLabel.Text = "0 active"
ActiveLabel.Font = FontMed
ActiveLabel.TextSize = 11
ActiveLabel.TextColor3 = Theme.TextDim
ActiveLabel.TextXAlignment = Enum.TextXAlignment.Right
ActiveLabel.Parent = StatusBar

-- ============================================================
--  SIDEBAR
-- ============================================================
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 150, 1, -24)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Body

local sidebarDivider = Instance.new("Frame")
sidebarDivider.Size = UDim2.new(0, 1, 1, 0)
sidebarDivider.Position = UDim2.new(1, -1, 0, 0)
sidebarDivider.BackgroundColor3 = Theme.CardBorder
sidebarDivider.BackgroundTransparency = 0.5
sidebarDivider.BorderSizePixel = 0
sidebarDivider.Parent = Sidebar

local TabList = Instance.new("ScrollingFrame")
TabList.Size = UDim2.new(1, -1, 1, 0)
TabList.BackgroundTransparency = 1
TabList.BorderSizePixel = 0
TabList.ScrollBarThickness = 2
TabList.ScrollBarImageColor3 = Theme.CardBorder
TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
TabList.Parent = Sidebar

local tabListLayout = Instance.new("UIListLayout")
tabListLayout.Padding = UDim.new(0, 4)
tabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabListLayout.Parent = TabList

local tabListPadding = Instance.new("UIPadding")
tabListPadding.PaddingTop = UDim.new(0, 10)
tabListPadding.PaddingBottom = UDim.new(0, 10)
tabListPadding.Parent = TabList

-- ============================================================
--  CONTENT AREA
-- ============================================================
local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Position = UDim2.new(0, 151, 0, 0)
Content.Size = UDim2.new(1, -151, 1, -24)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 3
Content.ScrollBarImageColor3 = Theme.CardBorder
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.Parent = Body

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 12)
contentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = Content

local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 14)
contentPadding.PaddingBottom = UDim.new(0, 14)
contentPadding.Parent = Content

-- ============================================================
--  OPTION STATE + CALLBACKS
-- ============================================================
local Options = {}
local StaminaConnection = nil

local function UpdateActiveCount()
    local count = 0
    for _, opt in pairs(Options) do
        if opt.Value == true then
            count = count + 1
        end
    end
    ActiveLabel.Text = tostring(count) .. " active"
end

local function OnOptionChanged(id, value)
    if id == "InfStamina" then
        if value == true then
            if not StaminaConnection then
                StaminaConnection = RunService.Heartbeat:Connect(function()
                    local char = LocalPlayer.Character
                    if not char then return end
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if not hum then return end
                    local maxStam = hum:GetAttribute("MaxStamina") or 100
                    local cur = hum:GetAttribute("Stamina")
                    if cur and cur < maxStam then
                        hum:SetAttribute("Stamina", maxStam)
                    end
                end)
            end
        else
            if StaminaConnection then
                StaminaConnection:Disconnect()
                StaminaConnection = nil
            end
        end
    end
    UpdateActiveCount()
end

-- ============================================================
--  CONTROL BUILDERS
-- ============================================================
local function CreateToggleSwitch(parent)
    local switch = Instance.new("TextButton")
    switch.Size = UDim2.new(0, 36, 0, 18)
    switch.AnchorPoint = Vector2.new(1, 0.5)
    switch.Position = UDim2.new(1, 0, 0.5, 0)
    switch.BackgroundColor3 = Theme.ToggleOff
    switch.BorderSizePixel = 0
    switch.AutoButtonColor = false
    switch.Text = ""
    switch.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = switch

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = UDim2.new(0, 2, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(232, 232, 238)
    knob.BorderSizePixel = 0
    knob.Parent = switch

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local function apply(value)
        TweenService:Create(switch, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = value and Theme.Accent or Theme.ToggleOff,
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = value and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
        }):Play()
    end

    return switch, apply
end

local function CreateSliderControl(parent, cfg, setValue)
    local container = Instance.new("TextButton")
    container.Size = UDim2.new(0, 160, 0, 30)
    container.AnchorPoint = Vector2.new(1, 0.5)
    container.Position = UDim2.new(1, 0, 0.5, 0)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.Text = ""
    container.AutoButtonColor = false
    container.Parent = parent

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0, 46, 1, 0)
    valueLabel.Position = UDim2.new(1, 0, 0, 0)
    valueLabel.AnchorPoint = Vector2.new(1, 0)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Font = FontMed
    valueLabel.TextSize = 12
    valueLabel.TextColor3 = Theme.Text
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = container

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -56, 0, 4)
    track.Position = UDim2.new(0, 0, 0.5, 0)
    track.AnchorPoint = Vector2.new(0, 0.5)
    track.BackgroundColor3 = Theme.ToggleOff
    track.BorderSizePixel = 0
    track.Parent = container

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(240, 240, 245)
    knob.BorderSizePixel = 0
    knob.ZIndex = 3
    knob.Parent = track

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local minV   = cfg.Min or 0
    local maxV   = cfg.Max or 100
    local step   = cfg.Step or 1
    local suffix = cfg.Suffix or ""

    local function formatValue(v)
        if step >= 1 then
            return tostring(math.floor(v + 0.5)) .. suffix
        end
        return string.format("%.2f", v) .. suffix
    end

    local function applyVisual(v)
        local alpha = 0
        if maxV > minV then
            alpha = (v - minV) / (maxV - minV)
        end
        alpha = math.clamp(alpha, 0, 1)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = formatValue(v)
    end

    local dragging = false

    local function updateFromInput(input)
        local rel = (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
        rel = math.clamp(rel, 0, 1)
        local raw = minV + (maxV - minV) * rel
        local v = raw
        if step > 0 then
            v = math.floor(raw / step + 0.5) * step
        end
        v = math.clamp(v, minV, maxV)
        setValue(v)
    end

    container.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromInput(input)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input)
        end
    end)

    return applyVisual
end

-- ============================================================
--  OPTION / SECTION BUILDERS
-- ============================================================
local function CreateOption(card, opt, order)
    local row = Instance.new("Frame")
    row.Name = "Option_" .. tostring(opt.Id or opt.Name)
    row.Size = UDim2.new(1, -24, 0, 46)
    row.BackgroundTransparency = 1
    row.LayoutOrder = order
    row.Parent = card

    local isSlider = opt.Type == "slider"
    local rightMargin = isSlider and 172 or 56
    local hasDesc = opt.Desc ~= nil and opt.Desc ~= ""

    local nameLabel = Instance.new("TextLabel")
    nameLabel.BackgroundTransparency = 1
    nameLabel.Size = UDim2.new(1, -rightMargin, 0, 18)
    nameLabel.Position = UDim2.new(0, 0, 0, hasDesc and 5 or 14)
    nameLabel.Font = FontMed
    nameLabel.TextSize = 13
    nameLabel.TextColor3 = Theme.Text
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Text = opt.Name or "Option"
    nameLabel.Parent = row

    if hasDesc then
        local descLabel = Instance.new("TextLabel")
        descLabel.BackgroundTransparency = 1
        descLabel.Size = UDim2.new(1, -rightMargin, 0, 14)
        descLabel.Position = UDim2.new(0, 0, 0, 23)
        descLabel.Font = Font
        descLabel.TextSize = 11
        descLabel.TextColor3 = Theme.TextDim
        descLabel.TextXAlignment = Enum.TextXAlignment.Left
        descLabel.Text = opt.Desc
        descLabel.TextTruncate = Enum.TextTruncate.AtEnd
        descLabel.Parent = row
    end

    local optState = { Value = opt.Default, Type = opt.Type, Config = opt }
    if opt.Id then
        Options[opt.Id] = optState
    end

    if opt.Type == "toggle" then
        local switch, applyVisual = CreateToggleSwitch(row)

        local function setValue(value, fire)
            value = value and true or false
            optState.Value = value
            applyVisual(value)
            if fire and OnOptionChanged then
                OnOptionChanged(opt.Id, value)
            end
        end

        optState.Set = function(v) setValue(v, true) end
        optState.SetSilent = function(v) setValue(v, false) end

        switch.MouseButton1Click:Connect(function()
            setValue(not optState.Value, true)
        end)

        setValue(opt.Default == true, false)

    elseif opt.Type == "slider" then
        local applyVisual

        local function setValue(value, fire)
            value = math.clamp(value, opt.Min or 0, opt.Max or 100)
            optState.Value = value
            applyVisual(value)
            if fire and OnOptionChanged then
                OnOptionChanged(opt.Id, value)
            end
        end

        applyVisual = CreateSliderControl(row, opt, function(v)
            setValue(v, true)
        end)

        optState.Set = function(v) setValue(v, true) end
        optState.SetSilent = function(v) setValue(v, false) end

        setValue(opt.Default or opt.Min or 0, false)
    end
end

local function CreateSection(parent, cfg, order)
    local card = Instance.new("Frame")
    card.Name = "Section_" .. tostring(cfg.Name)
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = Theme.Card
    card.BorderSizePixel = 0
    card.LayoutOrder = order
    card.Parent = parent

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 8)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Theme.CardBorder
    cardStroke.Thickness = 1
    cardStroke.Transparency = 0.3
    cardStroke.Parent = card

    local cardPadding = Instance.new("UIPadding")
    cardPadding.PaddingTop = UDim.new(0, 10)
    cardPadding.PaddingBottom = UDim.new(0, 8)
    cardPadding.Parent = card

    local cardLayout = Instance.new("UIListLayout")
    cardLayout.Padding = UDim.new(0, 6)
    cardLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
    cardLayout.Parent = card

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 14)
    title.BackgroundTransparency = 1
    title.Font = FontBold
    title.TextSize = 11
    title.TextColor3 = Theme.TextDim
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = string.upper(cfg.Name or "SECTION")
    title.LayoutOrder = 1
    title.Parent = card

    for i, opt in ipairs(cfg.Options or {}) do
        CreateOption(card, opt, i + 1)
    end
end

-- ============================================================
--  TAB BUILDER
-- ============================================================
local function CreateTabButton(name, order)
    local btn = Instance.new("TextButton")
    btn.Name = "Tab_" .. name
    btn.Size = UDim2.new(1, -16, 0, 34)
    btn.BackgroundColor3 = Theme.Card
    btn.BackgroundTransparency = 1
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Text = ""
    btn.LayoutOrder = order
    btn.Parent = TabList

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0, 16)
    indicator.Position = UDim2.new(0, 5, 0.5, 0)
    indicator.AnchorPoint = Vector2.new(0, 0.5)
    indicator.BackgroundColor3 = Theme.Accent
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn

    local indCorner = Instance.new("UICorner")
    indCorner.CornerRadius = UDim.new(1, 0)
    indCorner.Parent = indicator

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -14, 1, 0)
    label.Position = UDim2.new(0, 16, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.Font = FontMed
    label.TextSize = 13
    label.TextColor3 = Theme.TextDim
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = btn

    local data = { Button = btn, Label = label, Indicator = indicator, Active = false }

    data.Refresh = function()
        if data.Active then
            TweenService:Create(btn, TweenInfo.new(0.12), {
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 0,
            }):Play()
            label.TextColor3 = Theme.Text
            indicator.Visible = true
        else
            TweenService:Create(btn, TweenInfo.new(0.12), {
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 1,
            }):Play()
            label.TextColor3 = Theme.TextDim
            indicator.Visible = false
        end
    end

    btn.MouseEnter:Connect(function()
        if not data.Active then
            TweenService:Create(btn, TweenInfo.new(0.12), {
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 0.45,
            }):Play()
            label.TextColor3 = Theme.Text
        end
    end)

    btn.MouseLeave:Connect(function()
        if not data.Active then
            TweenService:Create(btn, TweenInfo.new(0.12), {
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 1,
            }):Play()
            label.TextColor3 = Theme.TextDim
        end
    end)

    return data
end

local TabButtons = {}
local TabContents = {}

for i, tabCfg in ipairs(Config.Tabs) do
    local data = CreateTabButton(tabCfg.Name, i)
    TabButtons[tabCfg.Name] = data

    local tabFrame = Instance.new("Frame")
    tabFrame.Name = tabCfg.Name .. "_Tab"
    tabFrame.Size = UDim2.new(1, -28, 0, 0)
    tabFrame.AutomaticSize = Enum.AutomaticSize.Y
    tabFrame.BackgroundTransparency = 1
    tabFrame.LayoutOrder = i
    tabFrame.Visible = false
    tabFrame.Parent = Content

    local tabLayout = Instance.new("UIListLayout")
    tabLayout.Padding = UDim.new(0, 12)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabFrame

    if tabCfg.Sections and #tabCfg.Sections > 0 then
        for s, sectionCfg in ipairs(tabCfg.Sections) do
            CreateSection(tabFrame, sectionCfg, s)
        end
    else
        local placeholder = Instance.new("Frame")
        placeholder.Size = UDim2.new(1, 0, 0, 72)
        placeholder.BackgroundColor3 = Theme.Card
        placeholder.BackgroundTransparency = 0.4
        placeholder.BorderSizePixel = 0
        placeholder.LayoutOrder = 1
        placeholder.Parent = tabFrame

        local phCorner = Instance.new("UICorner")
        phCorner.CornerRadius = UDim.new(0, 8)
        phCorner.Parent = placeholder

        local phStroke = Instance.new("UIStroke")
        phStroke.Color = Theme.CardBorder
        phStroke.Thickness = 1
        phStroke.Transparency = 0.5
        phStroke.Parent = placeholder

        local phLabel = Instance.new("TextLabel")
        phLabel.Size = UDim2.new(1, 0, 1, 0)
        phLabel.BackgroundTransparency = 1
        phLabel.Text = "No options in this tab yet."
        phLabel.Font = Font
        phLabel.TextSize = 12
        phLabel.TextColor3 = Theme.TextDim
        phLabel.Parent = placeholder
    end

    TabContents[tabCfg.Name] = tabFrame
end

-- ============================================================
--  TAB SELECTION
-- ============================================================
local function SelectTab(name)
    if not TabButtons[name] then return end
    for n, data in pairs(TabButtons) do
        data.Active = (n == name)
        data.Refresh()
    end
    for n, frame in pairs(TabContents) do
        frame.Visible = (n == name)
    end
end

for name, data in pairs(TabButtons) do
    data.Button.MouseButton1Click:Connect(function()
        SelectTab(name)
    end)
end

local defaultTab = Config.Tabs[1].Name
for _, tabCfg in ipairs(Config.Tabs) do
    if tabCfg.Sections and #tabCfg.Sections > 0 then
        defaultTab = tabCfg.Name
        break
    end
end
SelectTab(defaultTab)

UpdateActiveCount()

-- ============================================================
--  WINDOW DRAGGING
-- ============================================================
local dragging  = false
local dragInput = nil
local dragStart = nil
local startPos  = nil

local function BeginDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging  = true
        dragStart = input.Position
        startPos  = Window.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end

TitleBar.InputBegan:Connect(BeginDrag)
TitleLeft.InputBegan:Connect(BeginDrag)

TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and dragInput == input then
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- ============================================================
--  MINIMIZE / CLOSE
-- ============================================================
local minimized = false

local function SetMinimized(state)
    minimized = state
    if minimized then
        Body.Visible = false
        TweenService:Create(Window, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, WIN_W, 0, 44),
        }):Play()
    else
        Body.Visible = true
        TweenService:Create(Window, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, WIN_W, 0, WIN_H),
        }):Play()
    end
end

MinimizeBtn.MouseButton1Click:Connect(function()
    SetMinimized(not minimized)
end)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

-- ============================================================
--  KEYBIND — RightShift shows / hides the hub
-- ============================================================
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        ScreenGui.Enabled = not ScreenGui.Enabled
    end
end)
