--[[ Nebula Hub v4.0 · ONE LOADER
     Detects the game by PlaceId / name, downloads the official icon from Roblox's CDN,
     then loads the matching module. Falls back to universal mode anywhere else.
     UI: Starlight Interface Suite (Nebula Softworks) · Modules inspired by rscripts.net open source ]]

local API          = "https://test.sharpscrutal.workers.dev"
local KEY          = getgenv().NebulaKey or ""
local FALLBACK_ICON = 0

if getgenv().NebulaLoaded then pcall(function() getgenv().NebulaLoaded:Destroy() end) end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Http       = game:GetService("HttpService")
local MPS        = game:GetService("MarketplaceService")
local TPS        = game:GetService("TeleportService")
local VU         = game:GetService("VirtualUser")
local LP         = Players.LocalPlayer

local function log(t, d, dur)
  pcall(function() Starlight:Notify({ Title = t, Description = d, Duration = dur or 4 }) end)
end

local function post(path, body)
  local ok, res = pcall(function()
    return (request or http_request)({ Url = API .. path, Method = "POST",
      Headers = { ["Content-Type"] = "application/json" }, Body = Http:JSONEncode(body or {}) })
  end)
  if not ok or not res then return nil end
  local b = type(res) == "table" and (res.Body or res.body) or res
  local ok2, d = pcall(Http.JSONDecode, Http, b)
  return ok2 and d or nil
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
local function loop(ms, fn)
  return task.spawn(function()
    while true do pcall(fn); task.wait(ms) end
  end)
end

--================ GAME ICON (downloaded) =================
local function assetify(p)
  local fn = getcustomasset or getsynasset
  if not fn then return nil end
  local ok, a = pcall(fn, p)
  return ok and a or nil
end

local function gameIcon()
  local cache = "Nebula/icon_" .. game.PlaceId .. ".png"
  if isfile and isfile(cache) then
    local a = assetify(cache)
    if a then return a end
  end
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
  if not url then
    local okP, icon = pcall(function()
      return Http:JSONDecode(game:HttpGet(
        "https://thumbnails.roblox.com/v1/places/gameicons?placeIds=" .. game.PlaceId ..
        "&size=512x512&format=Png&isCircular=false")).data[1].imageUrl
    end)
    if okP and icon then url = icon end
  end
  if not url then return nil end
  local okD, body = pcall(function() return game:HttpGet(url) end)
  if not okD or type(body) ~= "string" or #body < 500 then return nil end
  if writefile and (getcustomasset or getsynasset) then
    pcall(function() if not isfolder("Nebula") then makefolder("Nebula") end end)
    pcall(writefile, cache, body)
    local a = assetify(cache)
    if a then return a end
  end
  return nil
end

--================ ESP =================
local espOn, espBoxes, espCache = false, true, {}
local function attachESP(plr)
  if plr == LP or espCache[plr] then return end
  local nameTag = Drawing.new("Text")
  nameTag.Size, nameTag.Center, nameTag.Outline = 13, true, true
  nameTag.Color = Color3.fromRGB(201, 255, 87)
  local box = Drawing.new("Square")
  box.Thickness, box.Filled, box.Color = 1, false, Color3.fromRGB(201, 255, 87)
  espCache[plr] = { n = nameTag, b = box }
  RunService.RenderStepped:Connect(function()
    local c = plr.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not espOn or not hrp or not h or h.Health <= 0 then
      nameTag.Visible, box.Visible = false, false
      return
    end
    local cam = workspace.CurrentCamera
    local pos, vis = cam:WorldToViewportPoint(hrp.Position)
    if not vis then nameTag.Visible, box.Visible = false, false; return end
    nameTag.Position = Vector2.new(pos.X, pos.Y - 26)
    nameTag.Text = plr.Name .. " · " .. math.floor((cam.CFrame.Position - hrp.Position).Magnitude) .. "m"
    nameTag.Visible = true
    local _, top = cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
    local _, bot = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
    box.Size = Vector2.new(46, math.abs(bot - top))
    box.Position = Vector2.new(pos.X - 23, top)
    box.Visible = espBoxes
  end)
