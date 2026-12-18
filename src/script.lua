--[[ SanHub v3.2.0 | single file | Delta ]]
-- Universal (ESP/aim/movement/safety) jalan di SEMUA game.
-- Tab AI: scan remote -> Gemini nulis fitur -> Run.
-- UI pakai CoreGui sendiri, nggak butuh lib luar.

local loadstring = loadstring or load

if getgenv().__SANHUB_RUNNING and getgenv().__SANHUB and getgenv().__SANHUB.unload then
    pcall(getgenv().__SANHUB.unload)
end
getgenv().__SANHUB_RUNNING = true

local VERSION = "3.2.0"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TPS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local Http = game:GetService("HttpService")
local Tween = game:GetService("TweenService")
local LP = Players.LocalPlayer
local Cam = workspace.CurrentCamera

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
    util.notify("Dump", n .. " remote dicetak")
end

local gg = (getgenv and getgenv()) or {}
local AI = { goal = "", out = "", samples = {}, rec = {}, recording = false, hooked = false, maxLines = 180, maxLine = 140 }
AI.key = gg.__SANHUB_KEY or ""
AI.origin = gg.__SANHUB_ORIGIN or ""
AI.keyless = gg.__SANHUB_KEYLESS == true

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
    setOut("")
    setStatus("Minta ke Gemini...")
    local body = Http:JSONEncode({ key = AI.key, goal = AI.goal, context = AI.build() })
    local res, err = httpPost(AI.origin .. "/api/ai", body)
    if not res then return setStatus(err or "gagal") end
    local ok, data = pcall(function() return Http:JSONDecode(res) end)
    if not ok or type(data) ~= "table" then return setStatus("balasan bukan JSON") end
    if not data.ok then return setStatus(tostring(data.error or "gagal")) end
    AI.out = tostring(data.code or "")
    if AI.out == "" then return setStatus("Kode kosong") end
    setOut(AI.out)
    setStatus("Kode siap. Baca dulu, baru Run.")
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

local T = {
    bg = Color3.fromRGB(14, 10, 20),
    card = Color3.fromRGB(24, 17, 32),
    line = Color3.fromRGB(62, 42, 82),
    accent = Color3.fromRGB(195, 123, 229),
    text = Color3.fromRGB(236, 231, 245),
    muted = Color3.fromRGB(150, 140, 168),
}

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do pcall(function() o[k] = v end) end
    if parent then o.Parent = parent end
    return o
end
local function corner(p, r)
    mk("UICorner", { CornerRadius = UDim.new(0, r or 8) }, p)
end
local function label(parent, txt, size, color)
    return mk("TextLabel", {
        Size = size, BackgroundTransparency = 1, Font = Enum.Font.GothamMedium,
        TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = color or T.text, Text = txt, RichText = false,
    }, parent)
end

