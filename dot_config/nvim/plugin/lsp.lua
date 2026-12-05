vim.pack.add({
  { src = "https://github.com/DNLHC/glance.nvim" },
})

require("glance").setup({
  border = {
    enable = true,
  },
  list = {
    position = "left",
    width = 0.3,
  },
  theme = {
    enable = true,
    mode = "darken",
  },
  winbar = {
    enable = true,
  },
  hooks = {
    before_open = function(results, open, jump, method)
      if #results == 1 then
        jump(results[1])
      else
        open(results)
      end
    end,
  },
})

-- builtin gr* defaults make `gr` wait for 'timeoutlen'; the leader maps below replace them
for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt", "grx" }) do
  for _, mode in ipairs({ "n", "x" }) do
    pcall(vim.keymap.del, mode, lhs)
  end
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    local function map(mode, lhs, rhs)
      vim.keymap.set(mode, lhs, rhs, { buffer = event.buf })
    end
    map("n", "gd", "<cmd>Glance definitions<CR>")
    map("n", "gD", "<cmd>Glance type_definitions<CR>")
    map("n", "gr", "<cmd>Glance references<CR>")
    map("n", "<leader>R", vim.lsp.buf.rename)
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action)
    map("n", "<leader>K", vim.lsp.buf.hover)

    if client:supports_method("textDocument/documentHighlight") then
      -- one group per buffer so multiple clients don't stack duplicate autocmds
      local group = vim.api.nvim_create_augroup("lsp-highlight-" .. event.buf, { clear = true })
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        group = group,
        buffer = event.buf,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        group = group,
        buffer = event.buf,
        callback = vim.lsp.buf.clear_references,
      })
    end

    if client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
    end
  end,
})
