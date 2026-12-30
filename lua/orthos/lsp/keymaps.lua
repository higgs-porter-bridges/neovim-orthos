local M = {}

local function jump_diagnostic(count)
  return function()
    vim.diagnostic.jump({
      count = count,
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float({
          scope = "cursor",
          bufnr = bufnr,
          focus = false,
        })
      end,
    })
  end
end

local function toggle_format_on_save()
  local current = vim.b.orthos_format_on_save
  if current == nil then
    current = vim.g.orthos_format_on_save
  end
  vim.b.orthos_format_on_save = not current
  vim.notify("Format on save " .. (vim.b.orthos_format_on_save and "enabled" or "disabled"))
end

function M.attach(bufnr)
  local map = function(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  map("<leader>gd", vim.lsp.buf.hover, "Hover [LSP]")
  map("<leader>rn", vim.lsp.buf.rename, "Rename symbol [LSP]")
  map("<leader>la", vim.lsp.buf.code_action, "Code action [LSP]")
  map("<leader>ls", vim.lsp.buf.signature_help, "Signature help [LSP]")
  map("<leader>le", vim.diagnostic.open_float, "Diagnostic float [LSP]")

  map("<leader>lgd", vim.lsp.buf.definition, "Go to definition [LSP]")
  map("<leader>lgD", vim.lsp.buf.declaration, "Go to declaration [LSP]")
  map("<leader>lgt", vim.lsp.buf.type_definition, "Go to type [LSP]")
  map("<leader>lgi", vim.lsp.buf.implementation, "Implementations [LSP]")
  map("<leader>lgr", vim.lsp.buf.references, "References [LSP]")
  map("<leader>lgn", jump_diagnostic(1), "Next diagnostic [LSP]")
  map("<leader>lgp", jump_diagnostic(-1), "Previous diagnostic [LSP]")

  map("<leader>lH", vim.lsp.buf.document_highlight, "Document highlight [LSP]")
  map("<leader>lS", vim.lsp.buf.document_symbol, "Document symbols [LSP]")
  map("<leader>lws", vim.lsp.buf.workspace_symbol, "Workspace symbols [LSP]")
  map("<leader>lwa", vim.lsp.buf.add_workspace_folder, "Add workspace folder [LSP]")
  map("<leader>lwr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder [LSP]")
  map("<leader>lwl", function()
    vim.notify(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, "List workspace folders [LSP]")

  map("<leader>lf", function()
    require("conform").format({ lsp_format = "fallback" })
  end, "Format buffer [LSP]")
  map("<leader>ltf", toggle_format_on_save, "Toggle format on save [LSP]")
end

return M
