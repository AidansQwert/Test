--[[ Nebula Hub v7.0 · ONE LOADER
     Game detection, icon resolution, registry-driven modules, universal fallback.
     UI: NebulaUI v1.1 from this worker (/ui.lua). Registry: /lib/registry.lua. ]]

local API       = "https://test.sharpscrutal.workers.dev"
local ASSET_CDN = "https://raw.githubusercontent.com/AidansQwert/Test/main/assets/"
local KEY       = getgenv().NebulaKey or ""
local FALLBACK_ICON = "rbxassetid://7734068321"

if getgenv().NebulaTeardown then pcall(getgenv().NebulaTeardown) end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Http       = game:GetService("HttpService")
local MPS        = game:GetService("MarketplaceService")
local TPS        = game:GetService("TeleportService")
local VU         = game:GetService("VirtualUser")
local Lighting   = game:GetService("Lighting")
local LP         = Players.LocalPlayer

local ST, CFG, SL = { run = {}, hbOrig = {}, hbSize = 2, espHealth = false }, { speed = 16, jump = 50 }, nil
local ALIVE = true
local CONNS, DRAW, espCache = {}, {}, {}
local espOn, espBoxes = false, true

local function track(conn)
  CONNS[#CONNS + 1] = conn
  return conn
end

getgenv().NebulaTeardown = function()
  ALIVE = false
  for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
  for _, d in ipairs(DRAW) do pcall(function() d:Remove() end) end
  for k in pairs(espCache) do espCache[k] = nil end
  for part, size in pairs(ST.hbOrig) do pcall(function() part.Size = size end) end
  table.clear(CONNS); table.clear(DRAW); table.clear(ST.run); table.clear(ST.hbOrig)
  if getgenv().NebulaLoaded then pcall(function() getgenv().NebulaLoaded:Destroy() end) end
  getgenv().NebulaLoaded = nil
end

local function log(title, desc, dur)
  if SL then pcall(function() SL:Notification({ Title = title, Description = desc, Duration = dur or 4 }) end) end
end

local function post(path, body)
  local ok, res = pcall(function()
    return (request or http_request)({ Url = API .. path, Method = "POST",
      Headers = { ["Content-Type"] = "application/json" }, Body = Http:JSONEncode(body or {}) })
  end)
  if not ok or not res then return nil end
  local raw = type(res) == "table" and (res.Body or res.body) or res
  local ok2, data = pcall(Http.JSONDecode, Http, raw)
  return ok2 and data or nil
end

local function hwid()
  local id = "unknown"
  pcall(function() id = game:GetService("RbxAnalyticsService"):GetClientId() end)
  return id
end

local function char() return LP.Character end
local function root()
  local c = char()
  return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso"))
end
local function hum()
  local c = char()
  return c and c:FindFirstChildOfClass("Humanoid")
end

local function once(key, ms, fn)
  if ST.run[key] then return end
  ST.run[key] = task.spawn(function()
    while ALIVE and ST.run[key] do
      pcall(fn)
      task.wait(ms)
    end
  end)
end
local function stop(key) ST.run[key] = nil end

local function clickUI(needles)
  if type(needles) == "string" then needles = { needles } end
  local pg = LP:FindFirstChild("PlayerGui")
  if not pg then return false end
  for _, gui in ipairs(pg:GetDescendants()) do
    if gui:IsA("TextButton") or gui:IsA("ImageButton") then
      if gui.Visible then
        local label = (gui:IsA("TextButton") and gui.Text or gui.Name):lower()
        for _, needle in ipairs(needles) do
          if label:find(needle, 1, true) then
            pcall(function() gui:Click() end)
            return true
          end
        end
      end
    end
  end
  return false
end

local function rejoin() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end

--================ ICON =================
local function assetify(path)
  local fn = getcustomasset or getsynasset
  if not fn then return nil end
  local ok, a = pcall(fn, path)
  return ok and a or nil
end
local function download(url)
  local ok, body = pcall(function() return game:HttpGet(url) end)
  if ok and type(body) == "string" and #body > 500 then return body end
  return nil
end
local function gameIcon(slug)
  local cache = "Nebula/icon_" .. tostring(game.PlaceId) .. ".png"
  if isfile and isfile(cache) then
    local a = assetify(cache)
    if a then return a end
  end
  local body
  if slug then body = download(ASSET_CDN .. slug .. ".png") end
  if not body then
    local url
    local okU, uid = pcall(function()
      return Http:JSONDecode(game:HttpGet(
        "https://apis.roblox.com/universes/v1/places/" .. game.PlaceId .. "/universe")).universeId
    end)
    if okU and uid then
      local okI, icon = pcall(function()
        return Http:JSONDecode(game:HttpGet(
          "https://thumbnails.roblox.com/v1/games/icons?universeIds=" .. uid ..
          "&size=512x512&format=Png&isCircular=false")).data[1].imageUrl
      end)
      if okI and icon then url = icon end
    end
    if url then body = download(url) end
  end
  if not body then return nil end
  if writefile and (getcustomasset or getsynasset) then
    pcall(function() if not isfolder("Nebula") then makefolder("Nebula") end end)
    pcall(writefile, cache, body)
    local a = assetify(cache)
    if a then return a end
  end
  return nil
end

--================ ESP =================
local function attachESP(plr)
  if plr == LP or espCache[plr] then return end
  local tag = Drawing.new("Text")
  tag.Size, tag.Center, tag.Outline = 13, true, true
  tag.Color = Color3.fromRGB(201, 255, 87)
  local hp = Drawing.new("Text")
  hp.Size, hp.Center, hp.Outline = 11, true, true
  hp.Color = Color3.fromRGB(120, 255, 160)
  local box = Drawing.new("Square")
  box.Thickness, box.Filled, box.Color = 1, false, Color3.fromRGB(201, 255, 87)
  DRAW[#DRAW + 1] = tag
  DRAW[#DRAW + 1] = hp
  DRAW[#DRAW + 1] = box
  espCache[plr] = { tag = tag, hp = hp, box = box }
  track(RunService.RenderStepped:Connect(function()
    if not espCache[plr] then return end
    local c = plr.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not espOn or not hrp or not h or h.Health <= 0 then
      tag.Visible, box.Visible, hp.Visible = false, false, false
      return
    end
    local cam = workspace.CurrentCamera
    local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
    if not onScreen then
      tag.Visible, box.Visible, hp.Visible = false, false, false
      return
    end
    local dist = math.floor((cam.CFrame.Position - hrp.Position).Magnitude)
    tag.Position = Vector2.new(pos.X, pos.Y - 28)
    tag.Text = plr.Name .. " - " .. dist .. "m"
    tag.Visible = true
    hp.Position = Vector2.new(pos.X, pos.Y + 24)
    hp.Text = math.floor(h.Health) .. "/" .. math.floor(h.MaxHealth)
    hp.Visible = ST.espHealth
    local _, topY = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
    local _, botY = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
    box.Size = Vector2.new(46, math.abs(botY - topY))
    box.Position = Vector2.new(pos.X - 23, topY)
    box.Visible = espBoxes
  end))
end

local function setESP(on)
  espOn = on
  if on then
    for _, p in ipairs(Players:GetPlayers()) do attachESP(p) end
  else
    for plr, entry in pairs(espCache) do
      pcall(function() entry.tag:Remove() end)
      pcall(function() entry.hp:Remove() end)
      pcall(function() entry.box:Remove() end)
      espCache[plr] = nil
    end
    table.clear(DRAW)
  end
end

track(Players.PlayerAdded:Connect(function(p) if espOn then attachESP(p) end end))

--================ AIM =================
local AIM = { on = false, fov = 400, smooth = 4, wallCheck = false, silent = false,
  conn = nil, target = nil, bone = "Head", prediction = 0 }

local function aimPoint(charRef)
  local name = AIM.bone or "Head"
  return charRef:FindFirstChild(name) or charRef:FindFirstChild("Head") or charRef:FindFirstChild("HumanoidRootPart")
end

local function bestTarget()
  local cam = workspace.CurrentCamera
  local best, bestDist = nil, AIM.fov
  local mid = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
  for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP and p.Character then
      local part = aimPoint(p.Character)
      local ph = p.Character:FindFirstChildOfClass("Humanoid")
      if part and ph and ph.Health > 0 then
        local predicted = part.Position
        if AIM.prediction > 0 then
          predicted = predicted + part.AssemblyLinearVelocity * (AIM.prediction * 0.12)
        end
        local sp, onScreen = cam:WorldToViewportPoint(predicted)
        if onScreen then
          local d = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
          if d < bestDist then
            local visible = true
            if AIM.wallCheck then
              local par = RaycastParams.new()
              par.FilterDescendantsInstances = { LP.Character, cam }
              local hit = workspace:Raycast(cam.CFrame.Position, predicted - cam.CFrame.Position, par)
              visible = hit == nil or (hit.Instance and hit.Instance:IsDescendantOf(p.Character))
            end
            if visible then
              best, bestDist = { part = part, position = predicted }, d
            end
          end
        end
      end
    end
  end
  return best
end

local function aimStart()
  if AIM.conn then return end
  AIM.conn = track(RunService.RenderStepped:Connect(function()
    if not AIM.on then return end
    local t = bestTarget()
    AIM.target = t and t.part or nil
    if not t then return end
    local cam = workspace.CurrentCamera
    local goal = CFrame.lookAt(cam.CFrame.Position, t.position)
    cam.CFrame = AIM.silent and goal or cam.CFrame:Lerp(goal, math.clamp(1 / AIM.smooth, 0.05, 1))
  end))
end

local function aimStop()
  if AIM.conn then AIM.conn:Disconnect(); AIM.conn = nil end
  AIM.target = nil
  AIM.silent = false
end

local function hitbox(on, size)
  if on then
    local pad = size or ST.hbSize or 2
    once("hitbox", 0.9, function()
      for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
          for _, part in ipairs(p.Character:GetChildren()) do
            if part:IsA("BasePart") and not ST.hbOrig[part] then
              ST.hbOrig[part] = part.Size
              part.Size = part.Size + Vector3.new(pad, pad, pad)
            end
          end
        end
      end
    end)
  else
    stop("hitbox")
    for part, size0 in pairs(ST.hbOrig) do pcall(function() part.Size = size0 end) end
    table.clear(ST.hbOrig)
  end
end

--================ REGISTRY =================
local okReg, buildRegistry = pcall(function()
  return loadstring(game:HttpGet(API .. "/registry.lua?v=" .. os.time()))()
end)
if not okReg or type(buildRegistry) ~= "function" then
  warn("[Nebula] registry failed to load")
  return
end

local REGISTRY = buildRegistry({
  Players = Players, LP = LP, TPS = TPS, Http = Http, VU = VU, ST = ST,
  RunService = RunService, UIS = UIS, Lighting = Lighting,
  root = root, hum = hum, char = char, once = once, stop = stop,
  clickUI = clickUI, rejoin = rejoin, AIM = AIM, setESP = setESP, hitbox = hitbox,
  aimStart = aimStart, aimStop = aimStop,
})

--================ UI LIBRARY =================
local okLib, Lib = pcall(function()
  return loadstring(game:HttpGet(API .. "/ui.lua?v=" .. os.time()))()
end)
if not okLib or not Lib then
  warn("[Nebula] UI library failed to load")
  return
end
SL = Lib

--================ KEY GATE =================
local function promptKey()
  local w = Lib:CreateWindow({ Name = "Nebula", Subtitle = "Enter your key" })
  local box = w:CreateTabSection("Access"):CreateTab({ Name = "Key" }):CreateGroupbox({ Name = "License" })
  box:CreateInput({ Name = "Key", Placeholder = "XXXX-XXXX-XXXX-XXXX", Callback = function(v) KEY = v end })
  box:CreateButton({ Name = "Verify", Callback = function()
    local r = post("/api/validate", { key = KEY, hwid = hwid() })
    if r and r.valid then
      getgenv().NebulaKey = KEY
      log("Key accepted", "Re-run the script", 5)
    else
      log("Key rejected", (r and r.reason) or "server unreachable", 5)
    end
  end })
  box:CreateParagraph({ Content = "Keys last 24 hours and bind to this device on first use." })
end

--================ DETECTION =================
local gameName = ""
pcall(function() gameName = (MPS:GetProductInfo(game.PlaceId).Name or ""):lower() end)

local module
for _, m in ipairs(REGISTRY) do
  if table.find(m.placeIds, game.PlaceId) then module = m; break end
end
if not module then
  for _, m in ipairs(REGISTRY) do
    for _, n in ipairs(m.names) do
      if gameName:find(n, 1, true) then module = m; break end
    end
    if module then break end
  end
end
local detected = module ~= nil
module = module or { id = "universal", label = "Universal", features = {} }

--================ BOOT =================
local function boot()
  local Window = Lib:CreateWindow({
    Name = "Nebula Hub",
    Subtitle = (detected and module.label or "Universal") .. " - key valid",
  })
  getgenv().NebulaLoaded = Window
  Lib:EnableAutoSave("Nebula", "config.json")

  local function group(tab, name)
    local ok1, g = pcall(function() return tab:CreateGroupbox({ Name = name }) end)
    if ok1 and g then return g end
    return tab:CreateSection(name)
  end

  local function build(box, list)
    for _, f in ipairs(list) do
      local label = f.status == "v" and "[V] " or (f.status == "b" and "[B] " or "")
      if f.kind == "toggle" then
        box:CreateToggle({ Name = label .. f.name, Description = f.desc, Default = false,
          Callback = function(v) pcall(f.run, v) end })
      elseif f.kind == "slider" then
        box:CreateSlider({ Name = label .. f.name, Description = f.desc, Min = f.min, Max = f.max,
          Increment = f.inc, Default = f.def, Callback = function(v) pcall(f.run, v) end })
      elseif f.kind == "button" then
        box:CreateButton({ Name = label .. f.name, Description = f.desc,
          Callback = function() pcall(f.run) end })
      elseif f.kind == "input" then
        box:CreateInput({ Name = label .. f.name, Description = f.desc, Default = f.def,
          Callback = function(v) pcall(f.run, v) end })
      elseif f.kind == "dropdown" then
        box:CreateDropdown({ Name = label .. f.name, Description = f.desc, Options = f.options,
          Default = f.def, Callback = function(v) pcall(f.run, v) end })
      end
    end
  end

  if detected then
    local tab = Window:CreateTabSection(module.label):CreateTab({ Name = "Features" })
    local gb = group(tab, "Module")
    if module.note then gb:CreateParagraph({ Content = module.note }) end
    gb:CreateParagraph({ Content = "[V] verified logic  ·  [B] best effort" })
    build(gb, module.features)
  else
    log("Game not recognised", "Universal mode enabled", 6)
  end

  local core = Window:CreateTabSection("General")

  local move = group(core:CreateTab({ Name = "Character" }), "Movement")
  move:CreateSlider({ Name = "Walk Speed", Min = 16, Max = 300, Default = CFG.speed, Callback = function(v)
    CFG.speed = v
    local h = hum(); if h then h.WalkSpeed = v end
  end })
  move:CreateSlider({ Name = "Jump Power", Min = 50, Max = 500, Increment = 5, Default = CFG.jump, Callback = function(v)
    CFG.jump = v
    local h = hum(); if h then h.UseJumpPower = true; h.JumpPower = v end
  end })

  local flyConn, flyBV
  move:CreateToggle({ Name = "Fly", Default = false, Callback = function(on)
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if flyBV then flyBV:Destroy(); flyBV = nil end
    if not on then return end
    local r = root()
    if not r then return end
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = r
    flyConn = track(RunService.RenderStepped:Connect(function()
      if not flyBV then return end
      local cam = workspace.CurrentCamera
      local dir = Vector3.zero
      if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
      if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
      if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
      if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
      if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
      flyBV.Velocity = dir * (CFG.speed or 16) * 3
    end))
  end })

  local noclipConn
  move:CreateToggle({ Name = "Noclip", Default = false, Callback = function(on)
    if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
    if not on then return end
    noclipConn = track(RunService.Stepped:Connect(function()
      local c = char()
      if not c then return end
      for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
      end
    end))
  end })

  track(UIS.JumpRequest:Connect(function()
    if ST.infJump then
      local h = hum()
      if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
  end))

  local visual = group(core:CreateTab({ Name = "Visual" }), "Overlay")
  visual:CreateToggle({ Name = "Player ESP", Default = false, Callback = function(on) setESP(on) end })
  visual:CreateToggle({ Name = "ESP Boxes", Default = true, Callback = function(on) espBoxes = on end })
  visual:CreateToggle({ Name = "Fullbright", Default = false, Callback = function(on)
    Lighting.Ambient = on and Color3.fromRGB(180, 180, 180) or Color3.fromRGB(70, 70, 70)
    Lighting.Brightness = on and 3 or 1
  end })
  visual:CreateColorPicker({ Name = "ESP Colour", Default = Color3.fromRGB(201, 255, 87), Callback = function(col)
    for _, d in ipairs(DRAW) do pcall(function() d.Color = col end) end
  end })

  local util = group(core:CreateTab({ Name = "Utility" }), "Server")
  util:CreateButton({ Name = "Rejoin", Callback = rejoin })
  util:CreateButton({ Name = "Server Hop", Callback = function()
    pcall(function()
      local res = Http:JSONDecode(game:HttpGet(
        "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
      for _, s in ipairs(res.data or {}) do
        if s.playing < s.maxPlayers and s.id ~= game.JobId then
          TPS:TeleportToPlaceInstance(game.PlaceId, s.id, LP)
          break
        end
      end
    end)
  end })

  local antiAfk
  util:CreateToggle({ Name = "Anti AFK", Default = false, Callback = function(on)
    if antiAfk then antiAfk:Disconnect(); antiAfk = nil end
    if not on then return end
    antiAfk = track(LP.Idled:Connect(function()
      pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.zero) end)
    end))
  end })

  local look = group(core:CreateTab({ Name = "Interface" }), "Appearance")
  look:CreateDropdown({ Name = "Accent", Options = { "Lime", "Cyan", "Violet", "Rose", "Mono" },
    Default = "Lime", Callback = function(name) Lib:SetTheme(name) end })
  look:CreateColorPicker({ Name = "Custom Accent", Global = true, Default = Lib.Accent })
  look:CreateKeybind({ Name = "Hide Key", Default = "RightShift" })
  look:CreateToggle({ Name = "Hide Window", Default = false, Callback = function(on) Window:SetHidden(on) end })

  local info = Window:CreateTabSection("Info"):CreateTab({ Name = "Status" }):CreateGroupbox({ Name = "Session" })
  info:CreateLabel({ Name = "Detected: " .. (detected and module.label or "unknown") })
  info:CreateLabel({ Name = "PlaceId: " .. game.PlaceId })
  info:CreateButton({ Name = "Check Key", Callback = function()
    local r = post("/api/validate", { key = KEY, hwid = hwid() })
    if r and r.valid then
      log("Key active", math.floor((r.expiresAt - os.time() * 1000) / 60000) .. " minutes left", 5)
    else
      log("Key problem", (r and r.reason) or "server unreachable", 5)
    end
  end })
  info:CreateButton({ Name = "Reset Config", Callback = function()
    if writefile then pcall(writefile, "Nebula/config.json", "{}") end
    log("Config reset", "Re-execute to apply defaults", 5)
  end })

  log("Nebula Hub", detected and ("Module " .. module.label .. " loaded") or "Universal mode", 4)
end

if KEY == "" then
  promptKey()
else
  local chk = post("/api/validate", { key = KEY, hwid = hwid() })
  if chk and chk.valid then
    boot()
  else
    log("Key rejected", (chk and chk.reason) or "server unreachable", 6)
    promptKey()
  end
end
