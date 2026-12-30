local function gs(method, ...)
  local args = { ... }
  return function()
    require("gitsigns")[method](unpack(args))
  end
end

local function nav_hunk(key, method)
  return function()
    if vim.wo.diff then
      return key
    end
    vim.schedule(function()
      require("gitsigns")[method]()
    end)
    return "<Ignore>"
  end
end

local function visual_hunk(method)
  return function()
    require("gitsigns")[method]({ vim.fn.line("."), vim.fn.line("v") })
  end
end

return {
  {
    "lewis6991/gitsigns.nvim",
    commit = "af9d944f1975414b5642cc189fb80af65f04d547",
    pin = true,
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "Gitsigns" },
    keys = {
      { "]c", nav_hunk("]c", "next_hunk"), expr = true, desc = "Next hunk [Gitsigns]" },
      { "[c", nav_hunk("[c", "prev_hunk"), expr = true, desc = "Previous hunk [Gitsigns]" },
      { "<leader>hs", gs("stage_hunk"), desc = "Stage hunk [Gitsigns]" },
      { "<leader>hr", gs("reset_hunk"), desc = "Reset hunk [Gitsigns]" },
      { "<leader>hs", visual_hunk("stage_hunk"), mode = "v", desc = "Stage hunk [Gitsigns]" },
      { "<leader>hr", visual_hunk("reset_hunk"), mode = "v", desc = "Reset hunk [Gitsigns]" },
      { "<leader>hu", gs("undo_stage_hunk"), desc = "Undo stage hunk [Gitsigns]" },
      { "<leader>hS", gs("stage_buffer"), desc = "Stage buffer [Gitsigns]" },
      { "<leader>hR", gs("reset_buffer"), desc = "Reset buffer [Gitsigns]" },
      { "<leader>hP", gs("preview_hunk"), desc = "Preview hunk [Gitsigns]" },
      { "<leader>hb", gs("blame_line", { full = true }), desc = "Blame line [Gitsigns]" },
      { "<leader>tb", gs("toggle_current_line_blame"), desc = "Toggle blame [Gitsigns]" },
      { "<leader>hd", gs("diffthis"), desc = "Diff this [Gitsigns]" },
      { "<leader>hD", gs("diffthis", "~"), desc = "Diff project [Gitsigns]" },
      { "<leader>td", gs("toggle_deleted"), desc = "Toggle deleted [Gitsigns]" },
    },
    opts = {},
  },
  {
    "sindrets/diffview.nvim",
    commit = "4516612fe98ff56ae0415a259ff6361a89419b0a",
    pin = true,
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewToggleFiles",
      "DiffviewFocusFiles",
      "DiffviewRefresh",
      "DiffviewFileHistory",
      "DiffviewLog",
    },
    opts = {},
  },
}
