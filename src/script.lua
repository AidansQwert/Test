--[[
	SanHub v5.0.0 — native UI build
	UI 100% pakai TextButton + UIListLayout, nggak lewat library.
	Ganti API kalau domain worker kamu beda.
]]

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService  = game:GetService("HttpService")
local VIM          = game:GetService("VirtualInputManager")
local LP           = Players.LocalPlayer
local Cam          = workspace.CurrentCamera

local API = "https://test.sharpscrutal.workers.dev" -- ganti kalau beda

-- ============================================================ palette
local COL = {
	bg     = Color3.fromRGB(17, 15, 21),
	panel  = Color3.fromRGB(24, 21, 30),
	row    = Color3.fromRGB(30, 26, 37),
	stroke = Color3.fromRGB(46, 40, 56),
	text   = Color3.fromRGB(232, 226, 240),
	dim    = Color3.fromRGB(146, 136, 160),
	accent = Color3.fromRGB(193, 122, 235),
	off    = Color3.fromRGB(58, 50, 70),
	ok     = Color3.fromRGB(122, 220, 160),
	bad    = Color3.fromRGB(235, 122, 122),
}

local FONT      = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

local function new(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in next, props do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function corner(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o)
	return o
end

local function stroke(o, c)
	new("UIStroke", { Color = c or COL.stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
	return o
end

-- ============================================================ notify
local Gui
local function notify(msg, good)
	if not Gui then return end
	local box = new("Frame", {
		Size = UDim2.fromOffset(260, 34),
		Position = UDim2.new(1, -16, 0, 16),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundColor3 = COL.panel,
		ZIndex = 200,
	}, Gui)
	corner(box, 8); stroke(box, good and COL.ok or COL.bad)
	new("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Font = FONT, TextSize = 12, TextColor3 = good and COL.ok or COL.bad,
		Text = tostring(msg), TextWrapped = true, ZIndex = 201,
	}, box)
	task.delay(2.6, function()
		TweenService:Create(box, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		task.wait(0.3); box:Destroy()
	end)
end

-- ============================================================ API layer
local PROVIDERS = {
	gemini     = { label = "Gemini (bawaan)", builtin = true },
	openrouter = { label = "OpenRouter", url = "https://openrouter.ai/api/v1", signup = "https://openrouter.ai/keys" },
	groq       = { label = "Groq", url = "https://api.groq.com/openai/v1", signup = "https://console.groq.com/keys" },
	cerebras   = { label = "Cerebras", url = "https://api.cerebras.ai/v1", signup = "https://cloud.cerebras.ai" },
	together   = { label = "Together", url = "https://api.together.xyz/v1", signup = "https://api.together.ai/settings/api-keys" },
	deepseek   = { label = "DeepSeek", url = "https://api.deepseek.com/v1", signup = "https://platform.deepseek.com/api_keys" },
	mistral    = { label = "Mistral", url = "https://api.mistral.ai/v1", signup = "https://console.mistral.ai/api-keys" },
	custom     = { label = "Custom (OpenAI format)", url = "", signup = "" },
}

local State = {
	key = "",
	provider = "gemini",
	model = "",
	customUrl = "",
	busy = false,
}

local function req(method, path, body, token)
	local opts = {
		Url = API .. path,
		Method = method,
		Headers = { ["Content-Type"] = "application/json" },
	}
	if token then opts.Headers["Authorization"] = "Bearer " .. token end
	if body then opts.Body = HttpService:JSONEncode(body) end
	local ok, res = pcall(function() return HttpService:RequestAsync(opts) end)
	if not ok or not res then return nil, "network" end
	local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
	return (okJ and data) or { raw = res.Body }, res.StatusCode
end

local AI = {}

function AI.load()
	if not State.key then return end
	local data = req("GET", "/api/provider", nil, State.key)
	if type(data) == "table" and data.provider then
		State.provider = data.provider
		State.model = data.model or ""
		State.customUrl = data.customUrl or ""
	end
end

function AI.save()
	if State.key == "" then return notify("key kosong", false) end
	local data, code = req("POST", "/api/provider", {
		provider = State.provider, model = State.model, customUrl = State.customUrl,
	}, State.key)
	if code == 200 then notify("provider disimpan", true) else notify("gagal simpan (" .. tostring(code) .. ")", false) end
end

function AI.test()
	if State.key == "" then return notify("key kosong", false) end
	notify("testing...", true)
	local data, code = req("POST", "/api/ai-test", {
		provider = State.provider, model = State.model, customUrl = State.customUrl,
	}, State.key)
	if code == 200 and type(data) == "table" and data.ok then
		notify("konek: " .. tostring(data.model or State.provider), true)
	else
		notify("gagal: " .. tostring(type(data) == "table" and (data.error or data.raw) or code), false)
	end
end

function AI.ask(prompt, out)
	if State.busy then return end
	if State.key == "" then return notify("masukin key dulu", false) end
	State.busy = true
	out.Text = "thinking..."
	local data, code = req("POST", "/api/ai", { prompt = prompt }, State.key)
	State.busy = false
	if code == 200 and type(data) == "table" then
		out.Text = tostring(data.text or data.reply or "kosong")
	else
		out.Text = "error " .. tostring(code) .. ": " .. tostring(type(data) == "table" and (data.error or data.raw) or "?")
	end
end

-- ============================================================ UI kit
local UI = {}
UI.win = nil
UI.tabs = {}
UI.body = nil

local function page(name)
	local sc = new("ScrollingFrame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = COL.stroke,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ZIndex = 14,
		Visible = false,
	}, UI.body)
	new("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
	}, sc)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 14),
		PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
	}, sc)
	return sc
