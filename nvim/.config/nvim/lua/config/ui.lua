vim.o.winborder = "rounded"

vim.o.autocomplete = true
vim.o.complete = "o,.^5,w^5,b^5"
vim.o.completeopt = "menuone,noselect,popup,fuzzy"
vim.o.pumborder = "rounded"
vim.o.pumheight = 12

vim.o.messagesopt = "hit-enter,history:500,progress:"
vim.api.nvim_create_autocmd("LspProgress", {
	desc = "Emit LSP progress as progress messages",
	callback = function(ev)
		local value = ev.data.params.value
		if type(value) ~= "table" then
			return
		end
		vim.api.nvim_echo({ { value.message or "done" } }, false, {
			id = ("lsp.%s.%s"):format(ev.data.client_id, ev.data.params.token),
			kind = "progress",
			source = "vim.lsp",
			title = value.title,
			status = value.kind ~= "end" and "running" or "success",
			percent = value.percentage,
		})
	end,
})

vim.keymap.set("n", "-", "<Plug>(nvim-dir-up)", { desc = "Open parent directory" })
