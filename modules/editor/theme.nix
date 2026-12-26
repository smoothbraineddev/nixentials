{ ... }:
let
  c = import ../../lib/colors.nix;
in
{
  programs.helix.themes.beans-dark = {
    inherits = "beans";
    palette = c.beans // {
      background = c.md3.background;
      # Popups, menus and help
      darkest = c.md3.background;
      # The cursor line
      darker = c.md3.surface_container_high;
      dark = c.md3.outline;
      dark_gray = c.md3.outline_variant;
      selection = c.md3.tertiary_container;
      selectionfg = c.md3.on_surface;
    };
    # beans draws the indent guides in its "dark" gray, brighter than the comments.
    # dark_gray is the line number color.
    "ui.virtual.indent-guide" = "dark_gray";
    # Text on the editor background, without beans' gray bar: the mode in color, the rest in the
    # comment gray, and the statusline of unfocused splits in the line number gray.
    "ui.statusline" = {
      fg = "light_gray";
      bg = "background";
    };
    "ui.statusline.inactive" = {
      fg = "dark_gray";
      bg = "background";
    };
    "ui.statusline.normal" = {
      fg = "mid_blue";
      bg = "background";
    };
    "ui.statusline.insert" = {
      fg = "light_purple";
      bg = "background";
    };
    # beans' own select color is the text color
    "ui.statusline.select" = {
      fg = "yellow";
      bg = "background";
    };
    "ui.menu.selected" = {
      fg = "yellow";
      bg = "selection";
    };
    "ui.text.focus" = {
      fg = "yellow";
      bg = "selection";
    };
    # The split separator in the editor background: the line numbers divide the splits.
    "ui.window" = {
      fg = "background";
      bg = "background";
    };
  };
}
