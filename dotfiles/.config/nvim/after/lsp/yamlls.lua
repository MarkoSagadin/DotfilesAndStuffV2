-- Find more schemas here: https://www.schemastore.org/json/
local schemas = {
	["https://json.schemastore.org/github-workflow.json"] = "/.github/workflows/*",
}

return {
	settings = {
		yaml = {
			schemas = schemas,
		},
	},
}
