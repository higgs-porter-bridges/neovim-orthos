{
  description = "Pure Lua Neovim configuration wrapped with lassulus/wrappers and themix support";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    wrappers = {
      url = "github:lassulus/wrappers";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      wrappers,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      orthosWrapperModule = wrappers.lib.wrapModule ./wrapper.nix;
    in
    {
      wrapperModules = {
        orthos = orthosWrapperModule;
        neovim-orthos = orthosWrapperModule;
        default = orthosWrapperModule;
      };

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          orthos = (orthosWrapperModule.apply { inherit pkgs; }).wrapper;
        in
        {
          inherit orthos;
          neovim-orthos = orthos;
          default = orthos;
        }
      );

      nixosModules = {
        orthos = import ./module.nix { inherit self; };
        neovim-orthos = self.nixosModules.orthos;
        default = self.nixosModules.orthos;
      };

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (nixpkgs) lib;

          evalModule =
            extraModules:
            (lib.nixosSystem {
              inherit system;
              modules = [
                self.nixosModules.default
                {
                  boot.loader.grub.enable = false;
                  fileSystems."/".device = "nodev";
                  system.stateVersion = "25.05";
                }
              ]
              ++ extraModules;
            }).config;

          standaloneCfg = evalModule [
            {
              programs.orthos = {
                enable = true;
                transparent = false;
                colors.accent = "#ff00aa";
              };
            }
          ];

          themixCfg = evalModule [
            {
              options.themix = {
                enable = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                };
                resolved = lib.mkOption {
                  type = lib.types.attrsOf lib.types.anything;
                  default = { };
                };
              };

              config = {
                themix = {
                  enable = true;
                  resolved = {
                    name = "tokyonight";
                    scheme = "tokyonight-night";
                    polarity = "dark";
                    colors = {
                      background = "#1a1b26";
                      foreground = "#c0caf5";
                      accent = "#7aa2f7";
                      hover = "#292e42";
                      muted = "#565f89";
                    };
                  };
                };

                programs.orthos.enable = true;
              };
            }
          ];

          wrapperApplied =
            (self.wrapperModules.default.apply {
              inherit pkgs;
              polarity = "light";
              viAlias = true;
              colors.accent = "#2848a9";
            }).wrapper;
        in
        {
          package = self.packages.${system}.default;

          fmt =
            pkgs.runCommand "orthos-check-fmt"
              {
                nativeBuildInputs = [ pkgs.nixfmt ];
              }
              ''
                find ${self} -type f -name '*.nix' -exec nixfmt --check {} +
                touch $out
              '';

          lua-syntax =
            pkgs.runCommand "orthos-check-lua"
              {
                nativeBuildInputs = [ pkgs.neovim-unwrapped ];
              }
              ''
                export HOME=$TMPDIR
                nvim --headless -u NONE --cmd 'lua
                  local files = vim.fn.globpath("${self}", "**/*.lua", true, true)
                  assert(#files > 0, "no lua files found")
                  for _, f in ipairs(files) do
                    local fn, err = loadfile(f)
                    assert(fn, "syntax error in " .. f .. ": " .. tostring(err))
                  end
                  local lock = vim.fn.readfile("${self}/lazy-lock.json")
                  local parsed = vim.json.decode(table.concat(lock, "\n"))
                  assert(type(parsed) == "table" and parsed["lazy.nvim"] ~= nil, "invalid lazy-lock.json")
                ' +qa
                touch $out
              '';

          module-standalone = pkgs.runCommand "orthos-check-module-standalone" { } ''
            test -x ${standaloneCfg.programs.orthos.finalPackage}/bin/nvim
            test -L ${standaloneCfg.programs.orthos.finalPackage}/bin/vim
            test ! -e ${standaloneCfg.programs.orthos.finalPackage}/bin/vi
            grep -q '\["transparent"\] = false' ${standaloneCfg.programs.orthos.finalPackage.configDir}/lua/orthos/theme_generated.lua
            grep -q '\["accent"\] = "#ff00aa"' ${standaloneCfg.programs.orthos.finalPackage.configDir}/lua/orthos/theme_generated.lua
            touch $out
          '';

          module-themix = pkgs.runCommand "orthos-check-module-themix" { } ''
            grep -q '\["name"\] = "tokyonight"' ${themixCfg.programs.orthos.finalPackage.configDir}/lua/orthos/theme_generated.lua
            grep -q '\["accent"\] = "#7aa2f7"' ${themixCfg.programs.orthos.finalPackage.configDir}/lua/orthos/theme_generated.lua
            grep -q '\["sel1"\] = "#292e42"' ${themixCfg.programs.orthos.finalPackage.configDir}/lua/orthos/theme_generated.lua
            grep -q '\["comment"\] = "#565f89"' ${themixCfg.programs.orthos.finalPackage.configDir}/lua/orthos/theme_generated.lua
            touch $out
          '';

          wrapper-apply = pkgs.runCommand "orthos-check-wrapper-apply" { } ''
            test -L ${wrapperApplied}/bin/vi
            test -L ${wrapperApplied}/bin/vim
            grep -q '\["polarity"\] = "light"' ${wrapperApplied.configDir}/lua/orthos/theme_generated.lua
            grep -q '\["accent"\] = "#2848a9"' ${wrapperApplied.configDir}/lua/orthos/theme_generated.lua
            touch $out
          '';
        }
      );
    };
}
