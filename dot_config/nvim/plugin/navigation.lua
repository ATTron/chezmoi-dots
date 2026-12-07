vim.pack.add({
  { src = "https://github.com/dmtrKovalenko/fff.nvim" },
})

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.spec.name == "fff.nvim" and event.data.kind ~= "delete" then
      require("fff.download").download_binary()
    end
  end,
})

require("fff").setup({
  debug = { enabled = true, show_scores = false },
  prompt = "🦆 ",
  title = "Whaddya Buyin ?",
  layout = {
    prompt_position = "top",
  },
  keymaps = {
    move_up = { "<S-Tab>", "<C-p>" },
    move_down = { "<Tab>", "<C-n>" },
    toggle_select = "<C-Space>",
    cycle_grep_modes = "<C-g>",
  },
})

vim.keymap.set("n", "<leader>sf", function()
  require("fff").find_files()
end)

vim.keymap.set("n", "<leader>sg", function()
  require("fff").live_grep()
end)

vim.pack.add({
  { src = "https://github.com/cbochs/grapple.nvim" },
})

vim.keymap.set("n", "<leader>a", "<cmd>Grapple toggle<cr>")
vim.keymap.set("n", "<c-e>", "<cmd>Grapple toggle_tags<cr>")

vim.keymap.set("n", "<c-t>", "<cmd>Grapple select index=2<cr>")
vim.keymap.set("n", "<c-n>", "<cmd>Grapple select index=3<cr>")
vim.keymap.set("n", "<c-s>", "<cmd>Grapple select index=4<cr>")

vim.keymap.set("n", "<c-s-n>", "<cmd>Grapple cycle_tags next<cr>")
vim.keymap.set("n", "<c-s-p>", "<cmd>Grapple cycle_tags prev<cr>")

vim.pack.add({
  { src = "https://github.com/alexghergh/nvim-tmux-navigation" },
})
local nvim_tmux_nav = require("nvim-tmux-navigation")

nvim_tmux_nav.setup({
  disable_when_zoomed = true, -- defaults to false
})

vim.keymap.set("n", "<C-h>", nvim_tmux_nav.NvimTmuxNavigateLeft)
vim.keymap.set("n", "<C-j>", nvim_tmux_nav.NvimTmuxNavigateDown)
vim.keymap.set("n", "<C-k>", nvim_tmux_nav.NvimTmuxNavigateUp)
vim.keymap.set("n", "<C-l>", nvim_tmux_nav.NvimTmuxNavigateRight)
vim.keymap.set("n", "<C-\\>", nvim_tmux_nav.NvimTmuxNavigateLastActive)
vim.keymap.set("n", "<C-Space>", nvim_tmux_nav.NvimTmuxNavigateNext)