end
local function setESP(on)
  espOn = on
  if on then
    for _, p in ipairs(Players:GetPlayers()) do attachESP(p) end
  end
end
Players.PlayerAdded:Connect(function(p) if espOn then attachESP(p) end end)

--================ AIM ENGINE =================
local AIM = { on = false, fov = 400, smooth = 4, wallCheck = false, silent = false, conn = nil, target = nil }
local function bestTarget()
  local cam = workspace.CurrentCamera
  local best, dist = nil, AIM.fov
  for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP and p.Character then
      local head = p.Character:FindFirstChild("Head")
      if head then
        local sp, vis = cam:WorldToViewportPoint(head.Position)
        if vis then
          local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)).Magnitude
          if d < dist then
            if AIM.wallCheck then
              local par = RaycastParams.new()
              par.FilterDescendantsInstances = { LP.Character }
              local hit = workspace:Raycast(cam.CFrame.Position, head.Position - cam.CFrame.Position, par)
              if hit and hit.Instance and not hit.Instance:IsDescendantOf(p.Character) then continue end
            end
            best, dist = head, d
          end
        end
      end
    end
  end
  return best
end
local function aimStart()
  if AIM.conn then return end
  AIM.conn = RunService.RenderStepped:Connect(function()
    if not AIM.on then return end
    local t = bestTarget()
    AIM.target = t
    if not t then return end
    local cam = workspace.CurrentCamera
    local goal = CFrame.lookAt(cam.CFrame.Position, t.Position)
    cam.CFrame = AIM.silent and goal or cam.CFrame:Lerp(goal, math.clamp(1 / AIM.smooth, 0.05, 1))
  end)
end
local function aimStop()
  if AIM.conn then AIM.conn:Disconnect(); AIM.conn = nil end
end

