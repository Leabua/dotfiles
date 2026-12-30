local M = { loaded = 0 }

local function gh(repo)
	return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if kind == "delete" then
			return
		end
		if name == "telescope-fzf-native.nvim" then
			local out = vim.system({ "make" }, { cwd = ev.data.path }):wait()
			if out.code ~= 0 then
				vim.notify("telescope-fzf-native build failed:\n" .. (out.stderr or ""), vim.log.levels.ERROR)
			end
		elseif name == "nvim-treesitter" and kind == "update" then
			-- parsers must match the plugin version
			vim.cmd.packadd("nvim-treesitter")
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	-- colorschemes
	gh("EdenEast/nightfox.nvim"),
	gh("folke/tokyonight.nvim"),
	{ src = gh("rose-pine/neovim"), name = "rose-pine" },
	{ src = gh("projekt0n/github-nvim-theme"), name = "github-theme" },
	gh("nyoom-engineering/oxocarbon.nvim"),
	gh("olivercederborg/poimandres.nvim"),
	gh("sainnhe/everforest"),
	gh("vimcolorschemes/olive-crt.nvim"),
	gh("vague-theme/vague.nvim"),

	-- ui
	gh("nvim-mini/mini.icons"),
	gh("folke/snacks.nvim"),
	gh("folke/todo-comments.nvim"),

	-- finding files
	gh("nvim-lua/plenary.nvim"),
	{ src = gh("nvim-telescope/telescope.nvim"), version = vim.version.range("*") },
	gh("nvim-telescope/telescope-fzf-native.nvim"),
	{ src = gh("ThePrimeagen/harpoon"), version = "harpoon2" },

	-- git
	gh("lewis6991/gitsigns.nvim"),
	gh("tpope/vim-fugitive"),
	gh("tpope/vim-rhubarb"),

	-- editing
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	{ src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
	gh("nvim-mini/mini.ai"),
	gh("nvim-mini/mini.pairs"),
	gh("windwp/nvim-ts-autotag"),

	-- lsp servers + formatters
	gh("neovim/nvim-lspconfig"),
	gh("mason-org/mason.nvim"),
	gh("stevearc/conform.nvim"),

	-- tests
	gh("nvim-neotest/nvim-nio"),
	gh("nvim-neotest/neotest"),
	{ src = gh("fredrikaverpil/neotest-golang"), version = vim.version.range("*") },
	gh("nvim-neotest/neotest-jest"),
	gh("marilari88/neotest-vitest"),
	gh("nvim-neotest/neotest-python"),
}, { load = function() end }) -- only registered here, loaded below

local seen = {}
function M.load(...)
	for _, name in ipairs({ ... }) do
		if not seen[name] then
			seen[name] = true
			M.loaded = M.loaded + 1
			vim.cmd.packadd(name)
		end
	end
end

package.loaded["config.pack"] = M

require("plugins.colors")
M.load("snacks.nvim", "nvim-treesitter")
require("plugins.snacks")
require("plugins.treesitter")

local function load_rest()
	M.load("mini.icons", "plenary.nvim", "telescope.nvim", "telescope-fzf-native.nvim", "todo-comments.nvim")
	M.load("harpoon", "gitsigns.nvim", "vim-fugitive", "vim-rhubarb", "conform.nvim")
	M.load("nvim-treesitter-textobjects", "mini.ai", "mini.pairs", "nvim-ts-autotag")
	M.load("nvim-lspconfig", "mason.nvim")
	require("plugins.mini")
	require("plugins.telescope")
	require("plugins.harpoon")
	require("plugins.git")
	require("plugins.conform")
	require("plugins.neotest")
	require("config.completion")
	require("config.lsp")
	require("nvim-treesitter").install(require("plugins.treesitter"))
end

if #vim.api.nvim_list_uis() == 0 then
	load_rest()
else
	-- after the first frame is on screen
	vim.api.nvim_create_autocmd("UIEnter", {
		once = true,
		callback = vim.schedule_wrap(function()
			vim.cmd.redraw()
			vim.schedule(load_rest)
		end),
	})
end

return M
