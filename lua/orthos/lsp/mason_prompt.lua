local M = {}

local SERVERS = {
  bash = { lsp = "bashls", mason = "bash-language-server" },
  sh = { lsp = "bashls", mason = "bash-language-server" },
  c = { lsp = "clangd", mason = "clangd" },
  cpp = { lsp = "clangd", mason = "clangd" },
  css = { lsp = "cssls", mason = "css-lsp" },
  go = { lsp = "gopls", mason = "gopls" },
  haskell = { lsp = "hls", mason = "haskell-language-server" },
  html = { lsp = "html", mason = "html-lsp" },
  javascript = { lsp = "ts_ls", mason = "typescript-language-server" },
  javascriptreact = { lsp = "ts_ls", mason = "typescript-language-server" },
  json = { lsp = "jsonls", mason = "json-lsp" },
  lua = { lsp = "lua_ls", mason = "lua-language-server" },
  odin = { lsp = "ols", mason = "ols" },
  python = { lsp = "basedpyright", mason = "basedpyright" },
  rust = { lsp = "rust_analyzer", mason = "rust-analyzer" },
  toml = { lsp = "taplo", mason = "taplo" },
  typescript = { lsp = "ts_ls", mason = "typescript-language-server" },
  typescriptreact = { lsp = "ts_ls", mason = "typescript-language-server" },
  yaml = { lsp = "yamlls", mason = "yaml-language-server" },
  zig = { lsp = "zls", mason = "zls" },
}

local seen = {}

local function server_in_path(lsp_name)
  local cfg = vim.lsp.config[lsp_name]
  local cmd = cfg and cfg.cmd
  if type(cmd) == "table" and type(cmd[1]) == "string" then
    return vim.fn.executable(cmd[1]) == 1
  end
  return false
end

local function install_via_mason(entry, ft)
  require("lazy").load({ plugins = { "mason.nvim", "mason-lspconfig.nvim" } })
  local registry = require("mason-registry")

  local function run()
    if not registry.has_package(entry.mason) then
      vim.notify("Mason package not found: " .. entry.mason, vim.log.levels.WARN)
      return
    end

    local pkg = registry.get_package(entry.mason)
    if pkg:is_installed() then
      vim.lsp.enable(entry.lsp)
      return
    end

    vim.notify("Installing LSP '" .. entry.lsp .. "' via Mason...")
    pkg:install()
    pkg:once("install:success", vim.schedule_wrap(function()
      vim.notify("Installed LSP '" .. entry.lsp .. "'")
      vim.lsp.enable(entry.lsp)
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == ft then
          vim.api.nvim_exec_autocmds("FileType", { buffer = buf, modeline = false })
        end
      end
    end))
    pkg:once("install:failed", vim.schedule_wrap(function()
      vim.notify("Failed to install LSP '" .. entry.lsp .. "'", vim.log.levels.ERROR)
    end))
  end

  if registry.has_package(entry.mason) then
    run()
  else
    registry.refresh(vim.schedule_wrap(run))
  end
end

local function check_buffer(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return
  end

  local ft = vim.bo[buf].filetype
  local entry = SERVERS[ft]
  if not entry or seen[entry.lsp] then
    return
  end

  if #vim.lsp.get_clients({ bufnr = buf }) > 0 then
    return
  end

  -- If the server is already on PATH (e.g. via a Nix devShell or Mason), enable it quietly.
  if server_in_path(entry.lsp) then
    seen[entry.lsp] = true
    vim.lsp.enable(entry.lsp)
    return
  end

  local mason_bin = vim.fn.stdpath("data") .. "/mason/packages/" .. entry.mason
  if vim.uv.fs_stat(mason_bin) then
    seen[entry.lsp] = true
    vim.lsp.enable(entry.lsp)
    return
  end

  seen[entry.lsp] = true
  require("orthos.ui.prompt").confirm({
    title = " Mason LSP ",
    message = ("Install '%s' for %s?"):format(entry.lsp, ft),
    on_yes = function()
      install_via_mason(entry, ft)
    end,
  })
end

function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("orthos_mason_prompt", { clear = true }),
    callback = function(args)
      vim.schedule(function()
        check_buffer(args.buf)
      end)
    end,
  })
end

return M
