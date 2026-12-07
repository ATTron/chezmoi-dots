require("vim._core.ui2").enable({})

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = true

-- netrw is legacy and no longer guaranteed to autoload; load it explicitly and
-- keep the builtin read-only `dir` browser from taking over directory buffers
vim.g.loaded_nvim_dir_plugin = 1
vim.g.netrw_liststyle = 1
vim.g.netrw_sort_by = "size"
vim.g.netrw_banner = 1
vim.g.netrw_sizestyle = "H"
vim.g.netrw_bufsettings = "noma nomod nonu nobl nowrap"
vim.cmd.packadd("netrw")

vim.opt.showmode = false
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"
vim.opt.updatetime = 100
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 5
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.breakindent = true
vim.opt.inccommand = "split"
vim.opt.cursorline = true

-- prefer zsh on machines where it isn't the login shell
for _, shell in ipairs({ vim.env.HOME .. "/.local/bin/zsh", "/usr/bin/zsh", "/usr/local/bin/zsh" }) do
  if vim.fn.executable(shell) == 1 then
    vim.opt.shell = shell
    break
  end
end

-- keymaps
vim.keymap.set("n", "-", vim.cmd.Ex)
vim.keymap.set("i", "jk", "<Esc>")
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "[m", "[mzz")
vim.keymap.set("n", "]m", "]mzz")
vim.keymap.set("n", "<A-j>", ":m .+1<CR>==")
vim.keymap.set("n", "<A-k>", ":m .-2<CR>==")
vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "<A-k>", ":m '<-2<CR>gv=gv")
vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")
vim.keymap.set("n", "<leader>bn", ":bnext<CR>")
vim.keymap.set("n", "<leader>bp", ":bprevious<CR>")
vim.keymap.set("n", "<C-Left>", ":vertical resize -2<CR>")
vim.keymap.set("n", "<C-Right>", ":vertical resize +2<CR>")
vim.keymap.set("n", "<leader>pp", vim.pack.update)
vim.keymap.set({ "n", "x" }, "c", '"_c')
vim.keymap.set({ "n", "x" }, "C", '"_C')
vim.keymap.set({ "n", "x" }, "x", '"_x')
-- <C-l> (default multicursor clear) is taken by tmux navigation
vim.keymap.set("n", "<leader>mc", function()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Clear multicursors" })

-- autocommands

vim.api.nvim_create_autocmd("FileType", {
  pattern = "netrw",
  callback = function()
    local bsr = { buffer = true, remap = true, silent = true }
    vim.api.nvim_set_hl(0, "netrwMarkFile", { reverse = true, italic = true, bold = true })

    vim.keymap.set("n", "q", "<cmd>bd<CR>", { buffer = true, silent = true, nowait = true })
    vim.keymap.set("n", "<Tab>", "mf", bsr)
    vim.keymap.set("n", "<S-Tab>", "mF", bsr)

    vim.keymap.set("n", "%", function()
      local dir = vim.b.netrw_curdir or vim.fn.expand("%:p:h")
      vim.ui.input({ prompt = "Enter filename: " }, function(input)
        if input and input ~= "" then
          local filepath = dir .. "/" .. input
          vim.fn.mkdir(vim.fn.fnamemodify(filepath, ":p:h"), "p")
          vim.fn.writefile({}, filepath, "a")
          -- netrw's own <C-l> mapping refreshes the listing
          vim.api.nvim_feedkeys(vim.keycode("<C-l>"), "m", false)
        end
      end)
    end, { buffer = true, silent = true })
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(args)
    require("conform").format({ bufnr = args.buf })
  end,
})

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    vim.api.nvim_set_hl(0, "GitSignsCurrentLineBlame", { fg = "#60c2db", italic = true })
  end,
})

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { current_line = true, source = "if_many" },
  float = { border = "rounded", source = "if_many" },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = vim.g.have_nerd_font and {
    text = {
      [vim.diagnostic.severity.ERROR] = "󰅚 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.INFO] = "󰋽 ",
      [vim.diagnostic.severity.HINT] = "󰌶 ",
    },
  } or {},
})

-- packages
vim.pack.add({
  { src = "https://github.com/ATTron/bebop.nvim" },
  { src = "https://github.com/neovim/nvim-lspconfig" },
  { src = "https://github.com/stevearc/conform.nvim.git" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
  { src = "https://github.com/nvim-tree/nvim-web-devicons" },
})

-- every vim.pack.add runs at startup, so anything still inactive once plugin/
-- has been sourced was removed from the config; uninstall it
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    local orphans = {}
    for _, p in ipairs(vim.pack.get(nil, { info = false })) do
      if not p.active then
        orphans[#orphans + 1] = p.spec.name
      end
    end
    if #orphans > 0 then
      vim.pack.del(orphans)
    end
  end,
})

require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua", lsp_format = "fallback" },
    python = { "ruff_format" },
    rust = { "rustfmt", lsp_format = "fallback" },
    typescript = { "oxfmt", lsp_format = "fallback" },
    javascript = { "oxfmt", lsp_format = "fallback" },
    typescriptreact = { "oxfmt", lsp_format = "fallback" },
    javascriptreact = { "oxfmt", lsp_format = "fallback" },
    c = { lsp_format = "fallback" },
    odin = { "odinfmt", lsp_format = "fallback" },
    zig = { "zigfmt", lsp_format = "fallback" },
    gleam = { "gleam", lsp_format = "fallback" },
  },
})

local ts_parsers = {
  "lua",
  "c",
  "vim",
  "vimdoc",
  "markdown",
  "markdown_inline",
  "typescript",
  "tsx",
  "javascript",
  "zig",
  "rust",
  "odin",
  "python",
  "gleam",
}

local ok_ts, nvim_ts = pcall(require, "nvim-treesitter")
if ok_ts then
  nvim_ts.install(ts_parsers)
end

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})

vim.opt.background = "dark"

-- see you <leader> cowboy
local bebop_opts = { transparent = true, terminal_colors = true, preset = "default" }
require("bebop").setup(bebop_opts)
vim.cmd.colorscheme("bebop")

-- reload bebop from disk (for hacking on it) and optionally switch preset
function BebopReload(preset)
  for k in pairs(package.loaded) do
    if k:match("^bebop") then
      package.loaded[k] = nil
    end
  end
  bebop_opts.preset = preset or bebop_opts.preset
  require("bebop").setup(bebop_opts)
  vim.cmd.colorscheme("bebop") -- fires ColorScheme so overrides like blame hl reapply
end

vim.keymap.set("n", "<leader>cs", function()
  vim.ui.select({ "default", "spike", "faye" }, {
    prompt = "Bebop preset:",
    format_item = function(item)
      return (item == bebop_opts.preset and "● " or "  ") .. item
    end,
  }, function(choice)
    if choice then
      BebopReload(choice)
    end
  end)
end, { desc = "Select bebop preset" })

-- add the nvim runtime to lua_ls unless the project has its own .luarc
vim.lsp.config("lua_ls", {
  on_init = function(client)
    local root = client.workspace_folders and client.workspace_folders[1].name
    if root and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc")) then
      return
    end
    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
      runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    })
  end,
  settings = { Lua = {} },
})

vim.lsp.enable({ "lua_ls", "tsc", "oxlint", "rust_analyzer", "zls", "ty", "clangd", "gleam", "ols" })

vim.filetype.add({
  extension = {
    h = "c",
  },
})
