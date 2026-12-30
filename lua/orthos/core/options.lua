local M = {}

function M.setup()
  local theme = require("orthos.theme.palette").get()

  vim.g.editorconfig = true
  vim.g.mapleader = " "
  vim.g.maplocalleader = ","

  vim.filetype.add({
    extension = { mdx = "markdown" },
  })

  local undodir = vim.fn.stdpath("state") .. "/undo"
  if vim.fn.isdirectory(undodir) == 0 then
    vim.fn.mkdir(undodir, "p")
  end

  local opts = {
    autoindent = true,
    autoread = true,
    background = theme.polarity == "light" and "light" or "dark",
    backup = false,
    clipboard = "unnamedplus",
    cmdheight = 1,
    cursorline = true,
    cursorlineopt = "line",
    errorbells = false,
    expandtab = true,
    foldlevel = 99,
    foldlevelstart = 99,
    hidden = true,
    hlsearch = true,
    ignorecase = true,
    inccommand = "split",
    incsearch = true,
    list = true,
    mouse = "v",
    number = true,
    relativenumber = true,
    shiftwidth = 4,
    showmatch = true,
    showmode = false,
    signcolumn = "yes",
    smartcase = false,
    smartindent = true,
    smarttab = false,
    softtabstop = 4,
    splitbelow = true,
    splitkeep = "screen",
    splitright = true,
    startofline = false,
    swapfile = false,
    tabstop = 4,
    termguicolors = true,
    timeoutlen = 500,
    undodir = undodir,
    undofile = true,
    updatetime = 300,
    visualbell = false,
    wildmode = "longest,list",
    winborder = "rounded",
    wrap = false,
    writebackup = false,
  }

  for name, value in pairs(opts) do
    vim.opt[name] = value
  end
end

return M
