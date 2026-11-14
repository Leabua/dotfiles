-- herdr-app (desktop) pane navigation: nvim splits count as herdr panes.
--
-- herdr-app owns alt+h/j/k/l. Its vimnav mod (~/.config/herdr-app/mods/vimnav)
-- asks the nvim in the focused pane, over this RPC socket, to move one split:
--   nvim --server ~/.cache/herdr-nvim/<terminal>.sock --remote-expr "v:lua.HerdrNav('h')"
-- 1 = moved inside nvim, 0 = already at the edge (herdr then moves pane focus).
-- No keys are typed into nvim, so it works the same in every mode.

function _G.HerdrNav(dir)
	local before = vim.api.nvim_get_current_win()
	local ok = pcall(vim.cmd, "wincmd " .. dir)
	return (ok and vim.api.nvim_get_current_win() ~= before) and 1 or 0
end

local id = vim.env.HC_TERMINAL_ID
if not id or id == "" or id:find("/") then
	return
end

local dir = vim.fn.expand("~/.cache/herdr-nvim")
vim.fn.mkdir(dir, "p")
local sock = dir .. "/" .. id .. ".sock"

-- The newest nvim in a terminal is the one in front, so it takes the socket
-- (also clears a stale one left by a crash).
if vim.g.herdr_nav_sock ~= sock then
	os.remove(sock)
	if pcall(vim.fn.serverstart, sock) then
		vim.g.herdr_nav_sock = sock
		vim.api.nvim_create_autocmd("VimLeavePre", {
			group = vim.api.nvim_create_augroup("herdr_nav", { clear = true }),
			callback = function()
				pcall(vim.fn.serverstop, sock)
				os.remove(sock)
			end,
		})
	end
end
