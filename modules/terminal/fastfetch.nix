{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.fastfetch;
  c = (import ../../lib/colors.nix).smoothbrained;
  # The white logo in the primary color, which keeps the shading at the folds. The transparent
  # margins move it by less than a cell, see `width` below.
  logo = pkgs.runCommand "nix-logo.png" { nativeBuildInputs = [ pkgs.imagemagick ]; } ''
    magick ${../../icons/nix-logo-white.png} -background none \
      -gravity west -splice 5x0 -gravity east -splice 2x0 \
      -channel RGB +level-colors 'black,${c.gold}' $out
  '';
  type = m: m.type or m;
  # Lines the modules print. Most print one, a second GPU or disk is not counted.
  leadingBreaks = lib.lists.findFirstIndex (m: type m != "break") 0 cfg.modules;
  trailingBreaks = lib.lists.findFirstIndex (m: type m != "break") 0 (lib.reverseList cfg.modules);
  textLines =
    lib.foldl' (n: m: n + (if type m == "colors" then 2 else 1)) 0 cfg.modules
    - leadingBreaks
    - trailingBreaks;
  # The logo is about as high as wide, and a cell of JetBrains Mono is 7x16 px at size 9.
  logoLines = cfg.logo.width * 4 / 9;
in
{
  options.fastfetch.logo = lib.mkOption {
    type = lib.types.attrs;
    # fastfetch renders the PNG itself and sizes it from the terminal's cell size, so the
    # info column lines up at any font size. A pre-rendered sixel needs a hand-tuned height.
    default = {
      type = "sixel";
      source = "${logo}";
      # Centered between the window's edge and the stats. WezTerm's 5px of padding, 3 cells and
      # the image's 5px margin are on the left, its 2px margin and 4 cells on the right.
      width = 46;
      padding = {
        left = 3;
        right = 4;
      };
    };
  };

  options.fastfetch.logoTop = lib.mkOption {
    type = lib.types.ints.unsigned;
    # Half of the lines that the text is longer than the logo, rounded up
    default = leadingBreaks + lib.max 0 ((textLines - logoLines + 1) / 2);
    defaultText = "centers the logo next to the text";
    description = "Empty lines above the logo. A shorter text moves down instead.";
  };

  options.fastfetch.modules = lib.mkOption {
    type = lib.types.listOf (lib.types.either lib.types.str lib.types.attrs);
    default = [
      "break"
      "title"
      "separator"
      "os"
      {
        type = "command";
        key = "Generation";
        text = ''
          gen=$(readlink /nix/var/nix/profiles/system | grep -oP '\d+')
          date=$(stat -c '%y' /nix/var/nix/profiles/system | cut -d'.' -f1 | cut -d':' -f1-2)
          echo "$gen ($date)"
        '';
      }
      "host"
      "kernel"
      "uptime"
      "packages"
      "shell"
      {
        type = "display";
        format = ''{width}x{height} in {inch}", {refresh-rate} Hz'';
      }
      "wm"
      "cpu"
      {
        type = "gpu";
        format = "{name}";
      }
      "memory"
      "swap"
      "disk"
      "localip"
      "break"
      "colors"
      "break"
    ];
  };

  options.fastfetch.display = lib.mkOption {
    type = lib.types.attrs;
    default.color = {
      keys = c.gold;
      title = c.gold;
    };
    description = "fastfetch's display section, such as the key and title colors.";
  };

  config.xdg.configFile."fastfetch/config.jsonc".text = builtins.toJSON (
    {
      logo = cfg.logo // {
        padding = cfg.logo.padding // {
          top = cfg.logoTop;
        };
      };
      modules = lib.replicate (lib.max 0 ((logoLines - textLines) / 2)) "break" ++ cfg.modules;
    }
    // lib.optionalAttrs (cfg.display != { }) { display = cfg.display; }
  );
}
