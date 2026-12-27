{
  description = "Shared look, terminal and session config for NixOS + home-manager hosts";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Steel plugins for steelix, the `sx` editor (homeModules.steelix).
    helix-plugins = {
      url = "github:maxschipper/helix-plugins-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      helix-plugins,
      ...
    }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = with pkgs; [
          nil
          nixd
          nixfmt
        ];
      };

      lib = {
        colors = import ./lib/colors.nix;
        dms = import ./lib/dms.nix;
        firefox = import ./lib/firefox.nix;
        niri = import ./lib/niri.nix;
        zen = import ./lib/zen.nix;
      };

      homeModules = {
        terminal = ./modules/terminal;
        editor = ./modules/editor;
        steelix = {
          imports = [
            helix-plugins.homeManagerModules.default
            (import ./modules/steelix.nix helix-plugins)
          ];
        };

        niri-core = ./modules/niri;

        niri-binds = {
          programs.niri.settings.binds = self.lib.niri.allBinds;
        };
        niri-rules = {
          programs.niri.settings.window-rules = self.lib.niri.allRules;
        };

        toolkit = ./modules/toolkit;
        dms-theme = ./modules/dms-theme.nix;
        dms-settings = ./modules/dms-settings;
        dms-patches = ./modules/dms-patches.nix;
        dms-calendar = ./modules/dms-calendar.nix;
        zen-theme = ./modules/zen-theme.nix;
        zen-profile = ./modules/zen-profile.nix;
        rebuild = ./modules/rebuild.nix;
        dms-diff = ./modules/dms-diff.nix;
        zen-diff = ./modules/zen-diff.nix;
        failed-units = ./modules/failed-units.nix;
      };

      nixosModules = {
        session = ./nixos/session.nix;
        portable = ./nixos/portable.nix;
        rescue = ./nixos/rescue.nix;
        installer = ./nixos/installer.nix;
        remote-builder = ./nixos/remote-builder.nix;
        watchlist = ./nixos/watchlist.nix;
      };
    };
}
