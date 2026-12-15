return {
	-- Better a/i text objects
	{
		"echasnovski/mini.ai",
		event = "VeryLazy",
		dependencies = {
			-- Provides the `textobjects.scm` query files (e.g. @function.outer) that mini.ai's treesitter spec reads.
			{ "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
		},
		config = function()
			local ai = require("mini.ai")
			local gen_spec = ai.gen_spec

			ai.setup({
				custom_textobjects = {
					-- Maps 'F' to the entire function definition via Treesitter.
					F = gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
				},
			})
		end,
	},
	{
		"echasnovski/mini.pairs",
		event = "InsertEnter",
		config = function()
			local MiniPairs = require("mini.pairs")
			MiniPairs.setup()

			vim.keymap.set("i", "<CR>", function()
				local tagpair = require("config.tagpair")
				if tagpair.cursor_between_tags() then
					vim.schedule(tagpair.expand)
					return ""
				end
				-- a Lua expr mapping must return the keys themselves, not the "v:lua..." string
				return MiniPairs.cr()
			end, {
				-- makes enter in parenthesis send the closure one line below cursor so you don't end up with closing bracket on same line as cursor
				expr = true,
				replace_keycodes = false, -- MiniPairs.cr() already returns raw keycodes
				desc = "MiniPairs <CR>",
			})
		end,
	},
}