end

local function section(parent, title)
	local s = new("Frame", {
		Size = UDim2.new(1, -6, 0, 0),
		BackgroundColor3 = COL.panel,
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 20,
	}, parent)
	corner(s, 10); stroke(s)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, s)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
	}, s)
	if title then
		local h = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
			Font = FONT_BOLD, TextSize = 11, TextColor3 = COL.accent,
			Text = string.upper(title), TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 21,
		}, s)
		new("UIPadding", { PaddingBottom = UDim.new(0, 2) }, h)
	end
	return s
end

-- row: label kiri + slot kanan, hitbox TextButton penuh
local function row(parent, h)
	local r = new("Frame", {
		Size = UDim2.new(1, 0, 0, h or 30),
		BackgroundColor3 = COL.row, BackgroundTransparency = 0.35,
		ZIndex = 25,
	}, parent)
	corner(r, 6)
	local hit = new("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
		Text = "", AutoButtonColor = false, Active = true, ZIndex = 30,
	}, r)
	return r, hit
end

local function label(parent, text, h)
	local l = new("TextLabel", {
		Size = UDim2.new(1, -70, 0, h or 28), BackgroundTransparency = 1,
		Font = FONT, TextSize = 12.5, TextColor3 = COL.text,
		Text = text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 31,
	}, parent)
	return l
end

