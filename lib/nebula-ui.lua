--[[ NebulaUI v2.1 · self-contained Luau interface library
     v2.1: cleaned CreateStatusTab (session stats + theme/mode controls),
     groupboxes expose G._holder for advanced use, minor tidy-ups.
     v2.0: mobile + PC auto layout, uptime / FPS / ping live stats,
     status badges (V/B), dark & light mode, 5 accent themes,
     gradient topbar, scrolling sidebar (unlimited game sections),
     bigger touch targets, PlayerGui fallback, spring animations.
     Single file, zero external dependencies.
     API: CreateWindow / CreateTabSection / CreateTab / CreateGroupbox /
          CreateToggle / CreateSlider / CreateButton / CreateInput /
          CreateLabel / CreateParagraph / CreateDivider / CreateDropdown /
          CreateKeybind / CreateColorPicker / CreateStatusTab / Notification /
          SetAccent / SetTheme / SetMode / EnableAutoSave / SaveConfig /
          LoadConfig / Stats / Destroy
     Backward compat: every Create* accepts o.Status = "v"|"b" for a badge. ]]

if getgenv and getgenv().NebulaUIDestroy then pcall(getgenv().NebulaUIDestroy) end

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS          = game:GetService("UserInputService")
local HttpService  = game:GetService("HttpService")
local RunService   = game:GetService("RunService")
local LP           = Players.LocalPlayer

local TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled
local SCALE = TOUCH and 0.9 or 1

local Lib = { Version = "2.1", Accent = Color3.fromRGB(201, 255, 87), Hidden = false }
local REG, STATE, CONNS, TWEENS, IDS = {}, {}, {}, {}, {}

--================ themes & modes =================
local THEMES = {
  Lime   = Color3.fromRGB(201, 255, 87),
  Cyan   = Color3.fromRGB(92, 225, 255),
  Violet = Color3.fromRGB(183, 139, 255),
  Rose   = Color3.fromRGB(255, 122, 184),
  Mono   = Color3.fromRGB(230, 236, 242),
}
local MODES = {
  Dark  = { BG  = Color3.fromRGB(12, 15, 19),  BG2 = Color3.fromRGB(18, 22, 27),
            TXT = Color3.fromRGB(233, 238, 244), DIM = Color3.fromRGB(139, 148, 159),
            INK = Color3.fromRGB(8, 10, 12) },
  Light = { BG  = Color3.fromRGB(242, 244, 247), BG2 = Color3.fromRGB(255, 255, 255),
            TXT = Color3.fromRGB(28, 32, 38),    DIM = Color3.fromRGB(110, 118, 128),
            INK = Color3.fromRGB(255, 255, 255) },
}
local MODE = "Dark"
local function M() return MODES[MODE] end
local BG, BG2 = M().BG, M().BG2
local LINE = Color3.fromRGB(255, 255, 255)
local TXT, DIM, INK = M().TXT, M().DIM, M().INK

local BADGE_COL = { v = Color3.fromRGB(120, 255, 150), b = Color3.fromRGB(255, 196, 92) }
local SWATCHES = {
  Color3.fromRGB(201, 255, 87), Color3.fromRGB(92, 225, 255), Color3.fromRGB(183, 139, 255),
  Color3.fromRGB(255, 122, 184), Color3.fromRGB(255, 196, 92), Color3.fromRGB(120, 255, 190),
  Color3.fromRGB(255, 106, 106), Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 160, 172),
  Color3.fromRGB(40, 46, 54), Color3.fromRGB(255, 240, 150), Color3.fromRGB(120, 150, 255),
}

--================ stats engine =================
local BOOT = os.clock()
local Stats = { start = BOOT, frames = 0, fps = 0, ping = 0, uptime = 0 }
do
  local acc = 0
  RunService.RenderStepped:Connect(function(dt)
    Stats.frames += 1
    acc += dt
    if acc >= 1 then
      Stats.fps = math.floor(Stats.frames / acc + 0.5)
      Stats.frames, acc = 0, 0
    end
    Stats.uptime = os.clock() - BOOT
    local ok, p = pcall(function() return LP:GetNetworkPing() end)
    if ok then Stats.ping = math.floor(p * 1000 + 0.5) end
  end)
end
Lib.Stats = Stats

