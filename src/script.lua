--[[ SanHub v3.6.0 | single file | Delta ]]
-- UI hybrid: Starlight -> WindUI -> Luna -> fallback internal.
-- Tab AI: pilih persona -> scan remote -> Gemini nulis fitur -> Run.

local loadstring = loadstring or load

if getgenv().__SANHUB_RUNNING and getgenv().__SANHUB and getgenv().__SANHUB.unload then
    pcall(getgenv().__SANHUB.unload)
end
getgenv().__SANHUB_RUNNING = true

local VERSION = "3.6.0"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TPS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- Kamera bisa nil kalau script di-inject pas loading. Jangan disimpan, ambil ulang tiap dipakai.
local function cam()
    local c = workspace.CurrentCamera
    if c then return c end
    for _ = 1, 30 do
        task.wait(0.1)
        c = workspace.CurrentCamera
        if c then return c end
    end
    return c
end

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

local Notify = function() end
local conns = {}
local function track(c) table.insert(conns, c) return c end

local util = {}
function util.notify(t, m) pcall(Notify, t, m) end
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
    util.notify("Dump", n .. " remote dicetak ke console")
end

local gg = (getgenv and getgenv()) or {}
local AI = { goal = "", out = "", notes = "", samples = {}, rec = {}, recording = false, hooked = false, maxLines = 180, maxLine = 140 }
AI.key = gg.__SANHUB_KEY or ""
AI.origin = gg.__SANHUB_ORIGIN or ""
AI.keyless = gg.__SANHUB_KEYLESS == true
AI.agent = gg.__SANHUB_AGENT or "luau-scripter"

