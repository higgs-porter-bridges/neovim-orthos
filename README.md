# neovim-orthos

Pure Lua Neovim configuration managed with [lazy.nvim](https://github.com/folke/lazy.nvim) (all plugins commit-locked and pinned) and packaged with [lassulus/wrappers](https://github.com/lassulus/wrappers) and out-of-the-box [themix](https://github.com/higgs-porter-bridges/themix) support.

## What's in it

- **Plugin management:** `lazy.nvim` pinned to a fixed commit; every plugin spec carries an explicit `commit` SHA + `pin = true`, mirrored in `lazy-lock.json` with auto-update checks disabled.
- **LSP & formatting:** Native Neovim `vim.lsp.config` with `nil` + `nixfmt` (auto-format on save) out of the box via the flake, plus `mason.nvim` / `mason-lspconfig.nvim` with an interactive floating popup (`y`/`n`/dismiss) to install missing LSPs on demand.
- **Treesitter:** `nvim-treesitter` (`main` branch) with the same interactive floating popup to install missing language parsers on demand instead of pre-bundling them.
- **Navigation & git:** `nvim-tree.lua` (toggleable left file tree), `oil.nvim`, `fzf-lua` (backed by system `fzf`), `grug-far.nvim`, `gitsigns.nvim`, `diffview.nvim`.
- **UI & editing:** `nightfox.nvim` (Carbonfox/Dayfox driven by `themix`), `blink.cmp` + `friendly-snippets`, `lualine.nvim`, `bufferline.nvim`, `which-key.nvim`, `zen-mode.nvim` + `twilight.nvim`, `todo-comments.nvim`, `rainbow-delimiters.nvim`, `mini.{cursorword,pairs,starter,surround,trailspace}`.

## Try it

```sh
nix run github:higgs-porter-bridges/neovim-orthos
```

Or use it as a standalone pure Lua config without Nix:

```sh
git clone https://github.com/higgs-porter-bridges/neovim-orthos ~/.config/nvim
```

## NixOS module

Add the flake input:

```nix
{
  inputs.neovim-orthos = {
    url = "github:higgs-porter-bridges/neovim-orthos";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.wrappers.follows = "wrappers";
  };
}
```

Import `inputs.neovim-orthos.nixosModules.default`:

```nix
{ inputs, ... }:
{
  imports = [ inputs.neovim-orthos.nixosModules.default ];

  programs.orthos = {
    enable = true;

    # Optional overrides (all have defaults):
    # transparent = false;
    # vimAlias = true;
    # viAlias = false;
    # colors.accent = "#78a9ff";
    # extraPackages = [ pkgs.lua-language-server ];
  };
}
```

### Theming with themix

When [themix](https://github.com/higgs-porter-bridges/themix) is enabled on the host, `programs.orthos` automatically reads `config.themix.resolved` (colors, bright ANSI overrides, and dark/light polarity) and generates `lua/orthos/theme/generated.lua`. You can also pass a theme explicitly via `programs.orthos.theme`, override tokens via `programs.orthos.colors`, or opt out with `programs.orthos.themix.enable = false`.

### Direct `lassulus/wrappers` usage

```nix
(inputs.neovim-orthos.wrapperModules.default.apply {
  inherit pkgs;
  theme = config.themix.resolved;
  transparent = true;
}).wrapper
```
