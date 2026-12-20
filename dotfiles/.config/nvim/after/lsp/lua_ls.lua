return {
	-- Formatting is done by conform.nvim instead
	on_init = function(client)
		client.server_capabilities.documentFormattingProvider = false
	end,
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim", "hl" },
			},
			workspace = {
				library = {
					[vim.fn.expand("$VIMRUNTIME/lua")] = true,
					[vim.fn.stdpath("config") .. "/lua"] = true,
				},
			},
		},
	},
}
