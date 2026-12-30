{
  config,
  lib,
  ...
}:
let
  inherit (config) pkgs;

  defaultColors = import ./colors.nix;

  normalizeHex = hex: "#${lib.removePrefix "#" hex}";

  themeAttr = if config.theme != null then config.theme else { };
  themeColors = lib.mapAttrs (_: normalizeHex) (themeAttr.colors or { });
  themeBright = lib.mapAttrs (_: normalizeHex) (themeAttr.bright or { });
  userColors = lib.mapAttrs (_: normalizeHex) config.colors;
  userBright = lib.mapAttrs (_: normalizeHex) config.bright;

  explicitColors = themeColors // userColors;

  pick =
    primary: fallback: defaultVal:
    explicitColors.${primary} or (explicitColors.${fallback} or defaultVal);

  resolvedColors = (defaultColors // explicitColors) // {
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

  themeLua = pkgs.writeText "generated.lua" ''
    return ${lib.generators.toLua { } resolvedTheme}
  '';

  configDir = pkgs.runCommand "orthos-config" { } ''
    mkdir -p $out/lua/orthos/theme
    cp ${./init.lua} $out/init.lua
    cp ${./lazy-lock.json} $out/lazy-lock.json
    cp -r ${./lua}/. $out/lua/
    chmod -R u+w $out
    cp ${themeLua} $out/lua/orthos/theme/generated.lua
  '';

  corePackages = [
    pkgs.git
    pkgs.fzf
    pkgs.ripgrep
    pkgs.fd
    pkgs.tree-sitter
    pkgs.gcc
    pkgs.curl
    pkgs.gnutar
    pkgs.gzip
    pkgs.unzip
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
      default = false;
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

    includeBlinkFuzzyLib = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Provide Nix-built `libblink_cmp_fuzzy.so` for `blink.cmp` so no prebuilt binary download is needed.";
    };

    lspPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ pkgs.nil ];
      defaultText = lib.literalExpression "[ pkgs.nil ]";
      description = "Language server packages bundled in PATH out of the box (other LSPs install on demand via Mason).";
    };

    formatterPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ pkgs.nixfmt ];
      defaultText = lib.literalExpression "[ pkgs.nixfmt ]";
      description = "Formatter packages bundled in PATH out of the box.";
    };
  };

  config = {
    package = lib.mkDefault pkgs.neovim-unwrapped;

    flags."-u" = lib.mkDefault "${configDir}/init.lua";

    env = {
      NVIM_APPNAME = lib.mkDefault config.appName;
      ORTHOS_CONFIG_DIR = "${configDir}";
    }
    // lib.optionalAttrs config.includeBlinkFuzzyLib {
      ORTHOS_BLINK_FUZZY_LIB = "${pkgs.vimPlugins.blink-cmp}/target/release/libblink_cmp_fuzzy.so";
    };

    extraPackages = corePackages ++ config.lspPackages ++ config.formatterPackages;

    patchHook = ''
      mkdir -p $out/bin
      ${lib.optionalString config.vimAlias "ln -sf nvim $out/bin/vim"}
      ${lib.optionalString config.viAlias "ln -sf nvim $out/bin/vi"}
    '';

    passthru = {
      inherit configDir;
      colors = resolvedColors;
      theme = resolvedTheme;
    };

    meta.platforms = lib.platforms.unix;
  };
}
