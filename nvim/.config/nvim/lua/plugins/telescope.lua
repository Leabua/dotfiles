return {
	"nvim-telescope/telescope.nvim",
	version = "*",
	cmd = "Telescope",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	keys = {
		{
			"<leader><leader>",
			function()
				require("telescope.builtin").find_files()
			end,
			desc = "Telescope find files",
		},
		{
			"<leader>ff",
			function()
				require("telescope.builtin").find_files()
			end,
			desc = "Telescope find files",
		},
		{
			"<leader>sg",
			function()
				require("telescope.builtin").live_grep()
			end,
			desc = "Telescope live grep",
		},
		{
			"<leader>fb",
			function()
				require("telescope.builtin").buffers()
			end,
			desc = "Telescope buffers",
		},
		{
			"<leader>fh",
			function()
				require("telescope.builtin").help_tags()
			end,
			desc = "Telescope help tags",
		},
		{
			"<leader>uc",
			function()
				-- lists not-yet-loaded lazy colorschemes too; config.theme persists the pick
				require("telescope.builtin").colorscheme({ enable_preview = true })
			end,
			desc = "Colorschemes (preview)",
		},
	},

	config = function()
		require("telescope").setup({
			defaults = {
				initial_mode = "insert",
				layout_config = {
					prompt_position = "top",
					width = 0.85,
					horizontal = {
						preview_width = 0.6,
					},
				},
				sorting_strategy = "ascending",
			},
			pickers = {
				find_files = {
					hidden = true,
					file_ignore_patterns = { "%.git/" },
				},

				-- match find_files: let ripgrep search hidden files too (still skip .git)
				live_grep = {
					additional_args = function()
						return { "--hidden", "--glob", "!**/.git/*" }
					end,
				},
			},
		})
		pcall(require("telescope").load_extension, "fzf")

		-- transparent panes, purple titles, blue borders (nightfox palette)
		local c = require("nightfox.palette").load("nightfox")
		for _, part in ipairs({ "", "Prompt", "Results", "Preview" }) do
			vim.api.nvim_set_hl(0, "Telescope" .. part .. "Normal", { bg = "none" })
			vim.api.nvim_set_hl(0, "Telescope" .. part .. "Border", { bg = "none", fg = c.blue.base })
			if part ~= "" then
				vim.api.nvim_set_hl(0, "Telescope" .. part .. "Title", { bg = "none", fg = c.magenta.base })
			end
		end
	end,
}
