# The btop theme. btop writes its config on exit, so the config stays a normal file and
# activation only sets the theme in it.
{ config, lib, ... }:
let
  c = (import ../../lib/colors.nix).smoothbrained;

  gradient = name: start: mid: end: {
    "${name}_start" = start;
    "${name}_mid" = mid;
    "${name}_end" = end;
  };

  theme = {
    main_bg = c.base;
    main_fg = c.silver;
    title = c.white;
    hi_fg = c.gold;
    selected_bg = c.bronze;
    selected_fg = c.gold;
    inactive_fg = c.slate;
    graph_text = c.ash;
    meter_bg = c.muted;
    proc_misc = c.cyan;
    cpu_box = c.slate;
    mem_box = c.slate;
    net_box = c.slate;
    proc_box = c.slate;
    div_line = c.slate;
  }
  // gradient "cpu" c.green c.gold c.hot_pink # the GPU and the battery meter use it too
  // gradient "temp" c.cyan c.gold c.red
  // gradient "free" c.fern c.green c.lime
  // gradient "cached" c.teal c.cyan c.cyan
  // gradient "available" c.fuchsia c.hot_pink c.pale_pink
  // gradient "used" c.amber c.gold c.red
  // gradient "download" c.teal c.cyan c.white
  // gradient "upload" c.fuchsia c.hot_pink c.pale_pink
  // gradient "process" c.fuchsia c.hot_pink c.gold;
in
{
  xdg.configFile."btop/themes/smoothbrained.theme".text = lib.concatStrings (
    lib.mapAttrsToList (name: color: "theme[${name}]=\"${color}\"\n") theme
  );

  home.activation.btopTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    conf="${config.xdg.configHome}/btop/btop.conf"
    if [ ! -e "$conf" ]; then
      run mkdir -p "$(dirname "$conf")"
      run cp ${builtins.toFile "btop.conf" "color_theme = \"smoothbrained\"\n"} "$conf"
      run chmod u+w "$conf"
    elif [ ! -L "$conf" ]; then
      run sed -i 's/^color_theme = .*/color_theme = "smoothbrained"/' "$conf"
    fi
  '';
}
