local ANSI_COLORS = {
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
}

local function build_palette(theme, is_light)
  local Shade = require("nightfox.lib.shade")
  local c = theme.colors or {}
  local b = theme.bright or {}

  local palette = {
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

  for _, name in ipairs(ANSI_COLORS) do
    local base = c[name]
    if base then
      local shade = Shade.new(base, 0.15, -0.15, is_light)
      palette[name] = {
        base = shade.base,
        bright = b[name] or shade.bright,
        dim = shade.dim,
      }
    end
  end

  return palette
end

return {
  {
    "EdenEast/nightfox.nvim",
    commit = "4dacd3f0185a2227bdf3b6c0975a8f0bf87cac9a",
    pin = true,
    lazy = false,
    priority = 1000,
    config = function()
      local theme = require("orthos.theme.palette").get()
      local highlights = require("orthos.theme.highlights")
      local is_light = theme.polarity == "light"
      local scheme = is_light and "dayfox" or "carbonfox"

      require("nightfox").setup({
        options = { transparent = theme.transparent ~= false },
        palettes = { [scheme] = build_palette(theme, is_light) },
      })

      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("orthos_ui_highlights", { clear = true }),
        callback = function()
          highlights.apply(theme)
        end,
      })

      vim.opt.background = is_light and "light" or "dark"
      vim.cmd.colorscheme(scheme)
      highlights.apply(theme)
    end,
  },
}
