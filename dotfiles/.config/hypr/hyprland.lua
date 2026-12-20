------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "1",
})

---------------------
---- MY PROGRAMS ----
---------------------

local scripts = os.getenv("HOME") .. "/.config/hypr/scripts"

local terminal = "ghostty"
local fileManager = "luciole"
local menu = scripts .. "/app_launcher.sh"

-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- swaync, hypridle, hyprpolkitagent, swayosd and waybar are started as systemd
-- user services (enabled by hyprbuntu.sh / Ubuntu packages), not from here.
-- Check them with: systemctl --user status <name>.service
hl.on("hyprland.start", function()
	hl.exec_cmd("awww-daemon")

	-- GTK apps read the cursor from gsettings, not the environment: copy the
	-- theme and size set in ~/.config/uwsm/env
	hl.exec_cmd(
		'gsettings set org.gnome.desktop.interface cursor-theme "$XCURSOR_THEME";'
			.. ' gsettings set org.gnome.desktop.interface cursor-size "$XCURSOR_SIZE"'
	)

	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- Set in ~/.config/uwsm/env instead, so systemd user services (waybar, swaync,
-- Ghostty, ...) see them too. hl.env would only reach Hyprland's own children.

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 10,

		border_size = 2,

		col = {
			active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
			inactive_border = "rgba(595959aa)",
		},

		-- Set to true to enable resizing windows by clicking and dragging on borders and gaps
		resize_on_border = true,
		extend_border_grab_area = 15, -- px beyond the border that still counts as the border
		hover_icon_on_border = true, -- show resize cursor when hovering the border

		-- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
		allow_tearing = false,

		layout = "dwindle",
	},

	decoration = {
		motion_blur = { enabled = true },
		rounding = 10,
		rounding_power = 2,

		-- Change transparency of focused and unfocused windows
		active_opacity = 1.0,
		inactive_opacity = 1.0,

		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},

		blur = {
			enabled = true,
			size = 1,
			passes = 3,
			vibrancy = 0.1696,
			ignore_opacity = true,
			popups = true,
			new_optimizations = true,
		},
	},

	animations = {
		enabled = true,
	},
})

hl.curve("wind", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("winIn", { type = "bezier", points = { { 0.1, 1.1 }, { 0.1, 1.1 } } })
hl.curve("liner", { type = "bezier", points = { { 1, 1 }, { 1, 1 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("smoothOut", { type = "bezier", points = { { 0.5, 0 }, { 0.99, 0.99 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "wind", style = "slide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "winIn", style = "popin" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "smoothOut", style = "popin" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "wind", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "liner" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "smoothOut" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "overshot", style = "fade" })

hl.curve("overshoot", { type = "bezier", points = { { 0.5, 0.9 }, { 0.1, 1.1 } } })
hl.animation({ leaf = "layers", enabled = true, speed = 5, bezier = "overshoot" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 5, bezier = "overshoot" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 5, bezier = "overshoot" })

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
	dwindle = {
		preserve_split = true, -- You probably want this
		-- always split to the right or bottom
		force_split = 2,
	},
})

----------------
----  MISC  ----
----------------

hl.config({
	misc = {
		force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
		disable_hyprland_logo = true, -- No random Hyprland logo / anime girl on the background
		-- Any key press turns a switched-off screen back on, even if hypridle's
		-- on-resume never fires (hypridle issues #145, #208)
		key_press_enables_dpms = true,
	},
})

----------------
---- LAYERS ----
----------------

hl.config({
	layers = {
		allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
	},
})

---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout = "us,si",
		kb_options = "grp:win_space_toggle",

		follow_mouse = 1,

		sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

		touchpad = {
			natural_scroll = true,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "ALT" -- Main modifier for the binds below

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(
	mainMod .. " + M",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))
-- Display rescue: switch the panel off and on again. Works on the lock screen
-- (locked = true), for when the screen stays dark after resume.
hl.bind(
	mainMod .. " + SHIFT + D",
	hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.dpms(\"off\")'; sleep 1; hyprctl dispatch 'hl.dsp.dpms(\"on\")'"),
	{ locked = true }
)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + O", hl.dsp.layout("togglesplit")) -- dwindle only
-- Clipboard history (filled by the cliphist watchers in autostart)
hl.bind(
	mainMod .. " + C",
	hl.dsp.exec_cmd(scripts .. "/clipboard.sh")
)

-- Move focus with mainMod + H/J/K/L
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Resize windows with keys
hl.bind(mainMod .. " + CONTROL + h", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + l", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + k", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + j", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { repeating = true })

-- Move windows with keys
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ direction = "down" }))

-- Switch between most recent workspace
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move windows with mainMod + LMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume +5 --max-volume 100"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume -5"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),
	{ locked = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),
	{ locked = true }
)

-- Screenshot
local flameshot = "XDG_CURRENT_DESKTOP=sway flameshot"
hl.bind("Print", hl.dsp.exec_cmd(flameshot .. " full -p ~/Pictures"))
hl.bind("CTRL + Print", hl.dsp.exec_cmd(flameshot .. " full -c"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(flameshot .. " gui -p ~/Pictures"))
hl.bind("CTRL + SHIFT + Print", hl.dsp.exec_cmd(flameshot .. " gui --raw | wl-copy"))

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness +5"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness -5 --min-brightness 2"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
	name = "suppress-maximize-events",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

-- Remove extra styling from flameshot
hl.window_rule({
	name = "flameshot",
	match = { class = "^(flameshot)$" },
	no_anim = true,
	float = true,
	move = "0 0",
	pin = true,
	rounding = 0,
	monitor = "1",
})

hl.layer_rule({
	name = "waybar",
	match = { namespace = "waybar" },
	blur = true,
})

-- Needed so that the rofi window is correctly blurred, otherwise the edges are visible.
hl.layer_rule({
	name = "rofi",
	match = { namespace = "rofi" },
	blur = true,
	ignore_alpha = 0,
})

-- The combination of both makes swaync blurred without blurring the whole screen.
hl.layer_rule({
	name = "swaync-notification",
	match = { namespace = "swaync-notification-window" },
	blur = true,
	ignore_alpha = 0.1,
})

hl.layer_rule({
	name = "swaync-control-center",
	match = { namespace = "swaync-control-center" },
	blur = true,
	ignore_alpha = 0.1,
})
