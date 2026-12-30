local function configure(pattern, plugin, fn)
	vim.api.nvim_create_autocmd("ColorSchemePre", {
		pattern = pattern,
		once = true,
		callback = function()
			require("config.pack").load(plugin)
			if fn then
				fn()
			end
		end,
	})
end

configure("*fox", "nightfox.nvim", function()
	require("nightfox").setup({ options = { transparent = true } })
end)
configure("tokyonight*", "tokyonight.nvim", function()
	require("tokyonight").setup({
		transparent = true,
		styles = { sidebars = "transparent", floats = "transparent" },
	})
end)
configure("rose-pine*", "rose-pine", function()
	require("rose-pine").setup({ styles = { transparency = true } })
end)
configure("github_*", "github-theme", function()
	require("github-theme").setup({ options = { transparent = true } })
end)
configure("oxocarbon", "oxocarbon.nvim")
configure("poimandres", "poimandres.nvim", function()
	require("poimandres").setup({ disable_background = true, disable_float_background = true })
end)
configure("everforest", "everforest", function()
	vim.g.everforest_background = "medium"
	vim.g.everforest_transparent_background = 1
	vim.g.everforest_enable_italic = 0
end)
configure("olive-crt", "olive-crt.nvim", function()
	require("olive_crt").setup({ transparent = true })
end)
configure("vague", "vague.nvim", function()
	require("vague").setup({ transparent = true })
end)

vim.api.nvim_create_autocmd("ColorScheme", {
	desc = "Fixed accent colors",
	callback = function()
		local red, blue, magenta = "#c94f6d", "#719cd6", "#9d79d6"
		local hl = vim.api.nvim_set_hl
		hl(0, "SnacksDashboardHeader", { fg = red })
		hl(0, "Directory", { fg = blue })
		for _, part in ipairs({ "", "Prompt", "Results", "Preview" }) do
			hl(0, "Telescope" .. part .. "Normal", {})
			hl(0, "Telescope" .. part .. "Border", { fg = blue })
			if part ~= "" then
				hl(0, "Telescope" .. part .. "Title", { fg = magenta })
			end
		end
	end,
})

local saved = require("config.theme").load()
if not (saved and pcall(vim.cmd.colorscheme, saved)) then
	vim.cmd.colorscheme("nightfox")
end
