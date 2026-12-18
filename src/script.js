const SCRIPT = `--[[ SanHub v3.0.0 | single file | Delta ]]
-- Universal (ESP/aim/movement/safety) jalan di SEMUA game.
-- Fitur per-game ada di tabel Games di bawah (kind: prompt / remote / tp / info).

if getgenv().__SANHUB_RUNNING and getgenv().__SANHUB and getgenv().__SANHUB.unload then
    pcall(getgenv().__SANHUB.unload)
end
getgenv().__SANHUB_RUNNING = true

local VERSION = "3.0.0"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TPS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

local GH = "https://raw.githubusercontent.com/ro0ti/Roblox-Scripting-UI/main/"
local UI_SRC = {
    { url = GH .. "Akiri%20Lib/Akiri%20Lib%20Source.lua", style = "akiri" },
    { url = GH .. "Rayfield%20Lib/Rayfield%20Lib%20Source.lua", style = "rayfield" },
    { url = "https://raw.githubusercontent.com/shlexware/Rayfield/main/source", style = "rayfield" },
}

local Games = {
    [4924922222] = { name = "Brookhaven", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [606849621]  = { name = "Jailbreak", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.4 } } },
    [286090429]  = { name = "Arsenal", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.4 } } },
    [292439477]  = { name = "Phantom Forces", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [189707]     = { name = "Natural Disaster Survival", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [192800]     = { name = "Work at a Pizza Place", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [3707318666] = { name = "MeepCity", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [185655149]  = { name = "Bloxburg", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [3260590327] = { name = "Tower Defense Sim", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [1537690962] = { name = "Bee Swarm Simulator", features = {
        { kind = "prompt", name = "Auto Collect", match = "collect", interval = 0.3 },
        { kind = "prompt", name = "Auto Interact", match = "", interval = 0.8 },
    } },
    [6284583030] = { name = "Pet Simulator X", features = {
        { kind = "prompt", name = "Auto Pickup", match = "", interval = 0.4 },
        { kind = "tp", name = "TP ke Coin", match = "coin", interval = 0.6 },
    } },
    [14552739232] = { name = "Toilet Tower Defense", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [654732683]  = { name = "Car Crushers 2", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [459860277]  = { name = "Criminality", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.4 } } },
    [258258996]  = { name = "Miner's Haven", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [69184822]   = { name = "Theme Park Tycoon 2", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [183364845]  = { name = "Speed Run 4", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [1224212277] = { name = "Mad City", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [4490140733] = { name = "My Restaurant", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [107646227453553] = { name = "Blue Lock Rivals", features = {
        { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 },
        { kind = "tp", name = "TP ke Ball", match = "ball", interval = 0.5 },
    } },
    [79546208666878] = { name = "Anime Vanguards", features = {
        { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 },
        { kind = "remote", name = "Auto Summon", remote = "Summon", interval = 2 },
    } },
    [128886352831272] = { name = "Jujutsu Shenanigans", features = {
        { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 },
    } },
    [121864768366944] = { name = "Arm Wrestle Simulator", features = {
        { kind = "prompt", name = "Auto Train", match = "train", interval = 0.3 },
    } },
    [5102749774] = { name = "Clicker Simulator", features = {
        { kind = "remote", name = "Auto Click", remote = "Click", interval = 0.2 },
        { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 },
    } },
    [5248937545] = { name = "Restaurant Tycoon 2", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.6 } } },
    [2753915549] = { name = "Blox Fruits", features = {
        { kind = "remote", name = "Fast Attack", remote = "CommF_", func = true, args = { "" }, interval = 0.12 },
        { kind = "tp", name = "TP ke Chest", match = "chest", interval = 0.6 },
        { kind = "tp", name = "TP ke Buah", match = "Fruit", interval = 0.8 },
    } },
    [8737899170] = { name = "Pet Simulator 99", features = {
        { kind = "remote", name = "Auto Breakable", remote = "Breakables_use", interval = 0.35 },
        { kind = "prompt", name = "Auto Pickup", match = "pickup", interval = 0.4 },
    } },
    [126884695634066] = { name = "Grow a Garden", features = {
        { kind = "prompt", name = "Auto Harvest", match = "harvest", interval = 0.3 },
        { kind = "prompt", name = "Auto Plant", match = "plant", interval = 0.5 },
        { kind = "remote", name = "Auto Sell", remote = "Sell", interval = 1.5 },
    } },
    [109983668079237] = { name = "Steal a Brainrot", features = {
        { kind = "prompt", name = "Auto Steal", match = "steal", interval = 0.25 },
        { kind = "prompt", name = "Auto Buy", match = "buy", interval = 0.6 },
        { kind = "prompt", name = "Auto Collect", match = "collect", interval = 0.4 },
    } },
    [15532962292] = { name = "Sol's RNG", features = {
        { kind = "remote", name = "Auto Roll", remote = "Roll", interval = 0.35 },
        { kind = "remote", name = "Auto Equip", remote = "Equip", interval = 2 },
    } },
    [142823291] = { name = "Murder Mystery 2", features = {
        { kind = "prompt", name = "Auto Coin", match = "coin", interval = 0.4 },
        { kind = "tp", name = "TP ke Coin", match = "coin", interval = 0.6 },
    } },
    [2753915549] = { name = "Blox Fruits", features = {
        { kind = "remote", name = "Fast Attack", remote = "CommF_", func = true, args = { "" }, interval = 0.12 },
        { kind = "tp", name = "TP ke Chest", match = "chest", interval = 0.6 },
    } },
    [4442272183] = { name = "Blox Fruits", features = {
        { kind = "remote", name = "Fast Attack", remote = "CommF_", func = true, args = { "" }, interval = 0.12 },
    } },
    [6516141723] = { name = "Doors", features = {
        { kind = "prompt", name = "Auto Interact", match = "", interval = 0.3 },
    } },
    [6872265039] = { name = "BedWars", features = {
        { kind = "prompt", name = "Auto Beli/Upgrade", match = "", interval = 0.8 },
    } },
    [920587237] = { name = "Adopt Me", features = {
        { kind = "prompt", name = "Auto Interact", match = "", interval = 0.4 },
    } },
}

local Hints = {
    ["blox fruits"] = 2753915549, ["grow a garden"] = 126884695634066,
    ["steal a brainrot"] = 109983668079237, ["pet simulator"] = 8737899170,
    ["sol's rng"] = 15532962292, ["murder mystery"] = 142823291,
    ["doors"] = 6516141723, ["bedwars"] = 6872265039, ["adopt me"] = 920587237,
}

local Rayfield, conns = nil, {}
local function track(c) table.insert(conns, c) return c end

local util = {}
function util.http(u)
    local ok, r = pcall(function() return game:HttpGet(u, true) end)
    if ok and type(r) == "string" and #r > 80 then return r end
end
function util.notify(t, m) if Rayfield then pcall(function() Rayfield.notify(t, m) end) end end
function util.hrp() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
function util.tp(v) local h = util.hrp() if h then h.CFrame = CFrame.new(v) end end
function util.findRemote(pat)
    local p = pat:lower()
    for _, d in ipairs(RS:GetDescendants()) do
        if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and d.Name:lower():find(p, 1, true) then return d end
    end
end
function util.prompts(f)
    local o = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            if not f or f == "" or ((d.ActionText or "") .. " " .. d.Name):lower():find(f:lower(), 1, true) then
                table.insert(o, d)
            end
        end
    end
    return o
end
function util.dump()
    local n = 0
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            n += 1
            if n <= 250 then print("[SanHub] R " .. d:GetFullName()) end
        end
    end
    for _, p in ipairs(workspace:GetDescendants()) do
        if p:IsA("ProximityPrompt") then print("[SanHub] P " .. p:GetFullName()) end
    end
    util.notify("Dump", n .. " remote dicetak")
end

local UI = {}
local function wrapRay(lib, t, s)
    local W = lib:CreateWindow({ Name = t, LoadingTitle = t, LoadingSubtitle = s,
        ConfigurationSaving = { Enabled = true, FolderName = "SanHub", FileName = "cfg" }, KeySystem = false })
    local function P(T)
        local o = {}
        function o:section(n) return o, T:CreateSection(n) end
        function o:toggle(c) T:CreateToggle({ Name = c.name, CurrentValue = c.default or false, Callback = c.cb }) end
        function o:slider(c) T:CreateSlider({ Name = c.name, Range = { c.min, c.max }, Increment = c.inc or 1,
            CurrentValue = c.default or c.min, Suffix = c.suffix or "", Callback = c.cb }) end
        function o:button(c) T:CreateButton({ Name = c.name, Callback = c.cb }) end
        function o:paragraph(a, b) T:CreateParagraph({ Title = a, Content = b }) end
        function o:dropdown(c) T:CreateDropdown({ Name = c.name, Options = c.options, CurrentOption = c.default, Callback = c.cb }) end
        return o
    end
    return { tab = function(n) return P(W:CreateTab(n, 4483362458)) end,
        notify = function(a, b) lib:Notify(a, b, 4483362458) end,
        destroy = function() pcall(function() lib:Destroy() end) end }
end
local function wrapAkiri(lib, t)
    pcall(function() lib.CreateLoader(t, Vector2.new(300, 220)) end)
    local W = lib.Window(t, Vector2.new(520, 540))
    local function P(T)
        local o, side = {}, "Left"
        function o:section(n)
            local sc = T:Section(n, side)
            side = (side == "Left") and "Right" or "Left"
            local s2 = {}
            function s2:toggle(c) sc:Toggle({ Title = c.name, Toggled = c.default or false, Callback = c.cb }) end
            function s2:slider(c) sc:Slider({ Title = c.name, Default = c.default or c.min, Decimals = 0,
                Min = c.min, Max = c.max, Symbol = c.suffix or "", Callback = c.cb }) end
            function s2:button(c) sc:Button({ Title = c.name, Callback = c.cb }) end
            function s2:paragraph(a, b) sc:Label({ Title = a .. " - " .. b }) end
            function s2:dropdown(c)
                local i = 1
                sc:Button({ Title = c.name .. ": " .. tostring(c.default or c.options[1]), Callback = function()
                    i = i % #c.options + 1
                    pcall(c.cb, c.options[i])
                end })
            end
            return s2
        end
        return o
    end
    return { tab = function(n) return P(W:Tab(n)) end,
        notify = function(a, b) pcall(function() W:SendNotification(a, b, 4) end) end,
        destroy = function() pcall(function() lib.SelfDestruct() end) end }
end
function UI.mount(t, s)
    for _, src in ipairs(UI_SRC) do
        local body = util.http(src.url)
        if body then
            local fn = loadstring(body)
            if fn then
                local ok, lib = pcall(fn)
                if ok and type(lib) == "table" then
                    local ok2, app = pcall(function()
                        if src.style == "akiri" then return wrapAkiri(lib, t) end
                        return wrapRay(lib, t, s)
                    end)
                    if ok2 and app then return app end
                end
            end
        end
    end
end

local ESP = { on = false, hl = true, tag = true, box = false, team = false, maxd = 2500,
              objs = {}, sq = {}, draw = typeof(Drawing) == "table" }
function ESP.clearOne(p)
    local o = ESP.objs[p]
    if o then
        if o.h then o.h:Destroy() end
        if o.bb then o.bb:Destroy() end
        ESP.objs[p] = nil
    end
    if ESP.sq[p] then ESP.sq[p]:Remove() ESP.sq[p] = nil end
end
function ESP.clearAll() for p in pairs(ESP.objs) do ESP.clearOne(p) end end
function ESP.add(p)
    if p == LP or not ESP.on then return end
    if ESP.team and LP.Team and p.Team == LP.Team then return end
    local c = p.Character
    local head = c and c:FindFirstChild("Head")
    if not head then return end
    ESP.clearOne(p)
    local r = {}
    if ESP.hl then
        local h = Instance.new("Highlight")
        h.FillColor = Color3.fromRGB(255, 60, 60)
        h.FillTransparency = 0.6
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Adornee = c
        h.Parent = c
        r.h = h
    end
    if ESP.tag then
        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 140, 0, 34)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = head
        bb.Parent = c
        local l = Instance.new("TextLabel")
        l.Size = UDim2.fromScale(1, 1)
        l.BackgroundTransparency = 1
        l.TextStrokeTransparency = 0
        l.TextScaled = true
        l.Text = p.Name
        l.Parent = bb
        r.bb = bb
        r.l = l
    end
    if ESP.box and ESP.draw then
        local sq = Drawing.new("Square")
        sq.Thickness = 1
        sq.Color = Color3.fromRGB(255, 60, 60)
        sq.Visible = false
        ESP.sq[p] = sq
    end
    ESP.objs[p] = r
end
function ESP.refresh()
    ESP.clearAll()
    if ESP.on then for _, p in ipairs(Players:GetPlayers()) do task.spawn(ESP.add, p) end end
end
local function hookP(p)
    track(p.CharacterAdded:Connect(function() task.wait(0.4) ESP.add(p) end))
    track(p.CharacterRemoving:Connect(function() ESP.clearOne(p) end))
end
for _, p in ipairs(Players:GetPlayers()) do hookP(p) end
track(Players.PlayerAdded:Connect(hookP))
track(Players.PlayerRemoving:Connect(ESP.clearOne))
track(RunService.RenderStepped:Connect(function()
    if not ESP.on then
        for _, s in pairs(ESP.sq) do s.Visible = false end
        return
    end
    local me = util.hrp()
    if not me then return end
    for p, o in pairs(ESP.objs) do
        local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local head = p.Character and p.Character:FindFirstChild("Head")
        if hrp and head then
            local d = (hrp.Position - me.Position).Magnitude
            local vis = d <= ESP.maxd
            if o.h then o.h.Enabled = vis end
            if o.bb then
                o.bb.Enabled = vis
                if o.l and vis then o.l.Text = p.Name .. " [" .. math.floor(d) .. "]" end
            end
            local sq = ESP.sq[p]
            if sq then
                local a, on = Cam:WorldToViewportPoint(head.Position + Vector3.new(0, 1.6, 0))
                local b = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.6, 0))
                if vis and on then
                    local h = math.abs(b.Y - a.Y)
                    sq.Size = Vector2.new(h * 0.55, h)
                    sq.Position = Vector2.new(a.X - h * 0.275, a.Y)
                    sq.Visible = true
                else
                    sq.Visible = false
                end
            end
        end
    end
end))

local Aim = { on = false, mode = "Client", team = true, fov = 130, smooth = 0.28,
              part = "Head", wall = false, pred = 0.1, hold = false, target = nil, jit = 0.6, jitOn = false }
local function vis(part)
    local rp = RaycastParams.new()
    pcall(function() rp.FilterType = Enum.RaycastFilterType.Exclude end)
    rp.FilterDescendantsInstances = { LP.Character, part.Parent }
    return workspace:Raycast(Cam.CFrame.Position, part.Position - Cam.CFrame.Position, rp) == nil
end
local function alive(p)
    if not p or not p.Parent then return false end
    local h = p.Parent:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end
local function scan()
    local mp = UIS:GetMouseLocation()
    local best, bd = nil, Aim.fov
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local h = pl.Character:FindFirstChildOfClass("Humanoid")
            local pt = pl.Character:FindFirstChild(Aim.part) or pl.Character:FindFirstChild("HumanoidRootPart")
            if h and pt and h.Health > 0 and not (Aim.team and LP.Team and pl.Team == LP.Team) then
                local sp, on = Cam:WorldToViewportPoint(pt.Position)
                if on and (not Aim.wall or vis(pt)) then
                    local d = (Vector2.new(sp.X, sp.Y) - mp).Magnitude
                    if d < bd then bd, best = d, pt end
                end
            end
        end
    end
    return best
end
track(RunService.RenderStepped:Connect(function()
    if not Aim.on then Aim.target = nil return end
    if Aim.hold and not UIS:IsKeyDown(Enum.KeyCode.E) then return end
    if not alive(Aim.target) then Aim.target = scan() end
    local t = Aim.target
    if not t then return end
    local pos = t.Position + t.AssemblyLinearVelocity * Aim.pred
    if Aim.jitOn and Aim.jit > 0 then
        pos = pos + Vector3.new((math.random() - .5) * Aim.jit, (math.random() - .5) * Aim.jit, (math.random() - .5) * Aim.jit)
    end
    if Aim.mode == "Lock" then
        Cam.CFrame = CFrame.new(Cam.CFrame.Position, pos)
    elseif Aim.mode == "Mouse" and mousemoverel then
        local sp = Cam:WorldToViewportPoint(pos)
        local mp = UIS:GetMouseLocation()
        mousemoverel((sp.X - mp.X) * Aim.smooth, (sp.Y - mp.Y) * Aim.smooth)
    else
        Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, pos), Aim.smooth)
    end
end))

local MV = { fly = false, spd = 80, infjump = false, noclip = false, bv = nil }
local function flyStop()
    if MV.bv then MV.bv:Destroy() MV.bv = nil end
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h.PlatformStand = false end
end
track(RunService.RenderStepped:Connect(function()
    if not MV.fly then return end
    local hrp = util.hrp()
    if not hrp then return end
    if not MV.bv or MV.bv.Parent ~= hrp then
        flyStop()
        MV.bv = Instance.new("BodyVelocity")
        MV.bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        MV.bv.Velocity = Vector3.zero
        MV.bv.Parent = hrp
    end
    local dir = Vector3.zero
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h and h.MoveDirection.Magnitude > 0 then dir += h.MoveDirection end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir += Vector3.new(0, -1, 0) end
    MV.bv.Velocity = dir * MV.spd
end))
track(UIS.JumpRequest:Connect(function()
    if not MV.infjump then return end
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
track(RunService.Stepped:Connect(function()
    if MV.noclip and LP.Character then
        for _, d in ipairs(LP.Character:GetDescendants()) do
            if d:IsA("BasePart") then d.CanCollide = false end
        end
    end
end))

local SF = { rejoin = true, old = {} }
function SF.fullbright(v)
    if v then
        SF.old = { Lighting.Brightness, Lighting.Ambient, Lighting.ClockTime }
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.ClockTime = 14
    else
        Lighting.Brightness = SF.old[1] or 2
        Lighting.Ambient = SF.old[2] or Color3.fromRGB(70, 70, 70)
        Lighting.ClockTime = SF.old[3] or 14
    end
end
function SF.rejoinNow(d)
    task.delay(d or 3, function()
        pcall(function()
            if game.JobId ~= "" then TPS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
            else TPS:Teleport(game.PlaceId, LP) end
        end)
    end)
end
pcall(function()
    local mt = getrawmetatable(game)
    local old = mt.__index
    setreadonly(mt, false)
    mt.__index = newcclosure(function(s, k)
        if k == "Kick" and s == LP then
            return function(_, m) util.notify("Kicked", tostring(m)) if SF.rejoin then SF.rejoinNow() end end
        end
        return old(s, k)
    end)
    setreadonly(mt, true)
end)
track(LP.Idled:Connect(function()
    local vu = game:GetService("VirtualUser")
    vu:CaptureController()
    vu:ClickButton2(Vector2.zero)
end))
task.spawn(function()
    while task.wait(3) do
        if SF.rejoin and LP.Parent and not LP.Character then
            task.wait(12)
            if SF.rejoin and not LP.Character then SF.rejoinNow(0) end
        end
    end
end)

local running = {}
local function startF(f)
    running[f.name] = true
    task.spawn(function()
        while running[f.name] do
            if f.kind == "prompt" then
                for _, p in ipairs(util.prompts(f.match)) do pcall(fireproximityprompt, p) end
            elseif f.kind == "remote" then
                local r = util.findRemote(f.remote)
                if r then
                    if f.func then pcall(function() r:InvokeServer(unpack(f.args or {})) end)
                    else pcall(function() r:FireServer(unpack(f.args or {})) end) end
                end
            elseif f.kind == "tp" then
                local me = util.hrp()
                local best, bd = nil, 1e9
                if me then
                    for _, d in ipairs(workspace:GetDescendants()) do
                        if d:IsA("BasePart") and d.Name:lower():find((f.match or ""):lower(), 1, true) then
                            local dd = (d.Position - me.Position).Magnitude
                            if dd < bd then bd, best = dd, d end
                        end
                    end
                    if best then util.tp(best.Position + Vector3.new(0, 3, 0)) end
                end
            end
            task.wait(f.interval or 0.4)
        end
    end)
end
local function stopF(f) running[f.name] = false end

local function main()
    getgenv().SecureMode = true
    local entry = Games[game.PlaceId] or Games[game.GameId]
    if not entry then
        local n = game.Name:lower()
        for h, id in pairs(Hints) do if n:find(h, 1, true) then entry = Games[id] break end end
    end
    local app = UI.mount(entry and ("SanHub | " .. entry.name) or "SanHub v" .. VERSION, "v" .. VERSION)
    if not app then return warn("[SanHub] semua sumber UI gagal") end
    Rayfield = app

    local Uni = app.tab("Universal")
    local v1 = Uni:section("Visual")
    v1:toggle({ name = "ESP", cb = function(v) ESP.on = v ESP.refresh() end })
    v1:toggle({ name = "Highlight", default = true, cb = function(v) ESP.hl = v ESP.refresh() end })
    v1:toggle({ name = "Nametag", default = true, cb = function(v) ESP.tag = v ESP.refresh() end })
    v1:toggle({ name = "Box", cb = function(v) ESP.box = v ESP.refresh() end })
    v1:toggle({ name = "Team Check", cb = function(v) ESP.team = v ESP.refresh() end })
    v1:slider({ name = "Max Distance", min = 100, max = 20000, inc = 100, default = 2500, suffix = " studs", cb = function(v) ESP.maxd = v end })
    v1:toggle({ name = "Fullbright", cb = function(v) SF.fullbright(v) end })

    local v2 = Uni:section("Combat")
    v2:toggle({ name = "Aim ON", cb = function(v) Aim.on = v Aim.target = nil end })
    v2:dropdown({ name = "Mode", options = { "Client", "Lock", "Mouse" }, default = "Client", cb = function(v) Aim.mode = v end })
    v2:dropdown({ name = "Part", options = { "Head", "HumanoidRootPart", "UpperTorso" }, default = "Head", cb = function(v) Aim.part = v end })
    v2:slider({ name = "FOV", min = 20, max = 600, inc = 10, default = 130, suffix = " px", cb = function(v) Aim.fov = v end })
    v2:slider({ name = "Smooth", min = 0.05, max = 1, inc = 0.01, default = 0.28, cb = function(v) Aim.smooth = v end })
    v2:slider({ name = "Prediction", min = 0, max = 0.4, inc = 0.01, default = 0.1, cb = function(v) Aim.pred = v end })
    v2:toggle({ name = "Wall Check", cb = function(v) Aim.wall = v end })
    v2:toggle({ name = "Hold [E]", cb = function(v) Aim.hold = v end })
    v2:toggle({ name = "Aim Jitter", cb = function(v) Aim.jitOn = v end })

    local v3 = Uni:section("Movement")
    v3:toggle({ name = "Fly", cb = function(v) MV.fly = v if not v then flyStop() end end })
    v3:slider({ name = "Fly Speed", min = 10, max = 400, inc = 5, default = 80, cb = function(v) MV.spd = v end })
    v3:slider({ name = "WalkSpeed", min = 16, max = 400, inc = 1, default = 32, cb = function(v)
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end })
    v3:toggle({ name = "Infinite Jump", cb = function(v) MV.infjump = v end })
    v3:toggle({ name = "Noclip", cb = function(v) MV.noclip = v end })

    local T = app.tab("Tools")
    local t1 = T:section("Debug")
    t1:button({ name = "Dump Remote + Prompt", cb = util.dump })
    t1:button({ name = "Copy Entri Game Ini", cb = function()
        local first
        for _, d in ipairs(RS:GetDescendants()) do
            if d:IsA("RemoteEvent") then first = d.Name break end
        end
        local s = "[" .. game.PlaceId .. "] = { name = \"" .. game.Name:gsub("\"", "") ..
            "\", features = { { kind = \"prompt\", name = \"Auto Prompt\", match = \"\", interval = 0.4 }, " ..
            "{ kind = \"remote\", name = \"Auto Remote\", remote = \"" .. (first or "GANTI") .. "\", interval = 0.4 } } },"
        print("[SanHub] " .. s)
        pcall(function() setclipboard(s) end)
        util.notify("Entri", "Disalin ke clipboard")
    end })
    t1:button({ name = "Server Hop", cb = function()
        pcall(function()
            local d = Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100"))
            for _, s in ipairs(d.data or {}) do
                if s.playing < s.maxPlayers then return TPS:TeleportToPlaceInstance(game.PlaceId, s.id, LP) end
            end
            TPS:Teleport(game.PlaceId, LP)
        end)
    end })
    local t2 = T:section("Safety")
    t2:toggle({ name = "Auto Rejoin", default = true, cb = function(v) SF.rejoin = v end })
    t2:button({ name = "Rejoin Sekarang", cb = function() SF.rejoinNow(0) end })
    t2:button({ name = "Unload", cb = function() getgenv().__SANHUB.unload() end })

    if entry then
        local GT = app.tab(entry.name)
        local gs = GT:section("Fitur Game")
        for _, f in ipairs(entry.features or {}) do
            if f.kind == "info" then
                gs:paragraph(f.name or "Info", f.text or "")
            else
                gs:toggle({ name = f.name, default = f.default or false,
                    cb = function(v) if v then startF(f) else stopF(f) end end })
            end
        end
    else
        app.tab("Game"):paragraph("Game belum terdaftar", "PlaceId " .. game.PlaceId .. " - pakai tab Universal/Tools, atau tempel entri hasil Copy")
    end

    util.notify("SanHub", "v" .. VERSION .. " siap")
end

local function unload()
    ESP.clearAll()
    flyStop()
    for k in pairs(running) do running[k] = false end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    if Rayfield and Rayfield.destroy then Rayfield.destroy() end
    getgenv().__SANHUB_RUNNING = false
    print("[SanHub] unloaded")
end

getgenv().__SANHUB = { util = util, unload = unload, version = VERSION }

local ok, err = pcall(main)
if not ok then warn("[SanHub] fatal: " .. tostring(err)) unload() end
`;

export default SCRIPT;
