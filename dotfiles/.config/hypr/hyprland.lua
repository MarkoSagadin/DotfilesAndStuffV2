-- Hyprland Lua config (ported from the old hyprland.conf).
-- Wiki: https://wiki.hypr.land/configuring/
-- API stubs (for lua-language-server): /usr/share/hypr/stubs/hl.meta.lua

local home    = os.getenv("HOME")
local scripts = home .. "/.config/hypr/scripts"

------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- WARN: before enabling this make sure that nwg-displays was set to good state
-- hl.monitor({ output = "eDP-1", disabled = true })
-- hl.monitor({ output = "DP-1", mode = "3440x1440@59.97", position = "0x1200", scale = 1 })
-- hl.workspace_rule({ workspace = "1", monitor = "DP-1", default = true })

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd(scripts .. "/resetxdgportal.sh") -- reset XDPH for screenshare
    hl.exec_cmd("awww-daemon")

    hl.exec_cmd("/usr/lib/policykit-1/polkit-agent-helper-1")

    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    hl.exec_cmd(scripts .. "/monitor_switch.sh")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "35")
hl.env("HYPRCURSOR_SIZE", "35")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- GPU order: AMD first (primary, drives the eDP-1 laptop panel),
-- NVIDIA second (drives HDMI-A-1 / DP outputs).
--
-- NOTE: AQ_DRM_DEVICES is a COLON-separated list, and /dev/dri/by-path/ names
-- themselves contain colons (pci-0000:06:00.0-card). Using by-path here makes
-- aquamarine split mid-path, find no GPUs, and abort. Never use by-path here.
-- The stable, colon-free symlinks below come from /etc/udev/rules.d/61-gpu-alias.rules.
hl.env("AQ_DRM_DEVICES", "/dev/dri/amdgpu:/dev/dri/nvidiagpu")

-- VA-API driver must match the primary (AMD) GPU, not NVIDIA.
hl.env("LIBVA_DRIVER_NAME", "radeonsi")

-- Do NOT enable these on this laptop: they force the whole session onto the
-- NVIDIA GPU, which has no connection to the internal panel -> black screen.
-- See nvidia_fix.md in the dotfiles repo.
-- hl.env("GBM_BACKEND", "nvidia-drm")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding         = 20,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        blur = {
            enabled           = true,
            size              = 3,
            passes            = 3,
            vibrancy          = 0.1696,
            ignore_opacity    = true,
            popups            = true,
            new_optimizations = true,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = true,
    },
})

hl.curve("wind",      { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("winIn",     { type = "bezier", points = { { 0.1, 1.1 },  { 0.1, 1.1 } } })
hl.curve("winOut",    { type = "bezier", points = { { 0.3, -0.3 }, { 0, 1 } } })
hl.curve("liner",     { type = "bezier", points = { { 1, 1 },      { 1, 1 } } })
hl.curve("overshot",  { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("smoothOut", { type = "bezier", points = { { 0.5, 0 },    { 0.99, 0.99 } } })
hl.curve("smoothIn",  { type = "bezier", points = { { 0.5, -0.5 }, { 0.68, 1.5 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 6, bezier = "wind",      style = "slide" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 5, bezier = "winIn",     style = "popin" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 3, bezier = "smoothOut", style = "popin" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "wind",      style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 1, bezier = "liner" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3, bezier = "smoothOut" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 5, bezier = "overshot",  style = "fade" })

-- Don't enable below, it will cause constant 10% increase in the CPU usage for
-- Wayland.
-- hl.animation({ leaf = "borderangle", enabled = true, speed = 90, bezier = "liner", style = "loop" })

---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,si",
        kb_options = "grp:win_space_toggle",

        follow_mouse = 1,
        sensitivity  = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

require("keybindings")

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name  = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Remove extra styling from flameshot
hl.window_rule({
    name  = "flameshot",
    match = { class = "^(flameshot)$" },
    no_anim  = true,
    float    = true,
    move     = "0 0",
    pin      = true,
    rounding = 0,
    monitor  = "1",
})

hl.window_rule({
    name  = "rofi",
    match = { class = "rofi" },
    rounding = 100, -- max allowed (was 500)
})

hl.window_rule({
    name  = "vncviewer",
    match = { class = "Vncviewer" },
    rounding = 0,
    float    = true,
    move     = "899 704",
})

hl.window_rule({
    name  = "chessmo",
    match = { class = "^(dev\\.chessmo\\.chessmo)$" },
    float    = true,
    size     = "430 900",
    center   = true,
    rounding = 0,
})

hl.layer_rule({
    name  = "waybar",
    match = { namespace = "waybar" },
    blur  = true,
})

-- Needed so that the rofi window is correctly blurred, otherwise the edges are visible.
hl.layer_rule({
    name  = "rofi",
    match = { namespace = "rofi" },
    blur         = true,
    animation    = "slide",
    ignore_alpha = 0,
})

-- The combination of both makes swaync blurred without blurring the whole screen.
hl.layer_rule({
    name  = "swaync-notification",
    match = { namespace = "swaync-notification-window" },
    blur         = true,
    ignore_alpha = 0.1,
})

hl.layer_rule({
    name  = "swaync-control-center",
    match = { namespace = "swaync-control-center" },
    blur         = true,
    ignore_alpha = 0.1,
})
