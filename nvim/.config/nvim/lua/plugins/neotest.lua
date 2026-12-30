local function is_test_file(path)
	return path:match("_test%.go$")
		or path:match("%.test%.")
		or path:match("%.spec%.")
		or path:match("test_[^/]+%.py$")
		or path:match("[^/]+_test%.py$")
end

local function style_summary_window(win)
	local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
	if normal.bg then
		local bg = normal.bg
		local function lift(c)
			return math.floor(c + (255 - c) * 0.1)
		end
		local r, g, b = math.floor(bg / 0x10000) % 256, math.floor(bg / 0x100) % 256, bg % 256
		vim.api.nvim_set_hl(0, "NeotestSummaryBg", { bg = lift(r) * 0x10000 + lift(g) * 0x100 + lift(b) })
	end
	vim.wo[win].winhighlight = "Normal:NeotestSummaryBg"
end

local function center_float(win)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end
	local cfg = vim.api.nvim_win_get_config(win)
	if cfg.relative == "" then
		return
	end
	vim.api.nvim_win_set_config(win, {
		relative = "editor",
		row = math.floor((vim.o.lines - cfg.height) / 2) - 1,
		col = math.floor((vim.o.columns - cfg.width) / 2) - 1,
		width = cfg.width,
		height = cfg.height,
		border = "rounded",
		style = "minimal",
	})
end

local ready = false
local function neotest()
	if not ready then
		ready = true
		require("config.pack").load(
			"nvim-nio",
			"neotest",
			"neotest-golang",
			"neotest-jest",
			"neotest-vitest",
			"neotest-python"
		)
		require("neotest").setup({
			icons = {
				passed = "✓",
				failed = "✗",
				running = "⟳",
				skipped = "–",
			},
			summary = {
				open = "botright vsplit | vertical resize 45",
				expand_errors = false,
			},
			floating = {
				border = "rounded",
			},
			output = {
				open_on_run = false,
			},
			adapters = {
				require("neotest-golang")({
				}),
				require("neotest-jest")({}),
				require("neotest-vitest")({
					filter_dir = function(name)
						return name ~= "node_modules"
					end,
				}),
				require("neotest-python")({
				}),
			},
		})
	end
	return require("neotest")
end

local function run_and_show(args)
	if not args and not is_test_file(vim.fn.expand("%:p")) then
		args = vim.fn.expand("%:p:h")
	end
	neotest().run.run(args)
	neotest().summary.open({ enter = true })
end

vim.api.nvim_create_autocmd("FileType", {
	pattern = "neotest-output",
	callback = function(args)
		local wins = vim.fn.win_findbuf(args.buf)
		if wins[1] then
			vim.defer_fn(function()
				center_float(wins[1])
			end, 50)
		end
	end,
})
vim.api.nvim_create_autocmd("FileType", {
	pattern = "neotest-summary",
	callback = function()
		style_summary_window(vim.api.nvim_get_current_win())
	end,
})
vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		for _, win in ipairs(vim.api.nvim_list_wins()) do
			if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "neotest-summary" then
				style_summary_window(win)
			end
		end
	end,
})

local map = vim.keymap.set
map("n", "<leader>tt", function()
	run_and_show()
end, { desc = "Run nearest test" })
map("n", "<leader>tf", function()
	run_and_show(vim.fn.expand("%"))
end, { desc = "Run current test file" })
map("n", "<leader>ta", function()
	run_and_show(vim.fn.getcwd())
end, { desc = "Run all tests" })
map("n", "<leader>ts", function()
	neotest().run.stop()
end, { desc = "Stop nearest test" })
map("n", "<leader>to", function()
	neotest().output.open({ last_run = true, enter = true, auto_close = true })
end, { desc = "Show last test output (centered float)" })
map("n", "<leader>tp", function()
	neotest().output_panel.toggle()
end, { desc = "Toggle output panel" })
map("n", "<leader>tS", function()
	neotest().summary.toggle()
end, { desc = "Toggle test summary" })
map("n", "<leader>tw", function()
	neotest().watch.toggle(vim.fn.expand("%"))
end, { desc = "Watch current test file" })
