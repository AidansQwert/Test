// src/script.js — hub core. Nama file tetap script.js karena worker.js: import SCRIPT from "./script.js"
const SCRIPT = `--[[ SanHub Universal v1.0.0 | hub core | Delta ]]
-- Loader resmi: /raw?key=...&hwid=... (key udah divalidasi server, hub TIDAK nembak /raw lagi)
-- Semua modul per-game di src/games/*.lua — hub cuma detek & render

if getgenv().__SANHUB_RUNNING and getgenv().__SANHUB and getgenv().__SANHUB.unload then
    pcall(getgenv().__SANHUB.unload)
end
getgenv().__SANHUB_RUNNING = true

local VERSION = "1.0.0"
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TPS = game:GetService("TeleportService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer

local RAW = "https://raw.githubusercontent.com/AidansQwert/Test/main/src/games/"
local MIRROR = "https://cdn.jsdelivr.net/gh/AidansQwert/Test@main/src/games/"
local UI_SRC = {
    "https://raw.githubusercontent.com/shlexware/Rayfield/main/source",
    "https://raw.githubusercontent.com/ro0ti/Roblox-Scripting-UI/main/Rayfield%20Lib/Rayfield%20Lib%20Source.lua",
}

-- registry: PlaceId -> slug modul. tambahin sendiri sesuai game inceran lu
local Games = {
    [2753915549]  = { name = "Blox Fruits",      file = "blox-fruits" },
    [4442272183]  = { name = "Blox Fruits",      file = "blox-fruits" },
    [7449423635]  = { name = "Blox Fruits",      file = "blox-fruits" },
    [8737899170]  = { name = "Pet Simulator 99", file = "pet-sim-99" },
    [126884695634066] = { name = "Grow a Garden", file = "grow-a-garden" },
    [109983668079237] = { name = "Steal a Brainrot", file = "steal-a-brainrot" },
    [15532962292] = { name = "Sol's RNG",      file = "sol-rng" },
    [142823291]   = { name = "Murder Mystery 2", file = "mm2" },
}

-- fallback kalau PlaceId berubah / versi baru (deteksi lewat nama game)
local Hints = {
    ["blox fruits"] = "blox-fruits", ["grow a garden"] = "grow-a-garden",
    ["steal a brainrot"] = "steal-a-brainrot", ["pet simulator"] = "pet-sim-99",
    ["sol's rng"] = "sol-rng", ["sol rng"] = "sol-rng",
    ["murder mystery"] = "mm2", ["mm2"] = "mm2",
}

local Rayfield

--========== util ==========--
local util = {}
function util.http(url)
    local ok, res = pcall(function() return game:HttpGet(url, true) end)
    if ok and type(res) == "string" and #res > 80 then return res end
    return nil
end
function util.notify(title, text)
    if Rayfield then pcall(function() Rayfield:Notify(title, text, 4483362458) end) end
end
function util.findRemote(pattern)
    local p = pattern:lower()
    for _, d in ipairs(RS:GetDescendants()) do
        if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and d.Name:lower():find(p, 1, true) then return d end
    end
end
function util.listRemotes()
    local n = 0
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            n += 1
            if n <= 200 then print("[SanHub] " .. d:GetFullName()) end
        end
    end
    util.notify("Remote", n .. " remote ketemu, cek console")
end
function util.hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end
function util.tp(pos)
    local h = util.hrp()
    if h then h.CFrame = CFrame.new(pos) end
end