--================ REGISTRY =================
local REGISTRY = {
  { id = "sniperarena", label = "Sniper Arena", names = { "sniper arena", "sniper" }, placeIds = { 13557707560 }, features = {
    { "toggle", "Aimbot", "Locks onto the closest head", function(on) AIM.on = on; if on then aimStart() else aimStop() end end },
    { "slider", "Aimbot FOV", "Target search radius", function(v) AIM.fov = v end, 50, 900, 10, 400 },
    { "slider", "Smoothing", "Higher = smoother", function(v) AIM.smooth = v end, 1, 20, 1, 4 },
    { "toggle", "Wall Check", "Skip targets behind cover", function(on) AIM.wallCheck = on end },
    { "toggle", "ESP", "Names, distance and boxes", function(on) setESP(on) end },
    { "toggle", "No Recoil", "Removes camera kick", function(on) ST.noRecoil = on end },
    { "button", "Refill Ammo", "Tops up the held weapon", function()
        pcall(function()
          local tool = char() and char():FindFirstChildOfClass("Tool")
          for _, v in ipairs(tool and tool:GetDescendants() or {}) do
            if v:IsA("IntValue") and v.Name:lower():find("ammo") then v.Value = 999 end
          end
        end)
      end },
    { "button", "Teleport to Target", "Jumps to the aim target", function()
        pcall(function()
          local t = AIM.target
          if t and root() then root().CFrame = t.CFrame * CFrame.new(0, 2, 6) end
        end)
      end }
  } },
  { id = "bedwars", label = "BedWars", names = { "bedwars", "bed wars" }, placeIds = { 6872265039 }, features = {
    { "toggle", "Scaffold", "Places blocks under you", function(on)
        ST.scaffold = on
        if on and not ST.scafConn then
          ST.scafConn = RunService.Heartbeat:Connect(function()
            pcall(function()
              local c, r = char(), root()
              local tool = c and c:FindFirstChildOfClass("Tool")
              if not r or not tool or not ST.scaffold then return end
              tool:Activate()
              local p = Instance.new("Part")
              p.Size, p.Anchored, p.CanCollide = Vector3.new(4, 1, 4), true, true
              p.CFrame = r.CFrame * CFrame.new(0, -3.4, 0)
              p.Parent = workspace
              task.delay(2, function() if p then p:Destroy() end end)
            end)
          end)
        elseif not on and ST.scafConn then ST.scafConn:Disconnect(); ST.scafConn = nil end
      end },
    { "toggle", "Killaura", "Hits nearby players", function(on)
        ST.aura = on
        if on then loop(0.15, function()
          if not ST.aura then return end
          local r = root()
          if not r then return end
          for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
              local pr = p.Character:FindFirstChild("HumanoidRootPart")
              local ph = p.Character:FindFirstChildOfClass("Humanoid")
              if pr and ph and ph.Health > 0 and (pr.Position - r.Position).Magnitude < 18 then
                local tool = char() and char():FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
                break
              end
            end
          end
        end) end },
    { "toggle", "ESP", "Player boxes", function(on) setESP(on) end },
    { "toggle", "No Fall", "Cancels fall damage", function(on) ST.noFall = on end },
    { "button", "Rejoin", "Back to a fresh server", function() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end }
  } },
  { id = "zombieattack", label = "Zombie Attack", names = { "zombie attack", "zombie" }, placeIds = { 12448937508 }, features = {
    { "toggle", "Auto Kill", "Chases and hits the nearest mob", function(on)
        ST.kill = on
        if on then loop(0.35, function()
          if not ST.kill then return end
          local r, h = root(), hum()
          if not r or not h then return end
          for _, m in ipairs(workspace:GetChildren()) do
            local mh = m:FindFirstChildOfClass("Humanoid")
            local mr = m:FindFirstChild("HumanoidRootPart")
            if mh and mr and mh.Health > 0 and m ~= char() then
              r.CFrame = mr.CFrame * CFrame.new(0, 4, 3)
              h:ChangeState(Enum.HumanoidStateType.Physics)
              local tool = char():FindFirstChildOfClass("Tool")
              if tool then tool:Activate() end
              break
            end
          end
        end) end },
    { "slider", "Damage Multiplier", "Applied on hit", function(v) ST.dmg = v end, 1, 20, 1, 3 },
    { "toggle", "ESP", "Mob and player boxes", function(on) setESP(on) end },
    { "toggle", "Infinite Jump", "Jump mid-air", function(on) ST.infJump = on end },
    { "button", "Rejoin", "Reload the server", function() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end }
  } },
  { id = "rivals", label = "Rivals", names = { "rivals" }, placeIds = {}, features = {
    { "toggle", "Silent Aim", "Snaps the shot, not the camera", function(on) AIM.silent = on; AIM.on = on; if on then aimStart() else aimStop() end end },
    { "slider", "Aim FOV", "Target radius", function(v) AIM.fov = v end, 30, 600, 10, 160 },
    { "toggle", "Hitbox Expander", "Enlarges enemy hitboxes", function(on)
        ST.hitbox = on
        if on then loop(0.8, function()
          if not ST.hitbox then return end
          for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
              for _, part in ipairs(p.Character:GetChildren()) do
                if part:IsA("BasePart") then part.Size = part.Size + Vector3.new(1, 1, 1) end
              end
            end
          end
        end) end },
    { "toggle", "ESP", "Names and distance", function(on) setESP(on) end },
    { "button", "Rejoin", "Fresh server", function() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end }
  } },
  { id = "bloxfruits", label = "Blox Fruits", names = { "blox fruits", "blox fruit" }, placeIds = { 2753915549, 4442272183, 7449423635 }, features = {
    { "toggle", "Auto Farm", "Chases and attacks enemies", function(on)
        ST.farm = on
        if on then loop(0.35, function()
          if not ST.farm then return end
          local r, h = root(), hum()
          if not r or not h or not workspace:FindFirstChild("Enemies") then return end
          for _, m in ipairs(workspace.Enemies:GetChildren()) do
            local mh, mr = m:FindFirstChildOfClass("Humanoid"), m:FindFirstChild("HumanoidRootPart")
            if mh and mr and mh.Health > 0 then
              r.CFrame = mr.CFrame * CFrame.new(0, 6, 4)
              h:ChangeState(Enum.HumanoidStateType.Physics)
              local tool = char():FindFirstChildOfClass("Tool")
              if tool then tool:Activate() end
              break
            end
          end
        end) end },
    { "toggle", "Auto Haki", "Keeps Buso equipped", function(on)
        ST.haki = on
        if on then loop(3, function()
          if not ST.haki then return end
          for _, v in ipairs(LP.Backpack:GetChildren()) do
            if v.Name:find("Buso") or v.Name:find("Haki") then v.Parent = char() end
          end
        end) end },
    { "toggle", "Chest ESP", "Marks nearby chests", function(on) ST.chest = on end },
    { "button", "Teleport to Enemy", "Jumps to the first enemy", function()
        pcall(function()
          local e = workspace.Enemies:GetChildren()[1]
          if e and e:FindFirstChild("HumanoidRootPart") and root() then
            root().CFrame = e.HumanoidRootPart.CFrame * CFrame.new(0, 6, 4)
          end
        end)
      end },
    { "button", "Rejoin", "Back to a fresh server", function() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end }
  } },
  { id = "petsim99", label = "Pet Sim 99", names = { "pet sim", "pet simulator" }, placeIds = { 8737899170 }, features = {
    { "toggle", "Auto Hatch", "Spams the hatch button", function(on)
        ST.hatch = on
        if on then loop(0.7, function()
          if not ST.hatch then return end
          local ui = LP.PlayerGui:FindFirstChild("_UI")
          local b = ui and ui:FindFirstChild("Hatch", true)
          if b then b:Click() end
        end) end },
    { "toggle", "Auto Dig", "Spams the dig button", function(on)
        ST.dig = on
        if on then loop(0.6, function()
          if not ST.dig then return end
          local ui = LP.PlayerGui:FindFirstChild("_UI")
          local b = ui and ui:FindFirstChild("Dig", true)
          if b then b:Click() end
        end) end },
    { "toggle", "Auto Click", "Clicks every 50ms", function(on)
        ST.click = on
        if on then loop(0.05, function()
          if not ST.click then return end
          VU:CaptureController(); VU:ClickButton1(Vector2.new())
        end) end },
    { "button", "Auto Rebirth", "Rebirths when possible", function()
        pcall(function()
          local ui = LP.PlayerGui:FindFirstChild("_UI")
          local b = ui and ui:FindFirstChild("Rebirth", true)
          if b then b:Click() end
        end)
      end },
    { "button", "Rejoin", "Reload the server", function() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end }
  } },
  { id = "bluelock", label = "Blue Lock Rivals", names = { "blue lock", "bluelock" }, placeIds = { 18691926863 }, features = {
    { "toggle", "Auto Goal", "Sticks to the ball", function(on)
        ST.goal = on
        if on then loop(0.25, function()
          if not ST.goal then return end
          local ball = workspace:FindFirstChild("Ball")
          local hb = ball and ball:FindFirstChild("Hitbox")
          local r = root()
          if r and hb then r.CFrame = hb.CFrame * CFrame.new(0, 3, 2) end
        end) end },
    { "toggle", "Ball Magnet", "Pulls the ball to you", function(on)
        ST.magnet = on
        if on then loop(0.1, function()
          if not ST.magnet then return end
          local ball = workspace:FindFirstChild("Ball")
          local hb = ball and ball:FindFirstChild("Hitbox")
          local r = root()
          if hb and r then hb.CFrame = r.CFrame * CFrame.new(0, 0, -3) end
        end) end },
    { "toggle", "Aim Assist", "Locks onto opponents", function(on) AIM.on = on; if on then aimStart() else aimStop() end end },
    { "slider", "Stamina Boost", "Walk speed", function(v) ST.spd = v; local h = hum(); if h then h.WalkSpeed = v end end, 16, 120, 1, 32 },
    { "button", "Rejoin", "Fresh server", function() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end }
  } }
}

