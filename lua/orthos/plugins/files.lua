local function link_fzf_native(plugin_dir)
  local nix_lib = vim.env.ORTHOS_FZF_LIB
  if not nix_lib or nix_lib == "" then
    return false
  end
  return require("orthos.lazy").ensure_native_link(nix_lib, plugin_dir .. "/build/libfzf.so")
end

return {
  {
    "stevearc/oil.nvim",
    commit = "4111fbea7a68b1f64527f3e531f78be895b286ee",
    pin = true,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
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
    "nvim-lua/plenary.nvim",
    commit = "74b06c6c75e4eeb3108ec01852001636d85a932b",
    pin = true,
    lazy = true,
  },
  {
    "nvim-telescope/telescope-fzf-native.nvim",
    commit = "b25b749b9db64d375d782094e2b9dce53ad53a40",
    pin = true,
    lazy = true,
    build = function(plugin)
      if link_fzf_native(plugin.dir) then
        return
      end
      local out = vim.fn.system({ "make", "-C", plugin.dir })
      if vim.v.shell_error ~= 0 then
        vim.notify("telescope-fzf-native build failed:\n" .. out, vim.log.levels.WARN)
      end
    end,
    config = function(plugin)
      link_fzf_native(plugin.dir)
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    commit = "1e1bab730218eaf97fce743be3f56e51075928ac",
    pin = true,
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-fzf-native.nvim",
    },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Find files [Telescope]" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Live grep [Telescope]" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Buffers [Telescope]" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Help tags [Telescope]" },
      { "<leader>ft", "<cmd>Telescope<CR>", desc = "Open [Telescope]" },
      { "<leader>fr", "<cmd>Telescope resume<CR>", desc = "Resume previous search [Telescope]" },
      { "<C-p>", "<cmd>Telescope git_files<CR>", desc = "Git files [Telescope]" },
      { "<leader>fs", "<cmd>Telescope git_status<CR>", desc = "Git status [Telescope]" },
      { "<leader>fvcw", "<cmd>Telescope git_commits<CR>", desc = "Git commits [Telescope]" },
      { "<leader>fvcb", "<cmd>Telescope git_bcommits<CR>", desc = "Git buffer commits [Telescope]" },
      { "<leader>fvb", "<cmd>Telescope git_branches<CR>", desc = "Git branches [Telescope]" },
      { "<leader>fvx", "<cmd>Telescope git_stash<CR>", desc = "Git stash [Telescope]" },
      { "<leader>flsb", "<cmd>Telescope lsp_document_symbols<CR>", desc = "LSP document symbols [Telescope]" },
      { "<leader>flsw", "<cmd>Telescope lsp_workspace_symbols<CR>", desc = "LSP workspace symbols [Telescope]" },
      { "<leader>flr", "<cmd>Telescope lsp_references<CR>", desc = "LSP references [Telescope]" },
      { "<leader>fli", "<cmd>Telescope lsp_implementations<CR>", desc = "LSP implementations [Telescope]" },
      { "<leader>flD", "<cmd>Telescope lsp_definitions<CR>", desc = "LSP definitions [Telescope]" },
      { "<leader>flt", "<cmd>Telescope lsp_type_definitions<CR>", desc = "LSP type definitions [Telescope]" },
      { "<leader>fld", "<cmd>Telescope diagnostics<CR>", desc = "Diagnostics [Telescope]" },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        defaults = {
          color_devicons = false,
          entry_prefix = "  ",
          file_ignore_patterns = {},
          initial_mode = "insert",
          layout_config = {
            height = 0.8,
            width = 0.8,
            preview_cutoff = 120,
            horizontal = {
              preview_width = 0.55,
              prompt_position = "top",
            },
            vertical = {
              mirror = false,
            },
          },
          layout_strategy = "horizontal",
          path_display = { "absolute" },
          prompt_prefix = "     ",
          selection_caret = "  ",
          selection_strategy = "reset",
          set_env = { COLORTERM = "truecolor" },
          sorting_strategy = "ascending",
          vimgrep_arguments = {
            "rg",
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
            "--smart-case",
            "--hidden",
            "--no-ignore",
          },
          winblend = 0,
        },
        pickers = {
          find_files = {
            find_command = {
              "rg",
              "--files",
              "--hidden",
              "-g",
              "!.git",
            },
          },
        },
      })

      pcall(telescope.load_extension, "fzf")
      pcall(telescope.load_extension, "noice")
    end,
  },
}
