local function harpoon()
	return require("harpoon")
end

-- harpoon list in a telescope picker (ivy layout, with file preview)
local function telescope_list()
	local conf = require("telescope.config").values
	local opts = require("telescope.themes").get_ivy({ prompt_title = "Working List" })
	local paths = vim.tbl_map(function(item)
		return item.value
	end, harpoon():list().items)

	require("telescope.pickers")
		.new(opts, {
			finder = require("telescope.finders").new_table({ results = paths }),
			previewer = conf.file_previewer(opts),
			sorter = conf.generic_sorter(opts),
		})
		:find()
end

local keys = {
	{
		"<leader>h",
		function()
			harpoon():list():add()
		end,
		desc = "Harpoon add file",
	},
	{
		"<leader>H",
		function()
			harpoon().ui:toggle_quick_menu(harpoon():list())
		end,
		desc = "Harpoon quick menu",
	},
	{ "<leader>fl", telescope_list, desc = "Open Telescope Harpoon List" },
	{
		"<C-p>",
		function()
			harpoon():list():prev()
		end,
		desc = "Harpoon prev",
	},
	{
		"<C-n>",
		function()
			harpoon():list():next()
		end,
		desc = "Harpoon next",
	},
}
for i = 1, 5 do
	table.insert(keys, {
		"<leader>" .. i,
		function()
			harpoon():list():select(i)
		end,
		desc = "Harpoon to file " .. i,
	})
end

return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
	config = function()
		harpoon():setup()
	end,
	keys = keys,
}