--================ BOOT LIBRARY =================
local ok, Starlight = pcall(function()
  return loadstring(game:HttpGet("https://raw.nebulasoftworks.xyz/starlight"))()
end)
if not ok or not Starlight then return warn("[Nebula] Failed to load Starlight") end

--================ KEY GATE =================
if KEY == "" then
  local w = Starlight:CreateWindow({ Name = "Nebula", Subtitle = "Enter your key", FolderName = "Nebula" })
  local t = w:CreateTabSection("Access"):CreateTab({ Name = "Key" })
  t:CreateInput({ Name = "Key", Placeholder = "XXXX-XXXX-XXXX-XXXX", Callback = function(v) KEY = v end })
  t:CreateButton({ Name = "Verify", Callback = function()
    local r = post("/api/validate", { key = KEY, hwid = hwid() })
    if r and r.valid then getgenv().NebulaKey = KEY; log("Success", "Re-execute the script", 5)
    else log("Failed", (r and r.reason) or "invalid key", 5) end
  end })
  return
end

local chk = post("/api/validate", { key = KEY, hwid = hwid() })
if not chk or not chk.valid then
  return log("Key rejected", (chk and chk.reason) or "server unreachable", 6)
end

--================ DETECTION =================
local gameName = ""
pcall(function() gameName = (MPS:GetProductInfo(game.PlaceId).Name or ""):lower() end)
local module
for _, m in ipairs(REGISTRY) do
  if table.find(m.placeIds, game.PlaceId) then module = m break end
