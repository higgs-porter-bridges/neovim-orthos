local function active_lsp()
  local ignored = { oil = true, ministarter = true, fzf = true }
  if ignored[vim.bo.filetype] then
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

return {
  {
    "nvim-tree/nvim-web-devicons",
    commit = "1058ecdb7f3b6395dd464b02581ee0e4b1ff44d9",
    pin = true,
    opts = { color_icons = true },
  },
  {
    "nvim-lualine/lualine.nvim",
    commit = "221ce6b2d999187044529f49da6554a92f740a96",
    pin = true,
    dependencies = { "nvim-tree/nvim-web-devicons" },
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
            symbols = { modified = " ", readonly = " " },
          },
        },
        lualine_x = {
          { active_lsp, icon = " " },
          "filetype",
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },
}
