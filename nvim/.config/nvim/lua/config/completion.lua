local map = vim.keymap.set

map({ "i", "s" }, "<Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-n>"
	elseif vim.snippet.active({ direction = 1 }) then
		return "<Cmd>lua vim.snippet.jump(1)<CR>"
	end
	return "<Tab>"
end, { expr = true, desc = "Next completion / snippet field" })

map({ "i", "s" }, "<S-Tab>", function()
	if vim.fn.pumvisible() == 1 then
		return "<C-p>"
	elseif vim.snippet.active({ direction = -1 }) then
		return "<Cmd>lua vim.snippet.jump(-1)<CR>"
	end
	return "<S-Tab>"
end, { expr = true, desc = "Previous completion / snippet field" })

map("i", "<C-Space>", function()
	vim.lsp.completion.get()
end, { desc = "Trigger LSP completion" })

map("i", "<CR>", function()
	local tagpairs = require("config.tagpairs")
	if tagpairs.cursor_between_tags() then
		tagpairs.expand()
		return ""
	end
	if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
		return vim.keycode("<C-y>")
	end
	return require("mini.pairs").cr()
end, { expr = true, replace_keycodes = false, desc = "Accept completion / smart newline" })

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "TelescopePrompt", "snacks_picker_input", "harpoon" },
	callback = function(ev)
		vim.bo[ev.buf].autocomplete = false
	end,
})