local function fmtUptime(s)
  s = math.floor(s)
  return string.format("%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
end

--================ instance helpers =================
local function new(class, props, kids)
  local o = Instance.new(class)
  for k, v in pairs(props or {}) do if k ~= "Parent" and v ~= nil then o[k] = v end end
  for _, c in ipairs(kids or {}) do c.Parent = o end
  if props and props.Parent then o.Parent = props.Parent end
  return o
end
local function corner(o, r) new("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = o }) end
local function stroke(o, col, t, tr)
  return new("UIStroke", { Color = col or LINE, Thickness = t or 1, Transparency = tr or 0.9, Parent = o })
end
local function pad(o, all, h)
  new("UIPadding", {
    PaddingTop = UDim.new(0, all), PaddingBottom = UDim.new(0, all),
    PaddingLeft = UDim.new(0, h or all), PaddingRight = UDim.new(0, h or all), Parent = o })
end
local function tw(o, t, props, style, dir)
  local T = TweenService:Create(o,
    TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
  T:Play()
  TWEENS[#TWEENS + 1] = T
  if #TWEENS > 160 then table.remove(TWEENS, 1) end
  return T
end
local function conn(c) CONNS[#CONNS + 1] = c; return c end

local function wid(name)
  local base = tostring(name or "w"):lower():gsub("[^%w]+", "_"):gsub("^_+", ""):gsub("_+$", "")
  if base == "" then base = "w" end
  local id, n = base, 1
  while IDS[id] do n += 1; id = base .. "_" .. n end
  IDS[id] = true
  return id
end

local function guiParent()
  if gethui then
    local ok, h = pcall(gethui)
    if ok and h then return h end
  end
  local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
  if ok2 and cg then return cg end
  return LP:WaitForChild("PlayerGui")
end

--================ theme api =================
function Lib:SetAccent(col)
  self.Accent = col
  for _, t in ipairs(REG) do if t.paint then pcall(t.paint, col) end end
end
function Lib:SetTheme(name) self:SetAccent(THEMES[name] or THEMES.Lime) end

function Lib:SetMode(mode)
  if not MODES[mode] then return end
  MODE = mode
  BG, BG2 = M().BG, M().BG2
  TXT, DIM, INK = M().TXT, M().DIM, M().INK
  for _, t in ipairs(REG) do if t.remode then pcall(t.remode) end end
end

--================ config =================
local Save = { enabled = false, path = nil, queued = false }

function Lib:SaveConfig()
  if not Save.enabled or not writefile then return end
  local out = {}
  for _, s in ipairs(STATE) do
    local ok, v = pcall(s.get)
    if ok and v ~= nil then
      if typeof(v) == "Color3" then
        out[s.id] = { __color = true, r = v.R, g = v.G, b = v.B }
      else
        out[s.id] = v
      end
    end
  end
  pcall(writefile, Save.path, HttpService:JSONEncode(out))
end

function Lib:LoadConfig()
  if not Save.enabled or not (isfile and isfile(Save.path)) then return end
  local ok, raw = pcall(readfile, Save.path)
  if not ok or not raw then return end
  local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
  if not ok2 or type(data) ~= "table" then return end
  for _, s in ipairs(STATE) do
    local v = data[s.id]
    if v ~= nil then
      if type(v) == "table" and v.__color then
        pcall(s.set, Color3.new(v.r, v.g, v.b))
      else
        pcall(s.set, v)
      end
    end
  end
end

function Lib:EnableAutoSave(folder, file)
  if not (writefile and isfolder and isfile and readfile) then return false end
  pcall(function() if not isfolder(folder) then makefolder(folder) end end)
  Save.enabled, Save.path = true, folder .. "/" .. file
  self:LoadConfig()
  return true
end

local function queueSave()
  if not Save.enabled or Save.queued then return end
  Save.queued = true
  task.delay(0.8, function() Save.queued = false; pcall(Lib.SaveConfig, Lib) end)
end

--================ notifications =================
local ngui, nstack
local function ensureNotifs()
  if ngui then return end
  ngui = new("ScreenGui", { Name = "NebulaNotifs", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 10000, Parent = guiParent() })
  nstack = new("Frame", { Size = UDim2.new(0, 232, 1, -24), Position = UDim2.new(1, -244, 0, 12),
    BackgroundTransparency = 1, Parent = ngui })
  new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Bottom, Parent = nstack })
end

function Lib:Notification(cfg)
  cfg = cfg or {}
  ensureNotifs()
  local card = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = BG2, BorderSizePixel = 0, ClipsDescendants = true, Parent = nstack })
  corner(card, 10); stroke(card, LINE, 1, 0.75)
  local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2),
    BackgroundColor3 = self.Accent, BorderSizePixel = 0, Parent = card })
  local body = new("Frame", { Size = UDim2.new(1, -18, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    Position = UDim2.new(0, 9, 0, 8), BackgroundTransparency = 1, Parent = card })
  new("UIListLayout", { Padding = UDim.new(0, 2), Parent = body })
  new("TextLabel", { Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = self.Accent, Text = cfg.Title or "Nebula", Parent = body })
  new("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = DIM, Text = cfg.Description or "", Parent = body })

  card.Position = UDim2.new(0, 30, 0, 0); card.BackgroundTransparency = 1
  tw(card, 0.22, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0 })
  tw(bar, cfg.Duration or 4, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

  task.delay(cfg.Duration or 4, function()
    if not card.Parent then return end
    tw(card, 0.18, { Position = UDim2.new(0, 30, 0, 0), BackgroundTransparency = 1 })
    task.delay(0.2, function() pcall(function() card:Destroy() end) end)
  end)
  return card
end
Lib.Notify = Lib.Notification

--================ row scaffold =================
local ROW_H = TOUCH and 38 or 34
local CTRL_H = TOUCH and 24 or 20

local function badgeLabel(parent, status)
  if not status then return end
  local s = tostring(status):lower()
  if s ~= "v" and s ~= "b" then return end
  return new("TextLabel", { Size = UDim2.fromOffset(14, 12), BackgroundTransparency = 1,
    Text = s:upper(), Font = Enum.Font.GothamBlack, TextSize = 8,
    TextColor3 = BADGE_COL[s], TextXAlignment = Enum.TextXAlignment.Left, Parent = parent })
end

local function row(parent, name, desc, status)
  local r = new("Frame", { Size = UDim2.new(1, 0, 0, ROW_H), BackgroundColor3 = LINE,
    BackgroundTransparency = 1, BorderSizePixel = 0, Parent = parent })
  corner(r, 7)
  local lb = new("Frame", { Size = UDim2.new(1, -96, 1, 0), BackgroundTransparency = 1, Parent = r })
  new("UIListLayout", { Padding = UDim.new(0, 1), VerticalAlignment = Enum.VerticalAlignment.Center, Parent = lb })
  local nameRow = new("Frame", { Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Parent = lb })
  new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
    VerticalAlignment = Enum.VerticalAlignment.Center, Parent = nameRow })
  badgeLabel(nameRow, status)
  new("TextLabel", { Size = UDim2.new(1, -18, 0, 13), BackgroundTransparency = 1, Text = name,
    Font = Enum.Font.GothamSemibold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = TXT, TextTruncate = Enum.TextTruncate.AtEnd, Parent = nameRow })
  if desc and desc ~= "" then
    new("TextLabel", { Size = UDim2.new(1, 0, 0, 11), BackgroundTransparency = 1, Text = desc,
      Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
      TextColor3 = DIM, TextTruncate = Enum.TextTruncate.AtEnd, Parent = lb })
  end
  local right = new("Frame", { Size = UDim2.new(0, 96, 1, 0), Position = UDim2.new(1, 0, 0, 0),
    BackgroundTransparency = 1, Parent = r })
  new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center, Parent = right })

  r.MouseEnter:Connect(function() tw(r, 0.14, { BackgroundTransparency = 0.94 }) end)
  r.MouseLeave:Connect(function() tw(r, 0.14, { BackgroundTransparency = 1 }) end)

  REG[#REG + 1] = { row = r, key = (tostring(name) .. " " .. tostring(desc or "")):lower() }
  return r, right
end

local function parseHex(text)
  local s = tostring(text):gsub("#", ""):gsub("%s", "")
  if #s == 6 then
    local r = tonumber(s:sub(1, 2), 16)
    local g = tonumber(s:sub(3, 4), 16)
    local b = tonumber(s:sub(5, 6), 16)
    if r and g and b then return Color3.fromRGB(r, g, b) end
  end
  return nil
end

--================ window =================
function Lib:CreateWindow(cfg)
  cfg = cfg or {}
  local W = {}

  local gui = new("ScreenGui", { Name = "NebulaUI", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 9999, Parent = guiParent() })
  local holder = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Parent = gui })

  local cg = new("Frame", { BackgroundColor3 = BG, BackgroundTransparency = 0.02,
    BorderSizePixel = 0, ClipsDescendants = true, Active = true, Parent = holder })
  corner(cg, 14)
  local winStroke = stroke(cg, self.Accent, 1, 0.8)
  local scale = new("UIScale", { Scale = SCALE, Parent = cg })

  local TOP_H, SEARCH_H = 42, 26

  local function fit()
    local vp = workspace.CurrentCamera.ViewportSize
    local w = TOUCH and math.min(420, vp.X - 16) or math.min(560, vp.X - 24)
    local h = TOUCH and math.min(400, vp.Y - 32) or math.min(450, vp.Y - 40)
    cg.Size = UDim2.fromOffset(w, h)
    if not cg:GetAttribute("moved") then
      cg.Position = UDim2.new(0.5, -w / 2, 0.5, -h / 2)
    end
  end
  fit()
  conn(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() pcall(fit) end))

  scale.Scale = SCALE * 0.9
  cg.BackgroundTransparency = 1
  tw(scale, 0.32, { Scale = SCALE }, Enum.EasingStyle.Back)
  tw(cg, 0.24, { BackgroundTransparency = 0.02 })

  -- topbar
  local top = new("Frame", { Size = UDim2.new(1, 0, 0, TOP_H), BackgroundColor3 = BG2,
    BackgroundTransparency = 0.25, BorderSizePixel = 0, Active = true, Parent = cg })
  local grad = new("UIGradient", { Rotation = 90, Color = ColorSequence.new(BG2, BG), Parent = top })
  local mark = new("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(0, 10, 0.5, -11),
    BackgroundColor3 = self.Accent, BorderSizePixel = 0, Parent = top })
  corner(mark, 7)
  new("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "N",
    Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = INK, Parent = mark })
  new("TextLabel", { Size = UDim2.new(1, -240, 0, 13), Position = UDim2.new(0, 40, 0, 6),
    BackgroundTransparency = 1, Text = cfg.Name or "Nebula Hub", Font = Enum.Font.GothamBold,
    TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = TXT,
    TextTruncate = Enum.TextTruncate.AtEnd, Parent = top })
  new("TextLabel", { Size = UDim2.new(1, -240, 0, 11), Position = UDim2.new(0, 40, 0, 21),
    BackgroundTransparency = 1, Text = cfg.Subtitle or "", Font = Enum.Font.Gotham, TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = DIM,
    TextTruncate = Enum.TextTruncate.AtEnd, Parent = top })
  local upChip = new("TextLabel", { Size = UDim2.fromOffset(64, 16),
    Position = UDim2.new(1, TOUCH and -212 or -222, 0.5, -8), BackgroundColor3 = BG,
    BackgroundTransparency = 0.35, Text = "00:00:00", Font = Enum.Font.Code, TextSize = 9,
    TextColor3 = self.Accent, BorderSizePixel = 0, Parent = top })
  corner(upChip, 8)
  new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = LINE, BackgroundTransparency = 0.9, BorderSizePixel = 0, Parent = top })
  conn(RunService.Heartbeat:Connect(function()
    if upChip and upChip.Parent then upChip.Text = fmtUptime(Stats.uptime) end
  end))

  local function iconBtn(glyph, x, cb)
    local s = TOUCH and 26 or 23
    local b = new("TextButton", { Size = UDim2.fromOffset(s, s), Position = UDim2.new(1, x, 0.5, -s / 2),
      BackgroundColor3 = LINE, BackgroundTransparency = 0.94, Text = glyph,
      Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = DIM,
      AutoButtonColor = false, BorderSizePixel = 0, Parent = top })
    corner(b, 7); stroke(b, LINE, 1, 0.86)
    b.MouseEnter:Connect(function() tw(b, 0.14, { BackgroundTransparency = 0.86, TextColor3 = TXT }) end)
    b.MouseLeave:Connect(function() tw(b, 0.14, { BackgroundTransparency = 0.94, TextColor3 = DIM }) end)
    b.MouseButton1Click:Connect(function()
      local rip = new("Frame", { Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = TXT, BackgroundTransparency = 0.5,
        BorderSizePixel = 0, Parent = b })
      corner(rip, 99)
      tw(rip, 0.4, { Size = UDim2.fromOffset(46, 46), BackgroundTransparency = 1 })
      task.delay(0.42, function() pcall(function() rip:Destroy() end) end)
      cb(b)
    end)
    return b
  end

  -- hide bubble (draggable)
  local bubble = new("TextButton", { Size = UDim2.fromOffset(42, 42), Position = UDim2.new(0, 14, 1, -62),
    BackgroundColor3 = self.Accent, Text = "N", Font = Enum.Font.GothamBlack, TextSize = 16,
    TextColor3 = INK, AutoButtonColor = false, BorderSizePixel = 0, Visible = false, Parent = holder })
  corner(bubble, 21); stroke(bubble, self.Accent, 1, 0.4)
  local bdrag, boff, bdown
  bubble.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      bdrag, bdown, boff = true, true, i.Position - bubble.AbsolutePosition
    end
  end)
  conn(UIS.InputChanged:Connect(function(i)
    if not bdrag then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
      bubble.Position = UDim2.fromOffset(
        math.clamp(i.Position.X - boff.X, 0, holder.AbsoluteSize.X - 42),
        math.clamp(i.Position.Y - boff.Y, 0, holder.AbsoluteSize.Y - 42))
    end
  end))
  conn(UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      bdrag = false
    end
  end))

  local hidden = false
  function W:SetHidden(state)
    if hidden == state then return end
    hidden, Lib.Hidden = state, state
    if state then
      tw(scale, 0.18, { Scale = SCALE * 0.88 })
      tw(cg, 0.16, { BackgroundTransparency = 1 })
      task.delay(0.18, function() if hidden then cg.Visible = false end end)
      bubble.Visible = true
      tw(bubble, 0.22, { Size = UDim2.fromOffset(42, 42) }, Enum.EasingStyle.Back)
      self:Notification({ Title = "Interface hidden", Description = "Tap the bubble to bring it back" })
    else
      cg.Visible = true
      tw(cg, 0.22, { BackgroundTransparency = 0.02 })
      tw(scale, 0.26, { Scale = SCALE }, Enum.EasingStyle.Back)
      tw(bubble, 0.16, { Size = UDim2.fromOffset(0, 0) })
      task.delay(0.16, function() if not hidden then bubble.Visible = false end end)
    end
  end
  function W:Toggle() self:SetHidden(not hidden) end
  bubble.MouseButton1Click:Connect(function()
    if not bdown then W:SetHidden(false) end
    bdown = false
  end)

  conn(UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then W:Toggle() end
  end))

  -- window drag
  local dragging, dragOff
  top.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      dragging, dragOff = true, i.Position - cg.AbsolutePosition
      cg:SetAttribute("moved", true)
    end
  end)
  conn(UIS.InputChanged:Connect(function(i)
    if not dragging then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
      local vp = workspace.CurrentCamera.ViewportSize
      cg.Position = UDim2.fromOffset(
        math.clamp(i.Position.X - dragOff.X, 0, vp.X - cg.AbsoluteSize.X),
        math.clamp(i.Position.Y - dragOff.Y, 0, vp.Y - TOP_H))
    end
  end))
  conn(UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      dragging = false
    end
  end))

  -- body + search
  local body = new("Frame", { Size = UDim2.new(1, 0, 1, -TOP_H), Position = UDim2.new(0, 0, 0, TOP_H),
    BackgroundTransparency = 1, Parent = cg })
  local searchWrap = new("Frame", { Size = UDim2.new(1, 0, 0, 0), Position = UDim2.new(0, 0, 0, TOP_H),
    ClipsDescendants = true, BackgroundColor3 = BG2, BackgroundTransparency = 1, ZIndex = 5, Parent = cg })
  local q = new("TextBox", { Size = UDim2.new(1, -18, 1, 0), Position = UDim2.new(0, 9, 0, 0),
    BackgroundTransparency = 1, PlaceholderText = "Search features...", Font = Enum.Font.Gotham,
    TextSize = 10, TextColor3 = TXT, PlaceholderColor3 = DIM, Text = "",
    ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = searchWrap })
  local searchOpen = false
  local function setSearch(open)
    searchOpen = open
    tw(searchWrap, 0.2, { Size = UDim2.new(1, 0, 0, open and SEARCH_H or 0) })
    tw(body, 0.2, { Position = UDim2.new(0, 0, 0, open and TOP_H + SEARCH_H or TOP_H),
      Size = UDim2.new(1, 0, 1, open and -(TOP_H + SEARCH_H) or -TOP_H) })
    if not open then
      q.Text = ""
      for _, t in ipairs(REG) do t.row.Visible = true end
    end
  end
  q:GetPropertyChangedSignal("Text"):Connect(function()
    local term = q.Text:lower()
    for _, t in ipairs(REG) do
      t.row.Visible = term == "" or t.key:find(term, 1, true) ~= nil
    end
  end)

  -- mobile: chip strip · desktop: scrolling sidebar
  local side, scroll
  if TOUCH then
    side = new("ScrollingFrame", { Size = UDim2.new(1, -8, 0, 32), Position = UDim2.new(0, 4, 0, 2),
      BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
      ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(),
      AutomaticCanvasSize = Enum.AutomaticSize.X, Parent = body })
    new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4),
      VerticalAlignment = Enum.VerticalAlignment.Center, Parent = side })
    scroll = new("ScrollingFrame", { Size = UDim2.new(1, -8, 1, -38), Position = UDim2.new(0, 4, 0, 36),
      BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
      ScrollBarImageColor3 = self.Accent, CanvasSize = UDim2.new(),
      AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = body })
  else
    side = new("ScrollingFrame", { Size = UDim2.new(0, 122, 1, 0), BackgroundColor3 = BG,
      BackgroundTransparency = 0.4, BorderSizePixel = 0, ScrollBarThickness = 2,
      ScrollBarImageTransparency = 0.6, CanvasSize = UDim2.new(),
      AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = body })
    pad(side, 6, 5)
    new("UIListLayout", { Padding = UDim.new(0, 3), Parent = side })
    scroll = new("ScrollingFrame", { Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 6, 0, 4),
      BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
      ScrollBarImageColor3 = self.Accent, CanvasSize = UDim2.new(),
      AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = body })
  end
  new("UIListLayout", { Padding = UDim.new(0, 7), Parent = scroll })

  iconBtn("S", TOUCH and -128 or -110, function() setSearch(not searchOpen) end)
  iconBtn("N", TOUCH and -100 or -82, function()
    self:Notification({ Title = "Nebula", Description = "No new notifications" })
  end)
  local collapsed = false
  iconBtn("_", TOUCH and -72 or -54, function()
    collapsed = not collapsed
    local vp = workspace.CurrentCamera.ViewportSize
    tw(cg, 0.22, { Size = UDim2.fromOffset(cg.Size.X.Offset,
      collapsed and TOP_H or (TOUCH and math.min(400, vp.Y - 32) or math.min(450, vp.Y - 40))) })
  end)
  local hideBtn = iconBtn("X", TOUCH and -44 or -26, function() W:SetHidden(true) end)
  hideBtn.TextColor3 = INK
  hideBtn.BackgroundColor3 = self.Accent
  hideBtn.BackgroundTransparency = 0

  W.Gui, W.Frame, W.Holder = gui, cg, holder
  REG[#REG + 1] = { row = cg, key = "", paint = function(c)
    winStroke.Color = c
    hideBtn.BackgroundColor3 = c
    bubble.BackgroundColor3 = c
    mark.BackgroundColor3 = c
    upChip.TextColor3 = c
    scroll.ScrollBarImageColor3 = c
  end, remode = function()
    cg.BackgroundColor3 = BG
    top.BackgroundColor3 = BG2
    upChip.BackgroundColor3 = BG
    grad.Color = ColorSequence.new(BG2, BG)
  end }

  function W:Destroy()
    pcall(Lib.SaveConfig, Lib)
    tw(cg, 0.16, { BackgroundTransparency = 1 })
    task.delay(0.18, function() pcall(function() gui:Destroy() end) end)
  end

  --================ tabs =================
  function W:CreateTabSection(name)
    local S = {}
    local chipW = TOUCH and math.max(46, 12 + #tostring(name) * 6) or 0
    local btn = new("TextButton", {
      Size = TOUCH and UDim2.fromOffset(chipW, 24) or UDim2.new(1, 0, 0, 24),
      BackgroundColor3 = LINE, BackgroundTransparency = 1,
      Text = TOUCH and name or ("  " .. name), Font = Enum.Font.GothamSemibold, TextSize = 10,
      TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = DIM, AutoButtonColor = false,
      BorderSizePixel = 0, Parent = side })
    corner(btn, TOUCH and 12 or 7)
    local bar
    if not TOUCH then
      bar = new("Frame", { Size = UDim2.new(0, 2, 0, 0), Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = self.Accent, BorderSizePixel = 0, Parent = btn })
      corner(bar, 2)
    end
    REG[#REG + 1] = { row = btn, key = tostring(name):lower() }

    local pages = {}
    local function select(tab)
      for _, p in ipairs(pages) do
        p.panel.Visible = false
        p.btn.TextColor3 = DIM
        p.btn.BackgroundTransparency = 1
        if p.bar then p.bar.Size = UDim2.new(0, 2, 0, 0) end
      end
      tab.panel.Visible = true
      tab.btn.TextColor3 = TXT
      tab.btn.BackgroundTransparency = TOUCH and 0.82 or 0.86
      if tab.bar then tab.bar.Size = UDim2.new(0, 2, 0, 14) end
      tab.panel.Position = UDim2.new(0, 8, 0, 0)
      tw(tab.panel, 0.2, { Position = UDim2.new(0, 0, 0, 0) })
    end
    btn.MouseButton1Click:Connect(function() local t = pages[1]; if t then select(t) end end)

    function S:CreateTab(tcfg)
      tcfg = tcfg or {}
      local T = {}
      local panel = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
        Visible = false, Parent = scroll })
      local sub = new("TextButton", { Size = TOUCH and UDim2.fromOffset(chipW, 24) or UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = TOUCH and (tcfg.Name or "Tab") or ("  > " .. (tcfg.Name or "Tab")),
        Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = DIM,
        TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, Parent = side })
      if TOUCH then corner(sub, 12) end
      local rec = { panel = panel, btn = sub, bar = bar }
      pages[#pages + 1] = rec
      sub.MouseButton1Click:Connect(function() select(rec) end)
      btn.MouseButton1Click:Connect(function() select(rec) end)
      if #pages == 1 then task.defer(select, rec) end

      function T:CreateGroupbox(gcfg)
        gcfg = gcfg or {}
        local box = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
          BackgroundColor3 = LINE, BackgroundTransparency = 0.97, BorderSizePixel = 0, Parent = panel })
        corner(box, 10); pad(box, 6, 7)
        new("UIListLayout", { Padding = UDim.new(0, 1), Parent = box })
        local head = new("TextButton", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1,
          Text = (gcfg.Name or "Section"):upper(), Font = Enum.Font.GothamBold, TextSize = 8,
          TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = DIM, AutoButtonColor = false, Parent = box })
        local holderF = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
          BackgroundTransparency = 1, Parent = box })
        new("UIListLayout", { Padding = UDim.new(0, 1), Parent = holderF })
        head.MouseButton1Click:Connect(function() holderF.Visible = not holderF.Visible end)

        local G = { _holder = holderF }
        T._panel = panel

        function G:CreateToggle(o)
          local _, right = row(holderF, o.Name, o.Description, o.Status)
          local state = o.Default and true or false
          local swH = TOUCH and 20 or 16
          local sw = new("Frame", { Size = UDim2.fromOffset(swH + 14, swH), BackgroundColor3 = self.Accent,
            BackgroundTransparency = state and 0 or 0.86, BorderSizePixel = 0, Parent = right })
          corner(sw, 99)
          local knob = new("Frame", { Size = UDim2.fromOffset(swH - 4, swH - 4),
            Position = UDim2.new(0, state and swH + 8 or 2, 0.5, -(swH - 4) / 2),
            BackgroundColor3 = state and INK or Color3.fromRGB(200, 208, 216),
            BorderSizePixel = 0, Parent = sw })
          corner(knob, 99)
          local hit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            Text = "", ZIndex = 3, Parent = sw })
          local function apply(v, silent)
            state = v and true or false
            tw(sw, 0.18, { BackgroundTransparency = state and 0 or 0.86 })
            tw(knob, 0.2, { Position = UDim2.new(0, state and swH + 8 or 2, 0.5, -(swH - 4) / 2),
              BackgroundColor3 = state and INK or Color3.fromRGB(200, 208, 216) }, Enum.EasingStyle.Back)
            if not silent then
              queueSave()
              if o.Callback then pcall(o.Callback, state) end
            end
          end
          hit.MouseButton1Click:Connect(function() apply(not state) end)
          local id = wid(o.Name)
          STATE[#STATE + 1] = { id = id, get = function() return state end, set = apply }
          return { Set = apply, Get = function() return state end, Id = id }
        end

        function G:CreateSlider(o)
          local _, right = row(holderF, o.Name, o.Description, o.Status)
          local min = o.Min or (o.Range and o.Range[1]) or 0
          local max = o.Max or (o.Range and o.Range[2]) or 100
          local value = o.Default or min
          local track = new("Frame", { Size = UDim2.new(0, 54, 0, 4), BackgroundColor3 = LINE,
            BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = right })
          corner(track, 99)
          local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = self.Accent,
            BorderSizePixel = 0, Parent = track })
          corner(fill, 99)
          local kn = new("Frame", { Size = UDim2.fromOffset(TOUCH and 12 or 9, TOUCH and 12 or 9),
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = TXT, BorderSizePixel = 0, Parent = track })
          corner(kn, 99)
          local lbl = new("TextLabel", { Size = UDim2.new(0, 22, 1, 0), BackgroundTransparency = 1,
            Text = tostring(value), Font = Enum.Font.GothamBold, TextSize = 9,
            TextColor3 = self.Accent, Parent = right })
          local hit = new("TextButton", { Size = UDim2.new(0, 62, 1, 0), BackgroundTransparency = 1,
            Text = "", ZIndex = 3, Parent = right })
          local function paint(v, silent)
            value = math.clamp(tonumber(v) or min, min, max)
            local a = (value - min) / math.max(max - min, 0.001)
            fill.Size = UDim2.new(a, 0, 1, 0)
            kn.Position = UDim2.new(a, 0, 0.5, 0)
            lbl.Text = tostring(math.floor(value * 10 + 0.5) / 10)
            if not silent then
              queueSave()
              if o.Callback then pcall(o.Callback, value) end
            end
          end
          local dragging2 = false
          local function fromX(px)
            paint(min + (px - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1) * (max - min))
          end
          hit.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
              dragging2 = true; fromX(i.Position.X)
            end
          end)
          conn(UIS.InputChanged:Connect(function(i)
            if dragging2 and (i.UserInputType == Enum.UserInputType.MouseMovement
              or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
          end))
          conn(UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
              dragging2 = false
            end
          end))
          paint(value, true)
          local id = wid(o.Name)
          STATE[#STATE + 1] = { id = id, get = function() return value end, set = paint }
          return { Set = paint, Get = function() return value end, Id = id }
        end

        function G:CreateButton(o)
          local _, right = row(holderF, o.Name, o.Description, o.Status)
          local b = new("TextButton", { Size = UDim2.fromOffset(58, CTRL_H), BackgroundColor3 = LINE,
            BackgroundTransparency = 0.92, Text = o.Name or "Run", Font = Enum.Font.GothamBold,
            TextSize = 9, TextColor3 = TXT, AutoButtonColor = false, ClipsDescendants = true,
            BorderSizePixel = 0, Parent = right })
          corner(b, 7); stroke(b, LINE, 1, 0.85)
          b.MouseEnter:Connect(function() tw(b, 0.14, { BackgroundTransparency = 0.84, TextColor3 = self.Accent }) end)
          b.MouseLeave:Connect(function() tw(b, 0.14, { BackgroundTransparency = 0.92, TextColor3 = TXT }) end)
          b.MouseButton1Click:Connect(function()
            local ripple = new("Frame", { Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5),
              Position = UDim2.new(0.5, 0, 0.5, 0), BackgroundColor3 = TXT,
              BackgroundTransparency = 0.6, BorderSizePixel = 0, Parent = b })
            corner(ripple, 99)
            tw(ripple, 0.45, { Size = UDim2.fromOffset(80, 80), BackgroundTransparency = 1 })
            task.delay(0.46, function() pcall(function() ripple:Destroy() end) end)
            if o.Callback then pcall(o.Callback) end
          end)
          return { Set = function(t) b.Text = tostring(t) end }
        end

        function G:CreateInput(o)
          local _, right = row(holderF, o.Name, o.Description, o.Status)
          local box = new("Frame", { Size = UDim2.fromOffset(80, CTRL_H), BackgroundColor3 = BG,
            BackgroundTransparency = 0.2, BorderSizePixel = 0, Parent = right })
          corner(box, 7)
          local bs = stroke(box, LINE, 1, 0.8)
          local tb = new("TextBox", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            PlaceholderText = o.Placeholder or "", Font = Enum.Font.Gotham, TextSize = 9,
            TextColor3 = TXT, PlaceholderColor3 = DIM, Text = o.Default or "",
            ClearTextOnFocus = false, Parent = box })
          tb.Focused:Connect(function() bs.Transparency = 0.3; bs.Color = self.Accent end)
          tb.FocusLost:Connect(function()
            bs.Transparency = 0.8; bs.Color = LINE
            if o.Callback then pcall(o.Callback, tb.Text) end
          end)
          local id = wid(o.Name)
          STATE[#STATE + 1] = { id = id, get = function() return tb.Text end,
            set = function(v) tb.Text = tostring(v) end }
          return { Set = function(t) tb.Text = tostring(t) end, Get = function() return tb.Text end, Id = id }
        end

        function G:CreateLabel(o)
          return new("TextLabel", { Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1,
            Text = o.Name or o.Text or "", Font = Enum.Font.Gotham, TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = DIM, Parent = holderF })
        end

        function G:CreateParagraph(o)
          return new("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Text = o.Content or o.Text or "", TextWrapped = true,
            Font = Enum.Font.Gotham, TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = DIM, Parent = holderF })
        end

        function G:CreateDivider()
          return new("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = LINE,
            BackgroundTransparency = 0.85, BorderSizePixel = 0, Parent = holderF })
        end

        function G:CreateDropdown(o)
          local _, right = row(holderF, o.Name, o.Description, o.Status)
          local b = new("TextButton", { Size = UDim2.fromOffset(64, CTRL_H), BackgroundColor3 = LINE,
            BackgroundTransparency = 0.92, Text = "Select v", Font = Enum.Font.GothamBold, TextSize = 9,
            TextColor3 = TXT, AutoButtonColor = false, BorderSizePixel = 0, Parent = right })
          corner(b, 7)
          local list = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = BG2, Visible = false, BorderSizePixel = 0, ZIndex = 6, Parent = holderF })
          corner(list, 8); pad(list, 3, 4)
          new("UIListLayout", { Padding = UDim.new(0, 2), Parent = list })
          b.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
          local current = o.Default
          for _, opt in ipairs(o.Options or {}) do
            local ob = new("TextButton", { Size = UDim2.new(1, 0, 0, TOUCH and 24 or 18),
              BackgroundTransparency = 1, Text = tostring(opt), Font = Enum.Font.Gotham, TextSize = 9,
              TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = TXT,
              AutoButtonColor = false, ZIndex = 6, Parent = list })
            ob.MouseEnter:Connect(function() ob.TextColor3 = self.Accent end)
            ob.MouseLeave:Connect(function() ob.TextColor3 = TXT end)
            ob.MouseButton1Click:Connect(function()
              current = opt
              b.Text = tostring(opt) .. " v"
              list.Visible = false
              queueSave()
              if o.Callback then pcall(o.Callback, opt) end
            end)
          end
          if current then b.Text = tostring(current) .. " v" end
          local id = wid(o.Name)
          STATE[#STATE + 1] = { id = id, get = function() return current end,
            set = function(v) current = v; b.Text = tostring(v) .. " v" end }
          return { Set = function(t) current = t; b.Text = tostring(t) .. " v" end,
            Get = function() return current end, Id = id }
        end

        function G:CreateKeybind(o)
          local _, right = row(holderF, o.Name, o.Description, o.Status)
          local b = new("TextButton", { Size = UDim2.fromOffset(48, CTRL_H), BackgroundColor3 = BG,
            BackgroundTransparency = 0.2, Text = o.Default or "None", Font = Enum.Font.GothamBold,
            TextSize = 9, TextColor3 = DIM, AutoButtonColor = false, BorderSizePixel = 0, Parent = right })
          corner(b, 7); stroke(b, LINE, 1, 0.8)
          local current = o.Default
          local waiting = false
          local function paint(name, silent)
            current = name
            b.Text = name
            if not silent and o.Callback then pcall(o.Callback, name) end
          end
          b.MouseButton1Click:Connect(function()
            if waiting then return end
            waiting = true
            b.Text, b.TextColor3, b.BackgroundColor3 = "...", INK, self.Accent
            local c
            c = UIS.InputBegan:Connect(function(i, gp)
              if gp or not waiting then return end
              waiting = false
              c:Disconnect()
              b.TextColor3, b.BackgroundColor3 = DIM, BG
              paint((tostring(i.KeyCode):gsub("Enum.KeyCode.", "")))
              queueSave()
            end)
            conn(c)
          end)
          local id = wid(o.Name)
          STATE[#STATE + 1] = { id = id, get = function() return current end,
            set = function(v) paint(tostring(v), true) end }
          return { Set = function(v) paint(tostring(v), true) end, Get = function() return current end, Id = id }
        end

        function G:CreateColorPicker(o)
          local _, right = row(holderF, o.Name, o.Description, o.Status)
          local cur = o.Default or self.Accent
          local sw = new("TextButton", { Size = UDim2.fromOffset(TOUCH and 24 or 20, TOUCH and 24 or 20),
            BackgroundColor3 = cur, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Parent = right })
          corner(sw, 6); stroke(sw, LINE, 1, 0.6)

          local popup = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = BG2, Visible = false, BorderSizePixel = 0, ZIndex = 6, Parent = holderF })
          corner(popup, 8); pad(popup, 5, 5)
          new("UIListLayout", { Padding = UDim.new(0, 4), Parent = popup })

          local grid = new("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Parent = popup })
          new("UIGridLayout", { CellSize = UDim2.fromOffset(TOUCH and 22 or 18, TOUCH and 22 or 18),
            CellPadding = UDim2.fromOffset(4, 4), Parent = grid })

          local function apply(col, silent)
            cur = col
            sw.BackgroundColor3 = col
            if not silent then
              queueSave()
              if o.Callback then pcall(o.Callback, col) end
              if o.Global then Lib:SetAccent(col) end
            end
          end

          for _, col in ipairs(SWATCHES) do
            local sb = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = col,
              Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 6, Parent = grid })
            corner(sb, 5)
            sb.MouseButton1Click:Connect(function() apply(col) end)
          end

          local hexBox = new("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = BG,
            BorderSizePixel = 0, Parent = popup })
          corner(hexBox, 6); stroke(hexBox, LINE, 1, 0.8)
          local hex = new("TextBox", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
            PlaceholderText = "#C9FF57", Font = Enum.Font.Code, TextSize = 9, TextColor3 = TXT,
            PlaceholderColor3 = DIM, Text = "", ClearTextOnFocus = false, Parent = hexBox })
          hex.FocusLost:Connect(function()
            local col = parseHex(hex.Text)
            if col then apply(col) else hex.Text = "" end
          end)

          sw.MouseButton1Click:Connect(function() popup.Visible = not popup.Visible end)
          local id = wid(o.Name)
          STATE[#STATE + 1] = { id = id, get = function() return cur end,
            set = function(v) apply(v, true) end }
          return { Set = function(v) apply(v, true) end, Get = function() return cur end, Id = id }
        end

        return G
      end

      function T:CreateSection(name) return T:CreateGroupbox({ Name = name }) end
      return T
    end
    return S
  end

  -- built-in status tab: session stats + theme/mode controls + optional rejoin
  function W:CreateStatusTab(o)
    o = o or {}
    local sec = W:CreateTabSection(o.Section or "Info")
    local tab = sec:CreateTab({ Name = o.Tab or "Status" })

    local gs = tab:CreateGroupbox({ Name = "Session" })
    local function statRow(label)
      local _, right = row(gs._holder, label, "")
      return new("TextLabel", { Size = UDim2.new(0, 100, 1, 0), BackgroundTransparency = 1,
        Text = "-", Font = Enum.Font.Code, TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = self.Accent, Parent = right })
    end
    local uUp, uFps, uPing = statRow("Uptime"), statRow("FPS"), statRow("Ping")
    local uGame, uMode = statRow("Game"), statRow("Input")
    uMode.Text = TOUCH and "Touch" or "Mouse+KB"
    task.spawn(function()
      local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
      end)
      uGame.Text = (ok and info and info.Name) and string.sub(info.Name, 1, 12) or ("#" .. game.PlaceId)
    end)
    conn(RunService.Heartbeat:Connect(function()
      if not uUp.Parent then return end
      uUp.Text = fmtUptime(Stats.uptime)
      uFps.Text = Stats.fps .. " fps"
      uPing.Text = Stats.ping .. " ms"
    end))

    local gi = tab:CreateGroupbox({ Name = "Interface" })
    local themeNames = { "Lime", "Cyan", "Violet", "Rose", "Mono" }
    gi:CreateDropdown({ Name = "Accent Theme", Options = themeNames, Default = "Lime",
      Callback = function(v) Lib:SetTheme(v) end })
    gi:CreateToggle({ Name = "Light Mode", Default = false,
      Callback = function(on) Lib:SetMode(on and "Light" or "Dark") end })
    if o.Rejoin then
      gi:CreateButton({ Name = "Rejoin Server", Callback = o.Rejoin })
    end
    return tab
  end

  function W:CreateHomeTab() return W:CreateTabSection("Home") end
  return W
end

--================ teardown =================
function Lib:Destroy()
  pcall(self.SaveConfig, self)
  for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
  for _, t in ipairs(TWEENS) do pcall(function() t:Cancel() end) end
  pcall(function() ngui:Destroy() end)
  for _, p in ipairs(game:GetService("CoreGui"):GetChildren()) do
    if p.Name == "NebulaUI" then pcall(function() p:Destroy() end) end
  end
  table.clear(CONNS); table.clear(TWEENS)
  table.clear(REG); table.clear(STATE); table.clear(IDS)
end
getgenv().NebulaUIDestroy = function() pcall(Lib.Destroy, Lib) end

return Lib
