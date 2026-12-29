# neovim-orthos

Pure Lua Neovim configuration managed with [lazy.nvim](https://github.com/folke/lazy.nvim) (all plugins commit-locked and pinned) and packaged with [lassulus/wrappers](https://github.com/lassulus/wrappers) and out-of-the-box [themix](https://github.com/higgs-porter-bridges/themix) support.

## What's in it

- **Plugin management:** `lazy.nvim` pinned to a fixed commit; every plugin spec carries an explicit `commit` SHA + `pin = true`, mirrored in `lazy-lock.json` with auto-update checks disabled.
- **LSP & formatting:** Native Neovim `vim.lsp.config` (`basedpyright`, `nil`), `blink.cmp` + `friendly-snippets`, and `conform.nvim` (`ruff`, `alejandra`, `ormolu`, `cabal-fmt`).
- **Navigation & git:** `oil.nvim`, `telescope.nvim` (+ `telescope-fzf-native.nvim`), `grug-far.nvim`, `gitsigns.nvim`, `diffview.nvim`.
- **UI & editing:** `nightfox.nvim` (Carbonfox/Dayfox driven by `themix`), `lualine.nvim`, `noice.nvim`, `markview.nvim`, `nvim-treesitter`, `rainbow-delimiters.nvim`, `twilight.nvim`, `mini.{cursorword,starter,trailspace}`.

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
    # transparent = true;
    # vimAlias = true;
    # viAlias = false;
    # colors.accent = "#78a9ff";
    # extraPackages = [ pkgs.lua-language-server ];
  };
}
```

### Theming with themix

When [themix](https://github.com/higgs-porter-bridges/themix) is enabled on the host, `programs.orthos` automatically reads `config.themix.resolved` (colors, bright ANSI overrides, and dark/light polarity) and generates `lua/orthos/theme_generated.lua`. You can also pass a theme explicitly via `programs.orthos.theme`, override tokens via `programs.orthos.colors`, or opt out with `programs.orthos.themix.enable = false`.

### Direct `lassulus/wrappers` usage

```nix
(inputs.neovim-orthos.wrapperModules.default.apply {
  inherit pkgs;
  theme = config.themix.resolved;
  transparent = true;
}).wrapper
```
