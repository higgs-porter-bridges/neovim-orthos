{
  config,
  lib,
  ...
}:
let
  inherit (config) pkgs;

  defaultColors = import ./colors.nix;

  normalizeHex =
    hex:
    let
      raw = lib.removePrefix "#" hex;
    in
    "#${raw}";

  themeAttr = if config.theme != null then config.theme else { };
  themeColors = lib.mapAttrs (_: normalizeHex) (themeAttr.colors or { });
  themeBright = lib.mapAttrs (_: normalizeHex) (themeAttr.bright or { });
  userColors = lib.mapAttrs (_: normalizeHex) config.colors;
  userBright = lib.mapAttrs (_: normalizeHex) config.bright;

  mergedExplicitColors = themeColors // userColors;

  resolvedColors =
    let
      merged = defaultColors // mergedExplicitColors;
      pick =
        primary: fallback: defaultVal:
        mergedExplicitColors.${primary} or (mergedExplicitColors.${fallback} or defaultVal);
    in
    merged
    // {
      bg0 = pick "bg0" "background" defaultColors.bg0;
      bg1 = pick "bg1" "background" defaultColors.bg1;
      bg2 = pick "bg2" "surface" defaultColors.bg2;
      bg3 = pick "bg3" "hover" defaultColors.bg3;
      bg4 = pick "bg4" "border" defaultColors.bg4;
      fg0 = pick "fg0" "foreground" defaultColors.fg0;
      fg1 = pick "fg1" "foreground" defaultColors.fg1;
      fg2 = pick "fg2" "secondary" defaultColors.fg2;
      fg3 = pick "fg3" "muted" defaultColors.fg3;
      sel0 = pick "sel0" "selection" defaultColors.sel0;
      sel1 = pick "sel1" "hover" defaultColors.sel1;
      comment = pick "comment" "muted" defaultColors.comment;
      background = pick "background" "bg1" defaultColors.background;
      foreground = pick "foreground" "fg1" defaultColors.foreground;
      surface = pick "surface" "bg2" defaultColors.surface;
      hover = pick "hover" "bg3" defaultColors.hover;
      border = pick "border" "bg4" defaultColors.border;
      secondary = pick "secondary" "fg2" defaultColors.secondary;
      muted = pick "muted" "fg3" defaultColors.muted;
      selection = pick "selection" "sel0" defaultColors.selection;
      accent = pick "accent" "blue" defaultColors.accent;
    };

  resolvedBright = themeBright // userBright;

  resolvedPolarity =
    if config.polarity != null then config.polarity else (themeAttr.polarity or "dark");

  resolvedTheme = {
    name = themeAttr.name or "carbonfox";
    scheme = themeAttr.scheme or (if resolvedPolarity == "light" then "dayfox" else "carbonfox");
    polarity = resolvedPolarity;
    transparent = config.transparent;
    colors = resolvedColors;
    bright = resolvedBright;
  };

  themeLua = pkgs.writeText "theme_generated.lua" ''
    return ${lib.generators.toLua { } resolvedTheme}
  '';

  configDir = pkgs.runCommand "orthos-config" { } ''
    mkdir -p $out/lua/orthos
    cp ${./init.lua} $out/init.lua
    cp ${./lazy-lock.json} $out/lazy-lock.json
    cp -r ${./lua}/. $out/lua/
    chmod -R u+w $out
    cp ${themeLua} $out/lua/orthos/theme_generated.lua
  '';

  tsParsersDir = pkgs.symlinkJoin {
    name = "orthos-treesitter-parsers";
    paths = map (
      lang: pkgs.vimPlugins.nvim-treesitter.grammarPlugins.${lang}
    ) config.treesitterLanguages;
  };

  corePackages = [
    pkgs.git
    pkgs.ripgrep
    pkgs.fd
    pkgs.tree-sitter
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.wl-clipboard-rs
  ];
in
{
  _class = "wrapper";

  options = {
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
      default = null;
      description = ''
        Optional themix-resolved theme attrset (e.g. `config.themix.resolved` or
        `themix.lib.resolveTheme { ... }`). Explicit `colors`, `bright`, and
        `polarity` options take precedence over values from `theme`.
      '';
    };

    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Hex color token overrides merged over the active theme or built-in Carbonfox palette.";
    };

    bright = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Optional bright ANSI hex color overrides merged over `theme.bright`.";
    };

    polarity = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "dark"
          "light"
        ]
      );
      default = null;
      description = "Theme polarity (`dark` or `light`). Defaults to `theme.polarity` or `dark`.";
    };

    transparent = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable transparent editor background in Nightfox.";
    };

    vimAlias = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install a `vim` symlink pointing to the wrapped `nvim` binary.";
    };

    viAlias = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install a `vi` symlink pointing to the wrapped `nvim` binary.";
    };

    appName = lib.mkOption {
      type = lib.types.str;
      default = "orthos";
      description = "`NVIM_APPNAME` used to isolate data, state, and cache directories.";
    };

    includeNativeLibs = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Provide Nix-built treesitter parsers, `blink.cmp` fuzzy matcher, and
        `telescope-fzf-native` shared library via environment variables so
        locked lazy.nvim plugins require no runtime compilation on NixOS.
      '';
    };

    treesitterLanguages = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "bash"
        "c"
        "cpp"
        "haskell"
        "json"
        "lua"
        "markdown"
        "markdown_inline"
        "nix"
        "odin"
        "python"
        "query"
        "regex"
        "rust"
        "vim"
        "vimdoc"
        "yaml"
      ];
      description = "Treesitter grammar names bundled from nixpkgs when `includeNativeLibs` is true.";
    };

    lspPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [
        pkgs.basedpyright
        pkgs.nil
      ];
      defaultText = lib.literalExpression "[ pkgs.basedpyright pkgs.nil ]";
      description = "Language server packages added to the wrapped Neovim PATH.";
    };

    formatterPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [
        pkgs.ruff
        pkgs.alejandra
        pkgs.ormolu
        pkgs.haskellPackages.cabal-fmt
      ];
      defaultText = lib.literalExpression "[ pkgs.ruff pkgs.alejandra pkgs.ormolu pkgs.haskellPackages.cabal-fmt ]";
      description = "Formatter packages added to the wrapped Neovim PATH.";
    };
  };

  config = {
    package = lib.mkDefault pkgs.neovim-unwrapped;

    flags."-u" = lib.mkDefault "${configDir}/init.lua";

    env = {
      NVIM_APPNAME = lib.mkDefault config.appName;
      ORTHOS_CONFIG_DIR = "${configDir}";
    }
    // lib.optionalAttrs config.includeNativeLibs {
      ORTHOS_TS_PARSERS = "${tsParsersDir}";
      ORTHOS_BLINK_FUZZY_LIB = "${pkgs.vimPlugins.blink-cmp}/target/release/libblink_cmp_fuzzy.so";
      ORTHOS_FZF_LIB = "${pkgs.vimPlugins.telescope-fzf-native-nvim}/build/libfzf.so";
    };

    extraPackages = corePackages ++ config.lspPackages ++ config.formatterPackages;

    patchHook = ''
      mkdir -p $out/bin
      ${lib.optionalString config.vimAlias "ln -sf nvim $out/bin/vim"}
      ${lib.optionalString config.viAlias "ln -sf nvim $out/bin/vi"}
    '';

    passthru = {
      inherit configDir tsParsersDir;
      colors = resolvedColors;
      theme = resolvedTheme;
    };

    meta = {
      platforms = lib.platforms.unix;
    };
  };
}
