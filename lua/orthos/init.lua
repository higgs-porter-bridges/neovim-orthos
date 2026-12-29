local M = {}

function M.setup()
  require("orthos.options").setup()
  require("orthos.lazy").setup()
  require("orthos.keymaps").setup()
  require("orthos.lsp").setup()
end

return M
