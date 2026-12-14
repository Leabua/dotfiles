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

local function run_and_show(args)
	local neotest = require("neotest")
	-- Outside a test file, run the current package/directory instead of "No tests found".
	if not args and not is_test_file(vim.fn.expand("%:p")) then
		args = vim.fn.expand("%:p:h")
	end
	neotest.run.run(args)
	neotest.summary.open({ enter = true }) -- focus summary so `q` closes it
end

return {
	"nvim-neotest/neotest",
	dependencies = {
		"nvim-neotest/nvim-nio",
		"nvim-lua/plenary.nvim",
		{ "fredrikaverpil/neotest-golang", version = "*" },
		"nvim-neotest/neotest-jest",
		"marilari88/neotest-vitest",
		"nvim-neotest/neotest-python",
	},
	init = function()
		-- Every neotest output float (including `o` in the summary) gets centered.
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
		-- Give the summary its own background so the split edge is obvious.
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
	end,

	-- <leader>t is the test group.
	keys = {
		{
			"<leader>tt",
			function()
				run_and_show()
			end,
			desc = "Run nearest test",
		},
		{
			"<leader>tf",
			function()
				run_and_show(vim.fn.expand("%"))
			end,
			desc = "Run current test file",
		},
		{
			"<leader>ta",
			function()
				run_and_show(vim.fn.getcwd())
			end,
			desc = "Run all tests",
		},
		{
			"<leader>ts",
			function()
				require("neotest").run.stop()
			end,
			desc = "Stop nearest test",
		},
		{
			"<leader>to",
			function()
				require("neotest").output.open({ last_run = true, enter = true, auto_close = true })
			end,
			desc = "Show last test output (centered float)",
		},
		{
			"<leader>tp",
			function()
				require("neotest").output_panel.toggle()
			end,
			desc = "Toggle output panel",
		},
		{
			"<leader>tS",
			function()
				require("neotest").summary.toggle()
			end,
			desc = "Toggle test summary",
		},
		{
			"<leader>tw",
			function()
				require("neotest").watch.toggle(vim.fn.expand("%"))
			end,
			desc = "Watch current test file",
		},
	},
	config = function()
		require("neotest").setup({
			icons = {
				passed = "✓",
				failed = "✗",
				running = "⟳",
				skipped = "–",
			},
			summary = {
				open = "botright vsplit | vertical resize 45",
				expand_errors = false, -- keep the tree to names + statuses
			},
			floating = {
				border = "rounded",
			},
			output = {
				open_on_run = false, -- don't dump failures on screen; use <leader>to
			},
			adapters = {
				require("neotest-golang")({
					-- Uses `go test -json` by default. For more reliable output install
					-- gotestsum (`go install gotest.tools/gotestsum@latest`) and set
					-- runner = "gotestsum".
				}),
				require("neotest-jest")({}),
				require("neotest-vitest")({
					filter_dir = function(name)
						return name ~= "node_modules"
					end,
				}),
				require("neotest-python")({
					-- Auto-detects pytest/unittest; set runner = "pytest" to force one.
				}),
			},
		})
	end,
}
