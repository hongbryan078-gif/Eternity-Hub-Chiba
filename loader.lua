-- ================= USER SETTINGS =================
local script_key = "" -- leave empty to use popup
-- =================================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local BACKEND_URL = "https://script.google.com/macros/s/AKfycbwWH1B0VpVH270Q6PrG5wMJlnVbU1YZx81G9Cisvy8UPkdbaM-L_Kmv2zSVFjlz1t5o/exec"
local KEY_FILE = "eternity_key.txt"

local function urlEncode(str)
    str = tostring(str)
    return (str:gsub("([^%w%-_%.~])", function(c)
        return string.format("%%%02X", string.byte(c))
    end))
end

local function getHWID()
    if syn and syn.get_hwid then return syn.get_hwid() end
    if gethwid then return gethwid() end
    if krnl_gethwid then return krnl_gethwid() end
    local ok, id = pcall(function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    return ok and id or "unknown_pc"
end

local function getExecutor()
    if identifyexecutor then
        local ok, name = pcall(identifyexecutor)
        if ok and name then return tostring(name) end
    end
    return "Unknown"
end

local function SaveKey(key)
    if writefile then pcall(writefile, KEY_FILE, key) end
end

local function LoadSavedKey()
    if isfile and readfile and isfile(KEY_FILE) then
        local ok, key = pcall(readfile, KEY_FILE)
        if ok and type(key) == "string" then return key:gsub("%s+", "") end
    end
    return nil
end

local function HttpGetRaw(url)
    if request then
        local ok, res = pcall(function()
            return request({ Url = url, Method = "GET" })
        end)
        if ok and res and type(res.Body) == "string" then return res.Body end
    end
    if syn and syn.request then
        local ok, res = pcall(function()
            return syn.request({ Url = url, Method = "GET" })
        end)
        if ok and res and type(res.Body) == "string" then return res.Body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" then return body end
    return nil
end

local function RunHub(key)
    local hwid = getHWID()
    local executor = getExecutor()
    local url = BACKEND_URL
        .. "?key=" .. urlEncode(key)
        .. "&hwid=" .. urlEncode(hwid)
        .. "&executor=" .. urlEncode(executor)
        .. "&placeId=" .. urlEncode(tostring(game.PlaceId))
        .. "&gameId=" .. urlEncode(tostring(game.GameId))

    local src = HttpGetRaw(url)
    if not src or src == "" then
        return false, "Failed to connect to server"
    end

    if src:sub(1, 1) == "{" then
        return false, "Server returned JSON instead of script"
    end

    if src:find("Invalid key") or src:find("Key locked") or src:find("Key expired")
        or src:find("Missing key") or src:find("Unsupported Game") or src:find("Error decoding")
        or src:find("Wrong admin") then
        return false, src
    end

    local fn, err = loadstring(src)
    if not fn then
        return false, "Compile error: " .. tostring(err)
    end
    local ok, runErr = pcall(fn)
    if not ok then
        return false, "Runtime error: " .. tostring(runErr)
    end
    return true
end

local function ShowUnsupported(msg)
    local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "EternityUnsupported"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000
    local ok = pcall(function() gui.Parent = parentGui end)
    if not ok or not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 420, 0, 130)
    frame.Position = UDim2.new(0.5, -210, 0.5, -65)
    frame.BackgroundColor3 = Color3.fromRGB(17, 17, 19)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = frame
    local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(255, 86, 96); stroke.Thickness = 1; stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -32, 0, 30); title.Position = UDim2.new(0, 16, 0, 14); title.BackgroundTransparency = 1
    title.Text = "ETERNITY - GAME NOT SUPPORTED"; title.Font = Enum.Font.GothamBold; title.TextSize = 14
    title.TextColor3 = Color3.fromRGB(255, 86, 96); title.TextXAlignment = Enum.TextXAlignment.Left; title.Parent = frame

    local desc = Instance.new("TextLabel")
    desc.Size = UDim2.new(1, -32, 0, 44); desc.Position = UDim2.new(0, 16, 0, 50); desc.BackgroundTransparency = 1
    desc.Text = msg or "This game is not supported yet."; desc.Font = Enum.Font.Gotham; desc.TextSize = 11
    desc.TextColor3 = Color3.fromRGB(200, 200, 210); desc.TextWrapped = true
    desc.TextXAlignment = Enum.TextXAlignment.Left; desc.TextYAlignment = Enum.TextYAlignment.Top; desc.Parent = frame

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 100, 0, 28); close.Position = UDim2.new(1, -116, 1, -40)
    close.BackgroundColor3 = Color3.fromRGB(90, 160, 255); close.Text = "OK"
    close.Font = Enum.Font.GothamBold; close.TextSize = 12; close.TextColor3 = Color3.new(1, 1, 1); close.Parent = frame
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 7); cc.Parent = close
    close.MouseButton1Click:Connect(function() gui:Destroy() end)
end

-- 1. script_key at top
if script_key and script_key ~= "" then
    local ok, err = RunHub(script_key)
    if ok then
        SaveKey(script_key)
        return
    elseif err and err:find("Unsupported Game") then
        ShowUnsupported(err)
        return
    end
end

-- 2. Auto-login with saved key
local saved = LoadSavedKey()
if saved and saved ~= "" then
    local ok, err = RunHub(saved)
    if ok then return end
    if err and err:find("Unsupported Game") then
        ShowUnsupported(err)
        return
    end
    -- If key invalid/expired/locked, fall through to UI
