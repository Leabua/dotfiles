vim.api.nvim_create_autocmd("FileType", {
	desc = "Enable treesitter highlighting + indentation",
	callback = function(args)
		if pcall(vim.treesitter.start, args.buf) then
			vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

return {
	"lua",
	"luadoc",
	"vim",
	"vimdoc",
	"query",
	"javascript",
	"typescript",
	"tsx",
	"svelte",
	"python",
	"go",
	"rust",
	"c",
	"cpp",
	"bash",
	"css",
	"html",
	"markdown",
	"markdown_inline",
}
