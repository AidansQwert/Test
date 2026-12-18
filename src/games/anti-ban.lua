--[[ Anti-Ban / Safety | auto rejoin, panic hide, humanize, stealth
     Best-effort: nggak ada yang 100% anti-ban, ini cuma nurunin jejak ]]

local U = getgenv().__SANHUB
local util = U.util
local TPS = game:GetService("TeleportService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local state = { rejoin = true, panic = false, stealth = false, jitter = false }

local function rejoin(delay)
    task.delay(delay or 4, function()
        pcall(function()
            if game.JobId ~= "" then
                TPS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
            else
                TPS:Teleport(game.PlaceId, LP)
            end
        end)
    end)
end

-- hook Kick kalau executor support
pcall(function()
    local mt = getrawmetatable(game)
    local old = mt.__index
    setreadonly(mt, false)
    mt.__index = newcclosure(function(self, k)
        if k == "Kick" and self == LP then
            return function(_, msg)
                util.notify("Kicked", tostring(msg))
                if state.rejoin then rejoin(3) end
            end
        end
        return old(self, k)
    end)
    setreadonly(mt, true)
end)

-- watchdog: karakter hilang lama tanpa respawn -> rejoin
task.spawn(function()
    while task.wait(3) do
        if state.rejoin and LP.Parent and not LP.Character then
            task.wait(12)
            if state.rejoin and not LP.Character then rejoin(0) end
        end
    end
end)

local Features = {
    { Type = "Paragraph", Name = "Anti-Ban", Content = "Semua best-effort. Fitur game tetap faktor terbesar risiko ban." },
    { Type = "Toggle", Name = "Auto Rejoin (kick / stuck)", Default = true, Flag = "ab_rejoin", Callback = function(v) state.rejoin = v end },
    { Type = "Toggle", Name = "Panic Hide (F2)", Flag = "ab_panic", Callback = function(v) state.panic = v end },
    { Type = "Toggle", Name = "Stealth Mode", Flag = "ab_stealth", Callback = function(v) state.stealth = v end },
    { Type = "Toggle", Name = "Humanize Aim Jitter", Flag = "ab_jitter", Callback = function(v) state.jitter = v end },
    { Type = "Slider", Name = "Jitter Amount", Range = { 0, 3 }, Inc = 0.1, Default = 0.6, Flag = "ab_jit", Callback = function(v) state.jit = v end },
    { Type = "Button", Name = "Rejoin Sekarang", Callback = function() rejoin(0) end },
    { Type = "Button", Name = "Full Restore (matikan semua)", Callback = function()
        local g = getgenv().__SANHUB
        if g and g.unload then g.unload() end
    end },
}

-- panic hide: F2
game:GetService("UserInputService").InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.F2 and state.panic then
        local cg = game:GetService("CoreGui")
        for _, d in ipairs(cg:GetChildren()) do
            if d.Name:find("Rayfield") or d.Name == "SanHub" then
                d.Enabled = not d.Enabled
            end
        end
    end
end)

return { Name = "Anti-Ban", Features = Features }
