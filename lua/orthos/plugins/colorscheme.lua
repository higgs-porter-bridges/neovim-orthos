local function apply_ui_highlights(theme)
  local c = theme.colors or {}
  local hl = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  local menu_bg = c.bg0 or c.background
  local doc_bg = c.bg0 or c.background
  local accent = c.accent or c.blue
  local on_accent = c.bg0 or c.background
  local fg = c.fg1 or c.foreground
  local muted = c.comment or c.muted

  -- Completion menu & docs (flat borderless NvChad-style)
  hl("BlinkCmpMenu", { bg = menu_bg, fg = fg })
  hl("BlinkCmpMenuBorder", { bg = menu_bg, fg = menu_bg })
  hl("BlinkCmpMenuSelection", { bg = accent, fg = on_accent, bold = true })
  hl("BlinkCmpDoc", { bg = doc_bg, fg = fg })
  hl("BlinkCmpDocBorder", { bg = doc_bg, fg = doc_bg })
  hl("BlinkCmpDocSeparator", { bg = doc_bg, fg = c.bg3 or c.border })
  hl("BlinkCmpLabel", { fg = fg })
  hl("BlinkCmpLabelMatch", { fg = accent, bold = true })
  hl("BlinkCmpLabelDetail", { fg = muted })
  hl("BlinkCmpLabelDescription", { fg = muted })
  hl("BlinkCmpKind", { fg = muted })

  local kind_colors = {
    Function = c.blue,
    Method = c.blue,
    Constructor = c.blue,
    Snippet = c.red,
    Field = c.red,
    Property = c.red,
    Variable = c.magenta,
    Class = c.yellow,
    Interface = c.yellow,
    Struct = c.yellow,
    Module = c.yellow,
    Keyword = c.fg2 or fg,
    Operator = c.cyan,
    Constant = c.orange,
    Value = c.orange,
    Enum = c.orange,
    EnumMember = c.cyan,
    Text = c.green,
    File = c.fg2 or fg,
    Folder = c.blue,
    Color = c.pink,
    Reference = c.cyan,
  }
  for kind, color in pairs(kind_colors) do
    if color then
      hl("BlinkCmpKind" .. kind, { fg = color })
    end
  end

  -- Crisp minimal file tree sidebar
  local tree_bg = theme.transparent and "NONE" or (c.bg0 or c.background)
  hl("NvimTreeNormal", { bg = tree_bg, fg = c.fg2 or fg })
  hl("NvimTreeNormalNC", { bg = tree_bg, fg = c.fg2 or fg })
  hl("NvimTreeEndOfBuffer", { bg = tree_bg, fg = tree_bg })
  hl("NvimTreeWinSeparator", { bg = tree_bg, fg = c.bg2 or c.border })
  hl("NvimTreeIndentMarker", { fg = c.bg3 or c.border })
  hl("NvimTreeCursorLine", { bg = c.bg2 or c.surface })
  hl("NvimTreeRootFolder", { fg = accent, bold = true })
  hl("NvimTreeFolderIcon", { fg = accent })
  hl("NvimTreeFolderName", { fg = fg })
  hl("NvimTreeOpenedFolderName", { fg = accent, bold = true })
end

return {
  {
    "EdenEast/nightfox.nvim",
    commit = "4dacd3f0185a2227bdf3b6c0975a8f0bf87cac9a",
    pin = true,
    lazy = false,
    priority = 1000,
    config = function()
      local theme = require("orthos.palette").get()
      local is_light = theme.polarity == "light"
      local scheme = is_light and "dayfox" or "carbonfox"
      local Shade = require("nightfox.lib.shade")

      local c = theme.colors or {}
      local b = theme.bright or {}

      local pal_override = {
        bg0 = c.bg0 or c.background,
        bg1 = c.bg1 or c.background,
        bg2 = c.bg2 or c.surface,
        bg3 = c.bg3 or c.hover,
        bg4 = c.bg4 or c.border,
        fg0 = c.fg0 or c.foreground,
        fg1 = c.fg1 or c.foreground,
        fg2 = c.fg2 or c.secondary,
        fg3 = c.fg3 or c.muted,
        sel0 = c.sel0 or c.selection,
        sel1 = c.sel1 or c.hover,
        comment = c.comment or c.muted,
      }

      for _, name in ipairs({
        "black",
        "red",
        "green",
        "yellow",
        "blue",
        "magenta",
        "cyan",
        "white",
        "orange",
        "pink",
      }) do
        local base = c[name]
        if base then
          local shade = Shade.new(base, 0.15, -0.15, is_light)
          pal_override[name] = {
            base = shade.base,
            bright = b[name] or shade.bright,
            dim = shade.dim,
          }
        end
      end

      require("nightfox").setup({
        options = {
          transparent = theme.transparent ~= false,
        },
        palettes = {
          [scheme] = pal_override,
        },
      })

      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("orthos_ui_highlights", { clear = true }),
        callback = function()
          apply_ui_highlights(theme)
        end,
      })

      vim.opt.background = is_light and "light" or "dark"
      vim.cmd.colorscheme(scheme)
      apply_ui_highlights(theme)
    end,
  },
}
