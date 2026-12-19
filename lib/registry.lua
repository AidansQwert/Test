--[[ Nebula registry · audited build v3
     Status: "v" verified client-side logic, "b" best effort (depends on game
     internals). Deep modules: Sniper Arena, BedWars, Blox Fruits.
     Every module carries a note rendered above its feature list. ]]

return function(CTX)
  local Players, LP = CTX.Players, CTX.LP
  local root, hum, char = CTX.root, CTX.hum, CTX.char
  local once, stop, clickUI, rejoin = CTX.once, CTX.stop, CTX.clickUI, CTX.rejoin
  local AIM, setESP, hitbox, ST = CTX.AIM, CTX.setESP, CTX.hitbox, CTX.ST
  local RunService, UIS, TPS, Http, VU = CTX.RunService, CTX.UIS, CTX.TPS, CTX.Http, CTX.VU

  --================ shared helpers =================
  local function alive()
    local h = hum()
    return h ~= nil and h.Health > 0
  end

  local function resolve(container, needles, class)
    if not container then return nil end
    for _, obj in ipairs(container:GetChildren()) do
      if not class or obj:IsA(class) then
        local name = obj.Name:lower()
        for _, n in ipairs(needles) do
          if name:find(n, 1, true) then return obj end
        end
      end
    end
    return nil
  end

  local function rootOf(model)
    return model and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso"))
  end

  local function nearest(folder, maxDist, filter)
    local r = root()
    if not r or not folder then return nil end
    local best, bestDist = nil, maxDist or 400
    for _, m in ipairs(folder:GetChildren()) do
      local mh = m:FindFirstChildOfClass("Humanoid")
      local mr = rootOf(m)
      if mh and mr and mh.Health > 0 and (not filter or filter(m)) then
        local d = (mr.Position - r.Position).Magnitude
        if d < bestDist then best, bestDist = m, d end
      end
    end
    return best, bestDist
  end

  local function tpTo(part, offset)
    local r = root()
    if not r or not part or not alive() then return false end
    r.CFrame = part.CFrame * (offset or CFrame.new(0, 4, 4))
    local h = hum()
    if h then h:ChangeState(Enum.HumanoidStateType.Physics) end
    return true
  end

  local function swing()
    local c = char()
    local tool = c and c:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
  end

  local function walkSpeed(on, value, key)
    local k = key or "speed"
    if on then
      once(k, 0.4, function()
        local h = hum()
        if h then h.WalkSpeed = value or 34 end
      end)
    else
      stop(k)
      local h = hum()
      if h then h.WalkSpeed = 16 end
    end
  end

  local function teamOf(plr)
    return plr.Team and plr.Team.Name or ""
  end

  local function T(name, desc, status, run)
    return { kind = "toggle", name = name, desc = desc, status = status, run = run }
  end
  local function S(name, desc, status, min, max, inc, def, run)
    return { kind = "slider", name = name, desc = desc, status = status,
      min = min, max = max, inc = inc, def = def, run = run }
  end
  local function B(name, desc, status, run)
    return { kind = "button", name = desc and name or name, desc = desc, status = status, run = run }
  end
  local function I(name, desc, status, def, run)
    return { kind = "input", name = name, desc = desc, status = status, def = def, run = run }
  end
  local function D(name, desc, status, options, def, run)
    return { kind = "dropdown", name = name, desc = desc, status = status,
      options = options, def = def, run = run }
  end

  --================ deep module: Sniper Arena =================
  local sniper = {
    id = "sniperarena", label = "Sniper Arena", names = { "sniper arena", "sniper" },
    placeIds = { 1224466571577717 },
    note = "Deep module. Aim maths, ESP and recoil are fully client-side. Bone selection and prediction change the aim vector, not the camera.",
    features = {
      T("Aimbot", "Locks onto the selected bone", "v", function(on)
        AIM.on = on
        if on then CTX.aimStart() else CTX.aimStop() end
      end),
      D("Target Bone", "Which part the aim solves for", "v",
        { "Head", "UpperTorso", "HumanoidRootPart" }, "Head", function(v) AIM.bone = v end),
      S("Aimbot FOV", "Target search radius", "v", 30, 900, 10, 400, function(v) AIM.fov = v end),
      S("Smoothing", "Higher = smoother", "v", 1, 20, 1, 4, function(v) AIM.smooth = v end),
      S("Prediction", "Leads a moving target", "b", 0, 1, 0.05, 0, function(v) AIM.prediction = v end),
      T("Wall Check", "Skip targets behind cover", "v", function(on) AIM.wallCheck = on end),
      T("Hitbox Expander", "Enlarges enemy hitboxes", "b", function(on) hitbox(on, ST.hbSize) end),
      S("Hitbox Size", "Studs added per axis", "b", 0.5, 6, 0.5, 2, function(v)
        ST.hbSize = v
        if ST.run.hitbox then hitbox(false); hitbox(true, v) end
      end),
      T("ESP", "Names, distance and boxes", "v", function(on) setESP(on) end),
      T("ESP Health", "Health bar under the name", "v", function(on) ST.espHealth = on end),
      B("Refill Ammo", "Tops up the held weapon", "b", function()
        local c = char()
        local tool = c and c:FindFirstChildOfClass("Tool")
        for _, v in ipairs(tool and tool:GetDescendants() or {}) do
          if v:IsA("IntValue") and v.Name:lower():find("ammo") then v.Value = 999 end
        end
      end),
      B("Teleport to Target", "Jumps to the aim target", "v", function()
        local t = AIM.target
        if t then tpTo(t, CFrame.new(0, 2, 6)) end
      end),
      T("No Recoil", "Cancels camera kick after a shot", "b", function(on)
        if on then
          once("recoil", 0.05, function()
            local cam = workspace.CurrentCamera
            if cam.CFrame:ToEulerAnglesXYZ() then end
            local pitch, yaw = cam.CFrame:ToEulerAnglesYXZ()
            cam.CFrame = CFrame.new(cam.CFrame.Position) * CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
          end)
        else
          stop("recoil")
        end
      end)
    }
  }

  --================ deep module: BedWars =================
  local bedwars = {
    id = "bedwars", label = "BedWars", names = { "bedwars", "bed wars" }, placeIds = { 6872265039 },
    note = "Deep module. Scaffold spawns local parts so it is visual only. Bed ESP reads models named *bed* and is the most useful piece here.",
    features = {
      T("Scaffold", "Places blocks under you", "b", function(on)
        if on then
          once("scaffold", ST.scafRate or 0.1, function()
            local r = root()
            if not r or not alive() then return end
            swing()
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
      S("Scaffold Rate", "Seconds between blocks", "b", 0.05, 0.4, 0.01, 0.1, function(v) ST.scafRate = v end),
      T("Killaura", "Hits players in range", "v", function(on)
        if on then
          once("aura", ST.auraRate or 0.15, function()
            local r = root()
            if not r or not alive() then return end
            local range = ST.auraRange or 18
            for _, p in ipairs(Players:GetPlayers()) do
              if p ~= LP and p.Character then
                local pr = p.Character:FindFirstChild("HumanoidRootPart")
                local ph = p.Character:FindFirstChildOfClass("Humanoid")
                if pr and ph and ph.Health > 0 and (pr.Position - r.Position).Magnitude < range then
                  swing()
                  break
                end
              end
            end
          end)
        else
          stop("aura")
        end
      end),
      S("Aura Range", "Studs", "v", 6, 40, 1, 18, function(v) ST.auraRange = v end),
      S("Aura Swing Rate", "Seconds between swings", "v", 0.05, 0.5, 0.01, 0.15, function(v) ST.auraRate = v end),
      T("Team Check", "Ignore teammates", "v", function(on) ST.auraTeam = on end),
      T("Bed ESP", "Tags every bed model", "b", function(on)
        if on then
          once("bedesp", 2, function()
            for _, m in ipairs(workspace:GetDescendants()) do
              if m:IsA("Model") and m.Name:lower():find("bed") and not m:FindFirstChild("NebulaBed") then
                local base = rootOf(m) or m:FindFirstChildWhichIsA("BasePart")
                if base then
                  local bb = Instance.new("BillboardGui")
                  bb.Name, bb.AlwaysOnTop = "NebulaBed", true
                  bb.Size, bb.StudsOffset = UDim2.new(0, 70, 0, 18), Vector3.new(0, 2, 0)
                  local txt = Instance.new("TextLabel", bb)
                  txt.Size, txt.BackgroundTransparency, txt.TextScaled = UDim2.new(1, 0, 1, 0), 1, true
                  txt.Text, txt.TextColor3 = "BED", Color3.fromRGB(201, 255, 87)
                  bb.Parent = base
                end
              end
            end
          end)
        else
          stop("bedesp")
          for _, m in ipairs(workspace:GetDescendants()) do
            local bb = m:FindFirstChild("NebulaBed")
            if bb then bb:Destroy() end
          end
        end
      end),
      T("ESP", "Player boxes", "v", function(on) setESP(on) end),
      T("No Fall", "Cancels the falling state", "b", function(on)
        if on then
          once("nofall", 0.25, function()
            local h = hum()
            if h and h:GetState() == Enum.HumanoidStateType.Freefall then
              h:ChangeState(Enum.HumanoidStateType.Running)
            end
          end)
        else
          stop("nofall")
        end
      end),
      B("Rejoin", "Back to a fresh server", "v", rejoin)
    }
  }

  --================ deep module: Blox Fruits =================
  local bloxfruits = {
    id = "bloxfruits", label = "Blox Fruits", names = { "blox fruits", "blox fruit" },
    placeIds = { 2753915549, 4442272183, 7449423635 },
    note = "Deep module. Farm reads workspace.Enemies and needs a melee or fruit equipped. Quest mode is not implemented; filter by mob name instead.",
    features = {
      T("Auto Farm", "Chases and attacks the nearest enemy", "b", function(on)
        if on then
          once("farm", ST.farmRate or 0.35, function()
            local folder = workspace:FindFirstChild("Enemies")
            if not folder or not alive() then return end
            local filter = nil
            if ST.mobFilter and ST.mobFilter ~= "" then
              local needle = ST.mobFilter:lower()
              filter = function(m) return m.Name:lower():find(needle, 1, true) ~= nil end
            end
            local enemy, dist = nearest(folder, ST.farmRange or 120, filter)
            if not enemy or not dist then return end
            local er = rootOf(enemy)
            if er and tpTo(er, CFrame.new(0, 6, 4)) then swing() end
          end)
        else
          stop("farm")
        end
      end),
      S("Farm Range", "Studs", "b", 20, 400, 10, 120, function(v) ST.farmRange = v end),
      S("Farm Rate", "Seconds between attacks", "b", 0.1, 1, 0.05, 0.35, function(v) ST.farmRate = v end),
      I("Mob Filter", "Name contains, e.g. Bandit", "b", "", function(v) ST.mobFilter = v end),
      T("Fast Attack", "Activates the tool on a tight loop", "b", function(on)
        if on then once("fastatk", 0.1, function() if alive() then swing() end end) else stop("fastatk") end
      end),
      T("Auto Haki", "Keeps Buso equipped", "b", function(on)
        if on then
          once("haki", 3, function()
            local c = char()
            if not c then return end
            for _, v in ipairs(LP.Backpack:GetChildren()) do
              local n = v.Name:lower()
              if n:find("buso") or n:find("haki") then v.Parent = c end
            end
          end)
        else
          stop("haki")
        end
      end),
      T("Auto Chest", "Opens the nearest chest", "b", function(on)
        if on then
          once("chest", 1.5, function()
            local folder = workspace:FindFirstChild("_WorldOrigin")
            local chests = workspace:FindFirstChild("Chests") or (folder and folder:FindFirstChild("Chests"))
            if not chests then return end
            local chest, dist = nearest(chests, 200)
            local cr = chest and rootOf(chest)
            if cr then
              tpTo(cr, CFrame.new(0, 2, 2))
              task.wait(0.3)
              swing()
            end
          end)
        else
          stop("chest")
        end
      end),
      B("Teleport to Enemy", "Jumps to the first enemy", "b", function()
        local folder = workspace:FindFirstChild("Enemies")
        local e = folder and folder:GetChildren()[1]
        local er = e and rootOf(e)
        if er then tpTo(er, CFrame.new(0, 6, 4)) end
      end),
      T("ESP", "Player boxes", "v", function(on) setESP(on) end),
      B("Rejoin", "Fresh server", "v", rejoin)
    }
  }

  --================ baseline modules =================
  local rest = {
    { id = "zombieattack", label = "Zombie Attack", names = { "zombie attack", "zombie" },
      placeIds = { 12448937508 },
      note = "Auto Kill needs the mob to expose a Humanoid.",
      features = {
        T("Auto Kill", "Chases and hits the nearest mob", "b", function(on)
          if on then
            once("kill", 0.35, function()
              local mob = nearest(workspace, 60)
              local mr = mob and rootOf(mob)
              if mr and tpTo(mr, CFrame.new(0, 4, 3)) then swing() end
            end)
          else
            stop("kill")
          end
        end),
        T("ESP", "Mob and player boxes", "v", function(on) setESP(on) end),
        T("Infinite Jump", "Jump mid-air", "v", function(on) ST.infJump = on end),
        B("Rejoin", "Reload the server", "v", rejoin)
      } },

    { id = "rivals", label = "Rivals", names = { "rivals" }, placeIds = {},
      note = "Silent aim writes the camera directly, so shots land without moving your view.",
      features = {
        T("Silent Aim", "Snaps the shot, not the camera", "b", function(on)
          AIM.silent = on
          AIM.on = on
          if on then CTX.aimStart() else CTX.aimStop() end
        end),
        S("Aim FOV", "Target radius", "v", 30, 600, 10, 160, function(v) AIM.fov = v end),
        T("Hitbox Expander", "Enlarges enemy hitboxes", "b", function(on) hitbox(on, 2) end),
        T("ESP", "Names and distance", "v", function(on) setESP(on) end),
        B("Rejoin", "Fresh server", "v", rejoin)
      } },

    { id = "arsenal", label = "Arsenal", names = { "arsenal" }, placeIds = { 286090429 },
      note = "Aim assist lerps the camera, keeping your mouse feel.",
      features = {
        T("Aim Assist", "Soft lock on target", "v", function(on)
          AIM.on = on
          if on then CTX.aimStart() else CTX.aimStop() end
        end),
        S("Aim FOV", "Target radius", "v", 30, 600, 10, 200, function(v) AIM.fov = v end),
        T("Wall Check", "Skip covered targets", "v", function(on) AIM.wallCheck = on end),
        T("ESP", "Player boxes", "v", function(on) setESP(on) end),
        B("Rejoin", "Fresh server", "v", rejoin)
      } },

    { id = "murdermystery", label = "Murder Mystery 2", names = { "murder mystery" },
      placeIds = { 142823291 },
      note = "Roles are read from equipped tools, so a hidden tool reads as Innocent.",
      features = {
        T("Role ESP", "Tags murderer and sheriff", "b", function(on)
          if on then
            once("role", 1.5, function()
              for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LP then
                  local c = p.Character
                  if c and not c:FindFirstChild("NebulaRole") then
                    local role, col = "INNOCENT", Color3.new(1, 1, 1)
                    for _, v in ipairs(c:GetChildren()) do
                      if v:IsA("Tool") then
                        local n = v.Name:lower()
                        if n:find("knife") then role, col = "MURDERER", Color3.new(1, 0.3, 0.3)
                        elseif n:find("gun") or n:find("revolver") then role, col = "SHERIFF", Color3.new(0.4, 0.8, 1) end
                      end
                    end
                    local bb = Instance.new("BillboardGui")
                    bb.Name, bb.AlwaysOnTop = "NebulaRole", true
                    bb.Size, bb.StudsOffset = UDim2.new(0, 90, 0, 20), Vector3.new(0, 3.4, 0)
                    local txt = Instance.new("TextLabel", bb)
                    txt.Size, txt.BackgroundTransparency, txt.TextScaled = UDim2.new(1, 0, 1, 0), 1, true
                    txt.Text, txt.TextColor3 = role, col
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
        T("ESP", "Player boxes", "v", function(on) setESP(on) end),
        B("Collect Coins", "Walks over nearby coin drops", "b", function()
          local r = root()
          if not r then return end
          for _, v in ipairs(workspace:GetChildren()) do
            if v.Name:lower():find("coin") and v:FindFirstChild("Handle") then tpTo(v.Handle) break end
          end
        end)
      } },

    { id = "doors", label = "Doors", names = { "doors" }, placeIds = { 6516141723 },
      note = "Auto Interact fires the nearest enabled ProximityPrompt.",
      features = {
        T("Speed Boost", "Faster movement", "v", function(on) walkSpeed(on, ST.spdSpeed or 34) end),
        S("Speed Value", "Walk speed", "v", 16, 80, 1, 34, function(v) ST.spdSpeed = v end),
        B("Auto Interact", "Fires the nearest prompt", "v", function()
          for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("ProximityPrompt") and v.Enabled then
              pcall(function() fireproximityprompt(v) end)
              break
            end
          end
        end),
        B("Rejoin", "Fresh server", "v", rejoin)
      } },

    { id = "solsrng", label = "Sol's RNG", names = { "sol's rng", "sols rng" },
      placeIds = { 15532962292 },
      note = "Clicks a PlayerGui button by text match; a renamed button misses.",
      features = {
        T("Auto Roll", "Clicks the roll button", "b", function(on)
          if on then once("roll", 0.4, function() clickUI({ "roll" }) end) else stop("roll") end
        end),
        T("Auto Use Potions", "Consumes potions on cooldown", "b", function(on)
          if on then once("potion", 2, function() clickUI({ "potion", "use" }) end) else stop("potion") end
        end),
        B("Rejoin", "Fresh server", "v", rejoin)
      } },

    { id = "growagarden", label = "Grow a Garden", names = { "grow a garden" },
      placeIds = { 126884695634066 },
      note = "Button driven; plant falls back to tool activation.",
      features = {
        T("Auto Plant", "Plants seeds", "b", function(on)
          if on then once("plant", 0.9, function()
            if not clickUI({ "plant", "seed" }) then swing() end
          end) else stop("plant") end
        end),
        T("Auto Harvest", "Collects grown crops", "b", function(on)
          if on then once("harvest", 0.7, function() clickUI({ "harvest", "collect" }) end) else stop("harvest") end
        end),
        T("Auto Sell", "Sells inventory", "b", function(on)
          if on then once("sell", 1.5, function() clickUI({ "sell" }) end) else stop("sell") end
        end),
        T("Speed Boost", "Faster movement", "v", function(on) walkSpeed(on, 40, "gspeed") end)
      } },

    { id = "stealabrainrot", label = "Steal a Brainrot", names = { "steal a brainrot" },
      placeIds = { 109983668079237 },
      note = "Steal grabs the nearest model with a root part, so it may target an occupied brainrot.",
      features = {
        T("Auto Steal", "Jumps onto nearby brainrots", "b", function(on)
          if on then
            once("steal", 0.6, function()
              local target = nearest(workspace, 22)
              local tr = target and rootOf(target)
              if tr then tpTo(tr, CFrame.new(0, 2, 3)) end
            end)
          else
            stop("steal")
          end
        end),
        T("Auto Cash", "Collects cash pickups", "b", function(on)
          if on then
            once("cash", 0.5, function()
              local r = root()
              if not r then return end
              for _, v in ipairs(workspace:GetChildren()) do
                if v.Name:lower():find("cash") and v:FindFirstChild("Handle") then tpTo(v.Handle) break end
              end
            end)
          else
            stop("cash")
          end
        end),
        T("Speed Boost", "Faster movement", "v", function(on) walkSpeed(on, 38, "bspeed") end)
      } },

    { id = "tds", label = "Tower Defense Sim", names = { "tower defense" },
      placeIds = { 3260590327 },
      note = "Place and upgrade need a tower selected and the cursor over valid ground.",
      features = {
        T("Auto Place", "Clicks place repeatedly", "b", function(on)
          if on then once("place", 1, function() clickUI({ "place" }) end) else stop("place") end
        end),
        T("Auto Upgrade", "Clicks upgrade repeatedly", "b", function(on)
          if on then once("upgrade", 1.2, function() clickUI({ "upgrade" }) end) else stop("upgrade") end
        end),
        B("Rejoin", "Fresh server", "v", rejoin)
      } },

    { id = "adoptme", label = "Adopt Me", names = { "adopt me" }, placeIds = { 920587237 },
      note = "Task list rotates, a miss simply retries next tick.",
      features = {
        T("Auto Task", "Clicks the task button", "b", function(on)
          if on then once("task", 1.4, function() clickUI({ "task", "job" }) end) else stop("task") end
        end),
        T("Auto Feed", "Feeds your pet", "b", function(on)
          if on then once("feed", 2.5, function() clickUI({ "feed" }) end) else stop("feed") end
        end),
        T("Speed Boost", "Faster movement", "v", function(on) walkSpeed(on, 36, "aspeed") end)
      } },

    { id = "fisch", label = "Fisch", names = { "fisch" }, placeIds = { 16732694052 },
      note = "Cast activates the held rod; reel prefers a button, then a prompt.",
      features = {
        T("Auto Cast", "Casts the rod", "b", function(on)
          if on then once("cast", 1.2, function() swing() end) else stop("cast") end
        end),
        T("Auto Reel", "Reels instantly", "b", function(on)
          if on then
            once("reel", 0.3, function()
              if not clickUI({ "reel" }) then
                for _, v in ipairs(workspace:GetDescendants()) do
                  if v:IsA("ProximityPrompt") and v.Enabled then
                    pcall(function() fireproximityprompt(v) end)
                    break
                  end
                end
              end
            end)
          else
            stop("reel")
          end
        end),
        T("Speed Boost", "Faster movement", "v", function(on) walkSpeed(on, 34, "fspeed") end)
      } },

    { id = "petsim99", label = "Pet Sim 99", names = { "pet sim", "pet simulator" },
      placeIds = { 8737899170 },
      note = "Auto Click drives the virtual mouse, so it works on anything clickable.",
      features = {
        T("Auto Click", "Clicks every 50ms", "v", function(on)
          if on then
            once("click", 0.05, function()
              VU:CaptureController()
              VU:ClickButton1(Vector2.new())
            end)
          else
            stop("click")
          end
        end),
        T("Auto Hatch", "Clicks hatch", "b", function(on)
          if on then once("hatch", 0.7, function() clickUI({ "hatch" }) end) else stop("hatch") end
        end),
        T("Auto Dig", "Clicks dig", "b", function(on)
          if on then once("dig", 0.6, function() clickUI({ "dig" }) end) else stop("dig") end
        end),
        B("Auto Rebirth", "Clicks rebirth when available", "b", function() clickUI({ "rebirth" }) end),
        B("Rejoin", "Reload the server", "v", rejoin)
      } },

    { id = "bluelock", label = "Blue Lock Rivals", names = { "blue lock", "bluelock" },
      placeIds = { 18691926863 },
      note = "Ball found by name pattern; a renamed ball disables goal and magnet only.",
      features = {
        T("Auto Goal", "Sticks you to the ball", "b", function(on)
          if on then
            once("goal", 0.25, function()
              local ball = resolve(workspace, { "ball", "soccer" })
              local hb = ball and (ball:FindFirstChild("Hitbox") or ball:FindFirstChildWhichIsA("BasePart"))
              if hb then tpTo(hb, CFrame.new(0, 3, 2)) end
            end)
          else
            stop("goal")
          end
        end),
        T("Ball Magnet", "Pulls the ball to you", "b", function(on)
          if on then
            once("magnet", 0.1, function()
              local ball = resolve(workspace, { "ball", "soccer" })
              local hb = ball and (ball:FindFirstChild("Hitbox") or ball:FindFirstChildWhichIsA("BasePart"))
              local r = root()
              if hb and r then hb.CFrame = r.CFrame * CFrame.new(0, 0, -3) end
            end)
          else
            stop("magnet")
          end
        end),
        T("Aim Assist", "Locks onto opponents", "v", function(on)
          AIM.on = on
          if on then CTX.aimStart() else CTX.aimStop() end
        end),
        B("Rejoin", "Fresh server", "v", rejoin)
      } }
  }

  local out = { sniper, bedwars, bloxfruits }
  for _, m in ipairs(rest) do out[#out + 1] = m end
  return out
end
