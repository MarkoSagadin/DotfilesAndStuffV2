return {
	-- Disable hover in favor of Pyright
	on_init = function(client)
		client.server_capabilities.hoverProvider = false
	end,
}
