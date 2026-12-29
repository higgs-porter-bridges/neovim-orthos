return {
  {
    "nvim-tree/nvim-web-devicons",
    commit = "1058ecdb7f3b6395dd464b02581ee0e4b1ff44d9",
    pin = true,
    opts = {
      color_icons = true,
      override = {},
    },
  },
  {
    "MunifTanjim/nui.nvim",
    commit = "a2ef3bb6d871dc920af900fd653b8338f3339920",
    pin = true,
    lazy = true,
  },
  {
    "nvim-lualine/lualine.nvim",
    commit = "221ce6b2d999187044529f49da6554a92f740a96",
    pin = true,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      options = {
        section_separators = { left = "", right = "" },
        component_separators = { left = "", right = "" },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = {
          {
            "filename",
            symbols = {
              modified = " ",
              readonly = " ",
            },
          },
        },
        lualine_x = {
          {
            function()
              local buf_ft = vim.bo.filetype
              local excluded = {
                TelescopePrompt = true,
                oil = true,
                ministarter = true,
              }
              if excluded[buf_ft] then
                return ""
              end
              local clients = vim.lsp.get_clients({ bufnr = vim.api.nvim_get_current_buf() })
              if vim.tbl_isempty(clients) then
                return ""
              end
              local names = {}
              for _, client in ipairs(clients) do
                table.insert(names, client.name)
              end
              return table.concat(names, ", ")
            end,
            icon = " ",
          },
          "filetype",
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },
  {
    "folke/noice.nvim",
    commit = "7bfd942445fb63089b59f97ca487d605e715f155",
    pin = true,
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
    },
    opts = {
      format = {
        cmdline = { icon = "", lang = "vim", pattern = "^:" },
        filter = { icon = "", lang = "bash", pattern = "^:%s*!" },
        help = { icon = "󰋖", pattern = "^:%s*he?l?p?%s+" },
        lua = { icon = "", lang = "lua", pattern = "^:%s*lua%s+" },
        search_down = { icon = " ", kind = "search", lang = "regex", pattern = "^/" },
        search_up = { icon = " ", kind = "search", lang = "regex", pattern = "^%?" },
      },
      lsp = {
        override = {
          ["cmp.entry.get_documentation"] = false,
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
        signature = {
          enabled = false,
        },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        inc_rename = false,
        long_message_to_split = true,
        lsp_doc_border = false,
      },
      routes = {
        {
          filter = {
            event = "msg_show",
            kind = "",
            find = "written",
          },
          opts = { skip = true },
        },
      },
    },
  },
}
