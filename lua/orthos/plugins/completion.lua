local function link_blink_fuzzy(plugin_dir)
  local src = vim.env.ORTHOS_BLINK_FUZZY_LIB
  if not src or src == "" or not vim.uv.fs_stat(src) then
    return false
  end

  local dst = plugin_dir .. "/target/release/libblink_cmp_fuzzy.so"
  vim.fn.mkdir(vim.fs.dirname(dst), "p")

  local stat = vim.uv.fs_lstat(dst)
  if stat then
    if stat.type == "link" and vim.uv.fs_readlink(dst) == src then
      return true
    end
    vim.uv.fs_unlink(dst)
  end

  return vim.uv.fs_symlink(src, dst) ~= nil
end

return {
  {
    "rafamadriz/friendly-snippets",
    commit = "7a1c9f7897a4eb078b157a04c7af81e5869215b1",
    pin = true,
    lazy = true,
  },
  {
    "Saghen/blink.cmp",
    commit = "78336bc89ee5365633bcf754d93df01678b5c08f", -- v1.10.2
    pin = true,
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = { "rafamadriz/friendly-snippets" },
    build = function(plugin)
      link_blink_fuzzy(plugin.dir)
    end,
    config = function(plugin)
      local has_nix_lib = link_blink_fuzzy(plugin.dir)

      require("blink.cmp").setup({
        appearance = {
          nerd_font_variant = "mono",
          kind_icons = {
            Text = "󰉿",
            Method = "󰆧",
            Function = "󰆧",
            Constructor = "",
            Field = "󰜢",
            Variable = "󰀫",
            Class = "󰠱",
            Interface = "",
            Module = "",
            Property = "󰜢",
            Unit = "󰑭",
            Value = "󰎠",
            Enum = "",
            Keyword = "󰌋",
            Snippet = "",
            Color = "󰏘",
            File = "󰈙",
            Reference = "󰈇",
            Folder = "󰉋",
            EnumMember = "",
            Constant = "󰏿",
            Struct = "󰙅",
            Event = "",
            Operator = "󰆕",
            TypeParameter = "󰅲",
          },
        },
        cmdline = {
          keymap = {
            preset = "none",
            ["<C-Space>"] = { "show", "fallback" },
            ["<C-d>"] = { "scroll_documentation_up", "fallback" },
            ["<C-e>"] = { "hide", "fallback" },
            ["<C-f>"] = { "scroll_documentation_down", "fallback" },
            ["<S-Tab>"] = { "select_prev", "fallback" },
            ["<Tab>"] = { "select_next", "show", "fallback" },
          },
        },
        completion = {
          menu = {
            auto_show = true,
            border = "none",
            scrollbar = false,
            draw = {
              padding = 1,
              gap = 2,
              treesitter = { "lsp" },
              columns = {
                { "kind_icon" },
                { "label", "label_description", gap = 1 },
                { "kind" },
              },
            },
          },
          documentation = {
            auto_show = true,
            auto_show_delay_ms = 100,
            window = {
              border = "none",
              scrollbar = false,
            },
          },
        },
        fuzzy = has_nix_lib and {
          implementation = "prefer_rust",
          prebuilt_binaries = { download = false },
        } or {
          implementation = "prefer_rust_with_warning",
        },
        keymap = {
          preset = "none",
          ["<C-Space>"] = { "show", "fallback" },
          ["<C-d>"] = { "scroll_documentation_up", "fallback" },
          ["<C-e>"] = { "hide", "fallback" },
          ["<C-f>"] = { "scroll_documentation_down", "fallback" },
          ["<CR>"] = { "accept", "fallback" },
          ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
          ["<Tab>"] = {
            "select_next",
            "snippet_forward",
            function(cmp)
              local line, col = unpack(vim.api.nvim_win_get_cursor(0))
              local prev = vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col)
              if col ~= 0 and prev:match("%s") == nil then
                return cmp.show()
              end
            end,
            "fallback",
          },
        },
        sources = {
          default = { "lsp", "path", "snippets", "buffer" },
        },
      })
    end,
  },
}
