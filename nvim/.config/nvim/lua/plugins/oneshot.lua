return {
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {},
	},
	{
		"j-hui/fidget.nvim",
		event = "LspAttach",
		opts = {
			progress = {
				suppress_on_insert = true,
				ignore_done_already = true,
				display = {
					render_limit = 1, -- max number of messages shown at once
					done_ttl = 3, -- how long a finished message lingers in seconds
				},
			},
		},
	},
	{
		"chentoast/marks.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			-- builtin marks shown in the gutter too (last insert, last change, etc.)
			builtin_marks = { ".", "<", ">", "^" },
			refresh_interval = 250,
			sign_priority = { lower = 10, upper = 15, builtin = 8, bookmark = 20 },
		},
	},
}
