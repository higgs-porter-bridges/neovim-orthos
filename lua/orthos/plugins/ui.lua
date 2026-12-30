return {
  {
    "nvim-tree/nvim-web-devicons",
    commit = "1058ecdb7f3b6395dd464b02581ee0e4b1ff44d9",
    pin = true,
    opts = { color_icons = true },
  },
  {
    "folke/which-key.nvim",
    commit = "3aab2147e74890957785941f0c1ad87d0a44c15a",
    pin = true,
    event = "VeryLazy",
    opts = {
      preset = "helix",
      delay = 350,
      icons = {
        mappings = true,
      },
      win = {
        border = "rounded",
      },
      spec = {
        { "<leader>b", group = "Buffer" },
        { "<leader>f", group = "Find" },
        { "<leader>fl", group = "LSP" },
        { "<leader>fv", group = "Git" },
        { "<leader>h", group = "Git Hunks" },
        { "<leader>l", group = "LSP" },
        { "<leader>lg", group = "Goto" },
        { "<leader>lw", group = "Workspace" },
        { "<leader>t", group = "Toggle" },
      },
    },
  },
}
