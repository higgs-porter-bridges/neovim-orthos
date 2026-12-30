local M = {}

local function capabilities()
  local caps = vim.lsp.protocol.make_client_capabilities()
  caps.textDocument = caps.textDocument or {}
  caps.textDocument.completion = vim.tbl_deep_extend("force", caps.textDocument.completion or {}, {
    contextSupport = true,
    insertTextMode = 1,
    completionItem = {
      snippetSupport = true,
      commitCharactersSupport = false,
      deprecatedSupport = true,
      preselectSupport = false,
      insertReplaceSupport = true,
      labelDetailsSupport = true,
      documentationFormat = { "markdown", "plaintext" },
      tagSupport = { valueSet = { 1 } },
      insertTextModeSupport = { valueSet = { 1 } },
      resolveSupport = {
        properties = { "documentation", "detail", "additionalTextEdits", "command", "data" },
      },
    },
    completionList = {
      itemDefaults = { "commitCharacters", "editRange", "insertTextFormat", "insertTextMode", "data" },
    },
  })
  return caps
end

function M.setup()
  vim.diagnostic.config({
    signs = false,
    underline = true,
    update_in_insert = false,
    virtual_lines = false,
    virtual_text = { prefix = "●", spacing = 2 },
    float = {
      focusable = false,
      style = "minimal",
      border = "rounded",
      source = "if_many",
      header = "",
      prefix = "",
    },
  })

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("orthos_lsp", { clear = true }),
    callback = function(event)
      require("orthos.lsp.keymaps").attach(event.buf)
    end,
  })

  vim.lsp.config("*", {
    capabilities = capabilities(),
  })

  -- Only Nix LSP (`nil`) is provided out of the box via the flake; other servers install on demand via Mason.
  vim.lsp.config("nil_ls", {
    cmd = { "nil" },
    filetypes = { "nix" },
    root_markers = { "flake.nix", ".git" },
    settings = {
      ["nil"] = {
        nix = {
          flake = { autoArchive = true },
        },
      },
    },
  })

  vim.lsp.enable("nil_ls")

  require("orthos.lsp.mason_prompt").setup()
end

return M
