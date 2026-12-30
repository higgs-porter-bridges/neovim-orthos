local function mode_accent(c)
  local map = {
    n = c.blue,
    i = c.green,
    v = c.magenta,
    V = c.magenta,
    ["\22"] = c.magenta,
    c = c.yellow,
    R = c.red,
    t = c.cyan,
  }
  return map[vim.fn.mode(1):sub(1, 1)] or c.accent or c.blue
end

local function has_file()
  return vim.bo.buftype == "" and vim.fn.expand("%:t") ~= ""
end

local function file_icon()
  local ok, devicons = pcall(require, "nvim-web-devicons")
  if ok then
    local icon = devicons.get_icon(vim.fn.expand("%:t"), vim.fn.expand("%:e"), { default = true })
    if icon then
      return icon
    end
  end
  return "󰈚"
end

local function active_lsp()
  if vim.bo.buftype ~= "" then
    return ""
  end
  local clients = vim.lsp.get_clients({ bufnr = vim.api.nvim_get_current_buf() })
  if #clients == 0 then
    return ""
  end
  return table.concat(
    vim.tbl_map(function(client)
      return client.name
    end, clients),
    ", "
  )
end

local function build_theme(theme)
  local c = theme.colors
  local bar_bg = theme.transparent and "NONE" or (c.bg1 or c.background)
  local active = { a = { bg = bar_bg, fg = c.fg2 }, b = { bg = bar_bg, fg = c.fg2 }, c = { bg = bar_bg, fg = c.fg2 } }
  local inactive = { a = { bg = bar_bg, fg = c.muted }, b = { bg = bar_bg, fg = c.muted }, c = { bg = bar_bg, fg = c.muted } }
  return {
    normal = active,
    insert = active,
    visual = active,
    replace = active,
    command = active,
    inactive = inactive,
  }
end

return {
  {
    "nvim-lualine/lualine.nvim",
    commit = "221ce6b2d999187044529f49da6554a92f740a96",
    pin = true,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local theme = require("orthos.theme.palette").get()
      local c = theme.colors
      local bar_bg = theme.transparent and "NONE" or (c.bg1 or c.background)
      local pill_bg = c.surface or c.bg2
      local badge_fg = c.bg0 or c.background
      local pad = { left = 1, right = 1 }

      local gap = {
        function()
          return " "
        end,
        color = { bg = bar_bg },
        padding = 0,
      }

      require("lualine").setup({
        options = {
          theme = build_theme(theme),
          globalstatus = true,
          section_separators = { left = "", right = "" },
          component_separators = { left = "", right = "" },
          disabled_filetypes = { statusline = { "ministarter" } },
        },
        sections = {
          lualine_a = {
            gap,
            {
              function()
                return ""
              end,
              color = function()
                return { bg = mode_accent(c), fg = badge_fg, gui = "bold" }
              end,
              padding = pad,
            },
            {
              "mode",
              color = function()
                return { bg = pill_bg, fg = mode_accent(c), gui = "bold" }
              end,
              padding = pad,
            },
          },
          lualine_b = {
            gap,
            { file_icon, cond = has_file, color = { bg = c.red, fg = badge_fg }, padding = pad },
            {
              "filename",
              cond = has_file,
              path = 0,
              symbols = { modified = " ●", readonly = " ", unnamed = "" },
              color = { bg = pill_bg, fg = c.red },
              padding = pad,
            },
          },
          lualine_c = {
            { "branch", icon = "", color = { bg = bar_bg, fg = c.secondary or c.fg2 }, padding = pad },
            {
              "diff",
              colored = false,
              symbols = { added = " ", modified = " ", removed = " " },
              color = { bg = bar_bg, fg = c.muted or c.fg3 },
              padding = { left = 0, right = 1 },
            },
          },
          lualine_x = {
            {
              "diagnostics",
              symbols = { error = " ", warn = " ", info = " ", hint = "󰌵 " },
              color = { bg = bar_bg },
            },
            { active_lsp, icon = " ", color = { bg = bar_bg, fg = c.secondary or c.fg2 } },
          },
          lualine_y = {},
          lualine_z = {
            {
              function()
                return ""
              end,
              color = { bg = c.green, fg = badge_fg },
              padding = pad,
            },
            { "%l:%c", color = { bg = pill_bg, fg = c.green }, padding = pad },
            gap,
          },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { "filename" },
          lualine_x = { "location" },
          lualine_y = {},
          lualine_z = {},
        },
      })
    end,
  },
}
