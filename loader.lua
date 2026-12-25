local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local HUB_URL = "https://raw.githubusercontent.com/hongbryan078-gif/Eternity-Hub-Chiba/main/eternity.lua"
local BACKEND_URL = "https://script.google.com/macros/s/AKfycbxQnewMY1ma1Uj5dGV8uhJtE-CbWpeogD95fKJuC6IhShCALiV7olbYT33YKlCreqeL/exec"
local LINKVERTISE_LINK = "https://link-center.net/11514165/PQb3RFY7LfY8"

local KEY_FILE = "eternity_key.txt"

-- Safe URL encoder (HttpService:UrlEncode does NOT exist in Roblox)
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

local function SaveKey(key)
    if writefile then pcall(writefile, KEY_FILE, key) end
end

local function LoadSavedKey()
    if isfile and readfile and isfile(KEY_FILE) then
        local ok, key = pcall(readfile, KEY_FILE)
        if ok and type(key) == "string" then
            return key:gsub("%s+", "")
        end
    end
    return nil
end

local function HttpGet(url)
    local headers = {
        ["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
        ["Accept"] = "application/json"
    }

    local function decode(body)
        if type(body) ~= "string" or body == "" then return nil end
        local ok, data = pcall(function()
            return HttpService:JSONDecode(body)
        end)
        if ok then return data end
        warn("[Eternity] JSON decode failed: " .. tostring(body))
        return nil
    end

    if request then
        local ok, res = pcall(function()
            return request({ Url = url, Method = "GET", Headers = headers })
        end)
        if ok and res and res.Body then
            local d = decode(res.Body)
            if d then return d end
        end
    end

    if syn and syn.request then
        local ok, res = pcall(function()
            return syn.request({ Url = url, Method = "GET", Headers = headers })
        end)
        if ok and res and res.Body then
            local d = decode(res.Body)
            if d then return d end
        end
    end

    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok then
        local d = decode(body)
        if d then return d end
    else
        warn("[Eternity] game:HttpGet failed: " .. tostring(body))
    end

    return nil
end

local function RunHub()
    local ok, err = pcall(function()
        local src = game:HttpGet(HUB_URL .. "?t=" .. os.time())
        assert(type(src) == "string" and #src > 0, "Empty hub source")
        local fn, compileErr = loadstring(src)
        assert(fn, "loadstring failed: " .. tostring(compileErr))
        fn()
    end)
    if not ok then
        warn("[Eternity] Hub load error: " .. tostring(err))
    end
end

-- Auto-login with saved key
local saved = LoadSavedKey()
if saved and saved ~= "" then
    local hwid = getHWID()
    local url = BACKEND_URL
        .. "/api/validate?key=" .. urlEncode(saved)
        .. "&hwid=" .. urlEncode(hwid)
    local data = HttpGet(url)
    if data and data.ok then
        RunHub()
        return
    end
end

-- Key UI
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local gui = Instance.new("ScreenGui")
gui.Name = "EternityKeyGate"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000

local okParent = pcall(function() gui.Parent = parentGui end)
if not okParent or not gui.Parent then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 380, 0, 235)
Frame.Position = UDim2.new(0.5, -190, 0.5, -117)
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
Title.Text = "ETERNITY - GET 24H KEY"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextColor3 = Color3.fromRGB(238, 238, 242)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -32, 0, 18)
Status.Position = UDim2.new(0, 16, 0, 40)
Status.BackgroundTransparency = 1
Status.Text = "Step 1: Copy link, finish ad, copy key from page."
Status.Font = Enum.Font.Gotham
Status.TextSize = 11
Status.TextColor3 = Color3.fromRGB(140, 140, 152)
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Frame

local CopyBtn = Instance.new("TextButton")
CopyBtn.Size = UDim2.new(1, -32, 0, 34)
CopyBtn.Position = UDim2.new(0, 16, 0, 66)
CopyBtn.BackgroundColor3 = Color3.fromRGB(92, 162, 255)
CopyBtn.BorderSizePixel = 0
CopyBtn.Font = Enum.Font.GothamBold
CopyBtn.TextSize = 13
CopyBtn.TextColor3 = Color3.new(1, 1, 1)
CopyBtn.Text = "Copy Linkvertise Ad Link"
CopyBtn.Parent = Frame

local cCorner = Instance.new("UICorner")
cCorner.CornerRadius = UDim.new(0, 8)
cCorner.Parent = CopyBtn

local Input = Instance.new("TextBox")
Input.Size = UDim2.new(1, -32, 0, 34)
Input.Position = UDim2.new(0, 16, 0, 108)
Input.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
Input.BorderSizePixel = 0
Input.Font = Enum.Font.GothamMedium
Input.TextSize = 12
Input.TextColor3 = Color3.fromRGB(238, 238, 242)
Input.PlaceholderText = "Paste key here (ETRN-...)"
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
ManualBtn.Position = UDim2.new(0, 16, 0, 150)
ManualBtn.BackgroundColor3 = Color3.fromRGB(88, 220, 150)
ManualBtn.BorderSizePixel = 0
ManualBtn.Font = Enum.Font.GothamBold
ManualBtn.TextSize = 13
ManualBtn.TextColor3 = Color3.fromRGB(17, 17, 19)
ManualBtn.Text = "Validate Key & Load Hub"
ManualBtn.Parent = Frame

local mCorner = Instance.new("UICorner")
mCorner.CornerRadius = UDim.new(0, 8)
mCorner.Parent = ManualBtn

local BottomHint = Instance.new("TextLabel")
BottomHint.Size = UDim2.new(1, -32, 0, 16)
BottomHint.Position = UDim2.new(0, 16, 0, 192)
BottomHint.BackgroundTransparency = 1
BottomHint.Text = "Key expires after 24h and locks to your PC."
BottomHint.Font = Enum.Font.Gotham
BottomHint.TextSize = 10
BottomHint.TextColor3 = Color3.fromRGB(110, 110, 120)
BottomHint.TextXAlignment = Enum.TextXAlignment.Center
BottomHint.Parent = Frame

local function setStatus(txt, color)
    Status.Text = txt
    Status.TextColor3 = color or Color3.fromRGB(140, 140, 152)
end

CopyBtn.MouseButton1Click:Connect(function()
    if setclipboard then pcall(setclipboard, LINKVERTISE_LINK) end
    setStatus("Link copied! Finish ad, copy key, paste below.", Color3.fromRGB(92, 162, 255))
    Input:CaptureFocus()
end)

ManualBtn.MouseButton1Click:Connect(function()
    local key = Input.Text:gsub("%s+", "")
    if key == "" then
        setStatus("Paste a key first.", Color3.fromRGB(255, 100, 100))
        return
    end

    setStatus("Validating key...", Color3.fromRGB(140, 140, 152))

    task.spawn(function()
        local hwid = getHWID()
        local url = BACKEND_URL
            .. "/api/validate?key=" .. urlEncode(key)
            .. "&hwid=" .. urlEncode(hwid)

        local data = HttpGet(url)

        if data and data.ok then
            SaveKey(key)
            setStatus("Valid! Loading Eternity Hub...", Color3.fromRGB(88, 220, 150))
            task.wait(0.5)
            gui:Destroy()
            RunHub()
        else
            local err = (data and data.error) or "HTTP error - check console"
            setStatus(err, Color3.fromRGB(255, 100, 100))
        end
    end)
end)

Input.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        ManualBtn:Fire("MouseButton1Click")
    end
end)
