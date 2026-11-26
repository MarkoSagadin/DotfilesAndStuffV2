-- Keybindings, loaded from hyprland.lua via require("keybindings").

local scripts     = os.getenv("HOME") .. "/.config/hypr/scripts"
local terminal    = "/usr/bin/alacritty"
local fileManager = "dolphin"
local menu        = scripts .. "/app_launcher.sh"

local mainMod = "ALT"
local function m(keys) return mainMod .. " + " .. keys end

-- Main binds
hl.bind(m("Return"), hl.dsp.exec_cmd(terminal))
hl.bind(m("Q"),      hl.dsp.window.close())
hl.bind(m("M"),      hl.dsp.exit())
hl.bind(m("E"),      hl.dsp.exec_cmd(fileManager))
hl.bind(m("V"),      hl.dsp.window.float({ action = "toggle" }))
hl.bind(m("D"),      hl.dsp.exec_cmd(menu))
hl.bind(m("P"),      hl.dsp.window.pseudo()) -- dwindle

-- Move focus
hl.bind(m("h"), hl.dsp.focus({ direction = "left" }))
hl.bind(m("l"), hl.dsp.focus({ direction = "right" }))
hl.bind(m("k"), hl.dsp.focus({ direction = "up" }))
hl.bind(m("j"), hl.dsp.focus({ direction = "down" }))

-- Switch workspaces / move active window to workspace with mainMod (+ SHIFT) + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(m(key),              hl.dsp.focus({ workspace = i }))
    hl.bind(m("SHIFT + " .. key), hl.dsp.window.move({ workspace = i }))
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(m("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(m("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(m("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(m("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Resize windows with keys
hl.bind(m("CONTROL + h"), hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
hl.bind(m("CONTROL + l"), hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
hl.bind(m("CONTROL + k"), hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
hl.bind(m("CONTROL + j"), hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })

-- Move windows with keys
hl.bind(m("SHIFT + h"), hl.dsp.window.move({ direction = "left" }))
hl.bind(m("SHIFT + l"), hl.dsp.window.move({ direction = "right" }))
hl.bind(m("SHIFT + k"), hl.dsp.window.move({ direction = "up" }))
hl.bind(m("SHIFT + j"), hl.dsp.window.move({ direction = "down" }))

-- Switch between most recent workspace
hl.bind(m("TAB"), hl.dsp.focus({ workspace = "previous" }))

-- Screenshot
local flameshot = "XDG_CURRENT_DESKTOP=sway flameshot"
hl.bind("Print",                hl.dsp.exec_cmd(flameshot .. " full -p ~/Pictures"))
hl.bind("CTRL + Print",         hl.dsp.exec_cmd(flameshot .. " full -c"))
hl.bind("SHIFT + Print",        hl.dsp.exec_cmd(flameshot .. " gui -p ~/Pictures"))
hl.bind("CTRL + SHIFT + Print", hl.dsp.exec_cmd(flameshot .. " gui --raw | wl-copy"))

-- Audio / brightness (locked + repeating, like the old bindel)
local lr = { locked = true, repeating = true }
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), lr)
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"), lr)
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), lr)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(scripts .. "/brightnesscontrol.sh i"), lr)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(scripts .. "/brightnesscontrol.sh d"), lr)

hl.bind(m("n"), hl.dsp.exec_cmd(scripts .. "/monitor_switch.sh"))

-- Media control
-- hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
-- hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
-- hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
-- hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
