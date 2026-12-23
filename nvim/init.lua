-- Bootstrap: leader first, then the two config files.
--   lua/config.lua  -> editor options, helpers, keymaps, autocmds
--   lua/plugins.lua -> plugin list + all plugin setup
-- Reference point for the dashboard's startup-time footer.
vim.g.start_time_ns = vim.uv.hrtime()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.loader.enable()

local config = require("config") -- options + helpers
require("plugins") -- plugin list + setups
config.keymaps() -- general keymaps (after plugins, as before)
config.autocmds() -- general autocmds
