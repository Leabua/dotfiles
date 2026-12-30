vim.loader.enable()
require("config.options") -- must be first: sets the leader key
require("config.theme").setup()
require("config.ui")
require("config.pack")
require("config.autocmds")
require("config.keymaps")
