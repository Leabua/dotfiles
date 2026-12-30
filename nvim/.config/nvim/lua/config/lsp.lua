require("mason").setup()

local ensure_installed = {
	"basedpyright",
	"clangd",
	"css-lsp",
	"gopls",
	"html-lsp",
	"lua-language-server",
	"rust-analyzer",
	"svelte-language-server",
	"tailwindcss-language-server",
	"typescript-language-server",
	"black",
	"prettier",
	"shfmt",
	"stylua",
}

vim.schedule(function()
	local registry = require("mason-registry")
	local missing = vim.tbl_filter(function(name)
		return not registry.is_installed(name)
	end, ensure_installed)
	if #missing == 0 then
		return
	end
	registry.refresh(function()
		for _, name in ipairs(missing) do
			local ok, pkg = pcall(registry.get_package, name)
			if ok and not pkg:is_installing() then
				pkg:install()
			end
		end
	end)
end)

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			workspace = { checkThirdParty = false },
			telemetry = { enable = false },
		},
	},
	on_init = function(client)
		local root = client.workspace_folders and client.workspace_folders[1].name
		if
			root
			and root ~= vim.fn.stdpath("config")
			and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc"))
		then
			return
		end
		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
			runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
			workspace = { library = { vim.env.VIMRUNTIME } },
		})
	end,
})

vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				typeCheckingMode = "basic",
				diagnosticMode = "openFilesOnly",
				autoSearchPaths = true,
				useLibraryCodeForTypes = true,
				autoImportCompletions = true,
			},
		},
	},
})

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			check = { command = "clippy" },
		},
	},
})

local publish_diagnostics = vim.lsp.handlers["textDocument/publishDiagnostics"]
vim.lsp.handlers["textDocument/publishDiagnostics"] = function(err, result, ctx)
	local tags = vim.lsp.protocol.DiagnosticTag
	local severity = vim.lsp.protocol.DiagnosticSeverity
	for _, diagnostic in ipairs((result and result.diagnostics) or {}) do
		-- LSP omits severity to mean ERROR, so treat nil as Error too.
		if diagnostic.severity == nil or diagnostic.severity == severity.Error then
			if vim.list_contains(diagnostic.tags or {}, tags.Unnecessary) then
				diagnostic.severity = severity.Warning
			end
		end
	end
	return publish_diagnostics(err, result, ctx)
end

vim.lsp.enable({
	"basedpyright",
	"clangd",
	"cssls",
	"gopls",
	"html",
	"lua_ls",
	"rust_analyzer",
	"svelte",
	"tailwindcss",
	"ts_ls",
})

local k_float_win = nil
local k_float_buf = nil

local function hover_with_diagnostics(bufnr)
	if k_float_win and vim.api.nvim_win_is_valid(k_float_win) and vim.api.nvim_get_current_buf() == k_float_buf then
		vim.api.nvim_set_current_win(k_float_win)
		return
	end

	local line = vim.fn.line(".") - 1
	local col = vim.fn.col(".") - 1
	local at_cursor = {}
	for _, d in ipairs(vim.diagnostic.get(bufnr, { lnum = line })) do
		if
			(line ~= d.lnum or col >= d.col)
			and (
				line ~= d.end_lnum
				or col < d.end_col
				or (d.lnum == d.end_lnum and d.col == d.end_col and col == d.col)
			)
		then
			table.insert(at_cursor, d)
		end
	end

	if #at_cursor == 0 then
		vim.lsp.buf.hover()
		return
	end

	local lines = {}
	for _, d in ipairs(at_cursor) do
		local sev = vim.diagnostic.severity[d.severity] or "ERROR"
		sev = sev:sub(1, 1) .. sev:sub(2):lower()
		local src = d.source and (" [" .. d.source .. "]") or ""
		for _, msg_line in ipairs(vim.split(d.message or "", "\n", { plain = true })) do
			table.insert(lines, string.format("- **%s**%s: %s", sev, src, msg_line))
		end
	end

	local params = function(client)
		return vim.lsp.util.make_position_params(0, client.offset_encoding)
	end
	vim.lsp.buf_request_all(bufnr, "textDocument/hover", params, function(results)
		for _, res in pairs(results or {}) do
			if res.result and res.result.contents then
				local hover = vim.lsp.util.convert_input_to_markdown_lines(res.result.contents)
				hover = vim.split(table.concat(hover, "\n"), "\n", { trimempty = true })
				if #hover > 0 then
					vim.list_extend(lines, { "", "---", "" })
					vim.list_extend(lines, hover)
				end
			end
		end

		local _, win = vim.lsp.util.open_floating_preview(lines, "markdown", {
			focus = false,
			focusable = true,
			max_width = 80,
			max_height = 30,
			wrap = true,
		})
		k_float_win = win
		k_float_buf = bufnr
	end)
end

vim.api.nvim_create_autocmd("LspAttach", {
	desc = "LSP keymaps + completion",
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end

		local map = function(keys, fn, desc)
			vim.keymap.set("n", keys, fn, { buf = ev.buf, desc = "LSP: " .. desc })
		end
		map("gd", vim.lsp.buf.definition, "Goto definition")
		map("<leader>rn", vim.lsp.buf.rename, "Rename")
		map("<leader>ca", vim.lsp.buf.code_action, "Code action")
		map("K", function()
			hover_with_diagnostics(ev.buf)
		end, "Hover docs + diagnostic (K again to enter, q to close)")
	end,
})