local function toggle(parent, text, def, cb)
	local r, hit = row(parent, 30)
	label(r, text)
	local sw = new("Frame", {
		Size = UDim2.fromOffset(36, 19),
		Position = UDim2.new(1, -6, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = def and COL.accent or COL.off, ZIndex = 31,
	}, r)
	corner(sw, 10)
	local knob = new("Frame", {
		Size = UDim2.fromOffset(15, 15),
		Position = def and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = COL.text, ZIndex = 32,
	}, sw)
	corner(knob, 8)
	local st = def and true or false
	local function paint()
		sw.BackgroundColor3 = st and COL.accent or COL.off
		TweenService:Create(knob, TweenInfo.new(0.12), {
			Position = st and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
		}):Play()
	end
	hit.MouseButton1Click:Connect(function()
		st = not st
		paint()
		if cb then task.spawn(cb, st) end
	end)
	return {
		get = function() return st end,
		set = function(v)
			if v == st then return end
			st = v; paint()
			if cb then task.spawn(cb, v) end
		end,
	}
end

local function slider(parent, text, min, max, def, cb)
	local r = new("Frame", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundColor3 = COL.row, BackgroundTransparency = 0.35,
		ZIndex = 25,
	}, parent)
	corner(r, 6)
	new("TextLabel", {
		Size = UDim2.new(1, -50, 0, 16), Position = UDim2.new(0, 10, 0, 5),
		BackgroundTransparency = 1, Font = FONT, TextSize = 12,
		TextColor3 = COL.text, Text = text, TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 31,
	}, r)
	local val = new("TextLabel", {
		Size = UDim2.fromOffset(44, 16), Position = UDim2.new(1, -52, 0, 5),
		BackgroundTransparency = 1, Font = FONT_BOLD, TextSize = 12,
		TextColor3 = COL.accent, Text = tostring(def), TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 31,
	}, r)
	local track = new("Frame", {
		Size = UDim2.new(1, -20, 0, 5), Position = UDim2.new(0, 10, 0, 28),
		BackgroundColor3 = COL.off, ZIndex = 31,
	}, r)
	corner(track, 3)
	local fill = new("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = COL.accent, ZIndex = 32 }, track)
	corner(fill, 3)
	local hit = new("TextButton", {
		Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 22),
		BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = 33,
	}, r)

	local cur = def
	local function paint(v)
		cur = math.clamp(v, min, max)
		fill.Size = UDim2.fromScale((cur - min) / (max - min), 1)
		val.Text = tostring(math.floor(cur * 100 + 0.5) / 100)
	end
	paint(def)
	local dragging = false
	local function fromX(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		paint(min + (max - min) * rel)
		if cb then task.spawn(cb, cur) end
	end
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true; fromX(i.Position.X)
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then fromX(i.Position.X) end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
	return { get = function() return cur end, set = function(v) paint(v); if cb then task.spawn(cb, cur) end end }
end

local function button(parent, text, cb)
	local b = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = COL.accent,
		Text = text, Font = FONT_BOLD, TextSize = 12.5,
		TextColor3 = Color3.fromRGB(24, 16, 30), AutoButtonColor = true,
		ZIndex = 31,
	}, parent)
	corner(b, 6)
	b.MouseButton1Click:Connect(function() if cb then task.spawn(cb) end end)
	return b
end

local function textbox(parent, placeholder, def)
	local wrap = new("Frame", {
		Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = COL.bg, ZIndex = 31,
	}, parent)
	corner(wrap, 6); stroke(wrap)
	local tb = new("TextBox", {
		Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 6, 0, 0),
		BackgroundTransparency = 1, Font = FONT, TextSize = 12,
		TextColor3 = COL.text, PlaceholderText = placeholder,
		PlaceholderColor3 = COL.dim, Text = def or "",
		TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
		ZIndex = 32,
	}, wrap)
	return tb
end

local function dropdown(parent, text, items, def, cb)
	local wrap = new("Frame", {
		Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = COL.row,
		BackgroundTransparency = 0.35, ZIndex = 25,
	}, parent)
	corner(wrap, 6)
	local lbl = new("TextLabel", {
		Size = UDim2.new(1, -110, 1, 0), Position = UDim2.new(0, 10, 0, 0),
		BackgroundTransparency = 1, Font = FONT, TextSize = 12,
		TextColor3 = COL.text, Text = text, TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 31,
	}, wrap)
	local btn = new("TextButton", {
		Size = UDim2.fromOffset(96, 20), Position = UDim2.new(1, -6, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = COL.bg,
		Text = def or "-", Font = FONT, TextSize = 11, TextColor3 = COL.accent,
		AutoButtonColor = true, ZIndex = 32,
	}, wrap)
	corner(btn, 5)
	local list = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = COL.bg,
		Visible = false, AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 40,
	}, parent)
	corner(list, 6); stroke(list)
	new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, list)

	local cur = def
	btn.MouseButton1Click:Connect(function()
		list.Visible = not list.Visible
		if list.Visible and #list:GetChildren() <= 3 then
			for _, item in next, items do
				local ib = new("TextButton", {
					Size = UDim2.new(1, -8, 0, 24), BackgroundColor3 = COL.row,
					Text = item.label or item, Font = FONT, TextSize = 11.5,
					TextColor3 = COL.text, AutoButtonColor = true, ZIndex = 41,
				}, list)
				corner(ib, 5)
				ib.MouseButton1Click:Connect(function()
					cur = item.value or item
					btn.Text = item.label or item
					list.Visible = false
					if cb then task.spawn(cb, cur) end
				end)
			end
		end
	end)
	return { get = function() return cur end, set = function(v) cur = v; btn.Text = tostring(v) end }
