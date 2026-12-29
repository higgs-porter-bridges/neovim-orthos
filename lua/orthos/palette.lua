local M = {}

-- Default Carbonfox palette (2x darker background tones, matching themix/kiri).
local default_theme = {
  name = "carbonfox",
  scheme = "carbonfox",
  polarity = "dark",
  transparent = true,
  colors = {
    bg0 = "#060606",
    bg1 = "#0b0b0b",
    bg2 = "#252525",
    bg3 = "#353535",
    bg4 = "#535353",
    fg0 = "#f9fbff",
    fg1 = "#f2f4f8",
    fg2 = "#b6b8bb",
    fg3 = "#7b7c7e",
    sel0 = "#2a2a2a",
    sel1 = "#525253",
    comment = "#6e6f70",
    black = "#282828",
    red = "#ee5396",
    green = "#25be6a",
    yellow = "#08bdba",
    blue = "#78a9ff",
    magenta = "#be95ff",
    cyan = "#33b1ff",
    white = "#dfdfe0",
    orange = "#3ddbd9",
    pink = "#ff7eb6",
    background = "#0b0b0b",
    foreground = "#f2f4f8",
    surface = "#252525",
    hover = "#353535",
    border = "#535353",
    muted = "#7b7c7e",
    secondary = "#b6b8bb",
    selection = "#2a2a2a",
    accent = "#78a9ff",
  },
  bright = {},
}

local cached = nil

function M.get()
  if cached then
    return cached
  end

  local theme = vim.deepcopy(default_theme)
  local ok, generated = pcall(require, "orthos.theme_generated")
  if ok and type(generated) == "table" then
    theme = vim.tbl_deep_extend("force", theme, generated)
  end

  cached = theme
  return cached
end

return M
