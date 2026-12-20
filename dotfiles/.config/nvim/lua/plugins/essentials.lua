return {
	"nvim-lua/plenary.nvim",
	{
		"gbprod/substitute.nvim",
		keys = { "<s>", "<ss>" },
		opts = {
			highlight_substituted_text = {
				enabled = false,
			},
		},
	},
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		opts = {},
	},

	{
		"karb94/neoscroll.nvim",
		keys = { "<C-a>", "<C-d>" },

		config = function(_, opts)
			neoscroll = require("neoscroll")
			neoscroll.setup({
				-- Disable all mappings, we will set them below manually
				mappings = {},
				easing = "quadratic",
			})
			local keymap = {
				-- Use the "sine" easing function
				["<C-a>"] = function()
					neoscroll.ctrl_u({ duration = 300 })
				end,
				["<C-d>"] = function()
					neoscroll.ctrl_d({ duration = 300 })
				end,
			}
			local modes = { "n", "v", "x" }
			for key, func in pairs(keymap) do
				vim.keymap.set(modes, key, func)
			end
		end,
	},
	{
		-- Ctrl+h/j/k/l across Neovim splits and tmux/herdr panes, as in the
		-- vim-herdr-navigation README. The plugin is cloned by
		-- installation_scripts/1_terminal_setup.sh.
		"christoomey/vim-tmux-navigator",
		lazy = false,
		init = function()
			vim.g.tmux_navigator_no_mappings = 1
		end,
		config = function()
			dofile(vim.fn.expand("~/.local/share/vim-herdr-navigation/editor/nvim.lua"))
		end,
	},
	{
		"iamcco/markdown-preview.nvim",
		ft = "markdown",
		build = function()
			require("lazy").load({ plugins = { "markdown-preview.nvim" } })
			vim.fn["mkdp#util#install"]()
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		event = "VimEnter",
		config = function(_, _)
			require("ui")
		end,
	},
	{
		"folke/which-key.nvim",
		keys = { "<leader>", "<c-r>", "<c-w>", "\"", "'", "`", "c", "v", "g" },
		cmd = "WhichKey",
		opts = {},
	},
	{
		"catgoose/nvim-colorizer.lua",
		event = "BufReadPre",
		opts = {},
	},
}
