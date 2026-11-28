{ lib, ... }:
let
  dms = import ../../lib/dms.nix;
in
{
  programs.dank-material-shell.settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
    lockScreenShowPowerActions = false;
    lockBeforeSuspend = true;
    # No wallpaper blur (DMS default 80). The 40% scrim (lockScreenScrimOpacity) keeps the clock
    # and password field readable.
    lockScreenBlurStrength = 0;
    lockScreenWidgetInstances = dms.lockScreenWidgets;
    greeterWidgetInstances = dms.greeterWidgets dms.lockScreenWidgets;
  };
}
