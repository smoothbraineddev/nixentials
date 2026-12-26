{ lib, ... }:
{
  programs.dank-material-shell.settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
    # A step since configVersion 45: -1 is off, 0..4 are 250/375/500/750/1000 ms.
    # The v45 migration turned the old 420 ms into 1.
    motionDuration = 1;
    fontWeight = 600;
    fontScale = 0.8;
    fontFamily = "Chakra Petch";
    displayFontFamily = "Chakra Petch";
    monoFontFamily = "JetBrainsMono Nerd Font";
    textRenderType = 1;
    textRenderQuality = 0;
    springBounce = 0;
    motionEffect = 2;
  };
}
