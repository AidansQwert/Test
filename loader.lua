--[[ Nebula Hub v6.3 · ONE LOADER
     Detects the game, resolves its icon (cache -> repo asset -> Roblox CDN -> fallback),
     then builds the matching module. Universal fallback everywhere else.
     UI: NebulaUI v1.1, served from this same worker (/ui.lua), no third-party library. ]]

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

local ST, CFG, SL = { run = {}, hbOrig = {} }, { speed = 16, jump = 50 }, nil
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

-- one loop per key, never stacked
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

-- generic UI click that does not assume a fixed gui name
local function clickUI(keyword)
  local pg = LP:FindFirstChild("PlayerGui")
  if not pg then return end
  local needle = keyword:lower()
  for _, gui in ipairs(pg:GetDescendants()) do
    if gui:IsA("TextButton") or gui:IsA("ImageButton") then
      local label = gui:IsA("TextButton") and gui.Text or gui.Name
      if tostring(label):lower():find(needle, 1, true) and gui.Visible then
        pcall(function() gui:Click() end)
        return true
      end
    end
  end
  return false
end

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
  local box = Drawing.new("Square")
  box.Thickness, box.Filled, box.Color = 1, false, Color3.fromRGB(201, 255, 87)
  DRAW[#DRAW + 1] = tag
  DRAW[#DRAW + 1] = box
  espCache[plr] = { tag = tag, box = box }
  track(RunService.RenderStepped:Connect(function()
    local entry = espCache[plr]
    if not entry then return end
    local c = plr.Character
    local hrp = c and c:FindFirstChild("HumanoidRootPart")
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not espOn or not hrp or not h or h.Health <= 0 then
      tag.Visible, box.Visible = false, false
      return
    end
    local cam = workspace.CurrentCamera
    local pos, onScreen = cam:WorldToViewportPoint(hrp.Position)
    if not onScreen then
      tag.Visible, box.Visible = false, false
      return
    end
    tag.Position = Vector2.new(pos.X, pos.Y - 26)
    tag.Text = plr.Name .. " - " .. math.floor((cam.CFrame.Position - hrp.Position).Magnitude) .. "m"
    tag.Visible = true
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
      pcall(function() entry.box:Remove() end)
      espCache[plr] = nil
    end
    for i = #DRAW, 1, -1 do DRAW[i] = nil end
  end
end

track(Players.PlayerAdded:Connect(function(p) if espOn then attachESP(p) end end))

--================ AIM =================
local AIM = { on = false, fov = 400, smooth = 4, wallCheck = false, silent = false, conn = nil, target = nil }

local function bestTarget()
  local cam = workspace.CurrentCamera
  local best, bestDist = nil, AIM.fov
  local mid = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
  for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP and p.Character then
      local head = p.Character:FindFirstChild("Head")
      if head then
        local sp, onScreen = cam:WorldToViewportPoint(head.Position)
        if onScreen then
          local d = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
          if d < bestDist then
            local visible = true
            if AIM.wallCheck then
              local par = RaycastParams.new()
              par.FilterDescendantsInstances = { LP.Character, cam }
              local hit = workspace:Raycast(cam.CFrame.Position, head.Position - cam.CFrame.Position, par)
              visible = hit == nil or (hit.Instance and hit.Instance:IsDescendantOf(p.Character))
            end
            if visible then best, bestDist = head, d end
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
    AIM.target = t
    if not t then return end
    local cam = workspace.CurrentCamera
    local goal = CFrame.lookAt(cam.CFrame.Position, t.Position)
    cam.CFrame = AIM.silent and goal or cam.CFrame:Lerp(goal, math.clamp(1 / AIM.smooth, 0.05, 1))
  end))
end

local function aimStop()
  if AIM.conn then AIM.conn:Disconnect(); AIM.conn = nil end
  AIM.target = nil
  AIM.silent = false
end

local function hitbox(on)
  if on then
    once("hitbox", 0.9, function()
      for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
          for _, part in ipairs(p.Character:GetChildren()) do
            if part:IsA("BasePart") and not ST.hbOrig[part] then
              ST.hbOrig[part] = part.Size
              part.Size = part.Size + Vector3.new(2, 2, 2)
            end
          end
        end
      end
    end)
  else
    stop("hitbox")
    for part, size in pairs(ST.hbOrig) do pcall(function() part.Size = size end) end
    table.clear(ST.hbOrig)
  end
end

--================ feature descriptors =================
local function T(name, desc, run) return { kind = "toggle", name = name, desc = desc, run = run } end
local function S(name, desc, min, max, inc, def, run)
  return { kind = "slider", name = name, desc = desc, min = min, max = max, inc = inc, def = def, run = run }
end
local function B(name, desc, run) return { kind = "button", name = name, desc = desc, run = run } end

local function rejoin() pcall(function() TPS:Teleport(game.PlaceId, LP) end) end

--================ REGISTRY =================
local REGISTRY = {
  { id = "sniperarena", label = "Sniper Arena", names = { "sniper arena", "sniper" }, placeIds = { 13557707560 }, features = {
    T("Aimbot", "Locks onto the closest head", function(on) AIM.on = on; if on then aimStart() else aimStop() end end),
    S("Aimbot FOV", "Target search radius", 50, 900, 10, 400, function(v) AIM.fov = v end),
    S("Smoothing", "Higher = smoother", 1, 20, 1, 4, function(v) AIM.smooth = v end),
    T("Wall Check", "Skip targets behind cover", function(on) AIM.wallCheck = on end),
    T("Hitbox Expander", "Bigger enemy hitboxes", function(on) hitbox(on) end),
    T("ESP", "Names, distance and boxes", function(on) setESP(on) end),
    B("Refill Ammo", "Tops up the held weapon", function()
      local tool = char() and char():FindFirstChildOfClass("Tool")
      for _, v in ipairs(tool and tool:GetDescendants() or {}) do
        if v:IsA("IntValue") and v.Name:lower():find("ammo") then v.Value = 999 end
      end
    end),
    B("Teleport to Target", "Jumps to the aim target", function()
      local t = AIM.target
      if t and root() then root().CFrame = t.CFrame * CFrame.new(0, 2, 6) end
    end)
  } },

  { id = "bedwars", label = "BedWars", names = { "bedwars", "bed wars" }, placeIds = { 6872265039 }, features = {
    T("Scaffold", "Places blocks under you", function(on)
      if on then
        once("scaffold", 0.08, function()
          local r = root()
          local tool = char() and char():FindFirstChildOfClass("Tool")
          if not r or not tool then return end
          pcall(function() tool:Activate() end)
          local p = Instance.new("Part")
          p.Size, p.Anchored, p.CanCollide = Vector3.new(4, 1, 4), true, true
          p.CFrame = r.CFrame * CFrame.new(0, -3.4, 0)
          p.Parent = workspace
          task.delay(2, function() if p then p:Destroy() end end)
        end)
      else
        stop("scaffold")
      end
    end),
    T("Killaura", "Hits nearby players", function(on)
      if on then
        once("aura", 0.15, function()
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
        end)
      else
        stop("aura")
      end
    end),
    T("ESP", "Player boxes", function(on) setESP(on) end),
    T("No Fall", "Cancels fall damage", function(on) ST.noFall = on end),
    B("Rejoin", "Back to a fresh server", rejoin)
  } },

  { id = "zombieattack", label = "Zombie Attack", names = { "zombie attack", "zombie" }, placeIds = { 12448937508 }, features = {
    T("Auto Kill", "Chases and hits the nearest mob", function(on)
      if on then
        once("kill", 0.35, function()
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
        end)
      else
        stop("kill")
      end
    end),
    T("ESP", "Mob and player boxes", function(on) setESP(on) end),
    T("Infinite Jump", "Jump mid-air", function(on) ST.infJump = on end),
    B("Rejoin", "Reload the server", rejoin)
  } },

  { id = "rivals", label = "Rivals", names = { "rivals" }, placeIds = {}, features = {
    T("Silent Aim", "Snaps the shot, not the camera", function(on)
      AIM.silent = on; AIM.on = on
      if on then aimStart() else aimStop() end
    end),
    S("Aim FOV", "Target radius", 30, 600, 10, 160, function(v) AIM.fov = v end),
    T("Hitbox Expander", "Enlarges enemy hitboxes", function(on) hitbox(on) end),
    T("ESP", "Names and distance", function(on) setESP(on) end),
    B("Rejoin", "Fresh server", rejoin)
  } },

  { id = "arsenal", label = "Arsenal", names = { "arsenal" }, placeIds = { 286090429 }, features = {
    T("Aim Assist", "Soft lock on target", function(on) AIM.on = on; if on then aimStart() else aimStop() end end),
    S("Aim FOV", "Target radius", 30, 600, 10, 200, function(v) AIM.fov = v end),
    T("Wall Check", "Skip covered targets", function(on) AIM.wallCheck = on end),
    T("ESP", "Player boxes", function(on) setESP(on) end),
    B("Rejoin", "Fresh server", rejoin)
  } },

  { id = "murdermystery", label = "Murder Mystery 2", names = { "murder mystery" }, placeIds = { 142823291 }, features = {
    T("Role ESP", "Shows murderer and sheriff", function(on)
      if on then
        once("role", 1.5, function()
          for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
              local c = p.Character
              if c and not c:FindFirstChild("NebulaRole") then
                local knife, gun = false, false
                for _, v in ipairs(c:GetChildren()) do
                  if v:IsA("Tool") then
                    if v.Name:lower():find("knife") then knife = true end
                    if v.Name:lower():find("gun") then gun = true end
                  end
                end
                local bb = Instance.new("BillboardGui")
                bb.Name, bb.AlwaysOnTop = "NebulaRole", true
                bb.Size, bb.StudsOffset = UDim2.new(0, 90, 0, 20), Vector3.new(0, 3.4, 0)
                local txt = Instance.new("TextLabel", bb)
                txt.Size, txt.BackgroundTransparency, txt.TextScaled = UDim2.new(1, 0, 1, 0), 1, true
                if knife then
                  txt.Text, txt.TextColor3 = "MURDERER", Color3.new(1, 0.3, 0.3)
                elseif gun then
                  txt.Text, txt.TextColor3 = "SHERIFF", Color3.new(0.4, 0.8, 1)
                else
                  txt.Text, txt.TextColor3 = "INNOCENT", Color3.new(1, 1, 1)
                end
                bb.Parent = c
              end
            end
          end
        end)
      else
        stop("role")
        for _, p in ipairs(Players:GetPlayers()) do
          local c = p.Character
          local bb = c and c:FindFirstChild("NebulaRole")
          if bb then bb:Destroy() end
        end
      end
    end),
    T("ESP", "Player boxes", function(on) setESP(on) end),
    B("Collect Coins", "Grabs nearby coins", function()
      local r = root()
      if not r then return end
      for _, v in ipairs(workspace:GetChildren()) do
        if v.Name:lower():find("coin") and v:FindFirstChild("Handle") then r.CFrame = v.Handle.CFrame end
      end
    end)
  } },

  { id = "doors", label = "Doors", names = { "doors" }, placeIds = { 6516141723 }, features = {
    T("Speed Boost", "Faster movement", function(on)
      if on then
        once("speed", 0.5, function()
          local h = hum()
          if h then h.WalkSpeed = ST.spdSpeed or 34 end
        end)
      else
        stop("speed")
        local h = hum(); if h then h.WalkSpeed = 16 end
      end
    end),
    S("Speed Value", "Walk speed", 16, 80, 1, 34, function(v) ST.spdSpeed = v end),
    B("Auto Interact", "Fires the nearest proximity prompt", function()
      for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and v.Enabled then
          pcall(function() fireproximityprompt(v) end)
          break
        end
      end
    end)
  } },

  { id = "solsrng", label = "Sol's RNG", names = { "sol's rng", "sols rng" }, placeIds = { 15532962292 }, features = {
    T("Auto Roll", "Spams roll", function(on)
      if on then once("roll", 0.4, function() clickUI("roll") end) else stop("roll") end
    end),
    T("Auto Use Potions", "Consumes potions on cooldown", function(on)
      if on then once("potion", 2, function() clickUI("potion") end) else stop("potion") end
    end),
    T("Auto Craft", "Crafts available items", function(on)
      if on then once("craft", 2, function() clickUI("craft") end) else stop("craft") end
    end),
    B("Rejoin", "Fresh server", rejoin)
  } },

  { id = "growagarden", label = "Grow a Garden", names = { "grow a garden" }, placeIds = { 126884695634066 }, features = {
    T("Auto Plant", "Plants seeds", function(on)
      if on then once("plant", 0.9, function() clickUI("plant") end) else stop("plant") end
    end),
    T("Auto Harvest", "Collects grown crops", function(on)
      if on then once("harvest", 0.7, function() clickUI("harvest") end) else stop("harvest") end
    end),
    T("Auto Sell", "Sells inventory", function(on)
      if on then once("sell", 1.5, function() clickUI("sell") end) else stop("sell") end
    end),
    T("Speed Boost", "Faster movement", function(on)
      local h = hum(); if h then h.WalkSpeed = on and 40 or 16 end
    end)
  } },

  { id = "stealabrainrot", label = "Steal a Brainrot", names = { "steal a brainrot" }, placeIds = { 109983668079237 }, features = {
    T("Auto Steal", "Snatches nearby brainrots", function(on)
      if on then
        once("steal", 0.6, function()
          local r = root()
          if not r then return end
          for _, v in ipairs(workspace:GetChildren()) do
            local h = v:FindFirstChild("HumanoidRootPart")
            if h and v ~= char() and (h.Position - r.Position).Magnitude < 22 then
              r.CFrame = h.CFrame * CFrame.new(0, 2, 3)
              break
            end
          end
        end)
      else
        stop("steal")
      end
    end),
    T("Auto Cash", "Collects cash pickups", function(on)
      if on then
        once("cash", 0.5, function()
          local r = root()
          if not r then return end
          for _, v in ipairs(workspace:GetChildren()) do
            if v.Name:lower():find("cash") and v:FindFirstChild("Handle") then r.CFrame = v.Handle.CFrame end
          end
        end)
      else
        stop("cash")
      end
    end),
    T("Speed Boost", "Faster movement", function(on)
      local h = hum(); if h then h.WalkSpeed = on and 38 or 16 end
    end)
  } },

  { id = "tds", label = "Tower Defense Sim", names = { "tower defense" }, placeIds = { 3260590327 }, features = {
    T("Auto Place", "Places the selected tower", function(on)
      if on then once("place", 1, function() clickUI("place") end) else stop("place") end
    end),
    T("Auto Upgrade", "Upgrades placed towers", function(on)
      if on then once("upgrade", 1.2, function() clickUI("upgrade") end) else stop("upgrade") end
    end),
    B("Rejoin", "Fresh server", rejoin)
  } },

  { id = "adoptme", label = "Adopt Me", names = { "adopt me" }, placeIds = { 920587237 }, features = {
    T("Auto Task", "Completes job tasks", function(on)
      if on then once("task", 1.4, function() clickUI("task") end) else stop("task") end
    end),
    T("Auto Feed", "Feeds your pet", function(on)
      if on then once("feed", 2.5, function() clickUI("feed") end) else stop("feed") end
    end),
    T("Speed Boost", "Faster movement", function(on)
      local h = hum(); if h then h.WalkSpeed = on and 36 or 16 end
    end)
  } },

  { id = "fisch", label = "Fisch", names = { "fisch" }, placeIds = { 16732694052 }, features = {
    T("Auto Cast", "Casts the rod", function(on)
      if on then
        once("cast", 1, function()
          local tool = char() and char():FindFirstChildOfClass("Tool")
          if tool then tool:Activate() end
        end)
      else
        stop("cast")
      end
    end),
    T("Auto Reel", "Reels instantly", function(on)
      if on then once("reel", 0.3, function() clickUI("reel") end) else stop("reel") end
    end),
    T("Speed Boost", "Faster movement", function(on)
      local h = hum(); if h then h.WalkSpeed = on and 34 or 16 end
    end)
  } },

  { id = "bloxfruits", label = "Blox Fruits", names = { "blox fruits", "blox fruit" },
    placeIds = { 2753915549, 4442272183, 7449423635 }, features = {
    T("Auto Farm", "Chases and attacks enemies", function(on)
      if on then
        once("farm", 0.35, function()
          local r, h = root(), hum()
          if not r or not h or not workspace:FindFirstChild("Enemies") then return end
          for _, m in ipairs(workspace.Enemies:GetChildren()) do
            local mh = m:FindFirstChildOfClass("Humanoid")
            local mr = m:FindFirstChild("HumanoidRootPart")
            if mh and mr and mh.Health > 0 then
              r.CFrame = mr.CFrame * CFrame.new(0, 6, 4)
              h:ChangeState(Enum.HumanoidStateType.Physics)
              local tool = char():FindFirstChildOfClass("Tool")
              if tool then tool:Activate() end
              break
            end
          end
        end)
      else
        stop("farm")
      end
    end),
    T("Auto Haki", "Keeps Buso equipped", function(on)
      if on then
        once("haki", 3, function()
          local c = char()
          if not c then return end
          for _, v in ipairs(LP.Backpack:GetChildren()) do
            if v.Name:find("Buso") or v.Name:find("Haki") then v.Parent = c end
          end
        end)
      else
        stop("haki")
      end
    end),
    B("Teleport to Enemy", "Jumps to the first enemy", function()
      local folder = workspace:FindFirstChild("Enemies")
      local e = folder and folder:GetChildren()[1]
      if e and e:FindFirstChild("HumanoidRootPart") and root() then
        root().CFrame = e.HumanoidRootPart.CFrame * CFrame.new(0, 6, 4)
      end
    end),
    B("Rejoin", "Fresh server", rejoin)
  } },

  { id = "petsim99", label = "Pet Sim 99", names = { "pet sim", "pet simulator" }, placeIds = { 8737899170 }, features = {
    T("Auto Hatch", "Spams hatch", function(on)
      if on then once("hatch", 0.7, function() clickUI("hatch") end) else stop("hatch") end
    end),
    T("Auto Dig", "Spams dig", function(on)
      if on then once("dig", 0.6, function() clickUI("dig") end) else stop("dig") end
    end),
    T("Auto Click", "Clicks every 50ms", function(on)
      if on then
        once("click", 0.05, function()
          VU:CaptureController()
          VU:ClickButton1(Vector2.new())
        end)
      else
        stop("click")
      end
    end),
    B("Auto Rebirth", "Rebirths when possible", function() clickUI("rebirth") end),
    B("Rejoin", "Reload the server", rejoin)
  } },

  { id = "bluelock", label = "Blue Lock Rivals", names = { "blue lock", "bluelock" }, placeIds = { 18691926863 }, features = {
    T("Auto Goal", "Sticks to the ball", function(on)
      if on then
        once("goal", 0.25, function()
          local ball = workspace:FindFirstChild("Ball")
          local hb = ball and ball:FindFirstChild("Hitbox")
          local r = root()
          if r and hb then r.CFrame = hb.CFrame * CFrame.new(0, 3, 2) end
        end)
      else
        stop("goal")
      end
    end),
    T("Ball Magnet", "Pulls the ball to you", function(on)
      if on then
        once("magnet", 0.1, function()
          local ball = workspace:FindFirstChild("Ball")
          local hb = ball and ball:FindFirstChild("Hitbox")
          local r = root()
          if hb and r then hb.CFrame = r.CFrame * CFrame.new(0, 0, -3) end
        end)
      else
        stop("magnet")
      end
    end),
    T("Aim Assist", "Locks onto opponents", function(on) AIM.on = on; if on then aimStart() else aimStop() end end),
    B("Rejoin", "Fresh server", rejoin)
  } }
}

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
    Icon = gameIcon(detected and module.id or nil) or FALLBACK_ICON,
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
      if f.kind == "toggle" then
        box:CreateToggle({ Name = f.name, Description = f.desc, Default = false,
          Callback = function(v) pcall(f.run, v) end })
      elseif f.kind == "slider" then
        box:CreateSlider({ Name = f.name, Description = f.desc, Min = f.min, Max = f.max,
          Increment = f.inc, Default = f.def, Callback = function(v) pcall(f.run, v) end })
      elseif f.kind == "button" then
        box:CreateButton({ Name = f.name, Description = f.desc, Callback = function() pcall(f.run) end })
      end
    end
  end

  if detected then
    build(group(Window:CreateTabSection(module.label):CreateTab({ Name = "Features" }), "Module"), module.features)
  else
    log("Game not recognised", "Universal mode enabled", 6)
  end

  local core = Window:CreateTabSection("General")

  local move = group(core:CreateTab({ Name = "Character" }), "Movement")
  local speedSlider = move:CreateSlider({ Name = "Walk Speed", Min = 16, Max = 300, Default = CFG.speed,
    Callback = function(v)
      CFG.speed = v
      local h = hum(); if h then h.WalkSpeed = v end
    end })
  move:CreateSlider({ Name = "Jump Power", Min = 50, Max = 500, Increment = 5, Default = CFG.jump,
    Callback = function(v)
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
  visual:CreateColorPicker({ Name = "ESP Colour", Global = false, Default = Color3.fromRGB(201, 255, 87),
    Callback = function(col)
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

  local themeTab = group(core:CreateTab({ Name = "Interface" }), "Appearance")
  themeTab:CreateDropdown({ Name = "Accent", Options = { "Lime", "Cyan", "Violet", "Rose", "Mono" },
    Default = "Lime", Callback = function(name) Lib:SetTheme(name) end })
  themeTab:CreateKeybind({ Name = "Hide Key", Default = "RightShift" })
  themeTab:CreateColorPicker({ Name = "Custom Accent", Global = true, Default = Lib.Accent })
  themeTab:CreateToggle({ Name = "Hide Window", Default = false, Callback = function(on) Window:SetHidden(on) end })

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
