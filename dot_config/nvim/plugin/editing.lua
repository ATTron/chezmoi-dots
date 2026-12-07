vim.pack.add({
  { src = "https://github.com/echasnovski/mini.pairs" },
  { src = "https://github.com/nvim-mini/mini.surround" },
})

require("mini.pairs").setup({})
require("mini.surround").setup({})

vim.pack.add({
  { src = "https://github.com/NMAC427/guess-indent.nvim" },
})

require("guess-indent").setup({
  filetype_exclude = {
    "netrw",
  },
  buftype_exclude = {
    "terminal",
    "prompt",
    "help",
    "nofile",
  },
})

vim.pack.add({
  { src = "https://github.com/chrisgrieser/nvim-chainsaw" },
})

local chainsaw = require("chainsaw")
chainsaw.setup({})

vim.keymap.set("n", "<leader>lg", chainsaw.variableLog, {
  desc = "Log variable",
})
