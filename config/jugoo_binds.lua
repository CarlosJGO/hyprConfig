-- Managed by Jugoo acomodador.py. Prefer editing the copy under packaging/hyprland/.
-- Only keep non-conflicting custom binds here.

local mainMod = "SUPER"
local youtubeMusic = "BROWSER='" .. BROWSER .. "' jugoo-youtube-music"

-- The launcher / tray / radial bindings live in config/binds/launcher.lua.
-- Music and the manual game override are managed here.
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(youtubeMusic), { locked = true })

-- Whatever sounds on the music workspace counts as music: Jugoo's pet dances to it.
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.window.move({ workspace = "name:Musica", follow = true }))

-- Repair the focused game window without relying on its WM_CLASS.
hl.bind(mainMod .. " + SHIFT + G", require("config.jugoo_gaming").mark_active)

-- Notes board, managed by Jugoo.
hl.bind(mainMod .. " + ALT + A", hl.dsp.exec_cmd("gapplication action com.jugoo.Shell notes"))

-- Immediate quick note, replacing the old editor shortcut.
hl.unbind(mainMod .. " + T")
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("gapplication action com.jugoo.Shell quick-note"))

-- Suspend the computer using the system sleep configuration.
hl.unbind(mainMod .. " + SHIFT + Q")
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("systemctl suspend"))
