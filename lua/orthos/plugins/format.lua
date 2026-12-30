local function should_format_on_save(bufnr)
  local buf_setting = vim.b[bufnr].orthos_format_on_save
  if buf_setting ~= nil then
    return buf_setting
  end
  return vim.g.orthos_format_on_save ~= false
end

return {
  {
    "stevearc/conform.nvim",
    commit = "d016443b1275c990cb7b278777e1129ee403191f",
    pin = true,
    event = { "BufReadPost", "BufNewFile", "BufWritePre" },
    cmd = { "ConformInfo" },
    init = function()
      vim.g.orthos_format_on_save = true
    end,
    opts = {
      default_format_opts = { lsp_format = "fallback" },
      format_on_save = function(bufnr)
        if should_format_on_save(bufnr) then
          return { lsp_format = "fallback", timeout_ms = 500 }
        end
      end,
      formatters_by_ft = {
        nix = { "nixfmt" },
      },
    },
  },
}