end

-- 3. Key Gate UI
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local gui = Instance.new("ScreenGui")
gui.Name = "EternityKeyGate"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
local okParent = pcall(function() gui.Parent = parentGui end)
if not okParent or not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 380, 0, 240)
Frame.Position = UDim2.new(0.5, -190, 0.5, -120)
Frame.BackgroundColor3 = Color3.fromRGB(17, 17, 19)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = gui
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = Frame
local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(42, 42, 48); stroke.Thickness = 1; stroke.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -32, 0, 28); Title.Position = UDim2.new(0, 16, 0, 12); Title.BackgroundTransparency = 1
Title.Text = "ETERNITY - ACTIVATE KEY"; Title.Font = Enum.Font.GothamBold; Title.TextSize = 14
Title.TextColor3 = Color3.fromRGB(238, 238, 242); Title.TextXAlignment = Enum.TextXAlignment.Left; Title.Parent = Frame

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -32, 0, 36); Status.Position = UDim2.new(0, 16, 0, 40); Status.BackgroundTransparency = 1
Status.Text = "Open a Discord ticket to buy a key."; Status.Font = Enum.Font.Gotham; Status.TextSize = 11
Status.TextColor3 = Color3.fromRGB(140, 140, 152); Status.TextWrapped = true
Status.TextXAlignment = Enum.TextXAlignment.Left; Status.TextYAlignment = Enum.TextYAlignment.Top; Status.Parent = Frame

local HwidBtn = Instance.new("TextButton")
HwidBtn.Size = UDim2.new(1, -32, 0, 30); HwidBtn.Position = UDim2.new(0, 16, 0, 78)
HwidBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55); HwidBtn.BorderSizePixel = 0
HwidBtn.Font = Enum.Font.GothamBold; HwidBtn.TextSize = 12; HwidBtn.TextColor3 = Color3.fromRGB(238, 238, 242)
HwidBtn.Text = "Copy My HWID (Send in Discord Ticket)"; HwidBtn.Parent = Frame
local hCorner = Instance.new("UICorner"); hCorner.CornerRadius = UDim.new(0, 8); hCorner.Parent = HwidBtn

local Input = Instance.new("TextBox")
Input.Size = UDim2.new(1, -32, 0, 32); Input.Position = UDim2.new(0, 16, 0, 116)
Input.BackgroundColor3 = Color3.fromRGB(24, 24, 28); Input.BorderSizePixel = 0
Input.Font = Enum.Font.GothamMedium; Input.TextSize = 12; Input.TextColor3 = Color3.fromRGB(238, 238, 242)
Input.PlaceholderText = "Paste your key here (ETRN-...)"; Input.PlaceholderColor3 = Color3.fromRGB(90, 90, 100)
Input.Text = ""; Input.ClearTextOnFocus = false; Input.Parent = Frame
local iCorner = Instance.new("UICorner"); iCorner.CornerRadius = UDim.new(0, 8); iCorner.Parent = Input

local ManualBtn = Instance.new("TextButton")
ManualBtn.Size = UDim2.new(1, -32, 0, 32); ManualBtn.Position = UDim2.new(0, 16, 0, 156)
ManualBtn.BackgroundColor3 = Color3.fromRGB(88, 220, 150); ManualBtn.BorderSizePixel = 0
ManualBtn.Font = Enum.Font.GothamBold; ManualBtn.TextSize = 13; ManualBtn.TextColor3 = Color3.fromRGB(17, 17, 19)
ManualBtn.Text = "Activate Key & Load Hub"; ManualBtn.Parent = Frame
local mCorner = Instance.new("UICorner"); mCorner.CornerRadius = UDim.new(0, 8); mCorner.Parent = ManualBtn

local BottomHint = Instance.new("TextLabel")
BottomHint.Size = UDim2.new(1, -32, 0, 16); BottomHint.Position = UDim2.new(0, 16, 0, 196); BottomHint.BackgroundTransparency = 1
BottomHint.Text = "Key locks to this PC automatically on first use."; BottomHint.Font = Enum.Font.Gotham
BottomHint.TextSize = 10; BottomHint.TextColor3 = Color3.fromRGB(110, 110, 120)
BottomHint.TextXAlignment = Enum.TextXAlignment.Center; BottomHint.Parent = Frame

local function setStatus(txt, color)
    Status.Text = txt
    Status.TextColor3 = color or Color3.fromRGB(140, 140, 152)
end

HwidBtn.MouseButton1Click:Connect(function()
    local hwid = getHWID()
    if setclipboard then pcall(setclipboard, hwid) end
    setStatus("HWID copied! Paste it in Discord ticket.", Color3.fromRGB(92, 162, 255))
end)

ManualBtn.MouseButton1Click:Connect(function()
    local key = Input.Text:gsub("%s+", "")
    if key == "" then setStatus("Paste a key first.", Color3.fromRGB(255, 100, 100)); return end
    setStatus("Validating key...", Color3.fromRGB(140, 140, 152))
    task.spawn(function()
        local ok, err = RunHub(key)
        if ok then
            SaveKey(key)
            setStatus("Valid! Loading Hub...", Color3.fromRGB(88, 220, 150))
            task.wait(0.2)
            gui:Destroy()
        else
            if err and err:find("Unsupported Game") then
                gui:Destroy()
                ShowUnsupported(err)
            else
                setStatus(err or "Invalid key", Color3.fromRGB(255, 100, 100))
            end
        end
    end)
end)
