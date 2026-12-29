return {
  {
    "lewis6991/gitsigns.nvim",
    commit = "af9d944f1975414b5642cc189fb80af65f04d547",
    pin = true,
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "Gitsigns" },
    keys = {
      {
        "]c",
        function()
          if vim.wo.diff then
            return "]c"
          end
          vim.schedule(function()
            require("gitsigns").next_hunk()
          end)
          return "<Ignore>"
        end,
        expr = true,
        desc = "Next hunk [Gitsigns]",
      },
      {
        "[c",
        function()
          if vim.wo.diff then
            return "[c"
          end
          vim.schedule(function()
            require("gitsigns").prev_hunk()
          end)
          return "<Ignore>"
        end,
        expr = true,
        desc = "Previous hunk [Gitsigns]",
      },
      { "<leader>hs", function() require("gitsigns").stage_hunk() end, desc = "Stage hunk [Gitsigns]" },
      { "<leader>hr", function() require("gitsigns").reset_hunk() end, desc = "Reset hunk [Gitsigns]" },
      {
        "<leader>hs",
        function()
          require("gitsigns").stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end,
        mode = "v",
        desc = "Stage hunk [Gitsigns]",
      },
      {
        "<leader>hr",
        function()
          require("gitsigns").reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end,
        mode = "v",
        desc = "Reset hunk [Gitsigns]",
      },
      { "<leader>hu", function() require("gitsigns").undo_stage_hunk() end, desc = "Undo stage hunk [Gitsigns]" },
      { "<leader>hS", function() require("gitsigns").stage_buffer() end, desc = "Stage buffer [Gitsigns]" },
      { "<leader>hR", function() require("gitsigns").reset_buffer() end, desc = "Reset buffer [Gitsigns]" },
      { "<leader>hP", function() require("gitsigns").preview_hunk() end, desc = "Preview hunk [Gitsigns]" },
      { "<leader>hb", function() require("gitsigns").blame_line({ full = true }) end, desc = "Blame line [Gitsigns]" },
      { "<leader>tb", function() require("gitsigns").toggle_current_line_blame() end, desc = "Toggle blame [Gitsigns]" },
      { "<leader>hd", function() require("gitsigns").diffthis() end, desc = "Diff this [Gitsigns]" },
      { "<leader>hD", function() require("gitsigns").diffthis("~") end, desc = "Diff project [Gitsigns]" },
      { "<leader>td", function() require("gitsigns").toggle_deleted() end, desc = "Toggle deleted [Gitsigns]" },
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
