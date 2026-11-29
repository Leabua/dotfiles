local keymap = vim.keymap.set

keymap("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

-- Jump between diagnostics
keymap("n", "<leader>[", function()
	vim.diagnostic.jump({ count = -1 })
end, { desc = "Previous diagnostic" })

keymap("n", "<leader>]", function()
	vim.diagnostic.jump({ count = 1 })
end, { desc = "Next diagnostic" })

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Toggle diagnostics on and off
keymap("n", "<leader>ud", function()
	local enabled = vim.diagnostic.is_enabled()
	vim.diagnostic.enable(not enabled)
	vim.notify(enabled and "Diagnostics disabled" or "Diagnostics enabled")
end, { desc = "Toggle Diagnostics" })

keymap("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

-- move things nicely in visual mode
keymap("v", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selected lines down" })
keymap("v", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selected lines up" })

-- Half page jumping with cursor in the same place
keymap("n", "<C-d>", "<C-d>zz", { desc = "Half page down stays centered" })
keymap("n", "<C-u>", "<C-u>zz", { desc = "Half page up stays centered" })

-- H/L cycle between buffers
keymap("n", "H", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
keymap("n", "L", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- when using "/" to search this keeps the search term in the middle
keymap("n", "n", "nzzzv")
keymap("n", "N", "Nzzzv")

-- This is to stop adding replaced text into clipboard
keymap("x", "<leader>p", '"_dP')

--del char w/o yank
keymap("n", "x", '"_x', { desc = "Delete char without yanking" })

--- Press <leader>d to see the full error in a pop-up
keymap("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line Diagnostics" })

-- Disable the command-line window accidental presses (q: and q?)
keymap("n", "q:", ":", { noremap = true })
keymap("n", "q?", ":", { noremap = true })

-- Disable the visual command-line window
keymap("v", "q:", ":", { noremap = true })

-- close all other buffers
keymap("n", "<leader>ba", "<cmd>%bd|e#|bd#<cr>", { desc = "Close all other buffers" })
-- close current  buffers
keymap("n", "<leader>bd", "<cmd>bd<cr>", { desc = "Close current bugger" })

-- herdr-app (desktop): splits as panes over RPC, see lua/config/herdr.lua
require("config.herdr")

-- Smart pane navigation: alt+h/j/k/l move between nvim splits, tmux panes
-- and herdr panes. tmux forwards the chord into nvim when vim is in the pane;
-- at a split edge we hand it back to tmux before falling through to herdr.
local herdr_dir = { h = "left", j = "down", k = "up", l = "right" }
local tmux_dir = { h = "L", j = "D", k = "U", l = "R" }
local tmux_edge = { h = "pane_at_left", j = "pane_at_bottom", k = "pane_at_top", l = "pane_at_right" }

local function tmux_can_move(dir)
	if not vim.env.TMUX or vim.env.TMUX == "" then return false end
	local at_edge = vim.fn.system({ "tmux", "display-message", "-p", "#{" .. tmux_edge[dir] .. "}" })
	return vim.trim(at_edge) == "0"
end

local function herdr_nav(dir)
	local before = vim.fn.winnr()
	vim.cmd("wincmd " .. dir)
	if vim.fn.winnr() ~= before then return end

	if tmux_can_move(dir) then
		vim.fn.system({ "tmux", "select-pane", "-" .. tmux_dir[dir] })
		return
	end

	if vim.env.HC_TERMINAL_ID then
		-- herdr desktop (herdr-app): its vimnav mod sent us this key
		vim.fn.jobstart({ "herdr-app", "do", "pane.go", "--direction", herdr_dir[dir] })
	else
		vim.fn.system({ "herdr", "pane", "focus", "--direction", herdr_dir[dir], "--current" })
	end
end

for _, dir in ipairs({ "h", "j", "k", "l" }) do
	keymap("n", "<A-" .. dir .. ">", function()
		herdr_nav(dir)
	end, { silent = true, desc = "Navigate split/tmux/herdr pane " .. dir })
end
