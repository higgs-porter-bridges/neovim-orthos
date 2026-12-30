local M = {}

function M.setup()
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
  end

  -- Editing & movement
  map("v", "J", ":m '>+1<CR>gv=gv", "Move selection down")
  map("v", "K", ":m '<-2<CR>gv=gv", "Move selection up")
  map("n", "J", "mzJ`z", "Join lines keeping cursor")
  map("n", "<C-d>", "<C-d>zz", "Half-page down centered")
  map("n", "<C-u>", "<C-u>zz", "Half-page up centered")
  map("n", "n", "nzzzv", "Next search match centered")
  map("n", "N", "Nzzzv", "Previous search match centered")
  map("n", "<leader>tw", function()
    require("mini.trailspace").trim()
  end, "Trim trailing whitespace")

  -- Navigation & files
  map("t", "<Esc>", "<C-\\><C-n>", "Exit terminal mode")
  map("n", "<C-Space>", "<cmd>bprev<CR>", "Previous buffer")
  map("n", "<leader>e", "<cmd>Oil<CR>", "Open Oil explorer")
  map("n", "<leader>o", "<cmd>update<CR><cmd>source<CR>", "Save and source file")
  map("n", "<leader>w", "<cmd>write<CR>", "Write buffer")
  map("n", "<leader>q", "<cmd>quit<CR>", "Quit window")

  -- System clipboard
  map({ "n", "v", "x" }, "<leader>y", '"+y', "Yank to clipboard")
  map({ "n", "v", "x" }, "<leader>d", '"+d', "Delete to clipboard")
end

return M
