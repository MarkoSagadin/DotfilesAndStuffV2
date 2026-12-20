local opts = {
    spec = {
        -- From where to import plugins
        { import = "plugins" },
    },

	defaults = { lazy = true },
	ui = {
        border = "rounded",
		icons = {
			ft = "",
			lazy = "󰂠 ",
			loaded = "",
			not_loaded = "",
		},
	},

	performance = {
		rtp = {
			disabled_plugins = {
				"gzip",
				"matchit",
				"tarPlugin",
				"zipPlugin",
				"tutor",
				"rplugin",
			},
		},
	},
}

require("lazy").setup(opts)
