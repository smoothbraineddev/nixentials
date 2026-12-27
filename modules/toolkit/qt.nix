{ config, lib, ... }:
let
  c = import ../../lib/colors.nix;
  rgb = c.hexToRgb;

  # The order of QPalette::ColorRole, as qt5ct and qt6ct store it
  qtPalette =
    text: accent:
    lib.concatStringsSep ", " (
      with c.md3;
      [
        text # WindowText
        surface_container_high # Button
        surface_bright # Light
        surface_variant # Midlight
        shadow # Dark
        outline_variant # Mid
        text # Text
        c.smoothbrained.white # BrightText
        text # ButtonText
        background # Base
        background # Window
        shadow # Shadow
        accent # Highlight
        on_primary # HighlightedText
        tertiary # Link
        tertiary_fixed # LinkVisited
        surface_container_low # AlternateBase
        background # NoRole
        surface_container_high # ToolTipBase
        on_surface # ToolTipText
        outline # PlaceholderText
        accent # Accent
      ]
    );

  qtctColors = ''
    [ColorScheme]
    active_colors=${qtPalette c.md3.on_surface c.md3.primary}
    disabled_colors=${qtPalette c.md3.outline c.md3.outline_variant}
    inactive_colors=${qtPalette c.md3.on_surface c.md3.primary}
  '';

  qtctSettings = name: {
    Appearance = {
      style = "Breeze";
      color_scheme_path = "${config.xdg.configHome}/${name}/colors/matugen.conf";
      custom_palette = true;
      icon_theme = "Papirus-Dark";
      standard_dialogs = "default";
    };
  };

  # What KDE apps read: kdeglobals by default, or the scheme picked in the app's own menu
  kdeColorScheme = ''
    [General]
    ColorScheme=Smoothbrained
    Name=Smoothbrained

    [ColorEffects:Disabled]
    Color=${rgb c.md3.on_surface_variant}
    ColorAmount=0
    ColorEffect=0
    ContrastAmount=0.65
    ContrastEffect=1
    IntensityAmount=0.1
    IntensityEffect=2

    [ColorEffects:Inactive]
    ChangeSelectionColor=true
    Color=${rgb c.md3.outline}
    ColorAmount=0.025
    ColorEffect=2
    ContrastAmount=0.1
    ContrastEffect=2
    Enable=false
    IntensityAmount=0
    IntensityEffect=0

    [Colors:Button]
    BackgroundAlternate=${rgb c.md3.surface_container_high}
    BackgroundNormal=${rgb c.md3.background}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.primary}
    ForegroundInactive=${rgb c.md3.on_surface_variant}
    ForegroundLink=${rgb c.md3.tertiary}
    ForegroundNegative=${rgb c.md3.error}
    ForegroundNeutral=${rgb c.md3.secondary}
    ForegroundNormal=${rgb c.md3.on_surface}
    ForegroundPositive=${rgb c.smoothbrained.sage}
    ForegroundVisited=${rgb c.md3.secondary}

    [Colors:Complementary]
    BackgroundAlternate=${rgb c.md3.surface_container_high}
    BackgroundNormal=${rgb c.md3.background}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.primary}
    ForegroundInactive=${rgb c.md3.on_surface_variant}
    ForegroundLink=${rgb c.md3.tertiary}
    ForegroundNegative=${rgb c.md3.error}
    ForegroundNeutral=${rgb c.md3.secondary}
    ForegroundNormal=${rgb c.md3.on_surface}
    ForegroundPositive=${rgb c.smoothbrained.sage}
    ForegroundVisited=${rgb c.md3.secondary}

    [Colors:Header]
    BackgroundAlternate=${rgb c.md3.background}
    BackgroundNormal=${rgb c.md3.background}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.primary}
    ForegroundInactive=${rgb c.md3.on_surface_variant}
    ForegroundLink=${rgb c.md3.tertiary}
    ForegroundNegative=${rgb c.md3.error}
    ForegroundNeutral=${rgb c.md3.secondary}
    ForegroundNormal=${rgb c.md3.on_surface}
    ForegroundPositive=${rgb c.smoothbrained.sage}
    ForegroundVisited=${rgb c.md3.secondary}

    [Colors:Header][Inactive]
    BackgroundAlternate=${rgb c.md3.background}
    BackgroundNormal=${rgb c.md3.background}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.primary}
    ForegroundInactive=${rgb c.md3.on_surface_variant}
    ForegroundLink=${rgb c.md3.tertiary}
    ForegroundNegative=${rgb c.md3.error}
    ForegroundNeutral=${rgb c.md3.secondary}
    ForegroundNormal=${rgb c.md3.on_surface}
    ForegroundPositive=${rgb c.smoothbrained.sage}
    ForegroundVisited=${rgb c.md3.secondary}

    [Colors:Selection]
    BackgroundAlternate=${rgb c.md3.primary_container}
    BackgroundNormal=${rgb c.md3.primary}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.on_primary}
    ForegroundInactive=${rgb c.md3.primary_container}
    ForegroundLink=${rgb c.md3.tertiary_container}
    ForegroundNegative=${rgb c.md3.error_container}
    ForegroundNeutral=${rgb c.md3.primary_container}
    ForegroundNormal=${rgb c.md3.on_primary}
    ForegroundPositive=${rgb c.smoothbrained.forest}
    ForegroundVisited=${rgb c.md3.tertiary_container}

    [Colors:Tooltip]
    BackgroundAlternate=${rgb c.md3.background}
    BackgroundNormal=${rgb c.md3.background}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.primary}
    ForegroundInactive=${rgb c.md3.on_surface_variant}
    ForegroundLink=${rgb c.md3.tertiary}
    ForegroundNegative=${rgb c.md3.error}
    ForegroundNeutral=${rgb c.md3.secondary}
    ForegroundNormal=${rgb c.md3.on_surface}
    ForegroundPositive=${rgb c.smoothbrained.sage}
    ForegroundVisited=${rgb c.md3.secondary}

    [Colors:View]
    BackgroundAlternate=${rgb c.md3.surface_container_low}
    BackgroundNormal=${rgb c.md3.background}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.primary}
    ForegroundInactive=${rgb c.md3.on_surface_variant}
    ForegroundLink=${rgb c.md3.tertiary}
    ForegroundNegative=${rgb c.md3.error}
    ForegroundNeutral=${rgb c.md3.secondary}
    ForegroundNormal=${rgb c.md3.on_surface}
    ForegroundPositive=${rgb c.smoothbrained.sage}
    ForegroundVisited=${rgb c.md3.secondary}

    [Colors:Window]
    BackgroundAlternate=${rgb c.md3.background}
    BackgroundNormal=${rgb c.md3.background}
    DecorationFocus=${rgb c.md3.primary}
    DecorationHover=${rgb c.md3.primary}
    ForegroundActive=${rgb c.md3.primary}
    ForegroundInactive=${rgb c.md3.on_surface_variant}
    ForegroundLink=${rgb c.md3.tertiary}
    ForegroundNegative=${rgb c.md3.error}
    ForegroundNeutral=${rgb c.md3.secondary}
    ForegroundNormal=${rgb c.md3.on_surface}
    ForegroundPositive=${rgb c.smoothbrained.sage}
    ForegroundVisited=${rgb c.md3.secondary}

    [WM]
    activeBackground=${rgb c.md3.background}
    activeBlend=${rgb c.md3.on_surface}
    activeForeground=${rgb c.md3.on_surface}
    inactiveBackground=${rgb c.md3.background}
    inactiveBlend=${rgb c.md3.on_surface_variant}
    inactiveForeground=${rgb c.md3.on_surface_variant}
  '';

in
{
  # Breeze takes all its colors from the palette. adwaita-dark, used before, has its own grays.
  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "breeze";
    qt5ctSettings = qtctSettings "qt5ct" // {
      Fonts = {
        general = "\"Sans Serif,9,-1,5,50,0,0,0,0,0\"";
        fixed = "\"monospace,9,-1,5,50,0,0,0,0,0\"";
      };
    };
    qt6ctSettings = qtctSettings "qt6ct" // {
      Fonts = {
        general = "\"Sans Serif,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\"";
        fixed = "\"monospace,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\"";
      };
    };
  };

  xdg.configFile."qt5ct/colors/matugen.conf".text = qtctColors;
  xdg.configFile."qt6ct/colors/matugen.conf".text = qtctColors;

  xdg.configFile."kdeglobals".text = kdeColorScheme;
  xdg.dataFile."color-schemes/Smoothbrained.colors".text = kdeColorScheme;
}
