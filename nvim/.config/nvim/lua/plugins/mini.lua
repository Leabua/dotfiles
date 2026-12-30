require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

local ai = require("mini.ai")
ai.setup({
	custom_textobjects = {
		F = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
	},
	mappings = {
		around_next = "aN",
		inside_next = "iN",
		around_last = "aL",
		inside_last = "iL",
	},
})

require("mini.pairs").setup()

require("nvim-ts-autotag").setup()
