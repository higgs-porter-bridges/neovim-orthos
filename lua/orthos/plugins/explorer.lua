return {
  {
    "nvim-tree/nvim-tree.lua",
    commit = "12d3a7d657a188177cba6009ce9537401b75c1c6",
    pin = true,
    cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeClose", "NvimTreeFocus", "NvimTreeFindFile" },
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<C-n>", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
      { "<leader>E", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
    },
    opts = {
      hijack_netrw = true,
      hijack_directories = { enable = false },
      sync_root_with_cwd = true,
      respect_buf_cwd = true,
      update_focused_file = { enable = true },
      view = {
        side = "left",
        width = 30,
        preserve_window_proportions = true,
      },
      renderer = {
        root_folder_label = false,
        highlight_git = "name",
        indent_width = 2,
        indent_markers = {
          enable = true,
          icons = { corner = "└", edge = "│", item = "│", none = " " },
        },
        icons = {
          show = { file = true, folder = true, folder_arrow = true, git = false },
          glyphs = {
            folder = {
              arrow_closed = "",
              arrow_open = "",
              default = "",
              open = "",
              empty = "",
              empty_open = "",
            },
          },
        },
      },
      git = { enable = true, ignore = false },
      filters = { dotfiles = false },
      actions = { open_file = { resize_window = true } },
    },
  },
  {
    "stevearc/oil.nvim",
    commit = "4111fbea7a68b1f64527f3e531f78be895b286ee",
    pin = true,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {},
  },
}
