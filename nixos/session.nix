# The system half of a graphical session: enough for niri, DMS and the home-manager
# modules in this flake to work, and nothing else.

{ lib, pkgs, ... }:
let
  dank16 = (import ../lib/colors.nix).dank16;
in
{
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  # The terminal palette on the Linux console, which tuigreet draws with
  console.colors = lib.mkDefault (
    map (lib.removePrefix "#") (
      with dank16;
      [
        bg
        red
        green
        yellow
        violet
        magenta
        bright
        silver
        gray
        pink
        bright_green
        cream
        bright_violet
        pale_magenta
        cyan
        white
      ]
    )
  );

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        # Color names are the console slots above, so blue is the violet.
        command = lib.concatStringsSep " " [
          "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks"
          "--theme 'border=blue;title=yellow;greet=white;prompt=yellow;input=white;time=blue;action=gray;button=yellow;text=gray;container=black'"
          "--cmd niri-session"
        ];
        user = "greeter";
      };
    };
  };

  programs.zsh.enable = true;
  programs.dconf.enable = true;
  programs.niri.enable = true;
  nixpkgs.overlays = [
    (final: prev: {
      niri = prev.niri.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          # Toggling a left or right strut negative moves windows into the freed space. Without
          # it, niri leaves them beside the old edge until a focus change refits the view.
          ../patches/niri-view-follows-strut.patch
          # geometry-corner-radius cuts corners at 45 degrees instead of rounding them.
          ../patches/niri-cut-corners.patch
        ];
      });
    })
  ];
  programs.xwayland.enable = true;
  environment.systemPackages = [ pkgs.xwayland-satellite ];

  # File-manager support: gvfs for trash and removable, network and MTP mounts, tumbler
  # for Nautilus thumbnails.
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  fonts.packages = [
    pkgs.nerd-fonts.jetbrains-mono
    # The shell's font (modules/dms-settings/fonts-motion.nix). nixpkgs has it only as part of
    # google-fonts, whose source is the whole Google Fonts repository, so the weights come one by
    # one from the designers' own.
    (pkgs.linkFarm "chakra-petch" (
      lib.mapAttrs'
        (
          weight: hash:
          lib.nameValuePair "share/fonts/truetype/ChakraPetch-${weight}.ttf" (
            pkgs.fetchurl {
              url = "https://raw.githubusercontent.com/cadsondemak/Chakra-Petch/3fc2b8f9443f871cc431ec4feb7c1a538c30e634/fonts/ChakraPetch-${weight}.ttf";
              inherit hash;
            }
          )
        )
        {
          Regular = "sha256-v6/5LDc9I2XjNwHA+h+g+iR1SGr3fIPbxPja2rUgfbM=";
          Medium = "sha256-DAj8rt+BKlCQN+5CRnA7Ve4ag0FQ1rEzPmgEl8t2/W8=";
          SemiBold = "sha256-FVw0SXVfRBcqG2tWU3b8K/TM0urVQ3B5sv75e4n2ZdE=";
          Bold = "sha256-xEYgcipfpBL1Sr4U8DIyY/nsyUjQdvmRpwdHb81I66c=";
        }
    ))
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
    config = {
      niri = {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      };
    };
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  environment.sessionVariables.GTK_USE_PORTAL = "1";
}
