require("gitsigns").setup({
	signcolumn = false,
	numhl = true,
})

local map = vim.keymap.set
map("n", "<leader>gs", "<cmd>Git status<cr>", { desc = "Git status" })
map({ "n", "v" }, "<leader>gb", ":topleft vertical Git blame<CR>", { desc = "Git blame (left sidebar)" })
map("n", "<leader>gd", ":topleft vertical Gdiffsplit<CR>", { desc = "Git diff (left sidebar)" })
map("n", "<leader>gl", "<cmd>Gclog<cr>", { desc = "Git log (quickfix)" })
map("n", "<leader>gL", ":.Gclog<CR><cmd>copen<CR>", { desc = "History of current line (one commit per change)" })
map("v", "<leader>gL", ":Gclog<CR><cmd>copen<CR>", { desc = "History of selected lines (one commit per change)" })
map("n", "<leader>gw", "<cmd>Gwrite<cr>", { desc = "Stage current file" })
map("n", "<leader>gc", "<cmd>Git commit<cr>", { desc = "Git commit" })
map("n", "<leader>gp", "<cmd>Git push<cr>", { desc = "Git push" })
map("n", "<leader>gu", "<cmd>Git pull<cr>", { desc = "Git pull" })
map("n", "<leader>go", "<cmd>GBrowse<cr>", { desc = "Open in GitHub (:GBrowse)" })
