return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	opts = {
		-- Anything not listed falls back to the LSP. Svelte goes that way on purpose:
		-- the svelte server runs the project's own prettier + plugins (svelte,
		-- tailwind class sorting) and its prettier config.
		formatters_by_ft = {
			javascript = { "prettier" },
			typescript = { "prettier" },
			javascriptreact = { "prettier" },
			typescriptreact = { "prettier" },
			json = { "prettier" },
			html = { "prettier" },
			css = { "prettier" },
			go = { "gofmt" },
			lua = { "stylua" },
			python = { "black" },
			rust = { "rustfmt" },
			sh = { "shfmt" },
			nix = { "nixfmt" },
		},
		format_on_save = {
			timeout_ms = 1500,
			lsp_format = "fallback",
		},
	},
}
