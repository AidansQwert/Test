--[[ Steal a Brainrot | auto steal + auto buy + auto collect ]]

local U = getgenv().__SANHUB
local util = U.util
local state = { steal = false, buy = false, cash = false }

local Features = {
    { Type = "Toggle", Name = "Auto Steal", Flag = "sab_st", Callback = function(v)
        state.steal = v
        if not v then return end
        task.spawn(function()
            while state.steal do
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        local t = (d.ActionText or ""):lower()
                        if t:find("steal") or t:find("ambil") then pcall(fireproximityprompt, d) end
                    end
                end
                task.wait(0.25)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Buy", Flag = "sab_b", Callback = function(v)
        state.buy = v
        if not v then return end
        task.spawn(function()
            while state.buy do
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        local t = (d.ActionText or ""):lower()
                        if t:find("buy") or t:find("beli") then pcall(fireproximityprompt, d) end
                    end
                end
                task.wait(0.6)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Collect Cash", Flag = "sab_c", Callback = function(v)
        state.cash = v
        if not v then return end
        task.spawn(function()
            while state.cash do
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        local t = (d.ActionText or ""):lower()
                        if t:find("collect") or t:find("cash") or t:find("money") then pcall(fireproximityprompt, d) end
                    end
                end
                task.wait(0.4)
            end
        end)
    end },
    { Type = "Button", Name = "Dump Remote (console)", Callback = function() util.dumpRemotes() end },
}

return { Name = "Steal a Brainrot", Features = Features }
