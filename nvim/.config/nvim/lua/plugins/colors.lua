return {
	-- Transparency + "no italics except comments" + last-scheme persistence for
	-- every colorscheme below live in lua/config/theme.lua, wired up in init.lua.
	{
		"EdenEast/nightfox.nvim",
		lazy = false,
		priority = 1000,
		config = function()
			-- Diagnostic underline colors live in lua/config/theme.lua so they
			-- stay red/blue on EVERY scheme, not just nightfox.
			require("nightfox").setup({
				options = {
					transparent = true,
				},
			})

			-- Last-picked scheme (persisted by config.theme), else nightfox. lazy.nvim
			-- loads a lazy colorscheme plugin on demand when its scheme is applied.
			local saved = require("config.theme").load()
			if not (saved and pcall(vim.cmd.colorscheme, saved)) then
				vim.cmd.colorscheme("nightfox")
			end

			local palette = require("nightfox.palette").load("nightfox")

			-- Snacks dashboard header + directory follow the colorscheme
			vim.api.nvim_set_hl(0, "SnacksDashboardHeader", { fg = palette.red.base })
			vim.api.nvim_set_hl(0, "Directory", { fg = palette.blue.base, bg = "NONE" })
		end,
	},
	{
		"folke/tokyonight.nvim",
		lazy = true,
		opts = {
			transparent = true,
			styles = {
				sidebars = "transparent",
				floats = "transparent",
			},
		},
	},
	{
		"rose-pine/neovim",
		name = "rose-pine",
		lazy = true,
		config = function()
			require("rose-pine").setup({ styles = { transparency = true } })
		end,
	},
	{
		"projekt0n/github-nvim-theme",
		name = "github-theme",
		lazy = true,
		config = function()
			-- the colorblind variant is `github_dark_colorblind` in the picker
			require("github-theme").setup({ options = { transparent = true } })
		end,
	},
	{
		"nyoom-engineering/oxocarbon.nvim",
		lazy = true,
		build = false,
	},
	{
		"olivercederborg/poimandres.nvim",
		lazy = true,
		config = function()
			require("poimandres").setup({
				disable_background = true,
				disable_float_background = true,
			})
		end,
	},
	{
		"sainnhe/everforest",
		lazy = true,
		config = function()
			-- vimscript scheme: configured via globals. Italics stay off here;
			-- config.theme re-asserts italic comments + strips the rest.
			vim.g.everforest_background = "medium"
			vim.g.everforest_transparent_background = 1
			vim.g.everforest_enable_italic = 0
		end,
	},
	{
		"vimcolorschemes/olive-crt.nvim",
		lazy = true,
		config = function()
			-- module name is olive_crt (underscore), not the repo's olive-crt
			require("olive_crt").setup({ transparent = true })
		end,
	},
	{
		"vague-theme/vague.nvim",
		lazy = true,
		config = function()
			require("vague").setup({ transparent = true })
		end,
	},
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		event = "VeryLazy",
		opts = {},
		keys = {
			{
				"]t",
				function()
					require("todo-comments").jump_next()
				end,
				desc = "Next todo comment",
			},
			{
				"[t",
				function()
					require("todo-comments").jump_prev()
				end,
				desc = "Previous todo comment",
			},
			{ "<leader>st", "<cmd>TodoTelescope<cr>", desc = "Search todos" },
		},
	},
	{
		"nvim-lualine/lualine.nvim",
		dependencies = {
			{
				"echasnovski/mini.icons",
				opts = {},
				init = function()
					-- lualine/telescope ask for nvim-web-devicons; serve them mini.icons
					package.preload["nvim-web-devicons"] = function()
						require("mini.icons").mock_nvim_web_devicons()
						return package.loaded["nvim-web-devicons"]
					end
				end,
			},
		},
		event = "VeryLazy", -- after the first frame; it's only chrome
		init = function()
			vim.o.statusline = " " -- blank until lualine takes over, so the default bar doesn't flash
		end,
		opts = function()
			local theme = require("lualine.themes.seoul256")
			-- local theme = require("lualine.themes.palenight")
			for _, mode in pairs(theme) do
				if mode.a and mode.a.bg then
					mode.a.fg = mode.a.bg
				end
				for _, section in pairs(mode) do
					section.bg = "NONE"
				end
			end

			-- show macro recording status in the statusline: (cmdheight=0 hides neovim's default "recording @q" message).
			local function macro_recording()
				local reg = vim.fn.reg_recording()
				if reg == "" then
					return ""
				end
				return "recording @" .. reg
			end

			local macro_group = vim.api.nvim_create_augroup("LualineMacroRecording", { clear = true })
			vim.api.nvim_create_autocmd("RecordingEnter", {
				group = macro_group,
				callback = function()
					require("lualine").refresh()
				end,
			})

			vim.api.nvim_create_autocmd("RecordingLeave", {
				group = macro_group,
				callback = function()
					-- reg_recording() is still set during RecordingLeave, so repaint next tick
					vim.defer_fn(function()
						require("lualine").refresh()
					end, 50)
				end,
			})

			return {
				options = {
					theme = theme,
					section_separators = { left = "", right = "" },
					component_separators = { left = "", right = "" },
				},
				sections = {
					lualine_a = { "mode" },
					lualine_c = {
						"filename",
						{ macro_recording, color = { gui = "bold" } },
					},
					lualine_z = { "location" },
				},
			}
		end,
	},
}
