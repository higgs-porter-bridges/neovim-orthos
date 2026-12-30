local M = {}

local function kind_colors(c, fg)
  return {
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
end

function M.apply(theme)
  local c = theme.colors or {}
  local hl = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  local menu_bg = c.bg0 or c.background
  local accent = c.accent or c.blue
  local on_accent = c.bg0 or c.background
  local fg = c.fg1 or c.foreground
  local muted = c.comment or c.muted

  -- Flat borderless completion menu & docs
  hl("BlinkCmpMenu", { bg = menu_bg, fg = fg })
  hl("BlinkCmpMenuBorder", { bg = menu_bg, fg = menu_bg })
  hl("BlinkCmpMenuSelection", { bg = accent, fg = on_accent, bold = true })
  hl("BlinkCmpDoc", { bg = menu_bg, fg = fg })
  hl("BlinkCmpDocBorder", { bg = menu_bg, fg = menu_bg })
  hl("BlinkCmpDocSeparator", { bg = menu_bg, fg = c.bg3 or c.border })
  hl("BlinkCmpLabel", { fg = fg })
  hl("BlinkCmpLabelMatch", { fg = accent, bold = true })
  hl("BlinkCmpLabelDetail", { fg = muted })
  hl("BlinkCmpLabelDescription", { fg = muted })
  hl("BlinkCmpKind", { fg = muted })

  for kind, color in pairs(kind_colors(c, fg)) do
    if color then
      hl("BlinkCmpKind" .. kind, { fg = color })
    end
  end

  -- Statusline & command area match the editor background
  local editor_bg = theme.transparent and "NONE" or (c.bg1 or c.background)
  hl("StatusLine", { bg = editor_bg, fg = c.fg2 or fg })
  hl("StatusLineNC", { bg = editor_bg, fg = muted })
  hl("MsgArea", { bg = editor_bg, fg = fg })

  -- Minimal file tree sidebar
  local tree_bg = editor_bg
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

  -- Borderless NvChad-style fzf-lua picker
  local fzf_bg = theme.transparent and "NONE" or (c.bg0 or c.background)
  hl("FzfLuaNormal", { bg = fzf_bg, fg = fg })
  hl("FzfLuaBorder", { bg = fzf_bg, fg = fzf_bg })
  hl("FzfLuaTitle", { bg = c.red, fg = on_accent, bold = true })
  hl("FzfLuaPreviewNormal", { bg = fzf_bg, fg = fg })
  hl("FzfLuaPreviewBorder", { bg = fzf_bg, fg = fzf_bg })
  hl("FzfLuaPreviewTitle", { bg = c.green, fg = on_accent, bold = true })
  hl("FzfLuaPrompt", { fg = c.red })
  hl("FzfLuaSelection", { bg = c.surface or c.bg2, fg = c.fg0 or fg, bold = true })
  hl("FzfLuaPointer", { fg = c.red })
  hl("FzfLuaInfo", { fg = muted })
end

return M
