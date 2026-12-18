--[[ Template modul SanHub
     Nama file = slug yang dipakai di registry (src/script.js)
     Kontrak: return { Name = "...", Features = { ... } }
     Type: Toggle | Button | Slider | Dropdown | Label | Paragraph
     Handler dipanggil dengan value (boolean / number / string) -- sudah dibungkus pcall oleh hub
]]

local U = getgenv().__SANHUB
local util = U.util
local state = {}

local Features = {
    { Type = "Paragraph", Name = "Catatan", Content = "Isi deskripsi game + status modul" },
    { Type = "Toggle", Name = "Fitur Contoh", Flag = "contoh", Callback = function(v)
        state.on = v
        if not v then return end
        task.spawn(function()
            while state.on do
                -- isi loop di sini
                task.wait(0.5)
            end
        end)
    end },
    { Type = "Button", Name = "Cek Remote", Callback = function()
        util.notify("Debug", "Remote dicek, lihat console")
        util.dumpRemotes()
    end },
}

return { Name = "Nama Game", Features = Features }