end

local function keybind(parent, text, def, cb)
	local r, hit = row(parent, 30)
	label(r, text)
	local kb = new("TextButton", {
		Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -6, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = COL.bg,
		Text = def and def.Name or "-", Font = FONT, TextSize = 11,
		TextColor3 = COL.accent, AutoButtonColor = false, ZIndex = 32,
	}, r)
	corner(kb, 5)
	local cur = def
	local capturing = false
	hit.MouseButton1Click:Connect(function()
		capturing = true
		kb.Text = "..."
	end)
	UIS.InputBegan:Connect(function(i, gp)
		if not capturing or gp then return end
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		capturing = false
		cur = i.KeyCode
		kb.Text = cur.Name
		if cb then task.spawn(cb, cur) end
	end)
	return { get = function() return cur end }
end

local function para(parent, text)
	local t = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
		Font = FONT, TextSize = 12, TextColor3 = COL.dim,
		Text = text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 31,
	}, parent)
	return t
end

-- ============================================================ aim engine
local Aim = {
	on = false, mode = "Camera", fov = 130, smooth = 0.22, predict = 0.1,
	jitter = 0, wall = true, team = true, trig = false, trigDelay = 0.09,
	hb = false, hbSize = 3, circle = true, dot = true,
	target = nil, conn = nil, hbParts = {}, drawFov = nil, drawDot = nil,
}

local function char(p)
	local c = p.Character
	if not c then return end
	local hum = c:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return end
	return c, hum
end

local function aimPart(c)
	return c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart")
end

local function visible(c)
	if not Aim.wall then return true end
	local p = aimPart(c)
	if not p then return true end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { c, LP.Character }
	local res = workspace:Raycast(Cam.CFrame.Position, p.Position - Cam.CFrame.Position, rp)
	return res == nil or res.Instance:IsDescendantOf(c)
end

