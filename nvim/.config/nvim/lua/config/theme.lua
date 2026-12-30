-- Shared colorscheme behaviour, applied to EVERY scheme
--  * strip the "canvas" backgrounds so the terminal background always wins  
--  * kill italics everywhere except comments
--  * remember the last-picked scheme (colors.lua restores it on the next launch)

local M = {}

-- Groups whose background we blank out. 
local transparent_groups = {
	-- editor core
	"Normal",
	"NormalNC",
	"EndOfBuffer",
	"MsgArea",
	"MsgSeparator",
	"StatusLine",
	"StatusLineNC",
	"WinBar",
	"WinBarNC",
	"WinSeparator",

	-- floats / popups and their chrome
	"NormalFloat",
	"FloatBorder",
	"FloatTitle",
	"FloatFooter",
	"FloatShadow",
	"FloatShadowThrough",
	"Pmenu",
	"PmenuKind",
	"PmenuExtra",
	"PmenuSbar",

	-- number column / gutter (LineNrAbove/Below link to LineNr)
	"SignColumn",
	"LineNr",
	"CursorLineNr",
	"FoldColumn",

	-- diagnostics
	"DiagnosticSignError",
	"DiagnosticSignWarn",
	"DiagnosticSignInfo",
	"DiagnosticSignHint",
	"DiagnosticSignOk",
	"GitSignsAdd",
	"GitSignsChange",
	"GitSignsDelete",
}

local function strip_backgrounds()
	for _, group in ipairs(transparent_groups) do
		local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
		if next(hl) ~= nil then
			hl.bg = nil
			hl.ctermbg = nil
			vim.api.nvim_set_hl(0, group, hl)
		end
	end
end

-- Comments stay italic; strip italic from everything else. 
local function fix_italics()
	for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
		if def.italic and not name:find("comment") and not name:find("[Ii]talic") and not name:find("[Ee]mphasis") then
			def.italic = nil
			pcall(vim.api.nvim_set_hl, 0, name, def)
		end
	end

	-- Make sure comments *are* italic
	for _, name in ipairs({ "Comment", "@comment", "@comment.documentation" }) do
		local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
		if next(hl) ~= nil then
			hl.italic = true
			pcall(vim.api.nvim_set_hl, 0, name, hl)
		end
	end
end

-- Fixed diagnostic underline colors for EVERY scheme: red errors, blue rest.
local function fix_diagnostics()
	local underline = { undercurl = true, underline = true }
	vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", vim.tbl_extend("force", underline, { sp = "#ff5d5d" }))
	vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn", vim.tbl_extend("force", underline, { sp = "#5aa9e6" }))
	vim.api.nvim_set_hl(0, "DiagnosticUnderlineInfo", vim.tbl_extend("force", underline, { sp = "#5aa9e6" }))
	vim.api.nvim_set_hl(0, "DiagnosticUnderlineHint", vim.tbl_extend("force", underline, { sp = "#5aa9e6" }))
	vim.api.nvim_set_hl(0, "DiagnosticUnnecessary", vim.tbl_extend("force", underline, { sp = "#5aa9e6" }))
end

-- The last-picked scheme is remembered between launches.
local persist_path = vim.fn.stdpath("state") .. "/last_colorscheme"

function M.save(name)
	if type(name) == "string" and name ~= "" then
		pcall(vim.fn.writefile, { name }, persist_path)
	end
end

function M.load()
	local ok, lines = pcall(vim.fn.readfile, persist_path)
	if ok and lines and lines[1] and lines[1] ~= "" then
		return lines[1]
	end
	return nil
end

-- One place that normalises the active scheme.
local function apply_fixes()
	pcall(strip_backgrounds)
	pcall(fix_italics)
	pcall(fix_diagnostics)
end

-- Re-assert the fixes once everything else has happened

local reassert_gen = 0
local function schedule_reassert()
	reassert_gen = reassert_gen + 1
	local mine = reassert_gen
	vim.defer_fn(function()
		if mine ~= reassert_gen then
			return -- superseded by a newer scheme change; let that one win
		end
		apply_fixes()
		M.save(vim.g.colors_name)
	end, 50)
end

function M.setup()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("UserTheme", { clear = true }),
		callback = function()
			apply_fixes()
			-- Whatever scheme just took effect (incl. a Telescope preview you land
			-- on with <CR>) becomes the pick that survives a restart.
			M.save(vim.g.colors_name)
			-- ...and re-assert once the picker's async churn settles. Startup has
			-- no picker racing it, so skip the second sweep there.
			if vim.v.vim_did_enter == 1 then
				schedule_reassert()
			end
		end,
	})
end

return M
