--[[ Sol's RNG | auto roll + auto equip + auto use potion ]]

local U = getgenv().__SANHUB
local util = U.util
local state = { roll = false, equip = false }

local Features = {
    { Type = "Toggle", Name = "Auto Roll", Flag = "sol_r", Callback = function(v)
        state.roll = v
        if not v then return end
        task.spawn(function()
            while state.roll do
                local r = util.findRemote("Roll")
                if r then pcall(function() r:FireServer() end) end
                task.wait(0.35)
            end
        end)
    end },
    { Type = "Toggle", Name = "Auto Equip Terbaik", Flag = "sol_e", Callback = function(v)
        state.equip = v
        if not v then return end
        task.spawn(function()
            while state.equip do
                local r = util.findRemote("Equip")
                if r then pcall(function() r:FireServer() end) end
                task.wait(2)
            end
        end)
    end },
    { Type = "Button", Name = "Dump Remote (console)", Callback = function() util.dumpRemotes() end },
}

return { Name = "Sol's RNG", Features = Features }
