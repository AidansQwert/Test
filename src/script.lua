--[[ SanHub v4.1.0 | single file | Delta ]]
-- UI: Starlight (satu-satunya backend). WindUI/Luna dibuang karena kena deteksi memori.
-- Tab Aim: modul bidik penuh. Tab AI: provider per-key (gemini bawaan, sisanya key sendiri).

local loadstring = loadstring or load

if getgenv().__SANHUB_RUNNING and getgenv().__SANHUB and getgenv().__SANHUB.unload then
    pcall(getgenv().__SANHUB.unload)
end
getgenv().__SANHUB_RUNNING = true

local VERSION = "4.1.0"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TPS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local LP = Players.LocalPlayer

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
    [122446657157717] = { name = "Sniper Arena", preset = {
        mode = "Silent", part = "Head", prio = "FOV", fov = 120, pred = 0.14,
        wall = false, hitbox = 1.6, trigger = true, trigFov = 14, hold = true,
    }, features = {
        { kind = "info", name = "Catatan", text = "Bullet hitscan. Silent + hitbox 1.6. Kalau kamera gelagapan, ganti Mode ke Mouse." },
    } },
    [116436175721792] = { name = "Snipers Arena", preset = {
        mode = "Camera", part = "Head", prio = "Distance", fov = 160, pred = 0.18,
        wall = true, hitbox = 1.4,
    } },
    [286090429] = { name = "Arsenal", preset = {
        mode = "Mouse", part = "Head", fov = 130, smooth = 0.35, pred = 0.08,
    } },
    [292439477] = { name = "Phantom Forces", preset = {
        mode = "Camera", part = "Head", fov = 100, pred = 0.22, wall = true,
    } },
    [4924922222] = { name = "Brookhaven", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.5 } } },
    [606849621]  = { name = "Jailbreak", features = { { kind = "prompt", name = "Auto Interact", match = "", interval = 0.4 } } },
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
    ["sniper arena"] = 122446657157717, ["snipers arena"] = 116436175721792,
    ["arsenal"] = 286090429, ["phantom forces"] = 292439477,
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
AI.provider = "gemini"
AI.apiKey = ""
AI.baseUrl = ""
AI.model = ""
AI.hasKey = false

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
    lines[#lines + 1] = "Aim: getgenv().__SANHUB.aim -> set(bool), modeSet(m), fov, pred, part"
    lines[#lines + 1] = "Loop wajib: while not getgenv().__SANHUB_AI_STOP do ... task.wait(0.3) end"
    return table.concat(lines, "\n")
end

local function httpReq(method, url, body)
    local fn = (syn and syn.request) or (http and http.request) or http_request or request
    if not fn then return nil, "executor tanpa request" end
    local ok, r = pcall(fn, {
        Url = url, Method = method or "GET",
        Headers = { ["content-type"] = "application/json" },
        Body = body,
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

function AI.loadProv()
    if AI.origin == "" or (AI.key == "" and not AI.keyless) then return end
    local body = httpReq("GET", AI.origin .. "/api/provider?key=" .. AI.key)
    if not body then return end
    local ok, d = pcall(function() return Http:JSONDecode(body) end)
    if not ok or type(d) ~= "table" or not d.ok then return end
    AI.provider = tostring(d.provider or "gemini")
    AI.model = tostring(d.model or "")
    AI.baseUrl = tostring(d.baseUrl or "")
    AI.hasKey = d.hasKey == true
    AI.keyMask = tostring(d.keyMask or "")
    util.notify("Provider", AI.provider .. (AI.hasKey and " (key tersimpan)" or ""))
end

function AI.saveProv()
    if AI.origin == "" then return util.notify("Provider", "origin kosong") end
    if AI.key == "" and not AI.keyless then return util.notify("Provider", "isi key ESP dulu") end
    local body = Http:JSONEncode({
        key = AI.key, provider = AI.provider, apiKey = AI.apiKey,
        baseUrl = AI.baseUrl, model = AI.model,
    })
    local res = httpReq("POST", AI.origin .. "/api/provider", body)
    if not res then return util.notify("Provider", "request gagal") end
    local ok, d = pcall(function() return Http:JSONDecode(res) end)
    if not ok or type(d) ~= "table" then return util.notify("Provider", "balasan rusak") end
    if d.ok then
        AI.apiKey = ""
        util.notify("Provider", "tersimpan untuk key ini")
    else
        util.notify("Provider", tostring(d.error or "gagal"))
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
    setStatus("Minta ke " .. AI.provider .. "...")
    local body = Http:JSONEncode({
        key = AI.key, goal = AI.goal, agent = AI.agent, context = AI.build(),
        provider = AI.provider, apiKey = AI.apiKey, baseUrl = AI.baseUrl, model = AI.model,
    })
    local res, err = httpReq("POST", AI.origin .. "/api/ai", body)
    if not res then return setStatus(err or "gagal") end
    local ok, data = pcall(function() return Http:JSONDecode(res) end)
    if not ok or type(data) ~= "table" then return setStatus("balasan bukan JSON") end
    if not data.ok then return setStatus(tostring(data.error or "gagal")) end
    AI.notes = tostring(data.notes or "")
    if AI.notes ~= "" then util.notify("Catatan AI", AI.notes:sub(1, 180)) end
    AI.out = tostring(data.code or "")
    if AI.out == "" then return setStatus("Kode kosong") end
    setOut(AI.out)
    setStatus("Kode siap (" .. tostring(data.model or AI.provider) .. "). Baca dulu, baru Run.")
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

--[[ ===== AIM CLIENT v4 | Sniper Arena & FPS generik ===== ]]
local Aim = {
    on = false, mode = "Silent", part = "Head", prio = "FOV",
    team = true, fov = 140, smooth = 0.30, pred = 0.12, wall = false,
    hold = false, key = Enum.KeyCode.E, jit = 0.4, jitOn = false,
    trigger = false, trigFov = 20, trigDelay = 0.03,
    hitbox = 1, drawFov = true, drawTgt = true, maxDist = 3000,
    rescan = 0.2, camType = true, ct = nil, firing = false,
    target = nil, tpart = nil, cands = {}, at = 0, hb = {},
    fovC = nil, tgtC = nil, dot = nil, lastFire = 0,
}

local function aimVis(part)
    local c = cam()
    if not c then return false end
    local rp = RaycastParams.new()
    pcall(function() rp.FilterType = Enum.RaycastFilterType.Exclude end)
    rp.FilterDescendantsInstances = { LP.Character, part.Parent }
    return workspace:Raycast(c.CFrame.Position, part.Position - c.CFrame.Position, rp) == nil
end

local function aimAlive(part)
    if not part or not part.Parent then return false end
    local h = part.Parent:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end

local function aimGather()
    local out, seen = {}, {}
    local function walk(inst, depth)
        if depth > 3 then return end
        for _, d in ipairs(inst:GetChildren()) do
            local hum = d:FindFirstChildOfClass("Humanoid")
            if hum and not seen[d] and d ~= LP.Character then
                seen[d] = true
                if hum.Health > 0 then
                    local pl = Players:GetPlayerFromCharacter(d)
                    if not (pl and Aim.team and LP.Team and pl.Team == LP.Team) then
                        out[#out + 1] = d
                    end
                end
            elseif d:IsA("Folder") or d:IsA("Model") then
                walk(d, depth + 1)
            end
        end
    end
    walk(workspace, 0)
    return out
end

local function hbAdd(ch)
    if Aim.hitbox <= 1 or Aim.hb[ch] then return end
    local p = ch:FindFirstChild(Aim.part) or ch:FindFirstChild("HumanoidRootPart")
    if not p then return end
    local box = Instance.new("Part")
    box.Name = "SanHubHB"
    box.Size = p.Size * Aim.hitbox
    box.CFrame = p.CFrame
    box.Transparency = 1
    box.CanCollide = false
    box.CanTouch = false
    box.Massless = true
    box.Anchored = false
    box.Parent = ch
    local w = Instance.new("WeldConstraint")
    w.Part0, w.Part1, w.Parent = box, p, box
    Aim.hb[ch] = box
end

function Aim.hbClear()
    for _, b in pairs(Aim.hb) do pcall(function() b:Destroy() end) end
    table.clear(Aim.hb)
end

local function aimPick()
    local c = cam()
    if not c then return nil end
    local mp = UIS:GetMouseLocation()
    local best, bestPart, bs = nil, nil, math.huge
    for _, ch in ipairs(Aim.cands) do
        if ch.Parent then
            local hum = ch:FindFirstChildOfClass("Humanoid")
            local pt = ch:FindFirstChild(Aim.part) or ch:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and pt then
                local dist = (pt.Position - c.CFrame.Position).Magnitude
                if dist <= Aim.maxDist then
                    local sp, on = c:WorldToViewportPoint(pt.Position)
                    if on then
                        local sd = (Vector2.new(sp.X, sp.Y) - mp).Magnitude
                        if sd <= Aim.fov and (not Aim.wall or aimVis(pt)) then
                            local s = sd
                            if Aim.prio == "Distance" then s = dist
                            elseif Aim.prio == "Health" then s = hum.Health end
                            if s < bs then bs, best, bestPart = s, ch, pt end
                        end
                    end
                end
            end
        end
    end
    return best, bestPart
end

local function triggerFire()
    task.wait(Aim.trigDelay)
    if mouse1click then pcall(mouse1click) return end
    if mouse1press and mouse1release then
        pcall(mouse1press) task.wait(0.03) pcall(mouse1release) return
    end
    pcall(function()
        local vim = game:GetService("VirtualInputManager")
        local mp = UIS:GetMouseLocation()
        vim:SendMouseButtonEvent(mp.X, mp.Y, 0, true, game, 0)
        vim:SendMouseButtonEvent(mp.X, mp.Y, 0, false, game, 0)
    end)
end

function Aim.set(v)
    if Aim.on == v then return end
    Aim.on = v
    local c = cam()
    if v then
        if typeof(Drawing) == "table" then
            if not Aim.fovC then
                Aim.fovC = Drawing.new("Circle")
                Aim.fovC.Thickness = 1.5
                Aim.fovC.NumSides = 48
                Aim.fovC.Filled = false
                Aim.fovC.Color = Color3.fromRGB(193, 122, 235)
                Aim.fovC.Transparency = 1
                Aim.fovC.Visible = false
            end
            if not Aim.tgtC then
                Aim.tgtC = Drawing.new("Circle")
                Aim.tgtC.Radius = 5
                Aim.tgtC.Thickness = 1.5
                Aim.tgtC.Color = Color3.fromRGB(255, 60, 60)
                Aim.tgtC.Filled = false
                Aim.tgtC.Visible = false
            end
            if not Aim.dot then
                Aim.dot = Drawing.new("Circle")
                Aim.dot.Radius = 2
                Aim.dot.Thickness = 1
                Aim.dot.Filled = true
                Aim.dot.Color = Color3.fromRGB(255, 255, 255)
                Aim.dot.Visible = false
            end
        end
        if c and Aim.mode ~= "Mouse" and Aim.camType then
            Aim.ct = Aim.ct or c.CameraType
            c.CameraType = Enum.CameraType.Scriptable
        end
    else
        Aim.target, Aim.tpart, Aim.firing = nil, nil, false
        if c and Aim.ct then
            pcall(function() c.CameraType = Aim.ct end)
            Aim.ct = nil
        end
        for _, d in ipairs({ Aim.fovC, Aim.tgtC, Aim.dot }) do
            if d then d.Visible = false end
        end
        Aim.hbClear()
    end
end

function Aim.modeSet(m)
    Aim.mode = m
    local c = cam()
    if not c or not Aim.on then return end
    if m == "Mouse" then
        if Aim.ct then pcall(function() c.CameraType = Aim.ct end) Aim.ct = nil end
    elseif Aim.camType then
        Aim.ct = Aim.ct or c.CameraType
        c.CameraType = Enum.CameraType.Scriptable
    end
end

track(UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 then Aim.firing = true end
end))
track(UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then Aim.firing = false end
end))
track(Players.PlayerRemoving:Connect(function() if next(Aim.hb) then Aim.hbClear() end end))

track(RunService.RenderStepped:Connect(function()
    local c = cam()
    if not c then return end
    local mp = UIS:GetMouseLocation()
    local held = Aim.firing or UIS:IsKeyDown(Aim.key)

    if Aim.fovC then
        Aim.fovC.Position = mp
        Aim.fovC.Radius = Aim.fov
        Aim.fovC.Visible = Aim.on and Aim.drawFov and (not Aim.hold or held)
    end
    if Aim.dot then Aim.dot.Position = mp Aim.dot.Visible = Aim.on end
    if not Aim.on then Aim.target = nil return end

    if os.clock() - Aim.at > Aim.rescan then
        Aim.at = os.clock()
        Aim.cands = aimGather()
        if Aim.hitbox > 1 then
            for _, ch in ipairs(Aim.cands) do hbAdd(ch) end
        end
    end

    local t, tp = Aim.target, Aim.tpart
    if not (aimAlive(tp) and tp.Parent == t) then
        t, tp = aimPick()
        Aim.target, Aim.tpart = t, tp
    end

    if Aim.tgtC then
        if tp and tp.Parent then
            local sp, on = c:WorldToViewportPoint(tp.Position)
            Aim.tgtC.Position = Vector2.new(sp.X, sp.Y)
            Aim.tgtC.Visible = on
        else
            Aim.tgtC.Visible = false
        end
    end

    if Aim.trigger and tp and tp.Parent then
        local sp, on = c:WorldToViewportPoint(tp.Position)
        if on and (Vector2.new(sp.X, sp.Y) - mp).Magnitude <= Aim.trigFov
            and os.clock() - Aim.lastFire > 0.09 then
            Aim.lastFire = os.clock()
            task.spawn(triggerFire)
        end
    end

    local active = (not Aim.hold) or held
    if not tp or not tp.Parent or not active then return end

    local pos = tp.Position + tp.AssemblyLinearVelocity * Aim.pred
    if Aim.jitOn and Aim.jit > 0 then
        pos += Vector3.new((math.random() - .5) * Aim.jit, (math.random() - .5) * Aim.jit, (math.random() - .5) * Aim.jit)
    end

    if Aim.mode == "Mouse" and mousemoverel then
        local sp = c:WorldToViewportPoint(pos)
        mousemoverel((sp.X - mp.X) * Aim.smooth, (sp.Y - mp.Y) * Aim.smooth)
    elseif Aim.mode == "Silent" then
        if held then c.CFrame = CFrame.new(c.CFrame.Position, pos) end
    else
        c.CFrame = c.CFrame:Lerp(CFrame.new(c.CFrame.Position, pos), math.clamp(Aim.smooth, 0.02, 1))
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

-- ===== adapter Starlight =====

local function uniq() return tostring(math.random(100000, 999999)) end

local function attempt(target, names, label, buildArgs)
    for _, name in ipairs(names) do
        local fn = target and target[name]
        if type(fn) == "function" then
            local ok, res = pcall(fn, target, buildArgs(name))
            if ok and res ~= nil then return res end
            if not ok then warn("[SanHub] " .. label .. " (" .. name .. "): " .. tostring(res)) end
        end
    end
    return nil
end

local function starSection(s)
    local S = {}
    local function el(label, names, argFn)
        return attempt(s, names, label, argFn)
    end
    function S.toggle(_, o)
        el("toggle:" .. o.title, { "CreateToggle" }, function()
            return { Name = o.title, Tooltip = o.desc, CurrentValue = o.value, Callback = o.cb }, "tg" .. uniq()
        end)
    end
    function S.slider(_, o)
        el("slider:" .. o.title, { "CreateSlider" }, function()
            return {
                Name = o.title, Min = o.min, Max = o.max, MinValue = o.min, MaxValue = o.max,
                CurrentValue = o.value, Rounding = o.step, Step = o.step, Callback = o.cb,
            }, "sl" .. uniq()
        end)
    end
    function S.button(_, o)
        el("button:" .. o.title, { "CreateButton" }, function()
            return { Name = o.title, Tooltip = o.desc, Callback = o.cb }, "bt" .. uniq()
        end)
    end
    function S.dropdown(_, o)
        el("dropdown:" .. o.title, { "CreateDropdown" }, function()
            return { Name = o.title, Options = o.values, CurrentOption = o.value, Callback = o.cb }, "dd" .. uniq()
        end)
    end
    function S.input(_, o)
        return el("input:" .. o.title, { "CreateInput", "CreateTextBox" }, function()
            return {
                Name = o.title, Placeholder = o.placeholder, PlaceholderText = o.placeholder,
                CurrentValue = o.value, Callback = o.cb,
            }, "in" .. uniq()
        end)
    end
    function S.paragraph(_, a, b)
        el("paragraph", { "CreateParagraph" }, function()
            return { Name = tostring(a), Content = tostring(b) }, "pg" .. uniq()
        end)
    end
    function S.setInput(_, obj, txt)
        if not obj then return end
        local ok = pcall(function() obj:Set(txt) end)
        if not ok then pcall(function() obj:Set({ CurrentValue = txt }) end) end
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
            local tb = attempt(w, { "CreateTab", "CreateCategory", "CreatePage" }, "tab:" .. t.title, function()
                return { Name = t.title, Icon = t.icon }
            end)
            if not tb then tb = w end
            local T = {}
            function T.section(_, title)
                local sec = attempt(tb, { "CreateTabSection", "CreateGroupbox", "CreateSection" }, "section:" .. title, function()
                    return title
                end)
                return starSection(sec or tb)
            end
            function T.paragraph(_, a, b)
                attempt(tb, { "CreateParagraph" }, "tabparagraph", function()
                    return { Name = tostring(a), Content = tostring(b) }, "tp" .. uniq()
                end)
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
            ok = pcall(function() lib:Notification({ Title = tostring(t), Content = tostring(m) }) end)
        end
        if not ok then print("[SanHub] " .. tostring(t) .. ": " .. tostring(m)) end
    end
    return A
end

-- ===== UI internal (cadangan) =====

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
    local function base(h, text)
        local r = row(h)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromScale(1, 1)
        b.BackgroundColor3 = Color3.fromRGB(30, 23, 40)
        b.Text = text
        b.TextSize = 12
        b.TextXAlignment = Enum.TextXAlignment.Left
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.TextColor3 = Color3.fromRGB(236, 231, 245)
        b.Parent = r
        local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = b
        local pd = Instance.new("UIPadding") pd.PaddingLeft = UDim.new(0, 8) pd.Parent = b
        return b
    end
    function S.toggle(_, o)
        local on = o.value and true or false
        local b = base(30, (on and "[ON] " or "[OFF] ") .. o.title)
        b.MouseButton1Click:Connect(function()
            on = not on
            b.Text = (on and "[ON] " or "[OFF] ") .. o.title
            if o.cb then pcall(o.cb, on) end
        end)
    end
    function S.slider(_, o)
        local steps = 20
        local idx = math.floor(((o.value or o.min) - o.min) / math.max(o.max - o.min, 1e-6) * steps + 0.5)
        local b = base(34, o.title .. "  " .. tostring(o.value or o.min))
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
        local b = base(30, o.title)
        if o.color then b.BackgroundColor3 = o.color end
        b.MouseButton1Click:Connect(function() if o.cb then pcall(o.cb) end end)
    end
    function S.dropdown(_, o)
        local i = 1
        for k, v in ipairs(o.values) do if v == o.value then i = k end end
        local b = base(30, o.title .. ": " .. tostring(o.value or o.values[1]))
        b.TextColor3 = Color3.fromRGB(193, 122, 235)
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
        box.TextSize = 12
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
        b.TextSize = 12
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

local function pickBackend()
    local ok, lib = pcall(function()
        return loadstring(game:HttpGet("https://raw.nebulasoftworks.xyz/starlight"))()
    end)
    if ok and type(lib) == "table" and type(lib.CreateWindow) == "function" then
        local ok2, ad = pcall(starAdapter, lib)
        if ok2 and ad then return ad, "Starlight" end
    elseif not ok then
        warn("[SanHub] Starlight gagal load: " .. tostring(lib))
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

    pcall(function()
        local AT = win:tab({ title = "Aim", icon = "solar:crosshair-bold-duotone" })
        local sA0 = AT:section("Aim")
        sA0:toggle({ title = "AIM ON", value = Aim.on, cb = function(v) Aim.set(v) end })
        sA0:dropdown({ title = "Mode", values = { "Silent", "Camera", "Mouse" }, value = Aim.mode, cb = function(v) Aim.modeSet(v) end })
        sA0:paragraph("Mode", "Silent = kamera snap cuma pas nembak. Camera = ngikutin terus. Mouse = mousemoverel.")

        local sA1 = AT:section("Target")
        sA1:dropdown({ title = "Part", values = { "Head", "UpperTorso", "HumanoidRootPart" }, value = Aim.part, cb = function(v) Aim.part = v Aim.hbClear() end })
        sA1:dropdown({ title = "Prioritas", values = { "FOV", "Distance", "Health" }, value = Aim.prio, cb = function(v) Aim.prio = v end })
        sA1:slider({ title = "Max Distance", min = 200, max = 8000, step = 100, value = Aim.maxDist, cb = function(v) Aim.maxDist = v end })
        sA1:toggle({ title = "Team Check", value = true, cb = function(v) Aim.team = v end })
        sA1:toggle({ title = "Wall Check", cb = function(v) Aim.wall = v end })

        local sA2 = AT:section("Feel")
        sA2:slider({ title = "FOV", min = 20, max = 600, step = 10, value = Aim.fov, cb = function(v) Aim.fov = v end })
        sA2:slider({ title = "Smooth", min = 0.05, max = 1, step = 0.01, value = Aim.smooth, cb = function(v) Aim.smooth = v end })
        sA2:slider({ title = "Prediction", min = 0, max = 0.4, step = 0.01, value = Aim.pred, cb = function(v) Aim.pred = v end })
        sA2:slider({ title = "Jitter", min = 0, max = 2, step = 0.1, value = Aim.jit, cb = function(v) Aim.jit = v end })
        sA2:toggle({ title = "Jitter ON", cb = function(v) Aim.jitOn = v end })
        sA2:toggle({ title = "Hold Mouse1", cb = function(v) Aim.hold = v end })

        local sA3 = AT:section("Ekstra")
        sA3:slider({ title = "Hitbox", min = 1, max = 5, step = 0.1, value = Aim.hitbox, cb = function(v)
            Aim.hitbox = v Aim.hbClear()
            if v > 1 then for _, ch in ipairs(Aim.cands) do hbAdd(ch) end end
        end })
        sA3:toggle({ title = "Triggerbot", cb = function(v) Aim.trigger = v end })
        sA3:slider({ title = "Trigger FOV", min = 2, max = 80, step = 1, value = Aim.trigFov, cb = function(v) Aim.trigFov = v end })
        sA3:slider({ title = "Trigger Delay", min = 0, max = 0.2, step = 0.01, value = Aim.trigDelay, cb = function(v) Aim.trigDelay = v end })
        sA3:toggle({ title = "FOV Circle", value = true, cb = function(v) Aim.drawFov = v end })
        sA3:toggle({ title = "Target Dot", value = true, cb = function(v) Aim.drawTgt = v end })
        sA3:button({ title = "Reset ke Default", icon = "rotate-ccw", cb = function()
            Aim.mode, Aim.part, Aim.prio, Aim.fov, Aim.smooth = "Silent", "Head", "FOV", 140, 0.30
            Aim.pred, Aim.wall, Aim.hold, Aim.hitbox, Aim.trigger = 0.12, false, false, 1, false
            Aim.hbClear() util.notify("Aim", "Default dipulihkan")
        end })
    end)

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
    sGen:paragraph("Cara pakai", "Pilih persona, scan, main manual 10-20 detik, generate, baca kode, baru Run.")

    local AgentList = { "luau-scripter", "aim-engineer", "remote-cartographer", "prompt-engineer", "ui-builder", "perf-guard", "reality-checker" }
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

    local sProv = AIT:section("Provider")
    sProv:paragraph("Provider", "Setelan disimpan per key di server. Gemini = bawaan, kosongkan key.")
    local ProvList = { "gemini" }
    pcall(function()
        if AI.origin == "" then return end
        local d = Http:JSONDecode(game:HttpGet(AI.origin .. "/api/providers"))
        local o = {}
        for _, p in ipairs(d.providers or {}) do o[#o + 1] = p.slug end
        if #o > 0 then ProvList = o end
    end)
    sProv:dropdown({ title = "Provider", values = ProvList, value = AI.provider, cb = function(v) AI.provider = v end })
    sProv:input({ title = "API key provider", value = AI.apiKey, placeholder = "kosongkan = pakai yang tersimpan", cb = function(v) AI.apiKey = v end })
    sProv:input({ title = "Base URL (custom)", value = AI.baseUrl, placeholder = "https://host/v1", cb = function(v) AI.baseUrl = v end })
    sProv:input({ title = "Model", value = AI.model, placeholder = "kosongkan = default provider", cb = function(v) AI.model = v end })
    sProv:button({ title = "Muat setelan key", icon = "download", cb = function() AI.loadProv() end })
    sProv:button({ title = "Simpan ke key", icon = "save", color = Color3.fromHex("#1d6b45"), cb = function() AI.saveProv() end })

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
        GT:paragraph("PlaceId " .. game.PlaceId .. " belum ada preset", "Pakai tab Universal / Aim / Tools, atau coba tab AI.")
    end

    util.notify("SanHub", "v" .. VERSION .. " · UI: " .. backend)
end

local function main()
    local entry = Games[game.PlaceId] or Games[game.GameId]
    if not entry then
        local n = game.Name:lower()
        for h, id in pairs(Hints) do if n:find(h, 1, true) then entry = Games[id] break end end
    end
    if entry and entry.preset then
        for k, v in pairs(entry.preset) do Aim[k] = v end
    end

    local ad, backend = pickBackend()
    if not ad then ad, backend = fallbackAdapter(), "internal" end

    local ok, err = pcall(build, ad, backend, entry)
    if ok then
        if entry and entry.preset then
            task.delay(1.5, function() pcall(Aim.set, true) end)
        end
        task.delay(2, function() pcall(AI.loadProv) end)
        return
    end

    warn("[SanHub] UI gagal: " .. tostring(err))
    pcall(function() if WIN and WIN.destroy then WIN.destroy(WIN) end end)
    WIN = nil
    for k in pairs(running) do running[k] = false end
    local ok2, err2 = pcall(build, fallbackAdapter(), "internal", entry)
    if not ok2 then warn("[SanHub] internal gagal: " .. tostring(err2)) end
end

local function unload()
    ESP.clearAll()
    flyStop()
    Aim.set(false)
    for _, d in ipairs({ Aim.fovC, Aim.tgtC, Aim.dot }) do pcall(function() d:Destroy() end) end
    Aim.fovC, Aim.tgtC, Aim.dot = nil, nil, nil
    Aim.hbClear()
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

getgenv().__SANHUB = { util = util, unload = unload, version = VERSION, aim = Aim }

local ok, err = pcall(main)
if not ok then
    warn("[SanHub] fatal: " .. tostring(err))
    pcall(function() util.notify("SanHub fatal", tostring(err)) end)
    task.wait(0.2)
    pcall(unload)
end
