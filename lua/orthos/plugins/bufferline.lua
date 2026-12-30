return {
  {
    "akinsho/bufferline.nvim",
    commit = "655133c3b4c3e5e05ec549b9f8cc2894ac6f51b3",
    pin = true,
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<S-h>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer tab" },
      { "<S-l>", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer tab" },
      { "<leader>x", "<cmd>bdelete<CR>", desc = "Close buffer" },
      { "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Pin buffer tab" },
      { "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", desc = "Close other buffers" },
    },
    config = function()
      local theme = require("orthos.theme.palette").get()
      local c = theme.colors
      local fill_bg = theme.transparent and "NONE" or (c.bg1 or c.background)
      local tab_bg = theme.transparent and "NONE" or (c.bg1 or c.background)
      local active_bg = c.surface or c.bg2
      local accent = c.accent or c.blue

      require("bufferline").setup({
        options = {
          mode = "buffers",
          themable = true,
          numbers = "none",
          close_command = "bdelete! %d",
          right_mouse_command = "bdelete! %d",
          indicator = { style = "icon", icon = "▎" },
          buffer_close_icon = "󰅖",
          modified_icon = "●",
          close_icon = "",
          left_trunc_marker = "",
          right_trunc_marker = "",
          max_name_length = 22,
          tab_size = 18,
          diagnostics = "nvim_lsp",
          show_buffer_icons = true,
          show_buffer_close_icons = true,
          show_close_icon = false,
          show_tab_indicators = false,
          separator_style = { "", "" },
          always_show_bufferline = false,
          offsets = {
            {
              filetype = "NvimTree",
              text = "Explorer",
              text_align = "left",
              separator = false,
            },
          },
        },
        highlights = {
          fill = { bg = fill_bg },
          background = { bg = tab_bg, fg = c.muted },
          buffer_visible = { bg = tab_bg, fg = c.secondary },
          buffer_selected = { bg = active_bg, fg = c.fg0 or c.foreground, bold = true, italic = false },
          indicator_selected = { bg = active_bg, fg = accent },
          indicator_visible = { bg = tab_bg, fg = tab_bg },
          separator = { bg = tab_bg, fg = fill_bg },
          separator_selected = { bg = active_bg, fg = fill_bg },
          separator_visible = { bg = tab_bg, fg = fill_bg },
          close_button = { bg = tab_bg, fg = c.muted },
          close_button_visible = { bg = tab_bg, fg = c.secondary },
          close_button_selected = { bg = active_bg, fg = c.fg2 or c.foreground },
          modified = { bg = tab_bg, fg = c.yellow },
          modified_visible = { bg = tab_bg, fg = c.yellow },
          modified_selected = { bg = active_bg, fg = c.yellow },
          duplicate = { bg = tab_bg, fg = c.muted, italic = true },
          duplicate_visible = { bg = tab_bg, fg = c.muted, italic = true },
          duplicate_selected = { bg = active_bg, fg = c.secondary, italic = true },
          offset_separator = { bg = fill_bg, fg = c.bg2 or c.border },
        },
      })
    end,
  },
}
