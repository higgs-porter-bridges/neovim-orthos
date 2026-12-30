return {
  {
    "neovim/nvim-lspconfig",
    commit = "57a0b8f0d20062ba0f8bf821f02eec96c99461d9",
    pin = true,
  },
  {
    "mason-org/mason.nvim",
    commit = "2a6940af80375532e5e9e7c1f2fc6319a1b7a69d",
    pin = true,
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUpdate", "MasonLog" },
    opts = {
      ui = { border = "rounded" },
    },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    commit = "761d376b5fbe6b21f659432ffadc1205c660176c",
    pin = true,
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {},
      automatic_enable = true,
    },
  },
}
