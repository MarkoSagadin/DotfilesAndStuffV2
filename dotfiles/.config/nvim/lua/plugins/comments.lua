return {
	{
		"folke/todo-comments.nvim",
		event = "VeryLazy",
        opts = {},
	},
	{
		"danymat/neogen",
		dependencies = "nvim-treesitter/nvim-treesitter",
		cmd = "Neogen",
		opts = {
			enabled = true,
			languages = {
				c = {
					template = {
						annotation_convention = "doxygen",
					},
				},
				cpp = {
					template = {
						annotation_convention = "doxygen",
					},
				},
				python = {
					template = {
						annotation_convention = "google_docstrings",
					},
				},
			},
		},
	},
	{
		"mzlogin/vim-markdown-toc",
		ft = "markdown",
	},
}
