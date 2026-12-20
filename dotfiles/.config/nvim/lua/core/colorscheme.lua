local status_ok_tn, tokyonight = pcall(require, "tokyonight")
if not status_ok_tn then
	return
end

local colorscheme = "tokyonight-storm"
-- Needs to run before colorscheme cmd
tokyonight.setup({
	transparent = true, -- Enable this to disable setting the background color
	styles = {
		sidebars = "transparent",
		floats = "transparent",
	},
})

-- Do protected call so nothing fails on the first run
local status_ok, _ = pcall(vim.cmd, "colorscheme " .. colorscheme)
if not status_ok then
	return
end