local function gather()
	local out = {}
	for _, p in next, Players:GetPlayers() do
		if p ~= LP and (not Aim.team or p.Team ~= LP.Team) then
			local c = char(p)
			if c then
				local pt = aimPart(c)
				if pt then out[#out + 1] = { part = pt, char = c, root = c:FindFirstChild("HumanoidRootPart") } end
			end
		end
	end
	for _, d in next, workspace:GetDescendants() do
		if d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(d) then
			local pt = aimPart(d)
			if pt then out[#out + 1] = { part = pt, char = d, root = d:FindFirstChild("HumanoidRootPart") } end
		end
	end
	return out
end

local function pick()
	local best, dist = nil, Aim.fov
	local center = Cam.ViewportSize / 2
	for _, t in next, gather() do
		local _, onScreen = Cam:WorldToViewportPoint(t.part.Position)
		if onScreen then
			local sp, vis = Cam:WorldToViewportPoint(t.part.Position)
			local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
			if vis and d < dist and visible(t.char) then best, dist = t, d end
		end
	end
	return best
end

local function paintFov()
	if not Drawing then return end
	if not Aim.drawFov then
		Aim.drawFov = Drawing.new("Circle")
		Aim.drawFov.Thickness = 1.4
		Aim.drawFov.Color = COL.accent
		Aim.drawFov.NumSides = 60
		Aim.drawFov.Filled = false
	end
	Aim.drawFov.Visible = Aim.circle
	Aim.drawFov.Radius = Aim.fov
	Aim.drawFov.Position = Cam.ViewportSize / 2
end

local function paintDot()
	if not Drawing then return end
	if not Aim.drawDot then
		Aim.drawDot = Drawing.new("Circle")
		Aim.drawDot.Thickness = 1.6
		Aim.drawDot.Color = COL.bad
		Aim.drawDot.Radius = 5
		Aim.drawDot.Filled = true
	end
	Aim.drawDot.Visible = false
end

local function hbClear()
	for _, v in next, Aim.hbParts do pcall(function() v:Destroy() end) end
	Aim.hbParts = {}
end

local function hbApply()
	hbClear()
	if not Aim.hb then return end
	for _, p in next, Players:GetPlayers() do
		local c = char(p)
		if c then
			local root = c:FindFirstChild("HumanoidRootPart")
			if root then
				local b = Instance.new("Part")
				b.Name = "SanHubHB"
				b.Shape = Enum.PartType.Ball
				b.Size = Vector3.new(Aim.hbSize, Aim.hbSize, Aim.hbSize)
				b.Transparency = 1
				b.CanCollide = false
				b.CanQuery = false
				b.Massless = true
				b.CFrame = root.CFrame
				b.Parent = c
				local w = Instance.new("WeldConstraint")
				w.Part0 = root; w.Part1 = b; w.Parent = b
				Aim.hbParts[#Aim.hbParts + 1] = b
			end
		end
	end
end

local function step()
	local t = pick()
	Aim.target = t
	if Aim.drawDot then
		Aim.drawDot.Visible = Aim.dot and t ~= nil
		if t then Aim.drawDot.Position = (Cam:WorldToViewportPoint(t.part.Position)) end
	end
	if Aim.drawFov and Aim.drawFov.Visible then Aim.drawFov.Position = Cam.ViewportSize / 2; Aim.drawFov.Radius = Aim.fov end
	if not t then return end

	local goal = t.part.Position
	if Aim.predict > 0 and t.root then
		goal = goal + t.root.AssemblyLinearVelocity * Aim.predict
	end
	if Aim.jitter > 0 then
		goal = goal + Vector3.new(
			(math.random() - 0.5) * Aim.jitter,
			(math.random() - 0.5) * Aim.jitter,
			0
		)
	end

	local cf = CFrame.new(Cam.CFrame.Position, goal)
	if Aim.mode == "Mouse" then
		local sp, on = Cam:WorldToViewportPoint(goal)
		if on then
			local center = Cam.ViewportSize / 2
			local dx = (sp.X - center.X) * (1 - Aim.smooth)
			local dy = (sp.Y - center.Y) * (1 - Aim.smooth)
			pcall(function() mousemoverel(dx, dy) end)
		end
	else
		local alpha = Aim.mode == "Silent" and 1 or math.clamp(1 - Aim.smooth, 0.02, 1)
		Cam.CFrame = Cam.CFrame:Lerp(cf, alpha)
	end

	if Aim.trig and Aim.target then
		local sp, on = Cam:WorldToViewportPoint(Aim.target.part.Position)
		if on and (Vector2.new(sp.X, sp.Y) - Cam.ViewportSize / 2).Magnitude <= Aim.fov * 0.5 then
			task.spawn(function()
				task.wait(Aim.trigDelay)
				pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0) end)
				task.wait(0.03)
				pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0) end)
			end)
		end
	end
end

function Aim.set(v)
	if Aim.on == v then return end
	Aim.on = v
	if v then
		Aim.conn = RunService.RenderStepped:Connect(step)
		paintFov(); paintDot(); hbApply()
	else
		if Aim.conn then Aim.conn:Disconnect(); Aim.conn = nil end
		Aim.target = nil
		if Aim.drawFov then Aim.drawFov.Visible = false end
		if Aim.drawDot then Aim.drawDot.Visible = false end
		hbClear()
	end
end

-- ============================================================ ESP
local Esp = { on = false, box = true, name = true, dist = true, maxd = 900, objs = {}, conn = nil }

local function espClear()
	for _, v in next, Esp.objs do pcall(function() v:Remove() end) end
	Esp.objs = {}
end

