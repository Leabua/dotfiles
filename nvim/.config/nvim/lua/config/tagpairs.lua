local M = {}

local filetypes = { html = true, svelte = true, vue = true, astro = true }

function M.cursor_between_tags()
	if not filetypes[vim.bo.filetype] then
		return false
	end
	local line = vim.api.nvim_get_current_line()
	local col = vim.fn.col(".")
	local opening = line:sub(1, col - 1):match("<([%w:_%-]+)[^<>]*>$")
	local closing = line:sub(col):match("^</([%w:_%-]+)%s*>")
	return opening ~= nil and closing ~= nil and opening:lower() == closing:lower()
end

function M.expand()
	vim.schedule(function()
		local cursor = vim.api.nvim_win_get_cursor(0)
		local row, col = cursor[1], cursor[2]
		local line = vim.api.nvim_get_current_line()
		local indent = line:match("^%s*")
		local step = vim.bo.expandtab and string.rep(" ", vim.fn.shiftwidth()) or "\t"
		vim.api.nvim_buf_set_lines(0, row - 1, row, false, {
			line:sub(1, col),
			indent .. step,
			indent .. line:sub(col + 1),
		})
		vim.api.nvim_win_set_cursor(0, { row + 1, #indent + #step })
	end)
end

return M
