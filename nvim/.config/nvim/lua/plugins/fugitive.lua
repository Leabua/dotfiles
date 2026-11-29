return {
	"tpope/vim-fugitive",
	dependencies = { "tpope/vim-rhubarb" }, -- adds :GBrowse for GitHub remotes
	cmd = { "Git", "G", "Gdiffsplit", "Gclog", "Gllog", "Gread", "Gwrite", "GBrowse" },
	-- <leader>g is the git group; <leader>gg is lazygit (see snacks.lua).
	keys = {
		{ "<leader>gs", "<cmd>Git status<cr>", desc = "Git status" },
		{ "<leader>gb", ":topleft vertical Git blame<CR>", desc = "Git blame (left sidebar)" },
		{ "<leader>gb", ":topleft vertical Git blame<CR>", mode = "v", desc = "Git blame selected lines (left sidebar)" },
		{ "<leader>gd", ":topleft vertical Gdiffsplit<CR>", desc = "Git diff (left sidebar)" },
		{ "<leader>gl", "<cmd>Gclog<cr>", desc = "Git log (quickfix)" },
		{ "<leader>gL", ":.Gclog<CR><cmd>copen<CR>", desc = "History of current line (one commit per change)" },
		{ "<leader>gL", ":Gclog<CR><cmd>copen<CR>", mode = "v", desc = "History of selected lines (one commit per change)" },
		{ "<leader>gw", "<cmd>Gwrite<cr>", desc = "Stage current file" },
		{ "<leader>gc", "<cmd>Git commit<cr>", desc = "Git commit" },
		{ "<leader>gp", "<cmd>Git push<cr>", desc = "Git push" },
		{ "<leader>gu", "<cmd>Git pull<cr>", desc = "Git pull" },
		{ "<leader>go", "<cmd>GBrowse<cr>", desc = "Open in GitHub (:GBrowse)" },
	},
}
