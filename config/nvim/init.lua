-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

vim.opt.termguicolors = false

-- Warna Neovim di-generate dari kitty/matugen-colors.conf oleh sync-nvim-matugen.sh
pcall(require, "config.matugen-colors")
