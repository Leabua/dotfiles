return {
	-- Not a blink dependency on purpose: lspconfig requires blink at the first
	-- buffer read just for its capabilities, and a dependency would drag LuaSnip +
	-- friendly-snippets in with it (~50ms before the server can start). As a
	-- standalone lazy spec lazy.nvim loads it when blink first requires "luasnip".
	{
		"L3MON4D3/LuaSnip",
		lazy = true,
		dependencies = { "rafamadriz/friendly-snippets" },
		config = function()
			require("luasnip.loaders.from_vscode").lazy_load()
		end,
	},
	{
		"saghen/blink.cmp",
		version = "1.*",
		event = "InsertEnter",
		opts = {
			snippets = { preset = "luasnip" },
			keymap = {
				preset = "none",
				["<CR>"] = {
					-- <script>|</script>: expand the tag pair even if the menu is open
					-- (it often is, offering the word you just typed)
					function(cmp)
						local tagpair = require("config.tagpair")
						if tagpair.cursor_between_tags() then
							cmp.hide()
							tagpair.expand()
							return true
						end
					end,
					"accept",
					"fallback",
				},
				["<C-Space>"] = { "show", "show_documentation", "hide_documentation", "fallback" },

				["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
				["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
			},
			sources = {
				default = { "lsp", "snippets", "buffer", "path" },
				per_filetype = {
					-- friendly-snippets' svelte set is Svelte 3/4 era (s-reactive-statement = `$:`,
					-- legacy in Svelte 5) and its fuzzy matches outrank the svelte LSP's real
					-- suggestions like $state/$derived/$props. Let the LSP drive in svelte.
					svelte = { "lsp", "path", "buffer" },
				},
			},
			completion = {
				trigger = {
					-- The svelte server lists `$` as a trigger character but answers a
					-- `$`-triggered request with nothing (it's for $store in markup). blink
					-- caches that empty list while you type `$de`, so $derived/$state never
					-- show. Don't treat `$` as a trigger in svelte: the `d` after it then
					-- asks normally and the runes come back.
					show_on_blocked_trigger_characters = function()
						local blocked = { " ", "\n", "\t" }
						if vim.bo.filetype == "svelte" then
							table.insert(blocked, "$")
						end
						return blocked
					end,
				},
				list = {
					selection = { preselect = true, auto_insert = false },
				},
				menu = {
					border = "rounded",
					winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:Visual,Search:None",
				},
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 200,
					window = {
						border = "rounded",
						winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,Search:None",
					},
				},
			},
		},
	},
}
