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
  local name = vim.fn.expand("%:t")
  local ext = vim.fn.expand("%:e")
  local ok, devicons = pcall(require, "nvim-web-devicons")
  if ok then
    local icon = devicons.get_icon(name, ext, { default = true })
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
  local names = {}
  for _, client in ipairs(clients) do
    table.insert(names, client.name)
  end
  return table.concat(names, ", ")
end

local function build_theme(theme)
  local c = theme.colors
  local bar_bg = theme.transparent and "NONE" or c.bg0
  local section = { bg = bar_bg, fg = c.fg2 }
  local mode_block = { a = section, b = section, c = section }
  return {
    normal = mode_block,
    insert = mode_block,
    visual = mode_block,
    replace = mode_block,
    command = mode_block,
    inactive = {
      a = { bg = bar_bg, fg = c.muted },
      b = { bg = bar_bg, fg = c.muted },
      c = { bg = bar_bg, fg = c.muted },
    },
  }
end

return {
  {
    "nvim-lualine/lualine.nvim",
    commit = "221ce6b2d999187044529f49da6554a92f740a96",
    pin = true,
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local theme = require("orthos.palette").get()
      local c = theme.colors
      local bar_bg = theme.transparent and "NONE" or c.bg0
      local pill_bg = c.surface or c.bg2
      local badge_fg = c.bg0 or c.background
      local file_accent = c.red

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
          disabled_filetypes = {
            statusline = { "ministarter" },
          },
        },
        sections = {
          lualine_a = {
            {
              function()
                return ""
              end,
              color = function()
                return { bg = mode_accent(c), fg = badge_fg, gui = "bold" }
              end,
              padding = { left = 1, right = 1 },
            },
            {
              "mode",
              color = function()
                return { bg = pill_bg, fg = mode_accent(c), gui = "bold" }
              end,
              padding = { left = 1, right = 1 },
            },
          },
          lualine_b = {
            gap,
            {
              file_icon,
              cond = has_file,
              color = { bg = file_accent, fg = badge_fg },
              padding = { left = 1, right = 1 },
            },
            {
              "filename",
              cond = has_file,
              path = 0,
              symbols = { modified = " ●", readonly = " ", unnamed = "" },
              color = { bg = pill_bg, fg = file_accent },
              padding = { left = 1, right = 1 },
            },
          },
          lualine_c = {
            {
              "branch",
              icon = "",
              color = { bg = bar_bg, fg = c.secondary or c.fg2 },
              padding = { left = 1, right = 1 },
            },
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
            {
              active_lsp,
              icon = " ",
              color = { bg = bar_bg, fg = c.secondary or c.fg2 },
            },
          },
          lualine_y = {},
          lualine_z = {
            {
              function()
                return ""
              end,
              color = { bg = c.green, fg = badge_fg },
              padding = { left = 1, right = 1 },
            },
            {
              "%l:%c",
              color = { bg = pill_bg, fg = c.green },
              padding = { left = 1, right = 1 },
            },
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
