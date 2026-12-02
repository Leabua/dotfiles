-- Not lazy-loaded: oil has to own directory buffers (`nvim .`, `:e dir`) from
-- the start, and it replaces netrw itself (default_file_explorer = true).
return {
	"stevearc/oil.nvim",
	lazy = false,
	dependencies = { { "echasnovski/mini.icons", opts = {} } },
	---@module 'oil'
	---@type oil.SetupOpts
	opts = {
		view_options = { show_hidden = true },
	},
	keys = {
		{ "-", "<cmd>Oil<cr>", desc = "Open parent directory (oil)" },
	},
}
