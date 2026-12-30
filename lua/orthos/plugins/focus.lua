return {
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
    opts = { signs = false },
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
        options = { signcolumn = "no", cursorline = false },
      },
      plugins = {
        options = { enabled = true, ruler = false, showcmd = false, laststatus = 0 },
        twilight = { enabled = true },
        gitsigns = { enabled = false },
      },
    },
  },
}
