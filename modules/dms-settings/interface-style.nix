{ lib, ... }:
{
  programs.dank-material-shell.settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
    # Switching the interface style also sets that style's defaults for the radius, the ripple, the
    # focus ring and the rest, so all of them are listed here.
    interfaceStyle = "expressive";
    density = "dense";
    niriLayoutRadiusOverride = -1;
    enableRippleEffects = false;
    focusRingEnabled = false;
    floatingWindowTitleBars = false;
    scrollbarsEnabled = true;
    # 4px on every corner, pills included.
    radiusMode = "fixed";
    fixedRadius = 4;
    popupTransparency = 0.9;
    foregroundLayerTransparency = 0;
    blurEnabled = false;
    # A 1px edge around the dash, the control center and other popouts, since black ones over black
    # windows have none otherwise. What opens from the island (launcher, power menu, notifications)
    # gets no edge from DMS. It works without blur, despite the name.
    blurBorderEnabled = true;
    blurBorderColor = "outline";
    blurBorderOpacity = 0.6;
    blurLayerOutlineOpacity = 0;
    barElevationEnabled = true;
    m3ElevationIntensity = 12;
    m3ElevationLightDirection = "autoBar";
    m3ElevationOpacity = 30;
  };
}
