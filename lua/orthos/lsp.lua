local M = {}

local function basedpyright_set_python_path(server_name, command)
  local path = command.args
  local clients = vim.lsp.get_clients({
    bufnr = vim.api.nvim_get_current_buf(),
    name = server_name,
  })
  for _, client in ipairs(clients) do
    if client.settings then
      client.settings.python = vim.tbl_deep_extend("force", client.settings.python or {}, {
        pythonPath = path,
      })
    else
      client.config.settings = vim.tbl_deep_extend("force", client.config.settings or {}, {
        python = { pythonPath = path },
      })
    end
    client:notify("workspace/didChangeConfiguration", { settings = nil })
  end
end

local function attach_keymaps(bufnr)
  local map = function(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, {
      buffer = bufnr,
      noremap = true,
      silent = true,
      desc = desc,
    })
  end

  map("<leader>lgD", vim.lsp.buf.declaration, "Go to declaration [LSP]")
  map("<leader>lgd", vim.lsp.buf.definition, "Go to definition [LSP]")
  map("<leader>lgt", vim.lsp.buf.type_definition, "Go to type [LSP]")
  map("<leader>lgi", vim.lsp.buf.implementation, "List implementations [LSP]")
  map("<leader>lgr", vim.lsp.buf.references, "List references [LSP]")
  map("<leader>lgn", function()
    vim.diagnostic.jump({
      count = 1,
      on_jump = function(_, target_bufnr)
        vim.diagnostic.open_float({
          scope = "cursor",
          bufnr = target_bufnr,
          focus = false,
        })
      end,
    })
  end, "Go to next diagnostic [LSP]")
  map("<leader>lgp", function()
    vim.diagnostic.jump({
      count = -1,
      on_jump = function(_, target_bufnr)
        vim.diagnostic.open_float({
          scope = "cursor",
          bufnr = target_bufnr,
          focus = false,
        })
      end,
    })
  end, "Go to previous diagnostic [LSP]")
  map("<leader>le", vim.diagnostic.open_float, "Open diagnostic float [LSP]")
  map("<leader>lH", vim.lsp.buf.document_highlight, "Document highlight [LSP]")
  map("<leader>lS", vim.lsp.buf.document_symbol, "List document symbols [LSP]")
  map("<leader>lwa", vim.lsp.buf.add_workspace_folder, "Add workspace folder [LSP]")
  map("<leader>lwr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder [LSP]")
  map("<leader>lwl", function()
    vim.notify(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, "List workspace folders [LSP]")
  map("<leader>lws", vim.lsp.buf.workspace_symbol, "List workspace symbols [LSP]")
  map("<leader>gd", vim.lsp.buf.hover, "Trigger hover [LSP]")
  map("<leader>ls", vim.lsp.buf.signature_help, "Signature help [LSP]")
  map("<leader>rn", vim.lsp.buf.rename, "Rename symbol [LSP]")
  map("<leader>la", vim.lsp.buf.code_action, "Code action [LSP]")
  map("<leader>lf", function()
    require("conform").format({ lsp_format = "fallback" })
  end, "Format [LSP]")
  map("<leader>ltf", function()
    if vim.b.orthos_format_on_save == nil then
      vim.b.orthos_format_on_save = not vim.g.orthos_format_on_save
    else
      vim.b.orthos_format_on_save = not vim.b.orthos_format_on_save
    end
    local state = vim.b.orthos_format_on_save and "enabled" or "disabled"
    vim.notify("Format on save " .. state .. " for buffer")
  end, "Toggle format on save [LSP]")
end

local function make_capabilities()
  local capabilities = vim.lsp.protocol.make_client_capabilities()
  -- Compatible with lazy-loaded blink.cmp without eagerly requiring it.
  capabilities.textDocument = capabilities.textDocument or {}
  capabilities.textDocument.completion = vim.tbl_deep_extend(
    "force",
    capabilities.textDocument.completion or {},
    {
      completionItem = {
        snippetSupport = true,
        commitCharactersSupport = false,
        documentationFormat = { "markdown", "plaintext" },
        deprecatedSupport = true,
        preselectSupport = false,
        tagSupport = { valueSet = { 1 } },
        insertReplaceSupport = true,
        resolveSupport = {
          properties = {
            "documentation",
            "detail",
            "additionalTextEdits",
            "command",
            "data",
          },
        },
        insertTextModeSupport = { valueSet = { 1 } },
        labelDetailsSupport = true,
      },
      completionList = {
        itemDefaults = {
          "commitCharacters",
          "editRange",
          "insertTextFormat",
          "insertTextMode",
          "data",
        },
      },
      contextSupport = true,
      insertTextMode = 1,
    }
  )
  return capabilities
end

function M.setup()
  vim.g.orthos_format_on_save = false

  vim.diagnostic.config({
    signs = false,
    underline = true,
    update_in_insert = false,
    virtual_lines = false,
    virtual_text = {
      prefix = "●",
      spacing = 2,
    },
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
    desc = "Attach orthos LSP keymaps",
    callback = function(event)
      attach_keymaps(event.buf)
    end,
  })

  vim.lsp.config("*", {
    capabilities = make_capabilities(),
  })

  vim.lsp.config("basedpyright", {
    cmd = { "basedpyright-langserver", "--stdio" },
    filetypes = { "python" },
    root_markers = {
      "pyproject.toml",
      "pyrightconfig.json",
      "setup.py",
      "setup.cfg",
      "requirements.txt",
      "Pipfile",
      ".git",
    },
    on_attach = function(client, bufnr)
      vim.api.nvim_buf_create_user_command(bufnr, "LspPyrightOrganizeImports", function()
        client:request("workspace/executeCommand", {
          command = "basedpyright.organizeimports",
          arguments = { vim.uri_from_bufnr(bufnr) },
        }, nil, bufnr)
      end, { desc = "Organize Imports" })

      vim.api.nvim_buf_create_user_command(bufnr, "LspPyrightSetPythonPath", function(command)
        basedpyright_set_python_path("basedpyright", command)
      end, {
        desc = "Reconfigure basedpyright with the provided python path",
        nargs = 1,
        complete = "file",
      })
    end,
    settings = {
      basedpyright = {
        analysis = {
          autoSearchPaths = true,
          diagnosticMode = "openFilesOnly",
          useLibraryCodeForTypes = true,
        },
      },
    },
  })

  vim.lsp.config("nil", {
    cmd = { "nil" },
    filetypes = { "nix" },
    root_markers = { "flake.nix", ".git" },
    settings = {
      ["nil"] = {
        nix = {
          flake = {
            autoArchive = true,
          },
        },
      },
    },
  })

  vim.lsp.enable({
    "basedpyright",
    "nil",
  })
end

return M
