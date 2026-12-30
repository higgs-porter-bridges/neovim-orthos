local M = {}

local LAZY_COMMIT = "bd97f99410c0297f142a22fed82620876ac78a49" -- v11.17.6

local function read_file(path)
  local file = io.open(path, "rb")
  if not file then
    return nil
  end
  local data = file:read("*a")
  file:close()
  return data
end

local function write_file(path, data)
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local file = io.open(path, "wb")
  if not file then
    return false
  end
  file:write(data)
  file:close()
  return true
end

local function resolve_lockfile(config_dir)
  local bundled = config_dir .. "/lazy-lock.json"
  if vim.uv.fs_access(config_dir, "W") then
    return bundled
  end

  -- Keep a writable mirror in stdpath("state") when config lives in the Nix store.
  local state_lock = vim.fn.stdpath("state") .. "/lazy-lock.json"
  local bundled_data = read_file(bundled)
  if bundled_data and read_file(state_lock) ~= bundled_data then
    write_file(state_lock, bundled_data)
  end
  return state_lock
end

local function bootstrap_lazy()
  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
  if not vim.uv.fs_stat(lazypath) then
    local out = vim.fn.system({
      "git",
      "clone",
      "--filter=blob:none",
      "https://github.com/folke/lazy.nvim.git",
      lazypath,
    })
    if vim.v.shell_error ~= 0 then
      error("orthos: failed to clone lazy.nvim:\n" .. out)
    end

    local checkout = vim.fn.system({
      "git",
      "-C",
      lazypath,
      "checkout",
      "--detach",
      LAZY_COMMIT,
    })
    if vim.v.shell_error ~= 0 then
      error("orthos: failed to checkout lazy.nvim " .. LAZY_COMMIT .. ":\n" .. checkout)
    end
  end

  vim.opt.rtp:prepend(lazypath)
end

function M.setup()
  bootstrap_lazy()

  local config_dir = vim.g.orthos_config_dir or vim.fn.stdpath("config")
  local site_dir = vim.fn.stdpath("data") .. "/site"
  vim.fn.mkdir(site_dir, "p")

  local palette = require("orthos.palette").get()
  local base_scheme = palette.polarity == "light" and "dayfox" or "carbonfox"

  require("lazy").setup({
    spec = {
      { import = "orthos.plugins" },
    },
    lockfile = resolve_lockfile(config_dir),
    defaults = { lazy = false },
    install = {
      missing = true,
      colorscheme = { base_scheme, "habamax" },
    },
    checker = { enabled = false },
    change_detection = { enabled = false, notify = false },
    rocks = { enabled = false },
    ui = { border = "rounded" },
    performance = {
      rtp = {
        reset = true,
        paths = { config_dir, site_dir },
        disabled_plugins = {
          "2html_plugin",
          "getscript",
          "getscriptPlugin",
          "gzip",
          "logipat",
          "matchit",
          "netrw",
          "netrwPlugin",
          "netrwSettings",
          "netrwFileHandlers",
          "rrhelper",
          "tar",
          "tarPlugin",
          "tohtml",
          "tutor",
          "vimball",
          "vimballPlugin",
          "zip",
          "zipPlugin",
        },
      },
    },
  })
end

return M
