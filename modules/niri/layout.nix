{ lib, ... }:
{
  programs.niri.settings = {
    # === Layout ===
    layout = {
      gaps = lib.mkDefault 10;
      background-color = "transparent";
      center-focused-column = "never";

      preset-column-widths = [
        { fixed = 420; }
        { fixed = 109 * 7 + 2 * 5; } # WezTerm, as in lib/niri.nix
        { proportion = 0.20; }
        { proportion = 0.25; }
        { proportion = 0.33333; }
        { proportion = 0.4125; }
        { proportion = 0.5; }
        { proportion = 0.66667; }
        { proportion = 0.75; }
      ];

      preset-window-heights = [
        { fixed = 28 * 16 + 4; } # 28 lines in WezTerm, 16px each, and its bottom padding
        { proportion = 0.25; }
        { proportion = 0.33333; }
        { proportion = 0.4125; }
        { proportion = 0.5; }
        { proportion = 0.66667; }
        { proportion = 0.75; }
        { proportion = 0.85; }
      ];

      default-column-width.proportion = 0.5;

      focus-ring = {
        enable = true;
        width = 2;
      };

      border.enable = false;

      tab-indicator = {
        gap = 3;
        width = 5;
        position = "left";
        length.total-proportion = 0.42;
        gaps-between-tabs = 5;
        corner-radius = 5;
        hide-when-single-tab = false;
        place-within-column = true;
      };

      shadow.enable = false;
    };

  };
}
