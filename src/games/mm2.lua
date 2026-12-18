--[[ Murder Mystery 2 | auto coin + auto pickup + info role ]]

local U = getgenv().__SANHUB
local util = U.util
local state = { coin = false }

local Features = {
    { Type = "Toggle", Name = "Auto Collect Coin", Flag = "mm2_c", Callback = function(v)
        state.coin = v
        if not v then return end
        task.spawn(function()
            while state.coin do
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") or d.Name == "Coin" then
                        if d:IsA("ProximityPrompt") then pcall(fireproximityprompt, d) end
                        if d.Name == "Coin" and d:IsA("BasePart") and util.hrp() then
                            util.tp(d.Position + Vector3.new(0, 3, 0))
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end },
    { Type = "Button", Name = "Teleport ke Coin Terdekat", Callback = function()
        local me = util.hrp()
        if not me then return end
        local best, bd = nil, 1e9
        for _, d in ipairs(workspace:GetDescendants()) do
            if d.Name == "Coin" and d:IsA("BasePart") then
                local dist = (d.Position - me.Position).Magnitude
                if dist &lt; bd then bd, best = dist, d end
            end
        end
        if best then util.tp(best.Position + Vector3.new(0, 3, 0)) else util.notify("MM2", "Coin nggak ada") end
    end },
}

return { Name = "Murder Mystery 2", Features = Features }