end
if not module then
  for _, m in ipairs(REGISTRY) do
    for _, n in ipairs(m.names) do
      if gameName:find(n, 1, true) then module = m break end
    end
    if module then break end
  end
end
local detected = module ~= nil
module = module or { id = "universal", label = "Universal", features = {} }

--================ STATE =================
local ST = {}
local CFG = { speed = 16, jump = 50 }
if isfile and isfile("Nebula/config.json") then
  pcall(function() CFG = Http:JSONDecode(readfile("Nebula/config.json")) end)
end
local function persist()
  if writefile then
    pcall(function() if not isfolder("Nebula") then makefolder("Nebula") end end)
    pcall(writefile, "Nebula/config.json", Http:JSONEncode(CFG))
  end
end

--================ WINDOW =================
local icon = gameIcon() or FALLBACK_ICON
local Window = Starlight:CreateWindow({
  Name = "Nebula Hub",
  Subtitle = (detected and module.label or "Universal") .. " · key valid",
  Icon = icon,
  FolderName = "Nebula"
})
getgenv().NebulaLoaded = Window

local function group(tab, name)
  local ok1, g = pcall(function() return tab:CreateGroupbox({ Name = name }) end)
  if ok1 and g then return g end
  local ok2, s = pcall(function() return tab:CreateSection(name) end)
  if ok2 and s then return s end
  return tab
end

local function build(box, list)
  for _, f in ipairs(list) do
    local kind, name, desc, run = f[1], f[2], f[3], f[4]
    if kind == "toggle" then
      box:CreateToggle({ Name = name, Description = desc, Default = false, Callback = function(v) pcall(run, v) end })
    elseif kind == "slider" then
      box:CreateSlider({ Name = name, Description = desc, Range = { f[5], f[6] },
        Increment = f[7] or 1, Default = f[8], Callback = function(v) pcall(run, v) end })
    elseif kind == "button" then
      box:CreateButton({ Name = name, Description = desc, Callback = function() pcall(run) end })
    end
  end
end

--================ MODULE =================
if detected then
  build(group(Window:CreateTabSection(module.label):CreateTab({ Name = "Features" }), "Module"), module.features)
