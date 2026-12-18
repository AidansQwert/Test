// src/script.js — SanHub v2 (single file, UI direferensikan dari repo ro0ti/Roblox-Scripting-UI)
const SCRIPT = `--[[ SanHub v2.0.0 | single file | Delta ]]
-- UI: rantai sumber dari repo Roblox-Scripting-UI + adapter, fallback berlapis
-- Game: src/games.json (data saja, engine yang jalanin)

if getgenv().__SANHUB_RUNNING and getgenv().__SANHUB and getgenv().__SANHUB.unload then
    pcall(getgenv().__SANHUB.unload)
end
getgenv().__SANHUB_RUNNING = true

local VERSION = "2.0.0"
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
local REG = "https://raw.githubusercontent.com/AidansQwert/Test/main/src/games.json"

-- sumber UI: {url, gaya adapter} -- dicoba urut, gagal geser
local UI_SRC = {
    { url = GH .. "Akiri%20Lib/Akiri%20Lib%20Source.lua", style = "akiri" },
    { url = GH .. "Rayfield%20Lib/Rayfield%20Lib%20Source.lua", style = "rayfield" },
    { url = "https://raw.githubusercontent.com/shlexware/Rayfield/main/source", style = "rayfield" },
    { url = GH .. "Prim%20Lib%20Source.lua", style = "rayfield" },
}

local Games, Hints = {}, {}
local Rayfield
local conns = {}
local function track(c) table.insert(conns, c) return c end

local util = {}
function util.http(url)
    local ok, res = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(res) == "string" and #res > 80 then return res end
end
function util.notify(t, m) if Rayfield then pcall(function() Rayfield.notify(t, m) end) end end
function util.findRemote(pat)
    local p = pat:lower()
    for _, d in ipairs(RS:GetDescendants()) do
        if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and d.Name:lower():find(p, 1, true) then return d end
    end
end
function util.hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
function util.tp(v)
    local h = util.hrp()
    if h then h.CFrame = CFrame.new(v) end
end
function util.prompts(filter)
    local out = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled then
            local t = ((d.ActionText or "") .. " " .. d.Name):lower()
            if not filter or t:find(filter:lower(), 1, true) then table.insert(out, d) end
        end
    end
    return out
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
        if p:IsA("ProximityPrompt") then print("[SanHub] P " .. p:GetFullName() .. " | " .. tostring(p.ActionText)) end
    end
    util.notify("Dump", n .. " remote + prompt dicetak ke console")
end

--================ adapter UI ================--
local UI = {}

local function wrapRay(lib, title, sub)
    local W = lib:CreateWindow({ Name = title, LoadingTitle = title, LoadingSubtitle = sub,
        ConfigurationSaving = { Enabled = true, FolderName = "SanHub", FileName = "cfg" }, KeySystem = false })
    local function tabProxy(T)
        local o = {}
        function o:section(n) return o, T:CreateSection(n) end
        function o:toggle(c) T:CreateToggle({ Name = c.name, CurrentValue = c.default or false, Flag = c.flag, Callback = c.cb }) end
        function o:slider(c) T:CreateSlider({ Name = c.name, Range = { c.min, c.max }, Increment = c.inc or 1,
            CurrentValue = c.default or c.min, Suffix = c.suffix or "", Flag = c.flag, Callback = c.cb }) end
        function o:button(c) T:CreateButton({ Name = c.name, Callback = c.cb }) end
        function o:label(t) T:CreateLabel(t) end
        function o:paragraph(a, b) T:CreateParagraph({ Title = a, Content = b }) end
        function o:dropdown(c) T:CreateDropdown({ Name = c.name, Options = c.options, CurrentOption = c.default, Flag = c.flag, Callback = c.cb }) end
        return o
    end
    return {
        tab = function(n) return tabProxy(W:CreateTab(n, 4483362458)) end,
        notify = function(t, m) lib:Notify(t, m, 4483362458) end,
        destroy = function() pcall(function() lib:Destroy() end) end,
    }
end

local function wrapAkiri(lib, title)
    pcall(function() lib.CreateLoader(title, Vector2.new(300, 220)) end)
    local W = lib.Window(title, Vector2.new(520, 540))
    local function mk(T)
        local o, side = {}, "Left"
        function o:section(n)
            local s = T:Section(n, side)
            if side == "Left" then side = "Right" else side = "Left" end
            local so = {}
            function so:toggle(c) s:Toggle({ Title = c.name, Toggled = c.default or false, Flag = c.flag, Callback = c.cb }) end
            function so:slider(c) s:Slider({ Title = c.name, Default = c.default or c.min, Decimals = 0,
                Min = c.min, Max = c.max, Symbol = c.suffix or "", Flag = c.flag, Callback = c.cb }) end
            function so:button(c) s:Button({ Title = c.name, Callback = c.cb }) end
            function so:label(t) s:Label({ Title = t }) end
            function so:paragraph(a, b) s:Label({ Title = a .. ": " .. b }) end
            function so:dropdown(c)
                local i = 1
                s:Button({ Title = c.name .. ": " .. tostring(c.default or c.options[1]), Callback = function()
                    i = i % #c.options + 1
                    pcall(c.cb, c.options[i])
                end })
            end
            return so
        end
        function o:toggle(c) return o:section("x") and nil end
        return o
    end
    return {
        tab = function(n) return mk(W:Tab(n)) end,
        notify = function(t, m) pcall(function() W:SendNotification(t, m, 4) end) end,
        destroy = function() pcall(function() lib.SelfDestruct() end) end,
    }
end

function UI.mount(title, sub)
    for _, s in ipairs(UI_SRC) do
        local src = util.http(s.url)
        if src then
            local fn = loadstring(src)
            if fn then
                local ok, lib = pcall(fn)
                if ok and type(lib) == "table" then
                    local ok2, app = pcall(function()
                        if s.style == "akiri" then return wrapAkiri(lib, title) end
                        return wrapRay(lib, title, sub)
                    end)
                    if ok2 and app then
                        print("[SanHub] UI: " .. s.url)
                        return app
                    end
                end
            end
        end
    end
end

--================ ESP ================--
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
    local rec = {}
    if ESP.hl then
        local h = Instance.new("Highlight")
        h.FillColor = Color3.fromRGB(255, 60, 60)
        h.FillTransparency = 0.6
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
        local l = Instance.new("TextLabel")
        l.Size = UDim2.fromScale(1, 1)
        l.BackgroundTransparency = 1
        l.TextColor3 = Color3.new(1, 1, 1)
        l.TextStrokeTransparency = 0
        l.TextScaled = true
        l.Text = p.Name
        l.Parent = bb
        rec.bb = bb
        rec.l = l
    end
    if ESP.box and ESP.draw then
        local s = Drawing.new("Square")
        s.Thickness = 1
        s.Color = Color3.fromRGB(255, 60, 60)
        s.Visible = false
        ESP.sq[p] = s
    end
    ESP.objs[p] = rec
end
function ESP.refresh()
    ESP.clearAll()
    if ESP.on then for _, p in ipairs(Players:GetPlayers()) do task.spawn(ESP.add, p) end end
end
for _, p in ipairs(Players:GetPlayers()) do
    track(p.CharacterAdded:Connect(function() task.wait(0.4) ESP.add(p) end))
    track(p.CharacterRemoving:Connect(function() ESP.clearOne(p) end))
end
track(Players.PlayerAdded:Connect(function(p)
    track(p.CharacterAdded:Connect(function() task.wait(0.4) ESP.add(p) end))
    track(p.CharacterRemoving:Connect(function() ESP.clearOne(p) end))
end))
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
            local ok = d <= ESP.maxd
            if o.h then o.h.Enabled = ok end
            if o.bb then
                o.bb.Enabled = ok
                if o.l and ok then o.l.Text = p.Name .. " [" .. math.floor(d) .. "]" end
            end
            local s = ESP.sq[p]
            if s then
                local a, on = Cam:WorldToViewportPoint(head.Position + Vector3.new(0, 1.6, 0))
                local b = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.6, 0))
                if ok and on then
                    local h = math.abs(b.Y - a.Y)
                    s.Size = Vector2.new(h * 0.55, h)
                    s.Position = Vector2.new(a.X - h * 0.275, a.Y)
                    s.Visible = true
                else
                    s.Visible = false
                end
            end
        end
    end
end))

--================ AIM ================--
local Aim = { on = false, mode = "Client", team = true, fov = 130, smooth = 0.28,
              part = "Head", wall = false, pred = 0.1, hold = false, target = nil, jit = 0.6, jitOn = false }

local function vis(part)
    local p = RaycastParams.new()
    pcall(function() p.FilterType = Enum.RaycastFilterType.Exclude end)
    p.FilterDescendantsInstances = { LP.Character, part.Parent }
    return workspace:Raycast(Cam.CFrame.Position, part.Position - Cam.CFrame.Position, p) == nil
end
local function alive(part)
    if not part or not part.Parent then return false end
    local h = part.Parent:FindFirstChildOfClass("Humanoid")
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

--================ MOVEMENT ================--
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

--================ SAFETY ================--
local SF = { rejoin = true, fb = false, old = {} }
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

--================ registry & engine ================--
local function mergeReg()
    local body = util.http(REG)
    if not body then return end
    local ok, d = pcall(function() return Http:JSONDecode(body) end)
    if not ok or type(d) ~= "table" then return end
    for id, g in pairs(d.games or {}) do
        local pid = tonumber(id)
        if pid and type(g) == "table" and g.file then
            Games[pid] = { name = tostring(g.name or "Game"), file = tostring(g.file) }
        end
    end
    for h, f in pairs(d.hints or {}) do Hints[h:lower()] = tostring(f) end
end
local function detect()
    local g = Games[game.PlaceId] or Games[game.GameId]
    if g then return g.name, g.file end
    local n = game.Name:lower()
    for h, f in pairs(Hints) do if n:find(h, 1, true) then return game.Name, f end end
end
local function loadSpec(slug)
    local body = util.http("https://raw.githubusercontent.com/AidansQwert/Test/main/src/games/" .. slug .. ".json")
    if not body then return end
    local ok, d = pcall(function() return Http:JSONDecode(body) end)
    if ok and type(d) == "table" then return d end
end

local running = {}
local function runFeature(f)
    local key = f.name
    running[key] = true
    task.spawn(function()
        while running[key] do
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
local function stopFeature(f) running[f.name] = false end

--================ main ================--
local function main()
    getgenv().SecureMode = true
    pcall(mergeReg)
    local gname, gfile = detect()
    local app = UI.mount(gname and ("SanHub | " .. gname) or "SanHub v" .. VERSION, "v" .. VERSION)
    if not app then return warn("[SanHub] semua sumber UI gagal") end
    Rayfield = app

    local Uni = app.tab("Universal")
    local s1 = Uni:section("Visual")
    s1:toggle({ name = "ESP", flag = "esp", cb = function(v) ESP.on = v ESP.refresh() end })
    s1:toggle({ name = "Highlight", default = true, flag = "hl", cb = function(v) ESP.hl = v ESP.refresh() end })
    s1:toggle({ name = "Nametag", default = true, flag = "tag", cb = function(v) ESP.tag = v ESP.refresh() end })
    s1:toggle({ name = "Box", flag = "box", cb = function(v) ESP.box = v ESP.refresh() end })
    s1:toggle({ name = "Team Check", flag = "team", cb = function(v) ESP.team = v ESP.refresh() end })
    s1:slider({ name = "Max Distance", min = 100, max = 20000, inc = 100, default = 2500, suffix = " studs", flag = "md", cb = function(v) ESP.maxd = v end })
    s1:toggle({ name = "Fullbright", flag = "fb", cb = function(v) SF.fullbright(v) end })

    local s2 = Uni:section("Combat")
    s2:toggle({ name = "Aim ON", flag = "aim", cb = function(v) Aim.on = v Aim.target = nil end })
    s2:dropdown({ name = "Mode", options = { "Client", "Lock", "Mouse" }, default = "Client", flag = "am", cb = function(v) Aim.mode = v end })
    s2:dropdown({ name = "Part", options = { "Head", "HumanoidRootPart", "UpperTorso" }, default = "Head", flag = "ap", cb = function(v) Aim.part = v end })
    s2:slider({ name = "FOV", min = 20, max = 600, inc = 10, default = 130, suffix = " px", flag = "af", cb = function(v) Aim.fov = v end })
    s2:slider({ name = "Smooth", min = 0.05, max = 1, inc = 0.01, default = 0.28, flag = "as", cb = function(v) Aim.smooth = v end })
    s2:slider({ name = "Prediction", min = 0, max = 0.4, inc = 0.01, default = 0.1, flag = "apr", cb = function(v) Aim.pred = v end })
    s2:toggle({ name = "Wall Check", flag = "aw", cb = function(v) Aim.wall = v end })
    s2:toggle({ name = "Hold [E]", flag = "ah", cb = function(v) Aim.hold = v end })
    s2:toggle({ name = "Aim Jitter", flag = "aj", cb = function(v) Aim.jitOn = v end })

    local s3 = Uni:section("Movement")
    s3:toggle({ name = "Fly", flag = "fly", cb = function(v) MV.fly = v if not v then flyStop() end end })
    s3:slider({ name = "Fly Speed", min = 10, max = 400, inc = 5, default = 80, flag = "fs", cb = function(v) MV.spd = v end })
    s3:slider({ name = "WalkSpeed", min = 16, max = 400, inc = 1, default = 32, flag = "ws", cb = function(v)
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end })
    s3:toggle({ name = "Infinite Jump", flag = "ij", cb = function(v) MV.infjump = v end })
    s3:toggle({ name = "Noclip", flag = "nc", cb = function(v) MV.noclip = v end })

    local Tools = app.tab("Tools")
    local t1 = Tools:section("Debug")
    t1:button({ name = "Dump Remote + Prompt", cb = util.dump })
    t1:button({ name = "Generate JSON Game Ini", cb = function()
        local names = {}
        for _, d in ipairs(RS:GetDescendants()) do
            if d:IsA("RemoteEvent") and #names < 40 then table.insert(names, d.Name) end
        end
        local out = { games = {}, hints = {} }
        out.games[tostring(game.PlaceId)] = { name = game.Name, file = "todo-" .. game.PlaceId, features = {
            { kind = "prompt", name = "Auto Prompt", match = "", interval = 0.4 },
            { kind = "remote", name = "Auto Remote", remote = names[1] or "GANTI", interval = 0.4 },
        } }
        local js = Http:JSONEncode(out)
        print("[SanHub] " .. js)
        pcall(function() setclipboard(js) end)
        util.notify("JSON", "Draft dicetak + disalin")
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
    local t2 = Tools:section("Safety")
    t2:toggle({ name = "Auto Rejoin", default = true, flag = "rj", cb = function(v) SF.rejoin = v end })
    t2:button({ name = "Rejoin Sekarang", cb = function() SF.rejoinNow(0) end })
    t2:button({ name = "Unload", cb = function() getgenv().__SANHUB.unload() end })

    if gfile then
        local GT = app.tab(gname)
        local spec = loadSpec(gfile)
        if spec and type(spec.features) == "table" then
            local gs = GT:section(spec.name or gname)
            for _, f in ipairs(spec.features) do
                if f.kind == "info" then
                    gs:paragraph(f.name or "Info", f.text or "")
                else
                    gs:toggle({ name = f.name, default = f.default or false, flag = f.name,
                        cb = function(v) if v then runFeature(f) else stopFeature(f) end end })
                end
            end
            util.notify("SanHub", "Modul " .. (spec.name or gname) .. " dimuat")
        else
            GT:paragraph("Modul belum ada", "src/games/" .. gfile .. ".json nggak ketemu")
        end
    else
        app.tab("Game"):paragraph("Game nggak dikenali", "PlaceId " .. game.PlaceId)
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
