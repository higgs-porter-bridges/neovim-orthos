return {
  {
    "nvim-tree/nvim-tree.lua",
    commit = "12d3a7d657a188177cba6009ce9537401b75c1c6",
    pin = true,
    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile" },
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
          show = {
            file = true,
            folder = true,
            folder_arrow = true,
            git = false,
          },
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
      git = {
        enable = true,
        ignore = false,
      },
      filters = {
        dotfiles = false,
      },
      actions = {
        open_file = { resize_window = true },
      },
    },
  },
  {
    "stevearc/oil.nvim",
    commit = "4111fbea7a68b1f64527f3e531f78be895b286ee",
    pin = true,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {},
  },
  {
    "MagicDuck/grug-far.nvim",
    commit = "2ae674a4e8decb5f5eee099d573fa551e8761f6b",
    pin = true,
    cmd = { "GrugFar", "GrugFarWithin" },
    opts = {},
  },
  {
    "ibhagwan/fzf-lua",
    commit = "14d424a8b8a1deae8fa85f2c19c75a01a09b9cb8",
    pin = true,
    cmd = "FzfLua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>ff", "<cmd>FzfLua files<CR>", desc = "Find files [fzf]" },
      { "<leader>fg", "<cmd>FzfLua live_grep<CR>", desc = "Live grep [fzf]" },
      { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "Buffers [fzf]" },
      { "<leader>fh", "<cmd>FzfLua helptags<CR>", desc = "Help tags [fzf]" },
      { "<leader>ft", "<cmd>FzfLua builtin<CR>", desc = "Pickers [fzf]" },
      { "<leader>fr", "<cmd>FzfLua resume<CR>", desc = "Resume previous search [fzf]" },
      { "<C-p>", "<cmd>FzfLua git_files<CR>", desc = "Git files [fzf]" },
      { "<leader>fs", "<cmd>FzfLua git_status<CR>", desc = "Git status [fzf]" },
      { "<leader>fvcw", "<cmd>FzfLua git_commits<CR>", desc = "Git commits [fzf]" },
      { "<leader>fvcb", "<cmd>FzfLua git_bcommits<CR>", desc = "Git buffer commits [fzf]" },
      { "<leader>fvb", "<cmd>FzfLua git_branches<CR>", desc = "Git branches [fzf]" },
      { "<leader>fvx", "<cmd>FzfLua git_stash<CR>", desc = "Git stash [fzf]" },
      { "<leader>flsb", "<cmd>FzfLua lsp_document_symbols<CR>", desc = "LSP document symbols [fzf]" },
      { "<leader>flsw", "<cmd>FzfLua lsp_workspace_symbols<CR>", desc = "LSP workspace symbols [fzf]" },
      { "<leader>flr", "<cmd>FzfLua lsp_references<CR>", desc = "LSP references [fzf]" },
      { "<leader>fli", "<cmd>FzfLua lsp_implementations<CR>", desc = "LSP implementations [fzf]" },
      { "<leader>flD", "<cmd>FzfLua lsp_definitions<CR>", desc = "LSP definitions [fzf]" },
      { "<leader>flt", "<cmd>FzfLua lsp_typedefs<CR>", desc = "LSP type definitions [fzf]" },
      { "<leader>fld", "<cmd>FzfLua diagnostics_document<CR>", desc = "Diagnostics [fzf]" },
    },
    opts = {
      winopts = {
        height = 0.8,
        width = 0.8,
        border = "rounded",
        preview = { horizontal = "right:55%" },
      },
      files = {
        rg_opts = "--color=never --files --hidden --follow -g '!.git'",
      },
      grep = {
        rg_opts = "--column --line-number --no-heading --color=always --smart-case --hidden -g '!.git'",
      },
    },
  },
}
