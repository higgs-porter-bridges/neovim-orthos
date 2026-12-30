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
        if not should_format_on_save(bufnr) then
          return
        end
        return { lsp_format = "fallback", timeout_ms = 500 }
      end,
      formatters_by_ft = {
        nix = { "nixfmt" },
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
    "nvim-mini/mini.pairs",
    commit = "e332261859814c307e72458222070f84b6d6f4e8",
    pin = true,
    event = "InsertEnter",
    opts = {},
  },
  {
    "nvim-mini/mini.surround",
    commit = "77f376bdebb3440ad13bc40b48062b29bccb7577",
    pin = true,
    event = "VeryLazy",
    opts = {},
  },
  {
    "nvim-lua/plenary.nvim",
    commit = "74b06c6c75e4eeb3108ec01852001636d85a932b",
    pin = true,
    lazy = true,
  },
  {
    "folke/todo-comments.nvim",
    commit = "31e3c38ce9b29781e4422fc0322eb0a21f4e8668",
    pin = true,
    event = { "BufReadPost", "BufNewFile" },
    cmd = { "TodoFzfLua", "TodoQuickFix", "TodoLocList" },
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      {
        "]t",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Next todo comment",
      },
      {
        "[t",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "Previous todo comment",
      },
      { "<leader>fT", "<cmd>TodoFzfLua<CR>", desc = "Todo comments [fzf]" },
    },
    opts = {
      signs = false,
    },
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
    keys = {
      { "<leader>tz", "<cmd>Twilight<CR>", desc = "Toggle scope dimming [Twilight]" },
    },
    opts = {
      dimming = { alpha = 0.25 },
      context = 10,
      treesitter = true,
      expand = { "function", "method", "table", "if_statement" },
    },
  },
  {
    "folke/zen-mode.nvim",
    commit = "8564ce6d29ec7554eb9df578efa882d33b3c23a7",
    pin = true,
    cmd = "ZenMode",
    dependencies = { "folke/twilight.nvim" },
    keys = {
      { "<leader>z", "<cmd>ZenMode<CR>", desc = "Toggle Zen Mode" },
    },
    opts = {
      window = {
        backdrop = 0.92,
        width = 110,
        options = {
          signcolumn = "no",
          cursorline = false,
        },
      },
      plugins = {
        options = {
          enabled = true,
          ruler = false,
          showcmd = false,
          laststatus = 0,
        },
        twilight = { enabled = true },
        gitsigns = { enabled = false },
      },
    },
  },
}
