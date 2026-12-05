-- native completion: LSP autotrigger in LSP buffers, buffer-word 'autocomplete' elsewhere

vim.o.autocomplete = true
vim.o.complete = ".^5,w^5,b^5,u^5"
vim.o.completeopt = "menuone,noselect,popup,fuzzy"
vim.o.completeitemalign = "kind,abbr,menu"
vim.o.pumborder = "rounded"
vim.o.pumheight = 10

-- stylua: ignore
local kind_icons = {
  Text = "󰉿", Method = "󰊕", Function = "󰊕", Constructor = "󰒓",
  Field = "󰜢", Variable = "󰆦", Property = "󰖷",
  Class = "󱡠", Interface = "󱡠", Struct = "󱡠", Module = "󰅩",
  Unit = "󰪚", Value = "󰦨", Enum = "󰦨", EnumMember = "󰦨",
  Keyword = "󰻾", Constant = "󰏿",
  Snippet = "󱄽", Color = "󰏘", File = "󰈔", Reference = "󰬲", Folder = "󰉋",
  Event = "󱐋", Operator = "󰪚", TypeParameter = "󰬛",
}

local function convert(item)
  local kind = vim.lsp.protocol.CompletionItemKind[item.kind] or "Text"
  return { kind = (kind_icons[kind] or "") .. " " .. kind }
end

-- trigger LSP completion on every keyword char, not just the server's triggerCharacters
local keyword_chars = vim.split("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_", "")

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("native-completion", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client or not client:supports_method("textDocument/completion") then
      return
    end
    local provider = client.server_capabilities.completionProvider
    if provider and not client._keyword_triggers then
      provider.triggerCharacters = vim.list_extend(provider.triggerCharacters or {}, keyword_chars)
      client._keyword_triggers = true
    end
    -- LSP drives the menu here; buffer-word autocomplete would fight it
    vim.bo[ev.buf].autocomplete = false
    vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true, convert = convert })
  end,
})

-- no autocomplete in prompts/pickers/scratch buffers
vim.api.nvim_create_autocmd("InsertEnter", {
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" then
      vim.bo[ev.buf].autocomplete = false
    end
  end,
})

-- rounded border on the docs popup ('pumborder' only covers the menu)
local function border_docs(win)
  if win and win > 0 and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_set_config(win, { border = "rounded" })
  end
end

vim.api.nvim_create_autocmd("CompleteChanged", {
  callback = function()
    vim.schedule(function()
      -- preview_winid is only reported when "selected" is also requested
      border_docs(vim.fn.complete_info({ "selected", "preview_winid" }).preview_winid)
    end)
  end,
})

-- LSP docs arrive async (completionItem/resolve) and create the window with no event to hook
local complete_set = vim.api.nvim__complete_set
vim.api.nvim__complete_set = function(...)
  local windata = complete_set(...)
  border_docs(windata and windata.winid)
  return windata
end

local function pum_selected()
  return vim.fn.complete_info({ "selected" }).selected ~= -1
end

-- snippet jumps win over menu navigation, like blink's show_in_snippet = false
vim.keymap.set("i", "<Tab>", function()
  if vim.snippet.active({ direction = 1 }) then
    return (vim.fn.pumvisible() == 1 and "<C-e>" or "") .. "<Cmd>lua vim.snippet.jump(1)<CR>"
  end
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Tab>"
end, { expr = true })

vim.keymap.set("i", "<S-Tab>", function()
  if vim.snippet.active({ direction = -1 }) then
    return (vim.fn.pumvisible() == 1 and "<C-e>" or "") .. "<Cmd>lua vim.snippet.jump(-1)<CR>"
  end
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { expr = true })

-- select_and_accept, falling back to mini.pairs' <CR>
vim.keymap.set("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 then
    return vim.keycode(pum_selected() and "<C-y>" or "<C-n><C-y>")
  end
  return MiniPairs and MiniPairs.cr() or vim.keycode("<CR>")
end, { expr = true, replace_keycodes = false })

-- cmdline autocompletion
vim.o.wildmode = "noselect:lastused,full"
vim.o.wildoptions = "pum,fuzzy"
vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = { ":", "/", "?" },
  callback = function()
    vim.fn.wildtrigger()
  end,
})
vim.keymap.set("c", "<Up>", function()
  return vim.fn.wildmenumode() == 1 and "<C-e><Up>" or "<Up>"
end, { expr = true })
vim.keymap.set("c", "<Down>", function()
  return vim.fn.wildmenumode() == 1 and "<C-e><Down>" or "<Down>"
end, { expr = true })
