--[[ Pet Simulator 99 | auto breakable + auto hatch
     Nama remote bisa berubah tiap update -- pakai Dump Remote kalau nggak ngefek ]]

local U = getgenv().__SANHUB
local util = U.util
local WS = workspace
local state = { coins = false, hatch = false, pick = false }

local function breakables()
    for _, d in ipairs(WS:GetDescendants()) do
        if d.Name == "Breakables" then return d end
    end
end

local Features = {
    { Type = "Toggle", Name = "Auto Breakable (coins)", Flag = "ps_coin", Callback = function(v)
        state.coins = v
        if not v then return end
        task.spawn(function()
            while state.coins do
                local r = util.findRemote("Breakables_use")
                local folder = breakables()
                if r and folder then
                    for _, b in ipairs(folder:GetChildren()) do
                        if b:IsA("Model") or b:IsA("BasePart") then
                            pcall(function() r:FireServer({ breakable = b }) end)
                        end
                    end
                else
                    util.notify("PS99", "Remote Breakables_use nggak ketemu")
                    state.coins = false
                    break
                end
                task.wait(0.35)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Hatch", Flag = "ps_hatch", Callback = function(v)
        state.hatch = v
        if not v then return end
        task.spawn(function()
            while state.hatch do
                local r = util.findRemote("Hatch")
                if r then pcall(function() r:FireServer() end) end
                task.wait(1)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Pickup Coin Drop", Flag = "ps_pick", Callback = function(v)
        state.pick = v
        if not v then return end
        task.spawn(function()
            while state.pick do
                for _, d in ipairs(WS:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then pcall(fireproximityprompt, d) end
                end
                task.wait(0.5)
            end
        end)
    end },
    { Type = "Button", Name = "Dump Remote (console)", Callback = function() util.dumpRemotes() end },
}

return { Name = "Pet Simulator 99", Features = Features }
