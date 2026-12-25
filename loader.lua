-- ================= USER SETTINGS =================
local script_key = ""
-- =================================================

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local BACKEND_URL = "https://script.google.com/macros/s/AKfycbxZgvprcJwdnr_iLxcZTDXnayJ-FpOlMWCjeRLvZpyNx8lH6hiO9w-UbRn9X7d74j1z/exec"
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

local function HttpGetJSON(url)
    local body = HttpGetRaw(url)
    if not body or body == "" then return nil end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    return ok and data or nil
end

local function ValidateKey(key)
    local hwid = getHWID()
    local executor = getExecutor()
    local url = BACKEND_URL
        .. "?route=validate&key=" .. urlEncode(key)
        .. "&hwid=" .. urlEncode(hwid)
        .. "&executor=" .. urlEncode(executor)
    return HttpGetJSON(url)
end

local function RunHub(key)
    local hwid = getHWID()
    local url = BACKEND_URL
        .. "?route=getscript&key=" .. urlEncode(key)
        .. "&hwid=" .. urlEncode(hwid)

    local src = HttpGetRaw(url)
    if not src or src == "" then
        warn("[Eternity] Failed to download hub script")
        return false, "Failed to download script"
    end

    if src:sub(1, 1) == "{" or src:find("Invalid key") or src:find("Key locked")
        or src:find("Key expired") or src:find("Missing key") or src:find("Wrong admin") then
        warn("[Eternity] Auth/script error: " .. src)
        return false, "Google returned error: " .. src:sub(1, 80)
    end

    local fn, err = loadstring(src)
    if not fn then
        warn("[Eternity] loadstring error: " .. tostring(err))
        return false, "Lua compile error"
    end

    local ok, runErr = pcall(fn)
    if not ok then
        warn("[Eternity] runtime error: " .. tostring(runErr))
        return false, "Runtime error: " .. tostring(runErr)
    end
    return true
end

-- 1. script_key at top
if script_key and script_key ~= "" then
    local data = ValidateKey(script_key)
    if data and data.ok then
        local ok = RunHub(script_key)
        if ok then
            SaveKey(script_key)
            return
        end
    end
end

-- 2. Auto-login with saved key
local saved = LoadSavedKey()
if saved and saved ~= "" then
    local data = ValidateKey(saved)
    if data and data.ok then
        local ok = RunHub(saved)
        if ok then
            return
        else
            if delfile then pcall(delfile, KEY_FILE) end
        end
    end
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

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = Frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(42, 42, 48)
stroke.Thickness = 1
stroke.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -32, 0, 28)
Title.Position = UDim2.new(0, 16, 0, 12)
Title.BackgroundTransparency = 1
Title.Text = "ETERNITY - ACTIVATE KEY"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextColor3 = Color3.fromRGB(238, 238, 242)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -32, 0, 18)
Status.Position = UDim2.new(0, 16, 0, 40)
Status.BackgroundTransparency = 1
Status.Text = "Open a Discord ticket to buy a key."
Status.Font = Enum.Font.Gotham
Status.TextSize = 11
Status.TextColor3 = Color3.fromRGB(140, 140, 152)
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Frame

local HwidBtn = Instance.new("TextButton")
HwidBtn.Size = UDim2.new(1, -32, 0, 34)
HwidBtn.Position = UDim2.new(0, 16, 0, 66)
HwidBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
HwidBtn.BorderSizePixel = 0
HwidBtn.Font = Enum.Font.GothamBold
HwidBtn.TextSize = 13
HwidBtn.TextColor3 = Color3.fromRGB(238, 238, 242)
HwidBtn.Text = "Copy My HWID (Send in Discord Ticket)"
HwidBtn.Parent = Frame
local hCorner = Instance.new("UICorner")
hCorner.CornerRadius = UDim.new(0, 8)
hCorner.Parent = HwidBtn

local Input = Instance.new("TextBox")
Input.Size = UDim2.new(1, -32, 0, 34)
Input.Position = UDim2.new(0, 16, 0, 110)
Input.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
Input.BorderSizePixel = 0
Input.Font = Enum.Font.GothamMedium
Input.TextSize = 12
Input.TextColor3 = Color3.fromRGB(238, 238, 242)
Input.PlaceholderText = "Paste your key here (ETRN-...)"
Input.PlaceholderColor3 = Color3.fromRGB(90, 90, 100)
Input.Text = ""
Input.ClearTextOnFocus = false
Input.Parent = Frame
local iCorner = Instance.new("UICorner")
iCorner.CornerRadius = UDim.new(0, 8)
iCorner.Parent = Input

local iStroke = Instance.new("UIStroke")
iStroke.Color = Color3.fromRGB(42, 42, 48)
iStroke.Thickness = 1
iStroke.Parent = Input

local ManualBtn = Instance.new("TextButton")
ManualBtn.Size = UDim2.new(1, -32, 0, 34)
ManualBtn.Position = UDim2.new(0, 16, 0, 154)
ManualBtn.BackgroundColor3 = Color3.fromRGB(88, 220, 150)
ManualBtn.BorderSizePixel = 0
ManualBtn.Font = Enum.Font.GothamBold
ManualBtn.TextSize = 13
ManualBtn.TextColor3 = Color3.fromRGB(17, 17, 19)
ManualBtn.Text = "Activate Key & Load Hub"
ManualBtn.Parent = Frame
local mCorner = Instance.new("UICorner")
mCorner.CornerRadius = UDim.new(0, 8)
mCorner.Parent = ManualBtn

local BottomHint = Instance.new("TextLabel")
BottomHint.Size = UDim2.new(1, -32, 0, 16)
BottomHint.Position = UDim2.new(0, 16, 0, 196)
BottomHint.BackgroundTransparency = 1
BottomHint.Text = "Key locks to this PC automatically on first use."
BottomHint.Font = Enum.Font.Gotham
BottomHint.TextSize = 10
BottomHint.TextColor3 = Color3.fromRGB(110, 110, 120)
BottomHint.TextXAlignment = Enum.TextXAlignment.Center
BottomHint.Parent = Frame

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
    if key == "" then
        setStatus("Paste a key first.", Color3.fromRGB(255, 100, 100))
        return
    end
    setStatus("Validating key...", Color3.fromRGB(140, 140, 152))
    task.spawn(function()
        local data = ValidateKey(key)
        if data and data.ok then
            setStatus("Valid! Loading Eternity Hub...", Color3.fromRGB(88, 220, 150))
            task.wait(0.3)
            local ok, err = RunHub(key)
            if ok then
                SaveKey(key)
                gui:Destroy()
            else
                setStatus(err or "Hub failed to load", Color3.fromRGB(255, 100, 100))
            end
        else
            setStatus((data and data.error) or "Connection error", Color3.fromRGB(255, 100, 100))
        end
    end)
end)
