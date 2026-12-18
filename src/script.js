const SCRIPT = `-- // Player ESP + Akiri UI \\ --

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer

local Config = {
	Enabled = true,
	Highlight = true,
	Fill = Color3.fromRGB(255, 60, 60),
	FillTransparency = 0.6,
	Outline = Color3.fromRGB(255, 255, 255),
	Nametag = true,
	Distance = true,
	TextColor = Color3.fromRGB(255, 255, 255),
	LabelSize = 120,
	MaxDistance = 5000,
	TeamCheck = false,
}

local objs = {}

local function clear(player)
	local o = objs[player]
	if not o then return end
	if o.h then o.h:Destroy() end
	if o.bb then o.bb:Destroy() end
	objs[player] = nil
end

local function clearAll()
	for p in pairs(objs) do clear(p) end
end

local function add(player)
	if player == lp then return end
	if Config.TeamCheck and lp.Team and player.Team == lp.Team then return end
	if not Config.Highlight and not Config.Nametag then return end

	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not head or not hrp then return end

	clear(player)
	local rec = {}

	if Config.Highlight then
		local h = Instance.new("Highlight")
		h.FillColor = Config.Fill
		h.FillTransparency = Config.FillTransparency
		h.OutlineColor = Config.Outline
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Adornee = char
		h.Parent = char
		rec.h = h
	end

	if Config.Nametag then
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.new(0, Config.LabelSize, 0, Config.LabelSize * 0.25)
		bb.StudsOffset = Vector3.new(0, 2.5, 0)
		bb.AlwaysOnTop = true
		bb.Adornee = head
		bb.Parent = char

		local label = Instance.new("TextLabel")
		label.Name = "Info"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = Config.TextColor
		label.TextStrokeTransparency = 0
		label.TextScaled = true
		label.Text = player.Name
		label.Parent = bb

		rec.bb = bb
		rec.label = label
	end

	objs[player] = rec
end

local function refresh()
	clearAll()
	if not Config.Enabled then return end
	for _, p in ipairs(Players:GetPlayers()) do
		task.spawn(add, p)
	end
end

local function applyColors()
	for _, o in pairs(objs) do
		if o.h then
			o.h.FillColor = Config.Fill
			o.h.FillTransparency = Config.FillTransparency
			o.h.OutlineColor = Config.Outline
		end
		if o.label then
			o.label.TextColor3 = Config.TextColor
		end
	end
end

local function hook(p)
	p.CharacterAdded:Connect(function()
		clear(p)
		task.wait(0.35)
		if Config.Enabled then add(p) end
	end)
	p.CharacterRemoving:Connect(function()
		clear(p)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do hook(p) end
Players.PlayerAdded:Connect(hook)
Players.PlayerRemoving:Connect(clear)

RunService.RenderStepped:Connect(function()
	if not Config.Enabled then return end
	local myHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not myHrp then return end

	for p, o in pairs(objs) do
		local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			local d = (hrp.Position - myHrp.Position).Magnitude
			local inRange = d <= Config.MaxDistance
			if o.h then o.h.Enabled = inRange end
			if o.bb then
				o.bb.Enabled = inRange
				if o.label and inRange then
					o.label.Text = Config.Distance and ("%s [%d]"):format(p.Name, d) or p.Name
				end
			end
		end
	end
end)

loadstring(game:HttpGet("https://raw.githubusercontent.com/ro0ti/Roblox-Scripting-UI/main/Akiri%20Lib/Akiri%20Lib%20Source.lua"))()
local Library = getgenv().Library
if not Library then return end

Library.CreateLoader("Player ESP", Vector2.new(300, 250))
local Window = Library.Window("Player ESP", Vector2.new(500, 520))

local Tab = Window:Tab("ESP")
local Main = Tab:Section("Main", "Left")
local Visuals = Tab:Section("Visuals", "Right")

Main:Toggle({
	Title = "Enabled",
	Toggled = true,
	Flag = "esp_enabled",
	Callback = function(v)
		Config.Enabled = v
		refresh()
	end
})

Main:Keybind({
	Title = "Toggle Key",
	Flag = "esp_key",
	Key = Enum.KeyCode.F4,
	StateType = "Toggle",
	Callback = function(v)
		local el = Library.Items["esp_enabled"]
		if el then
			if el.Toggled ~= v then el:Set(v) end
		else
			Config.Enabled = v
			refresh()
		end
	end
})

Main:Slider({
	Title = "Max Distance",
	Default = 5000,
	Decimals = 0,
	Min = 100,
	Max = 20000,
	Symbol = " studs",
	Flag = "esp_maxdist",
	Callback = function(v)
		Config.MaxDistance = v
	end
})

Main:Toggle({
	Title = "Team Check",
	Toggled = false,
	Flag = "esp_teamcheck",
	Callback = function(v)
		Config.TeamCheck = v
		refresh()
	end
})

Main:Button({ Title = "Rescan", Callback = refresh })

Main:Button({
	Title = "Unload",
	Callback = function()
		clearAll()
		Library.SelfDestruct()
	end
})

Visuals:Toggle({
	Title = "Highlight",
	Toggled = true,
	Flag = "esp_highlight",
	Callback = function(v)
		Config.Highlight = v
		refresh()
	end
})

Visuals:Colorpicker({
	Title = "Fill Color",
	Color = Config.Fill,
	Flag = "esp_fill",
	Callback = function(c)
		Config.Fill = c
		applyColors()
	end
})

Visuals:Slider({
	Title = "Fill Transparency",
	Default = 0.6,
	Decimals = 2,
	Min = 0,
	Max = 1,
	Flag = "esp_transp",
	Callback = function(v)
		Config.FillTransparency = v
		applyColors()
	end
})

Visuals:Colorpicker({
	Title = "Outline Color",
	Color = Config.Outline,
	Flag = "esp_outline",
	Callback = function(c)
		Config.Outline = c
		applyColors()
	end
})

Visuals:Toggle({
	Title = "Nametag",
	Toggled = true,
	Flag = "esp_nametag",
	Callback = function(v)
		Config.Nametag = v
		refresh()
	end
})

Visuals:Toggle({
	Title = "Show Distance",
	Toggled = true,
	Flag = "esp_distance",
	Callback = function(v)
		Config.Distance = v
	end
})

Visuals:Colorpicker({
	Title = "Text Color",
	Color = Config.TextColor,
	Flag = "esp_text",
	Callback = function(c)
		Config.TextColor = c
		applyColors()
	end
})

Visuals:Slider({
	Title = "Label Size",
	Default = 120,
	Decimals = 0,
	Min = 40,
	Max = 300,
	Flag = "esp_labelsize",
	Callback = function(v)
		Config.LabelSize = v
		for _, o in pairs(objs) do
			if o.bb then
				o.bb.Size = UDim2.new(0, v, 0, v * 0.25)
			end
		end
	end
})

Window:AddSettingsTab()
Window:SwitchTab(Tab)
pcall(function() Window.SendNotification("Warning", "Player ESP loaded", 4) end)

refresh()
`;

export default SCRIPT;
