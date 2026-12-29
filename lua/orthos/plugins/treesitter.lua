local DEFAULT_PARSERS = {
  "bash",
  "c",
  "cpp",
  "haskell",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "nix",
  "odin",
  "python",
  "query",
  "regex",
  "rust",
  "vim",
  "vimdoc",
  "yaml",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    commit = "0ea9b65612c28ea189430686c57c37df9b0b9551",
    pin = true,
    lazy = false,
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      vim.api.nvim_create_user_command("OrthosInstallParsers", function()
        ts.install(DEFAULT_PARSERS)
      end, { desc = "Install default orthos treesitter parsers" })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("orthos_treesitter", { clear = true }),
        pattern = "*",
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
        end,
      })
    end,
  },
}