local function ser(v, d)
    d = d or 0
    local t = typeof(v)
    if t == "string" then return string.format("%q", v)
    elseif t == "number" or t == "boolean" then return tostring(v)
    elseif t == "Vector3" then return string.format("Vector3.new(%g,%g,%g)", v.X, v.Y, v.Z)
    elseif t == "CFrame" then local p = v.Position return string.format("CFrame.new(%g,%g,%g)", p.X, p.Y, p.Z)
    elseif t == "Instance" then return v:GetFullName()
    elseif t == "EnumItem" then return "Enum." .. tostring(v)
    elseif t == "table" and d < 2 then
        local o = {}
        for i = 1, math.min(#v, 8) do o[#o + 1] = ser(v[i], d + 1) end
        return "{" .. table.concat(o, ", ") .. "}"
    end
    return "<" .. t .. ">"
end

function AI.hook()
    if AI.hooked then return end
    pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            if AI.recording and typeof(self) == "Instance" then
                local m = getnamecallmethod()
                if m == "FireServer" or m == "InvokeServer" then
                    local n = self:GetFullName()
                    local list = AI.samples[n]
                    if not list then list = {} AI.samples[n] = list end
                    if #list < 3 then
                        local a = table.pack(...)
                        local parts = {}
                        for i = 1, math.min(a.n, 5) do parts[#parts + 1] = ser(a[i]) end
                        list[#list + 1] = table.concat(parts, ", ")
                    end
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
        AI.hooked = true
    end)
end

function AI.scan()
    AI.rec, AI.samples = {}, {}
    local n = 0
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            n += 1
            if n <= 120 then AI.rec[#AI.rec + 1] = d:GetFullName() end
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and #AI.rec < 160 then
            AI.rec[#AI.rec + 1] = "PROMPT " .. d:GetFullName()
        end
    end
    AI.hook()
    AI.recording = true
    util.notify("Scan", #AI.rec .. " target. Main normal dulu biar argumen terekam.")
end

function AI.build()
    local lines = { "Game: " .. game.Name .. " (" .. game.PlaceId .. ")" }
    local n = 0
    for _, r in ipairs(AI.rec) do
        n += 1
        if n > AI.maxLines then break end
        local s = AI.samples[r]
        local line = r
        if s and s[1] then line = r .. "  <- contoh: " .. table.concat(s, " | ") end
        if #line > AI.maxLine then line = line:sub(1, AI.maxLine) .. "..." end
        lines[#lines + 1] = line
    end
    lines[#lines + 1] = "Helper: getgenv().__SANHUB.util -> hrp(), tp(v), prompts(filter), findRemote(pat), notify(t,m)"
    lines[#lines + 1] = "Loop wajib: while not getgenv().__SANHUB_AI_STOP do ... task.wait(0.3) end"
    return table.concat(lines, "\n")
end

local function httpPost(url, body)
    local fn = (syn and syn.request) or (http and http.request) or http_request or request
    if not fn then return nil, "executor tanpa request" end
    local ok, r = pcall(fn, {
        Url = url, Method = "POST",
        Headers = { ["content-type"] = "application/json" }, Body = body,
    })
    if ok and r and r.Body then return r.Body end
    return nil, "request gagal"
end

function AI.stop()
    getgenv().__SANHUB_AI_STOP = true
    local j = getgenv().__SANHUB_AI_JOBS
    if type(j) == "table" then
        for _, c in ipairs(j) do pcall(function() c:Disconnect() end) end
        table.clear(j)
    end
end

function AI.generate(setOut, setStatus)
    if AI.origin == "" then return setStatus("Origin kosong, jalanin lewat loadstring web") end
    if AI.key == "" and not AI.keyless then return setStatus("Isi key ESP dulu") end
    if not AI.rec[1] then return setStatus("Scan game dulu") end
    if AI.goal == "" then return setStatus("Tulis dulu mau bikin apa") end
    AI.recording = false
    AI.out = ""
    AI.notes = ""
    setOut("")
    setStatus("Minta ke Gemini...")
    local body = Http:JSONEncode({ key = AI.key, goal = AI.goal, agent = AI.agent, context = AI.build() })
    local res, err = httpPost(AI.origin .. "/api/ai", body)
    if not res then return setStatus(err or "gagal") end
    local ok, data = pcall(function() return Http:JSONDecode(res) end)
    if not ok or type(data) ~= "table" then return setStatus("balasan bukan JSON") end
    if not data.ok then return setStatus(tostring(data.error or "gagal")) end
    AI.notes = tostring(data.notes or "")
    if AI.notes ~= "" then util.notify("Catatan AI", AI.notes:sub(1, 180)) end
    AI.out = tostring(data.code or "")
    if AI.out == "" then return setStatus("Kode kosong") end
    setOut(AI.out)
    setStatus("Kode siap (" .. tostring(data.agent or AI.agent) .. "). Baca dulu, baru Run.")
end

function AI.run(code)
    if not code or code == "" then return end
    AI.stop()
    task.wait()
    getgenv().__SANHUB_AI_STOP = false
    getgenv().__SANHUB_AI_JOBS = {}
    local fn, err = loadstring(code)
    if not fn then return util.notify("Syntax error", tostring(err)) end
    local ok, e = pcall(fn)
    if not ok then
        util.notify("Error", tostring(e))
        print("[SanHub AI] " .. tostring(e))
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
    local c = cam()
    if not c then return end
    for p, o in pairs(ESP.objs) do
        local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local head = p.Character and p.Character:FindFirstChild("Head")
        if hrp and head then
            local d = (hrp.Position - me.Position).Magnitude
            local visd = d <= ESP.maxd
            if o.h then o.h.Enabled = visd end
            if o.bb then
                o.bb.Enabled = visd
                if o.l and visd then o.l.Text = p.Name .. " [" .. math.floor(d) .. "]" end
            end
            local sq = ESP.sq[p]
            if sq then
                local a, on = c:WorldToViewportPoint(head.Position + Vector3.new(0, 1.6, 0))
                local b = c:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.6, 0))
                if visd and on then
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
              part = "Head", wall = false, pred = 0.1, hold = false, target = nil, jit = 0.6, jitOn = false, ct = nil }
local function vis(part)
    local c = cam()
    if not c then return false end
    local rp = RaycastParams.new()
    pcall(function() rp.FilterType = Enum.RaycastFilterType.Exclude end)
    rp.FilterDescendantsInstances = { LP.Character, part.Parent }
    return workspace:Raycast(c.CFrame.Position, part.Position - c.CFrame.Position, rp) == nil
end
local function alive(p)
    if not p or not p.Parent then return false end
    local h = p.Parent:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end
local function scan()
    local c = cam()
    if not c then return nil end
    local mp = UIS:GetMouseLocation()
    local best, bd = nil, Aim.fov
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local h = pl.Character:FindFirstChildOfClass("Humanoid")
            local pt = pl.Character:FindFirstChild(Aim.part) or pl.Character:FindFirstChild("HumanoidRootPart")
            if h and pt and h.Health > 0 and not (Aim.team and LP.Team and pl.Team == LP.Team) then
                local sp, on = c:WorldToViewportPoint(pt.Position)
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
    local c = cam()
    if not c then return end
    if not alive(Aim.target) then Aim.target = scan() end
    local t = Aim.target
    if not t then return end
    local pos = t.Position + t.AssemblyLinearVelocity * Aim.pred
    if Aim.jitOn and Aim.jit > 0 then
        pos = pos + Vector3.new((math.random() - .5) * Aim.jit, (math.random() - .5) * Aim.jit, (math.random() - .5) * Aim.jit)
    end
    if Aim.mode == "Lock" then
        c.CFrame = CFrame.new(c.CFrame.Position, pos)
    elseif Aim.mode == "Mouse" and mousemoverel then
        local sp = c:WorldToViewportPoint(pos)
        local mp = UIS:GetMouseLocation()
        mousemoverel((sp.X - mp.X) * Aim.smooth, (sp.Y - mp.Y) * Aim.smooth)
    else
        c.CFrame = c.CFrame:Lerp(CFrame.new(c.CFrame.Position, pos), Aim.smooth)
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
                            if dd < bd then bd, best = d, dd end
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

-- ===== adapter layer =====

local function uniq()
    return tostring(math.random(100000, 999999))
end

local function starSection(s)
    local S = {}
    function S.toggle(_, o)
        pcall(function()
            s:CreateToggle({ Name = o.title, Tooltip = o.desc, CurrentValue = o.value, Callback = o.cb }, "tg" .. uniq())
        end)
    end
    function S.slider(_, o)
        pcall(function()
            s:CreateSlider({
                Name = o.title, Min = o.min, Max = o.max, CurrentValue = o.value,
                Rounding = o.step, Step = o.step, Callback = o.cb,
            }, "sl" .. uniq())
        end)
    end
    function S.button(_, o)
        pcall(function()
            s:CreateButton({ Name = o.title, Tooltip = o.desc, Callback = o.cb }, "bt" .. uniq())
        end)
    end
    function S.dropdown(_, o)
        pcall(function()
            s:CreateDropdown({ Name = o.title, Options = o.values, CurrentOption = o.value, Callback = o.cb }, "dd" .. uniq())
        end)
    end
    function S.input(_, o)
        local el
        pcall(function()
            el = s:CreateInput({
                Name = o.title, Placeholder = o.placeholder,
                CurrentValue = o.value, Callback = o.cb,
            }, "in" .. uniq())
        end)
        return el
    end
    function S.paragraph(_, a, b)
        pcall(function() s:CreateParagraph({ Name = tostring(a), Content = tostring(b) }, "pg" .. uniq()) end)
    end
    function S.setInput(_, el, txt)
        if el then
            pcall(function() el:Set(txt) end)
        end
    end
    return S
end

local function starAdapter(lib)
    local A = {}
    function A.newWindow(o)
        getgenv().InterfaceName = "SanHub"
        getgenv().SecureMode = true
        local w = lib:CreateWindow({
            Name = o.title,
            Subtitle = "v" .. VERSION,
            LoadingEnabled = false,
            NotifyOnCallbackError = true,
            InterfaceAdvertisingPrompts = false,
            FileSettings = { ConfigFolder = "SanHub" },
        })
        pcall(function() w:CreateTabSection("Home", false) end)
        task.delay(4, function()
            pcall(function()
                w.Minimized = false
                if w.Instance then w.Instance.Visible = true end
            end)
        end)
        local W = {}
        function W.tab(_, t)
            local tb = w:CreateTab({ Name = t.title })
            local T = {}
            function T.section(_, title) return starSection(tb:CreateTabSection(title)) end
            function T.paragraph(_, a, b)
                pcall(function() tb:CreateParagraph({ Name = tostring(a), Content = tostring(b) }, "tp" .. uniq()) end)
            end
            return T
        end
        function W.destroy()
            pcall(function() if w.Destroy then w:Destroy() end end)
            pcall(function() if lib.Unload then lib:Unload() end end)
        end
        return W
    end
    function A.notify(t, m)
        local ok = pcall(function() lib:Notify({ Title = tostring(t), Content = tostring(m), Duration = 4 }) end)
        if not ok then
            local ok2 = pcall(function() lib:Notification({ Title = tostring(t), Content = tostring(m) }) end)
            if not ok2 then print("[SanHub] " .. tostring(t) .. ": " .. tostring(m)) end
        end
    end
    return A
end

local function windSection(s)
    local S = {}
    function S.toggle(_, o) s:Toggle({ Title = o.title, Desc = o.desc, Value = o.value, Callback = o.cb }) end
    function S.slider(_, o) s:Slider({ Title = o.title, Step = o.step, Value = { Min = o.min, Max = o.max, Default = o.value }, Callback = o.cb }) end
    function S.button(_, o) s:Button({ Title = o.title, Icon = o.icon, Color = o.color, Callback = o.cb }) end
    function S.dropdown(_, o) s:Dropdown({ Title = o.title, Values = o.values, Value = o.value, Callback = o.cb }) end
    function S.input(_, o) return s:Input({ Title = o.title, Value = o.value, Placeholder = o.placeholder, Type = o.type, Callback = o.cb }) end
    function S.paragraph(_, a, b) s:Paragraph({ Title = a, Desc = b }) end
    function S.setInput(_, el, txt) pcall(function() el:Set(txt) end) end
    return S
end

local function windAdapter(lib)
    local A = {}
    function A.newWindow(o)
        local w = lib:CreateWindow({
            Title = o.title, Folder = "SanHub", Icon = "solar:bolt-bold-duotone",
            NewElements = true, Topbar = { ButtonsType = "Mac" },
            OpenButton = {
                Title = "Buka SanHub", CornerRadius = UDim.new(1, 0), Enabled = true,
                Draggable = true, Scale = 0.5,
                Color = ColorSequence.new(Color3.fromHex("#c37be5"), Color3.fromRGB(120, 70, 200)),
            },
        })
        pcall(function() w:SetToggleKey(Enum.KeyCode.RightShift) end)
        if UIS.TouchEnabled then pcall(function() w:SetUIScale(0.85) end) end
        pcall(function() w:Tag({ Title = "v" .. VERSION, Icon = "github", Border = true, Color = Color3.fromHex("#1c1c1c") }) end)
        local W = {}
        function W.tab(_, t)
            local tb = w:Tab({ Title = t.title, Icon = t.icon, Border = true })
            local T = {}
            function T.section(_, title) return windSection(tb:Section({ Title = title })) end
            function T.paragraph(_, a, b) tb:Paragraph({ Title = a, Desc = b }) end
            return T
        end
        function W.destroy() pcall(function() w:Destroy() end) end
        return W
    end
    function A.notify(t, m) pcall(function() lib:Notify({ Title = tostring(t), Content = tostring(m), Duration = 4 }) end) end
    return A
end

local function lunaSection(s)
    local S = {}
    function S.toggle(_, o) s:CreateToggle({ Name = o.title, Description = o.desc, CurrentValue = o.value, Callback = o.cb }) end
    function S.slider(_, o) s:CreateSlider({ Name = o.title, Range = { o.min, o.max }, Increment = o.step, CurrentValue = o.value, Callback = o.cb }) end
    function S.button(_, o) s:CreateButton({ Name = o.title, Description = o.desc, Callback = o.cb }) end
    function S.dropdown(_, o) s:CreateDropdown({ Name = o.title, Options = o.values, CurrentOption = o.value, Callback = o.cb }) end
    function S.input(_, o) return s:CreateInput({ Name = o.title, PlaceholderText = o.placeholder, CurrentValue = o.value, Callback = o.cb }) end
    function S.paragraph(_, a, b) s:CreateParagraph({ Title = a, Text = b }) end
    function S.setInput(_, el, txt) pcall(function() el:Set({ CurrentValue = txt }) end) end
    return S
end

local function lunaAdapter(lib)
    local A = {}
    function A.newWindow(o)
        local w = lib:CreateWindow({
            Name = o.title, Subtitle = "v" .. VERSION,
            LoadingEnabled = false, KeySystem = false,
        })
        local W = {}
        function W.tab(_, t)
            local tb = w:CreateTab({ Name = t.title })
            local T = {}
            function T.section(_, title) return lunaSection(tb:CreateSection(title)) end
            function T.paragraph(_, a, b) tb:CreateParagraph({ Title = a, Text = b }) end
            return T
        end
        function W.destroy() pcall(function() lib:Destroy() end) end
        return W
    end
    function A.notify(t, m) pcall(function() lib:Notification({ Title = tostring(t), Content = tostring(m) }) end) end
    return A
end

local function fallbackSection(page)
    local S = {}
    local function row(h)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, h)
        f.BackgroundTransparency = 1
        f.BorderSizePixel = 0
        f.Parent = page
        return f
    end
    function S.toggle(_, o)
        local r = row(30)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromScale(1, 1)
        b.BackgroundColor3 = Color3.fromRGB(30, 23, 40)
        b.Text = (o.value and "[ON] " or "[OFF] ") .. o.title
        b.TextSize = 11
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.TextColor3 = Color3.fromRGB(236, 231, 245)
        b.Parent = r
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = b
        local pd = Instance.new("UIPadding") pd.PaddingLeft = UDim.new(0, 8) pd.Parent = b
        local on = o.value and true or false
        b.MouseButton1Click:Connect(function()
            on = not on
            b.Text = (on and "[ON] " or "[OFF] ") .. o.title
            if o.cb then pcall(o.cb, on) end
        end)
    end
    function S.slider(_, o)
        local r = row(34)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromScale(1, 1)
        b.BackgroundColor3 = Color3.fromRGB(30, 23, 40)
        b.Text = o.title .. "  " .. tostring(o.value or o.min)
        b.TextSize = 11
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.TextColor3 = Color3.fromRGB(236, 231, 245)
        b.Parent = r
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = b
        local pd = Instance.new("UIPadding") pd.PaddingLeft = UDim.new(0, 8) pd.Parent = b
        local steps = 20
        local idx = math.floor(((o.value or o.min) - o.min) / math.max(o.max - o.min, 1e-6) * steps + 0.5)
        b.MouseButton1Click:Connect(function()
            idx = (idx + 1) % (steps + 1)
            local v = o.min + (o.max - o.min) * (idx / steps)
            if o.step then v = math.floor(v / o.step + 0.5) * o.step end
            v = math.clamp(v, o.min, o.max)
            b.Text = o.title .. "  " .. tostring(v)
            if o.cb then pcall(o.cb, v) end
        end)
    end
    function S.button(_, o)
        local r = row(30)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromScale(1, 1)
        b.BackgroundColor3 = o.color or Color3.fromRGB(30, 23, 40)
        b.Text = o.title
        b.TextSize = 11
        b.Font = Enum.Font.GothamMedium
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.TextColor3 = Color3.fromRGB(236, 231, 245)
        b.Parent = r
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = b
        b.MouseButton1Click:Connect(function() if o.cb then pcall(o.cb) end end)
    end
    function S.dropdown(_, o)
        local r = row(30)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromScale(1, 1)
        b.BackgroundColor3 = Color3.fromRGB(30, 23, 40)
        b.Text = o.title .. ": " .. tostring(o.value or o.values[1])
        b.TextSize = 11
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.TextColor3 = Color3.fromRGB(193, 122, 235)
        b.Parent = r
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = b
        local pd = Instance.new("UIPadding") pd.PaddingLeft = UDim.new(0, 8) pd.Parent = b
        local i = 1
        for k, v in ipairs(o.values) do if v == o.value then i = k end end
        b.MouseButton1Click:Connect(function()
            i = i % #o.values + 1
            b.Text = o.title .. ": " .. o.values[i]
            if o.cb then pcall(o.cb, o.values[i]) end
        end)
    end
    function S.input(_, o)
        local r = row(o.type == "Textarea" and 70 or 34)
        local box = Instance.new("TextBox")
        box.Size = UDim2.fromScale(1, 1)
        box.BackgroundColor3 = Color3.fromRGB(11, 8, 16)
        box.Text = o.value or ""
        box.PlaceholderText = o.placeholder or ""
        box.TextSize = 11
        box.Font = Enum.Font.Code
        box.TextColor3 = Color3.fromRGB(193, 122, 235)
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.TextYAlignment = Enum.TextYAlignment.Top
        box.ClearTextOnFocus = false
        box.TextWrapped = true
        box.MultiLine = (o.type == "Textarea")
        box.BorderSizePixel = 0
        box.Parent = r
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = box
        local pd = Instance.new("UIPadding")
        pd.PaddingLeft = UDim.new(0, 8)
        pd.PaddingRight = UDim.new(0, 8)
        pd.PaddingTop = UDim.new(0, 6)
        pd.Parent = box
        box.FocusLost:Connect(function() if o.cb then pcall(o.cb, box.Text) end end)
        return box
    end
    function S.paragraph(_, a, b)
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 0, 0)
        l.AutomaticSize = Enum.AutomaticSize.Y
        l.BackgroundTransparency = 1
        l.TextWrapped = true
        l.TextSize = 11
        l.TextColor3 = Color3.fromRGB(150, 140, 168)
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Text = tostring(a) .. ": " .. tostring(b)
        l.Parent = page
    end
    function S.setInput(_, el, txt) if el then pcall(function() el.Text = txt end) end end
    return S
end

local function fallbackAdapter()
    local holder = (gethui and gethui()) or game:GetService("CoreGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "SanHubUI"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999
    sg.Parent = holder

    local c0 = cam()
    local vp = (c0 and c0.ViewportSize) or Vector2.new(1280, 720)
    local W = math.clamp(vp.X - 24, 260, 440)
    local H = math.clamp(vp.Y - 110, 200, 380)
    local main = Instance.new("Frame")
    main.Size = UDim2.fromOffset(W, H)
    main.Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2)
    main.BackgroundColor3 = Color3.fromRGB(16, 12, 22)
    main.BorderSizePixel = 0
    main.Parent = sg
    local cr = Instance.new("UICorner") cr.CornerRadius = UDim.new(0, 12) cr.Parent = main
    local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(58, 44, 76) st.Parent = main

    local bar = Instance.new("ScrollingFrame")
    bar.Size = UDim2.new(1, -16, 0, 34)
    bar.Position = UDim2.fromOffset(8, 8)
    bar.BackgroundTransparency = 1
    bar.BorderSizePixel = 0
    bar.ScrollBarThickness = 0
    bar.CanvasSize = UDim2.new()
    bar.AutomaticCanvasSize = Enum.AutomaticSize.X
    bar.ScrollingDirection = Enum.ScrollingDirection.X
    bar.Parent = main
    local bl = Instance.new("UIListLayout")
    bl.FillDirection = Enum.FillDirection.Horizontal
    bl.Padding = UDim.new(0, 4)
    bl.Parent = bar

    local content = Instance.new("ScrollingFrame")
    content.Size = UDim2.new(1, -16, 1, -58)
    content.Position = UDim2.fromOffset(8, 48)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.ScrollBarThickness = 3
    content.CanvasSize = UDim2.new()
    content.AutomaticCanvasSize = Enum.AutomaticSize.Y
    content.Parent = main
    local cl = Instance.new("UIListLayout") cl.Padding = UDim.new(0, 6) cl.Parent = content

    local pages, btns, count = {}, {}, 0
    local function show(n)
        for k, p in pairs(pages) do p.Visible = (k == n) end
        for k, b in pairs(btns) do
            b.BackgroundColor3 = (k == n) and Color3.fromRGB(193, 122, 235) or Color3.fromRGB(30, 23, 40)
            b.TextColor3 = (k == n) and Color3.fromRGB(11, 8, 16) or Color3.fromRGB(236, 231, 245)
        end
    end

    local A = {}
    local W_ = {}
    function W_.tab(_, t)
        count += 1
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(84, 34)
        b.BackgroundColor3 = Color3.fromRGB(30, 23, 40)
        b.Text = t.title
        b.TextSize = 11
        b.Font = Enum.Font.GothamMedium
        b.TextColor3 = Color3.fromRGB(236, 231, 245)
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.Parent = bar
        local c2 = Instance.new("UICorner") c2.CornerRadius = UDim.new(0, 8) c2.Parent = b
        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 0
        page.CanvasSize = UDim2.new()
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = content
        local pl = Instance.new("UIListLayout") pl.Padding = UDim.new(0, 6) pl.Parent = page
        pages[t.title] = page
        btns[t.title] = b
        b.MouseButton1Click:Connect(function() show(t.title) end)
        if count == 1 then task.defer(function() show(t.title) end) end
        local T = {}
        function T.section(_, title)
            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(1, 0, 0, 18)
            l.BackgroundTransparency = 1
            l.Text = string.upper(title)
            l.TextSize = 10
            l.Font = Enum.Font.GothamBold
            l.TextColor3 = Color3.fromRGB(193, 122, 235)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Parent = page
            return fallbackSection(page)
        end
        function T.paragraph(_, a, b)
            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(1, 0, 0, 0)
            l.AutomaticSize = Enum.AutomaticSize.Y
            l.BackgroundTransparency = 1
            l.TextWrapped = true
            l.TextSize = 11
            l.TextColor3 = Color3.fromRGB(150, 140, 168)
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Text = tostring(a) .. ": " .. tostring(b)
            l.Parent = page
        end
        return T
    end
    function W_.destroy() pcall(function() sg:Destroy() end) end
    function A.newWindow(o) return W_ end
    function A.notify(t, m) print("[SanHub] " .. tostring(t) .. ": " .. tostring(m)) end
    return A
end

local SOURCES = {
    { name = "Starlight", url = "https://raw.nebulasoftworks.xyz/starlight", adapter = starAdapter },
    { name = "WindUI", url = "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua", adapter = windAdapter },
    { name = "Luna", url = "https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/master/source.lua", adapter = lunaAdapter },
}

local function pickBackend()
    for _, src in ipairs(SOURCES) do
        local ok, lib = pcall(function()
            return loadstring(game:HttpGet(src.url))()
        end)
        if ok and type(lib) == "table" and lib.CreateWindow then
            local ok2, ad = pcall(src.adapter, lib)
            if ok2 and ad then return ad, src.name end
        end
    end
    return nil, nil
end

local WIN
local ADAPTER

local function build(ad, backend, entry)
    ADAPTER = ad
    Notify = function(t, m) ad:notify(t, m) end

    local win = ad:newWindow({ title = "SanHub" .. (entry and (" · " .. entry.name) or "") })
    WIN = win

    local Uni = win:tab({ title = "Universal", icon = "solar:widget-bold-duotone" })
    local sVis = Uni:section("Visual")
    sVis:toggle({ title = "ESP", cb = function(v) ESP.on = v ESP.refresh() end })
    sVis:toggle({ title = "Highlight", value = true, cb = function(v) ESP.hl = v ESP.refresh() end })
    sVis:toggle({ title = "Nametag", value = true, cb = function(v) ESP.tag = v ESP.refresh() end })
    sVis:toggle({ title = "Box", cb = function(v) ESP.box = v ESP.refresh() end })
    sVis:toggle({ title = "Team Check", cb = function(v) ESP.team = v ESP.refresh() end })
    sVis:slider({ title = "Max Distance", min = 100, max = 20000, step = 100, value = 2500, cb = function(v) ESP.maxd = v end })
    sVis:toggle({ title = "Fullbright", cb = function(v) SF.fullbright(v) end })

    local sAim = Uni:section("Combat")
    sAim:toggle({ title = "Aim ON", cb = function(v)
        Aim.on = v
        Aim.target = nil
        local c = cam()
        if not c then return end
        if v and Aim.mode ~= "Mouse" then
            Aim.ct = Aim.ct or c.CameraType
            c.CameraType = Enum.CameraType.Scriptable
        elseif not v and Aim.ct then
            c.CameraType = Aim.ct
            Aim.ct = nil
        end
    end })
    sAim:dropdown({ title = "Mode", values = { "Client", "Lock", "Mouse" }, value = "Client", cb = function(v)
        Aim.mode = v
        local c = cam()
        if not c or not Aim.on then return end
        if v == "Mouse" then
            if Aim.ct then c.CameraType = Aim.ct Aim.ct = nil end
        else
            Aim.ct = Aim.ct or c.CameraType
            c.CameraType = Enum.CameraType.Scriptable
        end
    end })
    sAim:dropdown({ title = "Part", values = { "Head", "HumanoidRootPart", "UpperTorso" }, value = "Head", cb = function(v) Aim.part = v end })
    sAim:slider({ title = "FOV", min = 20, max = 600, step = 10, value = 130, cb = function(v) Aim.fov = v end })
    sAim:slider({ title = "Smooth", min = 0.05, max = 1, step = 0.01, value = 0.28, cb = function(v) Aim.smooth = v end })
    sAim:slider({ title = "Prediction", min = 0, max = 0.4, step = 0.01, value = 0.1, cb = function(v) Aim.pred = v end })
    sAim:toggle({ title = "Wall Check", cb = function(v) Aim.wall = v end })
    sAim:toggle({ title = "Hold [E]", cb = function(v) Aim.hold = v end })
    sAim:toggle({ title = "Aim Jitter", cb = function(v) Aim.jitOn = v end })

    local sMove = Uni:section("Movement")
    sMove:toggle({ title = "Fly", cb = function(v) MV.fly = v if not v then flyStop() end end })
    sMove:slider({ title = "Fly Speed", min = 10, max = 400, step = 5, value = 80, cb = function(v) MV.spd = v end })
    sMove:slider({ title = "WalkSpeed", min = 16, max = 400, step = 1, value = 32, cb = function(v)
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end })
    sMove:toggle({ title = "Infinite Jump", cb = function(v) MV.infjump = v end })
    sMove:toggle({ title = "Noclip", cb = function(v) MV.noclip = v end })

    local Tool = win:tab({ title = "Tools", icon = "solar:settings-bold-duotone" })
    local sDebug = Tool:section("Debug")
    sDebug:button({ title = "Dump Remote + Prompt", icon = "terminal", cb = util.dump })
    sDebug:button({ title = "Copy Entri Game Ini", icon = "copy", cb = function()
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
    sDebug:button({ title = "Server Hop", icon = "shuffle", cb = function()
        pcall(function()
            local d = Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100"))
            for _, s in ipairs(d.data or {}) do
                if s.playing < s.maxPlayers then return TPS:TeleportToPlaceInstance(game.PlaceId, s.id, LP) end
            end
            TPS:Teleport(game.PlaceId, LP)
        end)
    end })

    local sSafe = Tool:section("Safety")
    sSafe:toggle({ title = "Auto Rejoin", value = true, cb = function(v) SF.rejoin = v end })
    sSafe:button({ title = "Rejoin Sekarang", icon = "rotate-cw", cb = function() SF.rejoinNow(0) end })
    sSafe:button({ title = "Unload", icon = "x", color = Color3.fromHex("#3a1c22"), cb = function() getgenv().__SANHUB.unload() end })

    local AIT = win:tab({ title = "AI", icon = "solar:magic-stick-3-bold-duotone" })
    local sGen = AIT:section("Generator")
    sGen:paragraph("Cara pakai", "Pilih persona -> Scan -> main manual 10-20 detik -> Generate -> baca kode -> Run.")

    local AgentList = { "luau-scripter", "remote-cartographer", "prompt-engineer", "ui-builder", "perf-guard", "reality-checker" }
    pcall(function()
        if AI.origin == "" then return end
        local d = Http:JSONDecode(game:HttpGet(AI.origin .. "/api/agents"))
        local o = {}
        for _, a in ipairs(d.agents or {}) do o[#o + 1] = a.slug end
        if #o > 0 then AgentList = o end
    end)
    sGen:dropdown({ title = "Persona", values = AgentList, value = AI.agent, cb = function(v) AI.agent = v end })

    sGen:input({ title = "Key ESP", value = AI.key, placeholder = "ESP-XXXX-XXXX-XXXX", cb = function(v)
        AI.key = (v:gsub("%s", "")):upper()
    end })
    sGen:input({ title = "Mau bikin fitur apa", placeholder = "contoh: auto ambil coin terdekat", cb = function(v) AI.goal = v end })
    sGen:button({ title = "1. Scan Game", icon = "radar", cb = function() AI.scan() end })

    local sOut = AIT:section("Hasil")
    local outBox = sOut:input({ title = "Kode", type = "Textarea", value = "" })

    sGen:button({ title = "2. Generate", icon = "sparkles", color = Color3.fromHex("#7a4ad6"), cb = function()
        AI.generate(function(code) sOut:setInput(outBox, code) end, function(msg) util.notify("AI", msg) end)
    end })

    local sRun = AIT:section("Jalankan")
    sRun:button({ title = "Run", icon = "play", color = Color3.fromHex("#1d6b45"), cb = function() AI.run(AI.out) end })
    sRun:button({ title = "Stop", icon = "square", color = Color3.fromHex("#7a2a2a"), cb = function() AI.stop() util.notify("AI", "Stop dikirim") end })
    sRun:button({ title = "Copy", icon = "copy", cb = function() pcall(function() setclipboard(AI.out) end) util.notify("AI", "Disalin") end })

    if entry then
        local GT = win:tab({ title = entry.name, icon = "solar:star-bold-duotone" })
        local sG = GT:section("Fitur Game")
        for _, f in ipairs(entry.features or {}) do
            if f.kind == "info" then
                sG:paragraph(f.name or "Info", f.text or "")
            else
                sG:toggle({ title = f.name, value = f.default or false,
                    cb = function(v) if v then startF(f) else stopF(f) end end })
            end
        end
    else
        local GT = win:tab({ title = "Game", icon = "solar:gamepad-bold-duotone" })
        GT:paragraph("PlaceId " .. game.PlaceId .. " belum ada preset", "Pakai tab Universal / Tools, atau coba tab AI.")
    end

    util.notify("SanHub", "v" .. VERSION .. " · UI: " .. backend)
end

local function main()
    local entry = Games[game.PlaceId] or Games[game.GameId]
    if not entry then
        local n = game.Name:lower()
        for h, id in pairs(Hints) do if n:find(h, 1, true) then entry = Games[id] break end end
    end

    local ad, backend = pickBackend()
    if not ad then ad, backend = fallbackAdapter(), "fallback" end

    local ok, err = pcall(build, ad, backend, entry)
    if ok then return end

    -- Backend gagal di tengah jalan: bersihkan, ulang pakai UI internal.
    warn("[SanHub] UI gagal: " .. tostring(err))
    pcall(function() if WIN and WIN.destroy then WIN.destroy(WIN) end end)
    WIN = nil
    for k in pairs(running) do running[k] = false end
    local ok2, err2 = pcall(build, fallbackAdapter(), "fallback", entry)
    if not ok2 then warn("[SanHub] fallback gagal: " .. tostring(err2)) end
end

local function unload()
    ESP.clearAll()
    flyStop()
    local c = workspace.CurrentCamera
    if c and Aim.ct then pcall(function() c.CameraType = Aim.ct end) Aim.ct = nil end
    for k in pairs(running) do running[k] = false end
    for _, c2 in ipairs(conns) do pcall(function() c2:Disconnect() end) end
    table.clear(conns)
    AI.recording = false
    AI.stop()
    if WIN and WIN.destroy then pcall(WIN.destroy, WIN) end
    getgenv().__SANHUB_RUNNING = false
    print("[SanHub] unloaded")
end

getgenv().__SANHUB = { util = util, unload = unload, version = VERSION }

local ok, err = pcall(main)
if not ok then
    warn("[SanHub] fatal: " .. tostring(err))
    pcall(function() util.notify("SanHub fatal", tostring(err)) end)
    task.wait(0.2)
    pcall(unload)
end