local UI = {}
function UI.mount(title, sub)
    local holder = (gethui and gethui()) or game:GetService("CoreGui")
    local vp = Cam.ViewportSize
    local W = math.clamp(vp.X - 50, 300, 540)
    local H = math.clamp(vp.Y - 130, 280, 440)

    local sg = mk("ScreenGui", {
        Name = "SanHubUI", ResetOnSpawn = false, IgnoreGuiInset = true,
        DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, holder)

    local main = mk("Frame", {
        Size = UDim2.fromOffset(W, H),
        Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2),
        BackgroundColor3 = T.bg, BorderSizePixel = 0,
    }, sg)
    corner(main, 12)
    mk("UIStroke", { Color = T.line, Thickness = 1 }, main)

    local header = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = T.card, BorderSizePixel = 0,
    }, main)
    corner(header, 12)
    mk("Frame", { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12), BackgroundColor3 = T.card, BorderSizePixel = 0 }, header)
    label(header, title, UDim2.new(1, -60, 0, 20), T.text).Position = UDim2.fromOffset(14, 8)
    label(header, "v" .. VERSION .. " · " .. tostring(sub or ""), UDim2.new(1, -60, 0, 14), T.muted).Position = UDim2.fromOffset(14, 26)

    local close = mk("TextButton", {
        Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -34, 0, 11),
        BackgroundColor3 = T.card, Text = "×", Font = Enum.Font.GothamBold,
        TextSize = 18, TextColor3 = T.muted, AutoButtonColor = false, BorderSizePixel = 0,
    }, header)
    corner(close, 6)

    local tabCol = mk("Frame", {
        Size = UDim2.new(0, 116, 1, -54), Position = UDim2.fromOffset(8, 48),
        BackgroundTransparency = 1,
    }, main)
    mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabCol)

    local content = mk("ScrollingFrame", {
        Size = UDim2.new(1, -140, 1, -54), Position = UDim2.fromOffset(130, 48),
        BackgroundColor3 = T.card, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = T.accent, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, content and main or main)
    corner(content, 10)

    local pages, buttons = {}, {}
    local function show(name)
        for n, p in pairs(pages) do p.Visible = (n == name) end
        for n, b in pairs(buttons) do
            b.BackgroundColor3 = (n == name) and T.accent or T.card
            b.TextColor3 = (n == name) and T.bg or T.muted
        end
    end

    local function makeTab(name)
        local b = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = T.card, Text = name,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.muted,
            AutoButtonColor = false, BorderSizePixel = 0,
        }, tabCol)
        corner(b, 7)
        local page = mk("ScrollingFrame", {
            Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8),
            BackgroundTransparency = 1, ScrollBarThickness = 3,
            ScrollBarImageColor3 = T.accent, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
        }, content)
        mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
        pages[name] = page
        buttons[name] = b
        b.MouseButton1Click:Connect(function() show(name) end)
        return page
    end

    local order = 0
    local function api(page)
        local a = {}
        local function row(h)
            order += 1
            return mk("Frame", {
                Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1,
                LayoutOrder = order,
            }, page)
        end
        function a:section(name)
            order += 1
            local h = label(page, string.upper(name), UDim2.new(1, 0, 0, 20), T.accent)
            h.LayoutOrder = order
            h.TextSize = 11
            h.Font = Enum.Font.GothamBold
            return a
        end
        function a:toggle(c)
            local r = row(32)
            label(r, c.name, UDim2.new(1, -54, 1, 0), T.text)
            local sw = mk("TextButton", {
                Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -44, 0.5, -10),
                BackgroundColor3 = T.line, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            }, r)
            corner(sw, 10)
            local knob = mk("Frame", {
                Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(2, 2),
                BackgroundColor3 = T.text, BorderSizePixel = 0,
            }, sw)
            corner(knob, 8)
            local on = c.default and true or false
            local function paint()
                sw.BackgroundColor3 = on and T.accent or T.line
                knob.Position = UDim2.fromOffset(on and 22 or 2, 2)
            end
            paint()
            sw.MouseButton1Click:Connect(function()
                on = not on
                paint()
                if c.cb then pcall(c.cb, on) end
            end)
        end
        function a:slider(c)
            local r = row(42)
            label(r, c.name, UDim2.new(1, -70, 0, 18), T.text)
            local val = label(r, tostring(c.default or c.min) .. (c.suffix or ""), UDim2.new(0, 64, 0, 18), T.accent)
            val.TextXAlignment = Enum.TextXAlignment.Right
            val.Position = UDim2.new(1, -64, 0, 0)
            local bar = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0, 26),
                BackgroundColor3 = T.line, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
            }, r)
            corner(bar, 3)
            local fill = mk("Frame", {
                Size = UDim2.fromScale(0, 1), BackgroundColor3 = T.accent, BorderSizePixel = 0,
            }, bar)
            corner(fill, 3)
            local function apply(x)
                local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                local v = c.min + (c.max - c.min) * a
                local inc = c.inc or 1
                v = math.clamp(math.floor(v / inc + 0.5) * inc, c.min, c.max)
                fill.Size = UDim2.fromScale((v - c.min) / math.max(c.max - c.min, 1e-6), 1)
                val.Text = tostring(v) .. (c.suffix or "")
                if c.cb then pcall(c.cb, v) end
            end
            fill.Size = UDim2.fromScale((c.default or c.min) == c.min and 0 or ((c.default or c.min) - c.min) / math.max(c.max - c.min, 1e-6), 1)
            bar.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    apply(i.Position.X)
                end
            end)
            bar.InputChanged:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
                    if UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or i.UserInputType == Enum.UserInputType.Touch then
                        apply(i.Position.X)
                    end
                end
            end)
        end
        function a:button(c)
            local r = row(30)
            local b = mk("TextButton", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.line, Text = c.name,
                Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.text,
                AutoButtonColor = false, BorderSizePixel = 0,
            }, r)
            corner(b, 7)
            b.MouseButton1Click:Connect(function()
                if c.cb then pcall(c.cb) end
            end)
        end
        function a:paragraph(t, txt)
            local r = row(30)
            label(r, t, UDim2.new(1, 0, 0, 14), T.text).TextSize = 11
            label(r, txt, UDim2.new(1, 0, 0, 14), T.muted).Position = UDim2.fromOffset(0, 15).Y and UDim2.fromOffset(0, 15) or UDim2.fromOffset(0, 15)
            local sub2 = r:FindFirstChildOfClass("TextLabel")
            if sub2 then sub2.TextSize = 11 end
        end
        function a:dropdown(c)
            local r = row(30)
            label(r, c.name, UDim2.new(0.5, -4, 1, 0), T.text)
            local i = 1
            local b = mk("TextButton", {
                Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.new(0.5, 0, 0, 0),
                BackgroundColor3 = T.line, Text = tostring(c.default or c.options[1]),
                Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.accent,
                AutoButtonColor = false, BorderSizePixel = 0,
            }, r)
            corner(b, 7)
            b.MouseButton1Click:Connect(function()
                i = i % #c.options + 1
                b.Text = c.options[i]
                if c.cb then pcall(c.cb, c.options[i]) end
            end)
        end
        function a:input(c)
            local r = row(62)
            label(r, c.name, UDim2.new(1, 0, 0, 16), T.text)
            local box = mk("TextBox", {
                Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 20),
                BackgroundColor3 = T.bg, Text = c.default or "", PlaceholderText = c.placeholder or "",
                PlaceholderColor3 = T.muted, Font = Enum.Font.Code, TextSize = 12,
                TextColor3 = T.text, ClearTextOnFocus = false, TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                BorderSizePixel = 0,
            }, r)
            corner(box, 7)
            mk("UIStroke", { Color = T.line, Thickness = 1 }, box)
            box.FocusLost:Connect(function() if c.cb then pcall(c.cb, box.Text) end end)
            return box
        end
        function a:output(h)
            local r = row(h or 170)
            local sf = mk("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.bg, BorderSizePixel = 0,
                ScrollBarThickness = 3, ScrollBarImageColor3 = T.accent, CanvasSize = UDim2.new(),
            }, r)
            corner(sf, 7)
            local box = mk("TextBox", {
                Size = UDim2.new(1, -12, 0, 0), Position = UDim2.fromOffset(6, 6),
                BackgroundTransparency = 1, Text = "", Font = Enum.Font.Code, TextSize = 11,
                TextColor3 = T.text, ClearTextOnFocus = false, TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
            }, sf)
            box:GetPropertyChangedSignal("TextBounds"):Connect(function()
                sf.CanvasSize = UDim2.fromOffset(0, box.TextBounds.Y + 14)
            end)
            return box
        end
        return a
    end

    local app = {}
    function app.tab(name) return api(makeTab(name)) end

    -- drag
    local drag, dStart, sPos
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, dStart, sPos = true, i.Position, main.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if not drag then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
            local d = i.Position - dStart
            main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
        end
    end))
    track(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end))

    -- toast
    local toastBox = mk("Frame", {
        Size = UDim2.fromOffset(240, 44), Position = UDim2.new(0.5, -120, 1, -60),
        BackgroundColor3 = T.card, BorderSizePixel = 0, Visible = false,
    }, sg)
    corner(toastBox, 10)
    mk("UIStroke", { Color = T.line, Thickness = 1 }, toastBox)
    local toastTitle = label(toastBox, "", UDim2.new(1, -16, 0, 16), T.accent)
    toastTitle.Position = UDim2.fromOffset(10, 6)
    toastTitle.Font = Enum.Font.GothamBold
    toastTitle.TextSize = 12
    local toastMsg = label(toastBox, "", UDim2.new(1, -16, 0, 16), T.text)
    toastMsg.Position = UDim2.fromOffset(10, 22)
    toastMsg.TextSize = 11
    toastMsg.TextWrapped = true

    Notify = function(t, m)
        toastTitle.Text = tostring(t)
        toastMsg.Text = tostring(m)
        toastBox.Visible = true
        toastBox.BackgroundTransparency = 0
        task.delay(3, function()
            if toastBox and toastBox.Parent then toastBox.Visible = false end
        end)
    end

    -- hide / show
    local visible = true
    local function setVis(v)
        visible = v
        main.Visible = v
    end
    close.MouseButton1Click:Connect(function() setVis(false) end)
    local open = mk("TextButton", {
        Size = UDim2.fromOffset(38, 38), Position = UDim2.new(1, -50, 1, -50),
        BackgroundColor3 = T.accent, Text = "S", Font = Enum.Font.GothamBold,
        TextSize = 15, TextColor3 = T.bg, AutoButtonColor = false, BorderSizePixel = 0,
        Visible = false,
    }, sg)
    corner(open, 19)
    open.MouseButton1Click:Connect(function() setVis(true) end)
    track(UIS.InputBegan:Connect(function(i, g)
        if g then return end
        if i.KeyCode == Enum.KeyCode.RightShift then
            setVis(not visible)
            open.Visible = not visible
        end
    end))
    close.MouseButton1Click:Connect(function() open.Visible = true end)

    function app.destroy()
        pcall(function() sg:Destroy() end)
    end

    return app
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
    local entry = Games[game.PlaceId] or Games[game.GameId]
    if not entry then
        local n = game.Name:lower()
        for h, id in pairs(Hints) do if n:find(h, 1, true) then entry = Games[id] break end end
    end

    local app = UI.mount(entry and ("SanHub | " .. entry.name) or "SanHub", VERSION)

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

    local Tools = app.tab("Tools")
    local t1 = Tools:section("Debug")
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
    local t2 = Tools:section("Safety")
    t2:toggle({ name = "Auto Rejoin", default = true, cb = function(v) SF.rejoin = v end })
    t2:button({ name = "Rejoin Sekarang", cb = function() SF.rejoinNow(0) end })
    t2:button({ name = "Unload", cb = function() getgenv().__SANHUB.unload() end })

    local AIT = app.tab("AI")
    local a1 = AIT:section("Generator")
    local outBox
    a1:paragraph("Cara pakai", "Scan -> main manual 10-20 detik -> Generate -> baca kode -> Run.")
    a1:input({ name = "Key ESP", default = AI.key, placeholder = "ESP-XXXX-XXXX-XXXX", cb = function(v)
        AI.key = (v:gsub("%s", "")):upper()
    end })
    a1:input({ name = "Mau bikin fitur apa", placeholder = "contoh: auto ambil coin terdekat", cb = function(v) AI.goal = v end })
    a1:button({ name = "1. Scan Game", cb = function() AI.scan() end })
    a1:button({ name = "2. Generate", cb = function()
        AI.generate(function(code) if outBox then outBox.Text = code end end, function(msg) util.notify("AI", msg) end)
    end })
    local a2 = AIT:section("Hasil")
    outBox = a2:output(170)
    local a3 = AIT:section("Jalankan")
    a3:button({ name = "Run", cb = function() if outBox.Text ~= "" then AI.run(outBox.Text) end end })
    a3:button({ name = "Stop", cb = function() AI.stop() util.notify("AI", "Stop dikirim") end })
    a3:button({ name = "Copy", cb = function() pcall(function() setclipboard(outBox.Text) end) util.notify("AI", "Disalin") end })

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

    util.notify("SanHub", "v" .. VERSION .. " siap · RightShift buka/tutup")
end

local function unload()
    ESP.clearAll()
    flyStop()
    for k in pairs(running) do running[k] = false end
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    if Rayfield and Rayfield.destroy then Rayfield.destroy() end
    AI.recording = false
    AI.stop()
    getgenv().__SANHUB_RUNNING = false
    print("[SanHub] unloaded")
end

local Rayfield = nil
getgenv().__SANHUB = { util = util, unload = unload, version = VERSION }

local ok, err = pcall(function()
    Rayfield = nil
    main()
end)
if not ok then warn("[SanHub] fatal: " .. tostring(err)) unload() end
