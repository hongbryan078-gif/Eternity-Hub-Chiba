local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local HUB_URL = "https://raw.githubusercontent.com/hongbryan078-gif/Eternity-Hub-Chiba/main/eternity.lua"
local BACKEND_URL = "https://eternity-auth.hongbryan078.workers.dev"

-- 👇 PUT YOUR REAL LINKVERTISE SHORT LINK HERE 👇
local LINKVERTISE_LINK = "https://linkvertise.com/11514165/PQb3RFY7LfY8"

local KEY_FILE = "eternity_key.txt"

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
        if ok then return key:gsub("%s+", "") end
    end
    return nil
end

local function HttpGet(url)
    local ok, res = pcall(function()
        return game:HttpGet(url, true)
    end)
    if not ok or type(res) ~= "string" then return nil end
    local ok2, data = pcall(function() return HttpService:JSONDecode(res) end)
    return ok2 and data or nil
end

local function RunHub()
    local ok, err = pcall(function()
        local src = game:HttpGet(HUB_URL .. "?t=" .. os.time())
        assert(loadstring(src), "loadstring failed")()
    end)
    if not ok then warn("[Eternity] Hub load error: " .. tostring(err)) end
end

-- Auto-login with saved key
local saved = LoadSavedKey()
if saved then
    local hwid = getHWID()
    local url = BACKEND_URL .. "/api/validate?key=" .. HttpService:UrlEncode(saved) .. "&hwid=" .. HttpService:UrlEncode(hwid)
    local data = HttpGet(url)
    if data and data.ok then
        RunHub()
        return
    end
end

-- Key Gate UI
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
local gui = Instance.new("ScreenGui")
gui.Name = "EternityKeyGate"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
pcall(function() gui.Parent = parentGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 380, 0, 240)
Frame.Position = UDim2.new(0.5, -190, 0.5, -120)
Frame.BackgroundColor3 = Color3.fromRGB(17, 17, 19)
Frame.BorderSizePixel = 0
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
Title.Position = UDim2.new(0, 16, 0, 14)
Title.BackgroundTransparency = 1
Title.Text = "ETERNITY — GET 24H KEY"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextColor3 = Color3.fromRGB(238, 238, 242)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -32, 0, 18)
Status.Position = UDim2.new(0, 16, 0, 44)
Status.BackgroundTransparency = 1
Status.Text = "Step 1: Copy link, finish ad, copy key from page."
Status.Font = Enum.Font.Gotham
Status.TextSize = 11
Status.TextColor3 = Color3.fromRGB(140, 140, 152)
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Frame

local CopyBtn = Instance.new("TextButton")
CopyBtn.Size = UDim2.new(1, -32, 0, 34)
CopyBtn.Position = UDim2.new(0, 16, 0, 70)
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
Input.Position = UDim2.new(0, 16, 0, 114)
Input.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
Input.BorderSizePixel = 0
Input.Font = Enum.Font.GothamMedium
Input.TextSize = 12
Input.TextColor3 = Color3.fromRGB(238, 238, 242)
Input.PlaceholderText = "Paste key here (ETRN-...)"
Input.Text = ""
Input.Parent = Frame

local iCorner = Instance.new("UICorner")
iCorner.CornerRadius = UDim.new(0, 8)
iCorner.Parent = Input

local ManualBtn = Instance.new("TextButton")
ManualBtn.Size = UDim2.new(1, -32, 0, 34)
ManualBtn.Position = UDim2.new(0, 16, 0, 158)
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
        local url = BACKEND_URL .. "/api/validate?key=" .. HttpService:UrlEncode(key) .. "&hwid=" .. HttpService:UrlEncode(hwid)
        local data = HttpGet(url)
        if data and data.ok then
            SaveKey(key)
            setStatus("Valid! Loading Eternity Hub...", Color3.fromRGB(88, 220, 150))
            task.wait(0.5)
            gui:Destroy()
            RunHub()
        else
            setStatus((data and data.error) or "Invalid key", Color3.fromRGB(255, 100, 100))
        end
    end)
end)
