-- Find more schemas here: https://www.schemastore.org/json/
local schemas = {
	{
		description = "LLVM compilation database",
		fileMatch = {
			"compile_commands.json",
		},
		url = "https://json.schemastore.org/compile-commands.json",
	},
}

return {
	settings = {
		json = {
			schemas = schemas,
		},
	},
	-- Formatting is done by conform.nvim instead
	on_init = function(client)
		client.server_capabilities.documentFormattingProvider = false
	end,
}
