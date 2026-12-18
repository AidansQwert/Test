// src/script.js — HUB CORE (nama file wajib tetap script.js)
const SCRIPT = `--[[ SanHub Universal v1.0.0 | hub core | Delta ]]
-- Loader resmi: /raw?key=...&hwid=...  (key sudah divalidasi server)
-- Modul per-game: src/games/.lua  -> kontrak: return { Name=..., Features={...} }

if getgenv().__SANHUB_RUNNING and getgenv().__SANHUB and getgenv().__SANHUB.unload then
    pcall(getgenv().__SANHUB.unload)
end
getgenv().__SANHUB_RUNNING = true

local VERSION = "1.0.0"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TPS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local RAW = "https://raw.githubusercontent.com/AidansQwert/Test/main/src/games/"
local MIRROR = "https://cdn.jsdelivr.net/gh/AidansQwert/Test@main/src/games/"
local UI_SRC = {
    "https://raw.githubusercontent.com/shlexware/Rayfield/main/source",
    "https://raw.githubusercontent.com/ro0ti/Roblox-Scripting-UI/main/Rayfield%20Lib/Rayfield%20Lib%20Source.lua",
}

local Games = {
    [2753915549]  = { name = "Blox Fruits",      file = "blox-fruits" },
    [4442272183]  = { name = "Blox Fruits",      file = "blox-fruits" },
    [7449423635]  = { name = "Blox Fruits",      file = "blox-fruits" },
    [8737899170]  = { name = "Pet Simulator 99", file = "pet-sim-99" },
    [126884695634066] = { name = "Grow a Garden", file = "grow-a-garden" },
    [109983668079237] = { name = "Steal a Brainrot", file = "steal-a-brainrot" },
    [15532962292] = { name = "Sol's RNG",        file = "sol-rng" },
    [142823291]   = { name = "Murder Mystery 2", file = "mm2" },
}

local Hints = {
    ["blox fruits"] = "blox-fruits", ["grow a garden"] = "grow-a-garden",
    ["steal a brainrot"] = "steal-a-brainrot", ["pet simulator"] = "pet-sim-99",
    ["sol's rng"] = "sol-rng", ["sol rng"] = "sol-rng",
    ["murder mystery"] = "mm2", ["mm2"] = "mm2",
}

local Rayfield
local conns = {}

local function track(c) table.insert(conns, c) return c end

local util = {}
function util.http(url)
    local ok, res = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(res) == "string" and #res > 80 then return res end
    return nil
end
function util.notify(title, text)
    if Rayfield then pcall(function() Rayfield:Notify(title, text, 4483362458) end) end
end
function util.findRemote(pattern)
    local p = pattern:lower()
    for _, d in ipairs(RS:GetDescendants()) do
        if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and d.Name:lower():find(p, 1, true) then
            return d
        end
    end
end
function util.dumpRemotes()
    local n = 0
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            n += 1
            if n <= 250 then print("[SanHub] " .. d:GetFullName()) end
        end
    end
    util.notify("Remote Dump", n .. " remote dicetak ke console")
end
function util.hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
function util.tp(pos)
    local h = util.hrp()
    if h then h.CFrame = CFrame.new(pos) end
end

--================ ESP ================--
local ESP = { on = false, hl = true, tag = true, team = false, maxd = 2500, objs = {},
              fill = Color3.fromRGB(255, 60, 60), text = Color3.fromRGB(255, 255, 255) }

function ESP.clearOne(p)
    local o = ESP.objs[p]
    if not o then return end
    if o.h then o.h:Destroy() end
    if o.bb then o.bb:Destroy() end
    ESP.objs[p] = nil
end
function ESP.clearAll()
    for p in pairs(ESP.objs) do ESP.clearOne(p) end
end
function ESP.add(p)
    if p == LP or not ESP.on then return end
    if ESP.team and LP.Team and p.Team == LP.Team then return end
    local c = p.Character
    local head = c and c:FindFirstChild("Head")
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    if not head or not hrp then return end
    ESP.clearOne(p)
    local rec = {}
    if ESP.hl then
        local h = Instance.new("Highlight")
        h.FillColor = ESP.fill
        h.FillTransparency = 0.6
        h.OutlineColor = Color3.new(1, 1, 1)
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = c
        h.Parent = c
        rec.h = h
    end
    if ESP.tag then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 140, 0, 34)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.Parent = c
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3 = ESP.text
        lbl.TextStrokeTransparency = 0
        lbl.TextScaled = true
        lbl.Text = p.Name
        lbl.Parent = bb
        rec.bb = bb
        rec.lbl = lbl
    end
    ESP.objs[p] = rec
end
function ESP.refresh()
    ESP.clearAll()
    if not ESP.on then return end
    for _, p in ipairs(Players:GetPlayers()) do task.spawn(ESP.add, p) end
end
function ESP.hook(p)
    track(p.CharacterAdded:Connect(function()
        ESP.clearOne(p)
        task.wait(0.35)
        ESP.add(p)
    end))
    track(p.CharacterRemoving:Connect(function() ESP.clearOne(p) end))
end

for _, p in ipairs(Players:GetPlayers()) do ESP.hook(p) end
track(Players.PlayerAdded:Connect(ESP.hook))
track(Players.PlayerRemoving:Connect(ESP.clearOne))

track(RunService.RenderStepped:Connect(function()
    if not ESP.on then return end
    local me = util.hrp()
    if not me then return end
    for p, o in pairs(ESP.objs) do
        local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            local d = (hrp.Position - me.Position).Magnitude
            local ok = d <= ESP.maxd
            if o.h then o.h.Enabled = ok end
            if o.bb then
                o.bb.Enabled = ok
                if o.lbl and ok then o.lbl.Text = p.Name .. " [" .. math.floor(d) .. "]" end
            end
        end
    end
end))

--================ AIMBOT (flat) ================--
local Aim = { on = false, team = true, fov = 130, smooth = 0.28, mode = "Camera" }

local function aimTarget()
    local mp = UIS:GetMouseLocation()
    local best, bd = nil, Aim.fov
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local part = p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
            if hum and part and hum.Health > 0 and not (Aim.team and LP.Team and p.Team == LP.Team) then
                local sp, on = Cam:WorldToViewportPoint(part.Position)
                if on then
                    local d = (Vector2.new(sp.X, sp.Y) - mp).Magnitude
                    if d < bd then bd, best = d, part end
                end
            end
        end
    end
    return best
end

track(RunService.RenderStepped:Connect(function()
    if not Aim.on then return end
    local t = aimTarget()
    if not t then return end
    if Aim.mode == "Mouse" and mousemoverel then
        local sp = Cam:WorldToViewportPoint(t.Position)
        local mp = UIS:GetMouseLocation()
        mousemoverel((sp.X - mp.X) * Aim.smooth, (sp.Y - mp.Y) * Aim.smooth)
    else
        local goal = CFrame.new(Cam.CFrame.Position, t.Position)
        Cam.CFrame = Cam.CFrame:Lerp(goal, Aim.smooth)
    end
end))

--================ MOVEMENT ================--
local Move = { fly = false, speed = 32, jump = 55, infjump = false, noclip = false, bv = nil }

local function flyStop()
    if Move.bv then Move.bv:Destroy() Move.bv = nil end
    if Move.bg then Move.bg:Destroy() Move.bg = nil end
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

track(RunService.RenderStepped:Connect(function()
    if not Move.fly then return end
    local hrp = util.hrp()
    if not hrp then return end
    if not Move.bv or Move.bv.Parent ~= hrp then
        flyStop()
        Move.bv = Instance.new("BodyVelocity")
        Move.bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        Move.bv.Velocity = Vector3.zero
        Move.bv.Parent = hrp
    end
    local dir = Vector3.zero
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum and hum.MoveDirection.Magnitude > 0 then dir += hum.MoveDirection end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir += Vector3.new(0, -1, 0) end
    Move.bv.Velocity = dir * Move.speed
end))

track(UIS.JumpRequest:Connect(function()
    if not Move.infjump then return end
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

track(RunService.Stepped:Connect(function()
    if not Move.noclip or not LP.Character then return end
    for _, d in ipairs(LP.Character:GetDescendants()) do
        if d:IsA("BasePart") then d.CanCollide = false end
    end
end))

--================ MISC ================--
local Misc = { fb = false, afk = false, old = {} }

function Misc.fullbright(v)
    if v then
        Misc.old = { b = Lighting.Brightness, a = Lighting.Ambient, o = Lighting.OutdoorAmbient, c = Lighting.ClockTime }
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.ClockTime = 14
    else
        Lighting.Brightness = Misc.old.b or 2
        Lighting.Ambient = Misc.old.a or Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Misc.old.o or Color3.fromRGB(128, 128, 128)
        Lighting.ClockTime = Misc.old.c or 14
    end
end

function Misc.antiAfk(v)
    if not v then return end
    local vu = game:GetService("VirtualUser")
    track(LP.Idled:Connect(function()
        vu:CaptureController()
        vu:ClickButton2(Vector2.zero)
    end))
end

function Misc.spamPrompt(v)
    Misc.promptOn = v
    if not v then return end
    task.spawn(function()
        while Misc.promptOn do
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("ProximityPrompt") and d.Enabled then
                    pcall(fireproximityprompt, d)
                end
            end
            task.wait(0.4)
        end
    end)
end

--================ UI ================--
local function loadLibrary()
    for _, url in ipairs(UI_SRC) do
        local src = util.http(url)
        if src then
            local fn = loadstring(src)
            if fn then
                local ok, lib = pcall(fn)
                if ok and type(lib) == "table" then return lib end
            end
        end
    end
end

local function renderFeatures(tab, list)
    for _, f in ipairs(list) do
        local cb = f.Handler
        local safe = function(...)
            if not cb then return end
            local ok, err = pcall(cb, ...)
            if not ok then warn("[SanHub] " .. tostring(err)) end
        end
        if f.Type == "Toggle" then
            tab:CreateToggle({ Name = f.Name, CurrentValue = f.Default or false, Flag = f.Flag, Callback = safe })
        elseif f.Type == "Button" then
            tab:CreateButton({ Name = f.Name, Callback = safe })
        elseif f.Type == "Slider" then
            tab:CreateSlider({ Name = f.Name, Range = f.Range or {0, 100}, Increment = f.Inc or 1,
                Suffix = f.Suffix or "", CurrentValue = f.Default or 0, Flag = f.Flag, Callback = safe })
        elseif f.Type == "Dropdown" then
            tab:CreateDropdown({ Name = f.Name, Options = f.Options or {}, CurrentOption = f.Default,
                Flag = f.Flag, Callback = safe })
        elseif f.Type == "Label" then
            tab:CreateLabel(f.Name)
        elseif f.Type == "Paragraph" then
            tab:CreateParagraph({ Title = f.Name, Content = f.Content or "" })
        end
    end
end

--================ DETEKSI & MODUL ================--
local function detect()
    local byId = Games[game.PlaceId] or Games[game.GameId]
    if byId then return byId.name, byId.file end
    local n = game.Name:lower()
    for hint, file in pairs(Hints) do
        if n:find(hint, 1, true) then return game.Name, file end
    end
    return nil, nil
end

local function loadModule(slug)
    for _, base in ipairs({ RAW, MIRROR }) do
        local src = util.http(base .. slug .. ".lua")
        if src then
            local fn = loadstring(src)
            if fn then
                local ok, mod = pcall(fn)
                if ok and type(mod) == "table" and type(mod.Features) == "table" then return mod end
                warn("[SanHub] modul gagal: " .. tostring(mod))
            end
        end
    end
end

--================ MAIN ================--
local function main()
    getgenv().SecureMode = true
    Rayfield = loadLibrary()
    if not Rayfield then
        return warn("[SanHub] UI library gagal dimuat")
    end

    local gname, gfile = detect()
    local title = gname and ("SanHub | " .. gname) or "SanHub Universal"

    local Window = Rayfield:CreateWindow({
        Name = title,
        LoadingTitle = "SanHub Universal",
        LoadingSubtitle = "v" .. VERSION,
        ConfigurationSaving = { Enabled = true, FolderName = "SanHub", FileName = gfile or "universal" },
        KeySystem = false,
    })

    local Uni = Window:CreateTab("Universal", 4483362458)
    local Tools = Window:CreateTab("Tools", 4483362458)

    local vis = Uni:CreateSection("Visual")
    renderFeatures(vis, {
        { Type = "Toggle", Name = "ESP", Flag = "esp", Callback = function(v) ESP.on = v ESP.refresh() end },
        { Type = "Toggle", Name = "Highlight", Default = true, Flag = "esp_hl", Callback = function(v) ESP.hl = v ESP.refresh() end },
        { Type = "Toggle", Name = "Nametag + Distance", Default = true, Flag = "esp_tag", Callback = function(v) ESP.tag = v ESP.refresh() end },
        { Type = "Toggle", Name = "Team Check", Default = false, Flag = "esp_team", Callback = function(v) ESP.team = v ESP.refresh() end },
        { Type = "Slider", Name = "Max Distance", Range = { 100, 20000 }, Inc = 100, Default = 2500, Suffix = " studs", Flag = "esp_d", Callback = function(v) ESP.maxd = v end },
        { Type = "Toggle", Name = "Fullbright", Flag = "fb", Callback = function(v) Misc.fullbright(v) end },
    })

    local combat = Uni:CreateSection("Combat")
    renderFeatures(combat, {
        { Type = "Toggle", Name = "Aimbot (flat)", Flag = "aim", Callback = function(v) Aim.on = v end },
        { Type = "Dropdown", Name = "Mode", Options = { "Camera", "Mouse" }, Default = "Camera", Flag = "aim_mode", Callback = function(v) Aim.mode = v end },
        { Type = "Slider", Name = "FOV", Range = { 20, 600 }, Inc = 10, Default = 130, Suffix = " px", Flag = "aim_fov", Callback = function(v) Aim.fov = v end },
        { Type = "Slider", Name = "Smooth", Range = { 0.05, 1 }, Inc = 0.01, Default = 0.28, Flag = "aim_sm", Callback = function(v) Aim.smooth = v end },
        { Type = "Toggle", Name = "Team Check", Default = true, Flag = "aim_team", Callback = function(v) Aim.team = v end },
    })

    local mv = Uni:CreateSection("Movement")
    renderFeatures(mv, {
        { Type = "Toggle", Name = "Fly", Flag = "fly", Callback = function(v) Move.fly = v if not v then flyStop() end end },
        { Type = "Slider", Name = "Fly Speed", Range = { 10, 400 }, Inc = 5, Default = 80, Flag = "fly_s", Callback = function(v) Move.speed = v end },
        { Type = "Slider", Name = "WalkSpeed", Range = { 16, 400 }, Inc = 1, Default = 32, Flag = "ws", Callback = function(v)
            Move.speed = v
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = v end
        end },
        { Type = "Toggle", Name = "Infinite Jump", Flag = "infj", Callback = function(v) Move.infjump = v end },
        { Type = "Toggle", Name = "Noclip", Flag = "nc", Callback = function(v) Move.noclip = v end },
    })

    local tp = Tools:CreateSection("Teleport")
    local function playerList()
        local o = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then table.insert(o, p.Name) end
        end
        return o
    end
    renderFeatures(tp, {
        { Type = "Dropdown", Name = "Player", Options = playerList(), Flag = "tp_p", Callback = function(v) Misc.tpName = v end },
        { Type = "Button", Name = "Teleport ke Player", Callback = function()
            local p = Misc.tpName and Players:FindFirstChild(Misc.tpName)
            local hrp = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if hrp then util.tp(hrp.Position + Vector3.new(0, 3, 0)) else util.notify("Teleport", "Player nggak ada") end
        end },
        { Type = "Button", Name = "Refresh List", Callback = function() util.notify("Teleport", "List di-refresh, buka dropdown lagi") end },
    })

    local dg = Tools:CreateSection("Diagnostic")
    renderFeatures(dg, {
        { Type = "Toggle", Name = "Auto Fire ProximityPrompt", Flag = "prompt", Callback = function(v) Misc.spamPrompt(v) end },
        { Type = "Button", Name = "Dump Semua Remote (console)", Callback = function() util.dumpRemotes() end },
        { Type = "Input", Name = "Fire Remote (nama)", Callback = function() end },
        { Type = "Button", Name = "Server Hop", Callback = function()
            pcall(function()
                local ok, list = pcall(function()
                    return game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100")
                end)
                local data = ok and game:GetService("HttpService"):JSONDecode(list) or nil
                local pick
                for _, s in ipairs(data and data.data or {}) do
                    if s.playing < s.maxPlayers then pick = s.id break end
                end
                if pick then TPS:TeleportToPlaceInstance(game.PlaceId, pick, LP)
                else TPS:Teleport(game.PlaceId, LP) end
            end)
        end },
        { Type = "Button", Name = "Unload", Callback = function() getgenv().__SANHUB.unload() end },
    })

    if gfile then
        local GameTab = Window:CreateTab(gname, 4483362458)
        local mod = loadModule(gfile)
        if mod then
            local sec = GameTab:CreateSection(mod.Name or gname)
            renderFeatures(sec, mod.Features)
            util.notify("SanHub", "Modul " .. (mod.Name or gname) .. " dimuat")
        else
            GameTab:CreateParagraph({ Title = "Modul belum tersedia",
                Content = "Game terdeteksi (" .. gname .. ") tapi src/games/" .. gfile .. ".lua nggak ketemu. Pakai tab Universal + Tools." })
        end
    else
        local GT = Window:CreateTab("Game", 4483362458)
        GT:CreateParagraph({ Title = "Game nggak dikenali",
            Content = "PlaceId: " .. game.PlaceId .. " | Nama: " .. game.Name .. ". Tambahin PlaceId-nya ke registry di src/script.js." })
    end

    Window:CreateTab("Info", 4483362458):CreateParagraph({
        Title = "SanHub v" .. VERSION,
        Content = "Deteksi: " .. game.PlaceId .. " / " .. game.Name .. ". Fitur per-game spekulatif, kalau nggak ngefek pakai Dump Remote lalu laporin nama remote-nya.",
    })

    util.notify("SanHub", "Loaded v" .. VERSION)
end

--================ UNLOAD ================--
local function unload()
    ESP.clearAll()
    flyStop()
    Misc.promptOn = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    if Rayfield then pcall(function() Rayfield:Destroy() end) end
    getgenv().__SANHUB_RUNNING = false
    print("[SanHub] unloaded")
end

getgenv().__SANHUB = { util = util, unload = unload, version = VERSION }

local ok, err = pcall(main)
if not ok then
    warn("[SanHub] fatal: " .. tostring(err))
    unload()
end
`;

export default SCRIPT;
