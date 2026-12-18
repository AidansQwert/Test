--[[ Blox Fruits | fast attack + auto chest + auto farm basic ]]

local U = getgenv().__SANHUB
local util = U.util
local state = { atk = false, chest = false, farm = false }

local Features = {
    { Type = "Toggle", Name = "Fast Attack", Flag = "bf_a", Callback = function(v)
        state.atk = v
        if not v then return end
        task.spawn(function()
            while state.atk do
                local r = util.findRemote("CommF_")
                if r then pcall(function() r:InvokeServer("") end) end
                task.wait(0.12)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Chest", Flag = "bf_c", Callback = function(v)
        state.chest = v
        if not v then return end
        task.spawn(function()
            while state.chest do
                local me = util.hrp()
                if me then
                    for _, d in ipairs(workspace:GetDescendants()) do
                        if d.Name:lower():find("chest") and d:IsA("BasePart") then
                            local dist = (d.Position - me.Position).Magnitude
                            if dist &lt; 400 then
                                util.tp(d.Position + Vector3.new(0, 3, 0))
                                local r = util.findRemote("CommE_")
                                if r then pcall(function() r:InvokeServer() end) end
                                task.wait(0.25)
                            end
                        end
                    end
                end
                task.wait(0.6)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Farm Musuh Terdekat", Flag = "bf_f", Callback = function(v)
        state.farm = v
        if not v then return end
        task.spawn(function()
            while state.farm do
                local me = util.hrp()
                local best, bd = nil, 400
                if me then
                    for _, m in ipairs(workspace:GetDescendants()) do
                        if m:IsA("Humanoid") and m.Parent ~= game.Players.LocalPlayer.Character then
                            local root = m.Parent:FindFirstChild("HumanoidRootPart")
                            if root and m.Health &gt; 0 then
                                local dist = (root.Position - me.Position).Magnitude
                                if dist &lt; bd then bd, best = dist, root end
                            end
                        end
                    end
                    if best then
                        util.tp(best.Position + Vector3.new(0, 4, 0))
                        local r = util.findRemote("CommF_")
                        if r then pcall(function() r:InvokeServer("") end) end
                    end
                end
                task.wait(0.4)
            end
        end)
    end },
}

return { Name = "Blox Fruits", Features = Features }
