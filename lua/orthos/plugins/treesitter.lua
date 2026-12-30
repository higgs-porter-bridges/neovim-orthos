local seen = {}

local function attach(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return false
  end
  if not pcall(vim.treesitter.start, buf) then
    return false
  end

  vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.wo[win][0].foldmethod = "expr"
    vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
  end
  return true
end

local function install_parser(lang, ft)
  vim.notify("Installing treesitter parser '" .. lang .. "'...")
  require("nvim-treesitter").install({ lang }):await(function(err, ok)
    vim.schedule(function()
      if err or not ok then
        vim.notify("Failed to install treesitter parser '" .. lang .. "'", vim.log.levels.ERROR)
        return
      end

      vim.notify("Installed treesitter parser '" .. lang .. "'")
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == ft then
          attach(buf)
        end
      end
    end)
  end)
end

local function on_filetype(buf)
  if not vim.api.nvim_buf_is_valid(buf) or vim.bo[buf].buftype ~= "" then
    return
  end

  if attach(buf) then
    return
  end

  local ft = vim.bo[buf].filetype
  if ft == "" then
    return
  end

  local lang = vim.treesitter.language.get_lang(ft) or ft
  if seen[lang] then
    return
  end

  local parsers = require("nvim-treesitter.parsers")
  if not parsers[lang] then
    return
  end

  seen[lang] = true
  require("orthos.ui.prompt").confirm({
    title = " Treesitter ",
    message = ("Install parser '%s'?"):format(lang),
    on_yes = function()
      install_parser(lang, ft)
    end,
  })
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    commit = "0ea9b65612c28ea189430686c57c37df9b0b9551",
    pin = true,
    lazy = false,
    config = function()
      require("nvim-treesitter").setup({})

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("orthos_treesitter", { clear = true }),
        callback = function(args)
          on_filetype(args.buf)
        end,
      })
    end,
  },
}
