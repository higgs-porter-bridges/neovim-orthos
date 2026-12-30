local M = {}

function M.setup()
  require("orthos.core.options").setup()
  require("orthos.core.lazy").setup()
  require("orthos.core.keymaps").setup()
  require("orthos.lsp").setup()
end

return M
