--[[ Grow a Garden | auto harvest / plant / sell lewat ProximityPrompt + remote ]]

local U = getgenv().__SANHUB
local util = U.util
local state = { harvest = false, plant = false, sell = false }

local Features = {
    { Type = "Toggle", Name = "Auto Harvest", Flag = "gag_h", Callback = function(v)
        state.harvest = v
        if not v then return end
        task.spawn(function()
            while state.harvest do
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        local t = (d.ActionText or ""):lower()
                        if t:find("harvest") or t:find("collect") or t:find("ambil") then
                            pcall(fireproximityprompt, d)
                        end
                    end
                end
                task.wait(0.3)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Plant", Flag = "gag_p", Callback = function(v)
        state.plant = v
        if not v then return end
        task.spawn(function()
            while state.plant do
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        local t = (d.ActionText or ""):lower()
                        if t:find("plant") or t:find("tanam") then pcall(fireproximityprompt, d) end
                    end
                end
                task.wait(0.5)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Sell", Flag = "gag_s", Callback = function(v)
        state.sell = v
        if not v then return end
        task.spawn(function()
            while state.sell do
                local r = util.findRemote("Sell")
                if r then pcall(function() r:FireServer() end) end
                task.wait(1.5)
            end
        end)
    end },
    { Type = "Button", Name = "Dump Remote (console)", Callback = function() util.dumpRemotes() end },
}

return { Name = "Grow a Garden", Features = Features }