else
  log("Game not recognised", "Universal mode enabled", 6)
end

--================ CORE =================
local core = Window:CreateTabSection("General")
local move = group(core:CreateTab({ Name = "Character" }), "Movement")

move:CreateSlider({ Name = "Walk Speed", Range = { 16, 300 }, Default = CFG.speed, Callback = function(v)
  CFG.speed = v; persist(); local h = hum(); if h then h.WalkSpeed = v end
end })
move:CreateSlider({ Name = "Jump Power", Range = { 50, 500 }, Increment = 5, Default = CFG.jump, Callback = function(v)
  CFG.jump = v; persist(); local h = hum(); if h then h.UseJumpPower = true; h.JumpPower = v end
end })

local flyConn, flyBV
move:CreateToggle({ Name = "Fly", Default = false, Callback = function(on)
  if flyConn then flyConn:Disconnect() end
  if flyBV then flyBV:Destroy() end
  flyConn, flyBV = nil, nil
  if not on then return end
  local r = root(); if not r then return end
  flyBV = Instance.new("BodyVelocity")
  flyBV.MaxForce, flyBV.Velocity, flyBV.Parent = Vector3.new(1e5, 1e5, 1e5), Vector3.zero, r
  flyConn = RunService.RenderStepped:Connect(function()
    local dir, cam = Vector3.zero, workspace.CurrentCamera
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
    flyBV.Velocity = dir * CFG.speed * 3
  end)
end })

local noclipConn
move:CreateToggle({ Name = "Noclip", Default = false, Callback = function(on)
  if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
  if on then
    noclipConn = RunService.Stepped:Connect(function()
      local c = char(); if not c then return end
      for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
      end
    end)
  end
end })

UIS.JumpRequest:Connect(function()
  if ST.infJump and hum() then hum():ChangeState(Enum.HumanoidStateType.Jumping) end
end)

local visual = group(core:CreateTab({ Name = "Visual" }), "Overlay")
visual:CreateToggle({ Name = "Player ESP", Default = false, Callback = function(on) setESP(on) end })
visual:CreateToggle({ Name = "ESP Boxes", Default = true, Callback = function(on) espBoxes = on end })
visual:CreateToggle({ Name = "Fullbright", Default = false, Callback = function(on)
  pcall(function()
    if on then
      ST.light = Lighting:FindFirstChild("NebulaLight") or Instance.new("Ambient")
      Lighting.Ambient = Color3.fromRGB(180, 180, 180)
      Lighting.Brightness = 3
    else
      Lighting.Ambient = Color3.fromRGB(70, 70, 70)
      Lighting.Brightness = 1
    end
  end)
end })

local util = group(core:CreateTab({ Name = "Utility" }), "Server")
util:CreateButton({ Name = "Rejoin", Callback = function() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end })
util:CreateButton({ Name = "Server Hop", Callback = function()
  pcall(function()
    local res = Http:JSONDecode(game:HttpGet(
      "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    for _, s in ipairs(res.data or {}) do
      if s.playing < s.maxPlayers and s.id ~= game.JobId then
        TPS:TeleportToPlaceInstance(game.PlaceId, s.id, LP); break
      end
    end
  end)
end })
local antiAfk
util:CreateToggle({ Name = "Anti AFK", Default = false, Callback = function(on)
  if antiAfk then antiAfk:Disconnect(); antiAfk = nil end
  if on then
    antiAfk = LP.Idled:Connect(function()
      pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.zero) end)
    end)
  end
end })

--================ INFO =================
local info = group(Window:CreateTabSection("Info"):CreateTab({ Name = "Key" }), "Status")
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
info:CreateButton({ Name = "Re-download Icon", Callback = function()
  local a = gameIcon()
  log(a and "Icon cached" or "Icon failed", a and "Nebula/ folder" or "CDN blocked", 4)
end })

log("Nebula Hub", detected and ("Module " .. module.label .. " loaded") or "Universal mode", 4)
