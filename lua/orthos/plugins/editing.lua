local function should_format_on_save(bufnr)
  local buf_setting = vim.b[bufnr].orthos_format_on_save
  if buf_setting ~= nil then
    return buf_setting
  end
  return vim.g.orthos_format_on_save == true
end

return {
  {
    "stevearc/conform.nvim",
    commit = "d016443b1275c990cb7b278777e1129ee403191f",
    pin = true,
    event = { "BufReadPost", "BufNewFile", "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      default_format_opts = {
        lsp_format = "fallback",
      },
      format_on_save = function(bufnr)
        if not should_format_on_save(bufnr) then
          return
        end
        return { lsp_format = "fallback", timeout_ms = 500 }
      end,
      formatters = {
        ["cabal-fmt"] = {
          command = "cabal-fmt",
          args = function(_, ctx)
            return {
              "--indent",
              tostring(vim.bo[ctx.buf].shiftwidth),
              "--inplace",
              "$FILENAME",
            }
          end,
          stdin = false,
        },
        ruff = {
          command = "ruff",
          args = function(_, ctx)
            local style = vim.bo[ctx.buf].expandtab and "'space'" or "'tab'"
            return {
              "format",
              "--config",
              "indent-width = " .. vim.bo[ctx.buf].shiftwidth,
              "--config",
              "format.indent-style = " .. style,
              "--force-exclude",
              "--stdin-filename",
              "$FILENAME",
              "-",
            }
          end,
          range_args = function(_, ctx)
            local style = vim.bo[ctx.buf].expandtab and "'space'" or "'tab'"
            return {
              "format",
              "--config",
              "indent-width = " .. vim.bo[ctx.buf].shiftwidth,
              "--config",
              "format.indent-style = " .. style,
              "--force-exclude",
              "--range",
              string.format(
                "%d:%d-%d:%d",
                ctx.range.start[1],
                ctx.range.start[2] + 1,
                ctx.range["end"][1],
                ctx.range["end"][2] + 1
              ),
              "--stdin-filename",
              "$FILENAME",
              "-",
            }
          end,
          stdin = true,
        },
      },
      formatters_by_ft = {
        cabal = { "cabal-fmt" },
        haskell = { "ormolu" },
        lhaskell = { "ormolu" },
        nix = { "alejandra" },
        python = { "ruff" },
      },
    },
  },
  {
    "nvim-mini/mini.cursorword",
    commit = "fee9913b2a3c236704e1b53b54b0392e5769f20c",
    pin = true,
    opts = {},
  },
  {
    "nvim-mini/mini.starter",
    commit = "6bf56c3c2f964917fbdd208bd5ef9fac1a2a644f",
    pin = true,
    opts = {},
  },
  {
    "nvim-mini/mini.trailspace",
    commit = "50b96b876a3d599d7d61696ba947ac02f890ab74",
    pin = true,
    opts = {},
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    commit = "65734f76783705255d9ede8a6e4692e1572801a5",
    pin = true,
    init = function()
      vim.g.rainbow_delimiters = {}
    end,
  },
  {
    "folke/twilight.nvim",
    commit = "664e752f4a219801265cc3fc18782b457b58c1e1",
    pin = true,
    cmd = { "Twilight", "TwilightEnable", "TwilightDisable" },
    opts = {},
  },
}
