local M = {}

local LAZY_COMMIT = "bd97f99410c0297f142a22fed82620876ac78a49" -- v11.17.6

local function read_file(path)
  local f = io.open(path, "rb")
  if not f then
    return nil
  end
  local data = f:read("*a")
  f:close()
  return data
end

local function write_file(path, data)
  vim.fn.mkdir(vim.fs.dirname(path), "p")
  local f = io.open(path, "wb")
  if not f then
    return false
  end
  f:write(data)
  f:close()
  return true
end

local function resolve_lockfile(config_dir)
  local bundled = config_dir .. "/lazy-lock.json"
  if vim.uv.fs_access(config_dir, "W") then
    return bundled
  end

  -- When running from a read-only Nix store path, mirror the repo lockfile into
  -- stdpath("state") so lazy.nvim can read and maintain a writable lockfile.
  local state_lock = vim.fn.stdpath("state") .. "/lazy-lock.json"
  local bundled_data = read_file(bundled)
  if bundled_data then
    local state_data = read_file(state_lock)
    if state_data ~= bundled_data then
      write_file(state_lock, bundled_data)
    end
  end
  return state_lock
end

local function bootstrap_lazy()
  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
  if not vim.uv.fs_stat(lazypath) then
    local clone_out = vim.fn.system({
      "git",
      "clone",
      "--filter=blob:none",
      "https://github.com/folke/lazy.nvim.git",
      lazypath,
    })
    if vim.v.shell_error ~= 0 then
      error("orthos: failed to clone lazy.nvim:\n" .. clone_out)
    end

    local checkout_out = vim.fn.system({
      "git",
      "-C",
      lazypath,
      "checkout",
      "--detach",
      LAZY_COMMIT,
    })
    if vim.v.shell_error ~= 0 then
      error("orthos: failed to checkout pinned lazy.nvim commit " .. LAZY_COMMIT .. ":\n" .. checkout_out)
    end
  end
  vim.opt.rtp:prepend(lazypath)
end

function M.ensure_native_link(src, dst)
  if not src or src == "" or not vim.uv.fs_stat(src) then
    return false
  end

  vim.fn.mkdir(vim.fs.dirname(dst), "p")
  local stat = vim.uv.fs_lstat(dst)
  if stat then
    if stat.type == "link" and vim.uv.fs_readlink(dst) == src then
      return true
    end
    vim.uv.fs_unlink(dst)
  end

  local ok = vim.uv.fs_symlink(src, dst)
  return ok ~= nil
end

function M.setup()
  bootstrap_lazy()

  local config_dir = vim.g.orthos_config_dir or vim.fn.stdpath("config")
  local palette = require("orthos.palette").get()
  local base_scheme = palette.polarity == "light" and "dayfox" or "carbonfox"

  local extra_rtp_paths = { config_dir }
  local ts_parsers = vim.env.ORTHOS_TS_PARSERS
  if ts_parsers and ts_parsers ~= "" and vim.uv.fs_stat(ts_parsers) then
    table.insert(extra_rtp_paths, ts_parsers)
  end

  require("lazy").setup({
    spec = {
      { import = "orthos.plugins" },
    },
    lockfile = resolve_lockfile(config_dir),
    defaults = {
      lazy = false,
    },
    install = {
      missing = true,
      colorscheme = { base_scheme, "habamax" },
    },
    checker = {
      enabled = false,
    },
    change_detection = {
      enabled = false,
      notify = false,
    },
    rocks = {
      enabled = false,
    },
    ui = {
      border = "rounded",
    },
    performance = {
      rtp = {
        reset = true,
        paths = extra_rtp_paths,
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
