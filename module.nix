{ self }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.orthos;

  themixTheme =
    if cfg.theme != null then
      cfg.theme
    else if cfg.themix.enable && (config ? themix) && (config.themix.enable or false) then
      config.themix.resolved or { }
    else
      null;

  applied = self.wrapperModules.default.apply {
    inherit pkgs;
    imports = [
      {
        theme = themixTheme;
        inherit (cfg)
          colors
          bright
          polarity
          transparent
          vimAlias
          viAlias
          appName
          includeBlinkFuzzyLib
          extraPackages
          ;
      }
      cfg.wrapperConfig
    ];
  };
in
{
  options.programs.orthos = {
    enable = lib.mkEnableOption "orthos Neovim configuration";

    finalPackage = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      description = "Final wrapped Neovim package with theme, tools, and settings applied.";
    };

    themix.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Automatically inherit palette and polarity from `config.themix.resolved`
        when the themix NixOS module is enabled.
      '';
    };

    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
      default = null;
      description = ''
        Optional themix-resolved theme attrset (e.g. `config.themix.resolved` or
        `themix.lib.resolveTheme { ... }`). Takes precedence over auto-detected
        themix and yields to explicit `programs.orthos.{colors,bright,polarity}`
        overrides.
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
      description = "Provide Nix-built `libblink_cmp_fuzzy.so` for `blink.cmp`.";
    };

    defaultEditor = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Set `EDITOR` and `VISUAL` environment variables to `nvim`.";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Additional packages appended to the wrapped Neovim PATH.";
    };

    wrapperConfig = lib.mkOption {
      type = lib.types.deferredModule;
      default = { };
      description = "Additional `lassulus/wrappers` module configuration merged into the wrapper.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.orthos.finalPackage = applied.wrapper;

    environment.systemPackages = [ cfg.finalPackage ];

    environment.variables = lib.mkIf cfg.defaultEditor {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}
