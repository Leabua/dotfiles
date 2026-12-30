require("telescope").setup({
	defaults = {
		initial_mode = "insert",
		layout_config = {
			prompt_position = "top",
			width = 0.85,
			horizontal = { preview_width = 0.6 },
		},
		sorting_strategy = "ascending",
	},
	pickers = {
		find_files = {
			hidden = true,
			file_ignore_patterns = { "%.git/" },
		},
		live_grep = {
			additional_args = function()
				return { "--hidden", "--glob", "!**/.git/*" }
			end,
		},
	},
})
pcall(require("telescope").load_extension, "fzf")

require("todo-comments").setup()

local map = vim.keymap.set
map("n", "<leader><leader>", "<cmd>Telescope find_files<cr>", { desc = "Telescope find files" })
map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Telescope find files" })
map("n", "<leader>sg", "<cmd>Telescope live_grep<cr>", { desc = "Telescope live grep" })
map("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Telescope buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", { desc = "Telescope help tags" })
map("n", "<leader>st", "<cmd>TodoTelescope<cr>", { desc = "Search todos" })
map("n", "<leader>uc", "<cmd>Telescope colorscheme enable_preview=true<cr>", { desc = "Colorschemes (preview)" })

map("n", "]t", function()
	require("todo-comments").jump_next()
end, { desc = "Next todo comment" })
map("n", "[t", function()
	require("todo-comments").jump_prev()
end, { desc = "Previous todo comment" })
