local startup_ms
local function startup()
	if not startup_ms then
		local now = vim.uv.clock_gettime("realtime")
		startup_ms = math.floor((now.sec * 1e9 + now.nsec - vim.v.starttime) / 1e4) / 100
	end
	return {
		align = "center",
		text = {
			{ "⚡ Neovim loaded ", hl = "footer" },
			{ require("config.pack").loaded .. "/" .. #vim.pack.get(nil, { info = false }), hl = "special" },
			{ " plugins in ", hl = "footer" },
			{ startup_ms .. "ms", hl = "special" },
		},
	}
end

require("snacks").setup({
	picker = {
		enabled = true,
		sources = {
			explorer = {
				hidden = true,
				layout = { layout = { width = 30 } },
			},
		},
	},
	explorer = { replace_netrw = false },
	indent = {
		enabled = true,
		animate = {
			style = "down",
		},
	},
	dashboard = {
		enabled = true,
		sections = {
			{ section = "header" },
			{ section = "keys", gap = 1, padding = 1 },
			startup,
		},
		preset = {
			header = [[
                                                                     
       ████ ██████           █████      ██                     
      ███████████             █████                             
      █████████ ███████████████████ ███   ███████████   
     █████████  ███    █████████████ █████ ██████████████   
    █████████ ██████████ █████████ █████ █████ ████ █████   
  ███████████ ███    ███ █████████ █████ █████ ████ █████  
 ██████  █████████████████████ ████ █████ █████ ████ ██████ 
        ]],
			keys = {
				{ icon = "󰈞", key = "f", desc = "Find File", action = ":Telescope find_files" },
				{ icon = "󰝒", key = "n", desc = "New File", action = ":ene | startinsert" },
				{ icon = "󰊄", key = "s", desc = "Find Text", action = ":Telescope live_grep" },
				{ icon = "󱋡", key = "r", desc = "Recent Files", action = ":Telescope oldfiles" },
				{
					icon = "󰒓",
					key = "c",
					desc = "Config",
					action = function()
						require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
					end,
				},
				{ icon = "󰒲", key = "l", desc = "Plugins", action = ":packupdate" },
				{ icon = "󰅚", key = "q", desc = "Quit", action = ":qa" },
			},
		},
	},
})

vim.keymap.set("n", "<leader>gg", function()
	require("snacks").lazygit()
end, { desc = "Lazygit" })

vim.keymap.set("n", "<leader>e", function()
	require("snacks").explorer()
end, { desc = "File Explorer" })
