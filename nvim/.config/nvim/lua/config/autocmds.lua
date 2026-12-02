-- autoread on buffer change
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
	desc = "Reload file if changed on disk",
	command = "checktime",
})

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	callback = function()
		vim.hl.on_yank()
	end,
})