local function espStep()
	espClear()
	if not Drawing then return end
	for _, p in next, Players:GetPlayers() do
		if p ~= LP then
			local c = char(p)
			local root = c and c:FindFirstChild("HumanoidRootPart")
			if root then
				local sp, on = Cam:WorldToViewportPoint(root.Position)
				local d = (Cam.CFrame.Position - root.Position).Magnitude
				if on and d <= Esp.maxd then
					local tl = Drawing.new("Text")
					tl.Size = 13; tl.Center = true; tl.Outline = true; tl.Color = COL.text
					tl.Position = Vector2.new(sp.X, sp.Y - 30)
					tl.Text = Esp.name and p.Name or ""
					tl.Visible = Esp.name
					Esp.objs[#Esp.objs + 1] = tl
					local dt = Drawing.new("Text")
					dt.Size = 12; dt.Center = true; dt.Outline = true; dt.Color = COL.accent
					dt.Position = Vector2.new(sp.X, sp.Y + 18)
					dt.Text = math.floor(d) .. "m"
					dt.Visible = Esp.dist
					Esp.objs[#Esp.objs + 1] = dt
					if Esp.box then
						local sq = Drawing.new("Square")
						sq.Thickness = 1; sq.Color = COL.accent; sq.Filled = false
						local hgt = 60 * (60 / math.max(d, 1)) + 20
						sq.Size = Vector2.new(hgt * 0.45, hgt)
						sq.Position = Vector2.new(sp.X - hgt * 0.225, sp.Y - hgt * 0.6)
						Esp.objs[#Esp.objs + 1] = sq
					end
				end
			end
		end
	end
end

function Esp.set(v)
	if Esp.on == v then return end
	Esp.on = v
	if v then
		Esp.conn = RunService.RenderStepped:Connect(espStep)
	else
		if Esp.conn then Esp.conn:Disconnect(); Esp.conn = nil end
		espClear()
	end
end

-- ============================================================ games
local Games = {
	{ name = "Sniper Arena", id = 122446657157717, preset = { fov = 90, smooth = 0.12, predict = 0.16, hb = true, hbSize = 4 } },
	{ name = "Snipers Arena", id = 116436175721792, preset = { fov = 90, smooth = 0.12, predict = 0.16, hb = true, hbSize = 4 } },
	{ name = "Arsenal", id = 286090429, preset = { fov = 110, smooth = 0.2, predict = 0.1 } },
	{ name = "Phantom Forces", id = 292439477, preset = { fov = 130, smooth = 0.25, predict = 0.2 } },
}

-- ============================================================ build
local build

function build()
	Gui = new("ScreenGui", {
		Name = "SanHub", ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, LP:WaitForChild("PlayerGui"))

	-- backdrop TANPA Active, di bawah window
	local dim = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.55, ZIndex = 1,
	}, Gui)
	dim.Active = false

	local win = new("Frame", {
		Name = "Window",
		Size = UDim2.fromOffset(560, 420),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = COL.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 10,
	}, Gui)
	corner(win, 12); stroke(win, COL.stroke)
	UI.win = win

	-- titlebar (satu-satunya area drag)
	local bar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = COL.panel, ZIndex = 20,
	}, win)
	corner(bar, 12)
	new("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = COL.panel, BorderSizePixel = 0, ZIndex = 20 }, bar)
	new("TextLabel", {
		Size = UDim2.new(1, -80, 1, 0), Position = UDim2.new(0, 12, 0, 0),
		BackgroundTransparency = 1, Font = FONT_BOLD, TextSize = 13,
		TextColor3 = COL.text, Text = "SanHub  ·  v5", TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 21,
	}, bar)

	local dragBtn = new("TextButton", {
		Size = UDim2.new(1, -34, 1, 0), BackgroundTransparency = 1,
		Text = "", AutoButtonColor = false, ZIndex = 22,
	}, bar)
	local dragging, dragStart, winStart = false, nil, nil
	dragBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = i.Position
			winStart = win.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - dragStart
			win.Position = UDim2.new(winStart.X.Scale, winStart.X.Offset + d.X, winStart.Y.Scale, winStart.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
	end)

	local close = new("TextButton", {
		Size = UDim2.fromOffset(20, 20), Position = UDim2.new(1, -26, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = COL.row,
		Text = "×", Font = FONT_BOLD, TextSize = 14, TextColor3 = COL.text,
		AutoButtonColor = true, ZIndex = 23,
	}, bar)
	corner(close, 6)
	close.MouseButton1Click:Connect(function()
		Aim.set(false); Esp.set(false)
		Gui:Destroy(); Gui = nil
	end)

	-- sidebar
	local side = new("Frame", {
		Size = UDim2.new(0, 124, 1, -34), Position = UDim2.new(0, 0, 0, 34),
		BackgroundColor3 = COL.panel, ZIndex = 12,
	}, win)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, side)
	new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, side)

	-- body
	UI.body = new("Frame", {
		Size = UDim2.new(1, -124, 1, -34), Position = UDim2.new(0, 124, 0, 34),
		BackgroundTransparency = 1, ZIndex = 13,
	}, win)

	local pages = {}
	local buttons = {}

	local function addTab(name, order)
		local b = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = COL.row,
			BackgroundTransparency = 0.4, Text = name, Font = FONT, TextSize = 12,
			TextColor3 = COL.dim, TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false, LayoutOrder = order, ZIndex = 15,
		}, side)
		corner(b, 6)
		new("UIPadding", { PaddingLeft = UDim.new(0, 9) }, b)
		local p = page(name)
		p.LayoutOrder = order
		pages[name] = p
		buttons[name] = b
		b.MouseButton1Click:Connect(function()
			for n, pg in next, pages do pg.Visible = (n == name) end
			for n, bb in next, buttons do
				bb.BackgroundColor3 = n == name and COL.accent or COL.row
				bb.BackgroundTransparency = n == name and 0 or 0.4
				bb.TextColor3 = n == name and Color3.fromRGB(24, 16, 30) or COL.dim
			end
		end)
		return p
	end

	-- ---------- AIM
	local aimP = addTab("Aim", 1)
	do
		local s = section(aimP, "Target")
		local tOn = toggle(s, "Aktifkan aim", false, function(v) Aim.set(v) end)
		dropdown(s, "Mode", {
			{ label = "Camera", value = "Camera" },
			{ label = "Silent", value = "Silent" },
			{ label = "Mouse", value = "Mouse" },
		}, "Camera", function(v) Aim.mode = v end)
		slider(s, "FOV", 20, 400, 130, function(v) Aim.fov = v end)
		slider(s, "Smooth", 0, 0.95, 0.22, function(v) Aim.smooth = v end)
		slider(s, "Prediction", 0, 0.4, 0.1, function(v) Aim.predict = v end)
		slider(s, "Jitter", 0, 3, 0, function(v) Aim.jitter = v end)
		keybind(s, "Tombol aim", Enum.KeyCode.Q)

		local s2 = section(aimP, "Filter")
		toggle(s2, "Wall check", true, function(v) Aim.wall = v end)
		toggle(s2, "Team check", true, function(v) Aim.team = v end)
		toggle(s2, "Lingkaran FOV", true, function(v) Aim.circle = v end)
		toggle(s2, "Titik target", true, function(v) Aim.dot = v end)

		local s3 = section(aimP, "Hitbox")
		toggle(s3, "Hitbox expander", false, function(v) Aim.hb = v; hbApply() end)
		slider(s3, "Ukuran hitbox", 1, 12, 3, function(v) Aim.hbSize = v; if Aim.hb then hbApply() end end)

		local s4 = section(aimP, "Triggerbot")
		toggle(s4, "Aktifkan triggerbot", false, function(v) Aim.trig = v end)
		slider(s4, "Delay", 0, 0.4, 0.09, function(v) Aim.trigDelay = v end)
	end

	-- ---------- ESP
	local espP = addTab("ESP", 2)
	do
		local s = section(espP, "Pemain")
		toggle(s, "Aktifkan ESP", false, function(v) Esp.set(v) end)
		toggle(s, "Kotak", true, function(v) Esp.box = v end)
		toggle(s, "Nama", true, function(v) Esp.name = v end)
		toggle(s, "Jarak", true, function(v) Esp.dist = v end)
		slider(s, "Jarak maks", 50, 2000, 900, function(v) Esp.maxd = v end)
	end

	-- ---------- AI
	local aiP = addTab("AI", 3)
	do
		local s = section(aiP, "Key")
		local kIn = textbox(s, "KEY kamu (ESP-XXXX-...)", State.key)
		button(s, "Verifikasi key", function()
			State.key = kIn.Text
			local data, code = req("POST", "/api/verify", { key = State.key })
			if code == 200 and type(data) == "table" and data.ok then
				notify("key valid, sisa " .. tostring(data.uses or "?"), true)
				AI.load()
			else
				notify("key invalid", false)
			end
		end)
		local rIn = textbox(s, "HWID baru (opsional)")
		button(s, "Reset HWID", function()
			local data, code = req("POST", "/api/reset", { key = kIn.Text, hwid = rIn.Text })
			if code == 200 then notify("HWID direset", true) else notify("gagal", false) end
		end)

		local p = section(aiP, "Provider")
		local provList = {}
		for id, info in next, PROVIDERS do provList[#provList + 1] = { label = info.label, value = id } end
		table.sort(provList, function(a, b) return a.label < b.label end)
		dropdown(p, "Provider", provList, State.provider, function(v) State.provider = v end)
		local mIn = textbox(p, "model (kosong = default)", State.model)
		local uIn = textbox(p, "base URL (custom saja)", State.customUrl)
		button(p, "Simpan provider", function()
			State.key = kIn.Text
			State.model = mIn.Text
			State.customUrl = uIn.Text
			AI.save()
		end)
		button(p, "Test koneksi", function()
			State.key = kIn.Text
			AI.test()
		end)
		para(p, "Beli key: " .. table.concat((function()
			local t = {}
			for id, info in next, PROVIDERS do
				if info.signup and info.signup ~= "" then t[#t + 1] = info.label .. " → " .. info.signup end
			end
			return t
		end)(), "\n"))

		local c = section(aiP, "Chat")
		local qIn = textbox(c, "tanya apa aja...")
		local out = para(c, "belum ada output")
		button(c, "Kirim", function()
			State.key = kIn.Text
			AI.ask(qIn.Text, out)
		end)
	end

	-- ---------- GAME
	local gP = addTab("Game", 4)
	do
		local s = section(gP, "Preset")
		for _, g in next, Games do
			local b = button(s, g.name .. "  (" .. g.id .. ")", function()
				if game.PlaceId ~= g.id then
					notify("bukan place ini, preset tetap dipasang", false)
				end
				local pr = g.preset
				if pr.fov then Aim.fov = pr.fov end
				if pr.smooth then Aim.smooth = pr.smooth end
				if pr.predict then Aim.predict = pr.predict end
				if pr.hb then Aim.hb = true; hbApply() end
				notify("preset " .. g.name .. " dipasang", true)
			end)
			b.LayoutOrder = 0
		end
	end

	-- buka tab pertama
	for n, b in next, buttons do
		local p = pages[n]
		p.Visible = (n == "Aim")
		b.BackgroundColor3 = n == "Aim" and COL.accent or COL.row
		b.BackgroundTransparency = n == "Aim" and 0 or 0.4
		b.TextColor3 = n == "Aim" and Color3.fromRGB(24, 16, 30) or COL.dim
	end
end

-- ============================================================ main
local function main()
	local old = LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("SanHub")
	if old then old:Destroy() end

	local ok, err = pcall(build)
	if not ok then
		warn("[SanHub] build gagal: " .. tostring(err))
		notify("UI gagal: " .. tostring(err), false)
		return
	end
	notify("SanHub siap", true)

	task.spawn(function()
		if not State.key or State.key == "" then return end
		AI.load()
	end)
end

main()
