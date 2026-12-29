-- orthos: pure Lua Neovim configuration with optional Nix/themix integration.
local config_dir = vim.env.ORTHOS_CONFIG_DIR
if not config_dir or config_dir == "" then
  local source = debug.getinfo(1, "S").source:sub(2)
  config_dir = vim.fs.dirname(vim.uv.fs_realpath(source) or source)
end

vim.g.orthos_config_dir = config_dir

if not vim.tbl_contains(vim.opt.rtp:get(), config_dir) then
  vim.opt.rtp:prepend(config_dir)
end

require("orthos").setup()
