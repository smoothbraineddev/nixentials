# Single source of truth for the frozen Matugen colorway.
# Recursive attrset. Not a module, never imported into `imports`.
#
# Modules in this flake import it by relative path, so they stay self-contained and a
# consumer can import one without extra wiring. Consumers theming their own modules
# against it take it as a module argument instead:
#
#   _module.args.colors = inputs.nixentials.lib.colors;   # set once
#   { colors, ... }: let c = colors; in ...             # in each module
#
let
  hexToInt = hex: (fromTOML "v=0x${hex}").v;
in
rec {
  # ── Canonical color values (all hex lives here) ───────────────────────────
  smoothbrained = {
    # Neutrals: the surface stack, darkest to lightest. Both backgrounds
    # are black, so the outlines carry the edges.
    black = "#000000"; # pure black
    abyss = "#000000"; # darkest surface
    base = "#000000"; # main background
    shade = "#0d0d0d"; # near-black
    dim = "#131313"; # near-black
    muted = "#202020"; # dark gray
    charcoal = "#272727"; # dark gray
    graphite = "#313131"; # dark gray
    slate = "#474747"; # dark gray
    gray = "#919191";
    ash = "#c6c6c6"; # light gray
    silver = "#e2e2e2";
    white = "#ffffff";
    # Terminal-specific grays (dank16 slots)
    cool_gray = "#5c6370"; # medium gray
    pewter = "#6d6d6d"; # medium gray, for comments
    warm_gray = "#abb2bf"; # blue-tinted light gray

    # Yellows, one hue: the primary and its shades
    gold = "#fcf430"; # the yellow of David's jacket in Edgerunners, the primary
    bright_gold = "#fff872";
    pale_gold = "#fffcb8"; # pale yellow
    source = "#f5ec20"; # the source color for matugen
    amber = "#c9c227"; # darker yellow
    umber = "#787318"; # dark yellow
    bronze = "#4a470f";

    # Muted tones of the same yellow
    cream = "#f6f4c8"; # pale cream
    warm_cream = "#fffa8c"; # light yellow
    tan = "#d3d1a3";
    warm_tan = "#f2ec5c"; # soft yellow
    dark_brown = "#302e08"; # near-black yellow
    dark_sepia = "#2e2d14";
    espresso = "#1d1c05";
    deep_espresso = "#1c1b0a";
    deep_umber = "#454426";
    brown = "#b5af3a";
    rust = "#9c9528";
    olive = "#878238";

    # Reds / pinks / errors
    red = "#ff005b"; # neon red, from beans
    f00 = "#ff0000"; # pure red, named after its short hex
    pink = "#ff4f9a"; # neon pink
    salmon = "#ff6b7f";
    blush = "#ffd9de";
    crimson = "#8f0024";
    maroon = "#5c0014";

    # Pinks, one hue: the accent and its shades
    hot_pink = "#ff1eb5"; # neon pink between pink and magenta, the accent
    fuchsia = "#c8008c"; # darker pink, for fills behind text
    pale_pink = "#fdc0df";
    mulberry = "#6a0049"; # dark pink
    black_cherry = "#230116"; # near-black pink

    # Pure yellow
    ff0 = "#ffff00"; # pure yellow, named after its short hex like f00

    # Oranges
    orange = "#ff8800";

    # Purples, one hue, for code and the terminal
    purple = "#8b2cf5";
    orchid = "#b45cff"; # neon purple
    violet = "#9d5cff"; # neon violet, bluer than orchid
    bright_violet = "#c49bff";
    lavender = "#e2c8ff"; # pale purple
    plum = "#4a1480"; # dark purple
    nightshade = "#14062a"; # near-black purple

    # Magentas
    magenta = "#ff3df2"; # neon magenta
    pale_magenta = "#ff9af7";

    # Cyans
    cyan = "#5ef6ff"; # neon cyan
    teal = "#00d9e8";

    # Blues
    sky = "#48c6ff"; # from beans

    # Greens
    green = "#5cff3b"; # neon green
    phosphor = "#00ff00"; # green-screen CRT green
    phosphor_dim = "#00bf00"; # darker phosphor
    phosphor_mid = "#00cc00"; # between phosphor_dim and phosphor
    fern = "#4fbf3a"; # darker green
    jade = "#2fc98f";
    lime = "#ccff00"; # neon lime, from beans
    sage = "#a6f0b0";
    mint = "#c8ffd6";
    forest = "#1f4d2a";
    dark_forest = "#123619";
    deep_forest = "#05210c";
  };

  # Syntax highlighting palette for Helix, Zed, bat and glow. The names are those of Helix's
  # beans theme, a jellybeans variant, and the values are neon ones from above. Functions are
  # yellow, so strings are green: beans' own string color is too close to the primary.
  beans = with smoothbrained; {
    yellow = gold;
    light_yellow = silver;
    yellow_accent = amber;
    green = lime;
    dark_green = green;
    light_blue = sky;
    mid_blue = bright_violet;
    dark_blue = teal;
    blue = sky;
    blue_accent = cyan;
    purple = magenta;
    light_purple = orchid;
    dark_orange = red;
    orange = orange;
    orange_accent = orange;
    light_gray = pewter;
    red = salmon;
    red_accent = red;
    red_error = red;
    diff_plus = green;
  };

  # ── Gruvbox, retro groove palette (morhetz/gruvbox) ──────────────────────
  gruvbox = {
    # Backgrounds, dark to light
    bg_hard = "#1d2021";
    bg = "#282828";
    bg_soft = "#32302f";
    bg1 = "#3c3836";
    bg2 = "#504945";
    bg3 = "#665c54";
    bg4 = "#7c6f64";

    # Foregrounds, light to dark
    fg0 = "#fbf1c7";
    fg1 = "#ebdbb2";
    fg2 = "#d5c4a1";
    fg3 = "#bdae93";
    fg4 = "#a89984";

    # Gray
    gray = "#928374";

    # Neutral accents
    red = "#cc241d";
    green = "#98971a";
    yellow = "#d79921";
    blue = "#458588";
    purple = "#b16286";
    aqua = "#689d6a";
    orange = "#d65d0e";

    # Bright accents
    bright_red = "#fb4934";
    bright_green = "#b8bb26";
    bright_yellow = "#fabd2f";
    bright_blue = "#83a598";
    bright_purple = "#d3869b";
    bright_aqua = "#8ec07c";
    bright_orange = "#fe8019";

    # Faded accents
    faded_red = "#9d0006";
    faded_green = "#79740e";
    faded_yellow = "#b57614";
    faded_blue = "#076678";
    faded_purple = "#8f3f71";
    faded_aqua = "#427b58";
    faded_orange = "#af3a03";

    # Not in gruvbox: violets at the saturation and lightness of its accents,
    # since its purple leans pink
    violet = "#8b60a9";
    bright_violet = "#ab83c3";
    # Between faded_red and red, and between yellow and bright_yellow
    deep_red = "#b51511";
    light_yellow = "#e0a526";
  };

  # ── Terminal ANSI 16-color palette ────────────────────────────────────────
  dank16 = with smoothbrained; {
    bg = base; # black (ANSI 0, black slot)
    red = red; # neon red (ANSI 1)
    green = green; # neon green (ANSI 2)
    yellow = gold; # the primary (ANSI 3, yellow slot)
    violet = violet; # neon violet (ANSI 4, blue slot)
    magenta = magenta; # neon magenta (ANSI 5, magenta slot)
    bright = white; # white (ANSI 6, cyan slot)
    silver = warm_gray; # blue-tinted (ANSI 7, white slot)
    gray = cool_gray; # medium gray (ANSI 8, bright black)
    pink = pink; # neon pink (ANSI 9, bright red)
    bright_green = lime; # bright lime (ANSI 10, bright green)
    cream = warm_cream; # light yellow (ANSI 11, bright yellow)
    bright_violet = bright_violet; # light violet (ANSI 12, bright blue)
    pale_magenta = pale_magenta; # pale magenta (ANSI 13, bright magenta)
    cyan = cyan; # neon cyan (ANSI 14, bright cyan)
    white = white; # white (ANSI 15)
  };

  # ── MD3 semantic roles, referencing smoothbrained values ─────────────────
  # Tertiary is pink, the accent for small spots such as graph lines and links. Purple stays in
  # code, through beans.
  md3 = with smoothbrained; {
    background = base;
    error = salmon;
    error_container = crimson;
    inverse_on_surface = charcoal;
    inverse_primary = umber;
    inverse_surface = silver;
    on_background = silver;
    on_error = maroon;
    on_error_container = blush;
    on_primary = dark_brown;
    on_primary_container = pale_gold;
    on_primary_fixed = espresso;
    on_primary_fixed_variant = bronze;
    on_secondary = dark_sepia;
    on_secondary_container = cream;
    on_secondary_fixed = deep_espresso;
    on_secondary_fixed_variant = deep_umber;
    on_surface = silver;
    on_surface_variant = ash;
    on_tertiary = black_cherry;
    on_tertiary_container = pale_pink;
    on_tertiary_fixed = black_cherry;
    on_tertiary_fixed_variant = mulberry;
    outline = gray;
    outline_variant = slate;
    primary = gold;
    primary_container = bronze;
    primary_fixed = pale_gold;
    primary_fixed_dim = gold;
    scrim = black;
    secondary = tan;
    secondary_container = deep_umber;
    secondary_fixed = cream;
    secondary_fixed_dim = tan;
    shadow = black;
    source_color = source;
    surface = base;
    surface_bright = graphite;
    surface_container = base;
    surface_container_high = dim;
    surface_container_highest = muted;
    surface_container_low = shade;
    surface_container_lowest = abyss;
    surface_dim = base;
    surface_tint = gold;
    surface_variant = slate;
    tertiary = hot_pink;
    tertiary_container = mulberry;
    tertiary_fixed = pale_pink;
    tertiary_fixed_dim = hot_pink;
  };

  # Strips the leading '#' from a hex color, for spicetify which uses bare hex
  stripHash = hex: builtins.substring 1 6 hex;

  # Converts "#RRGGBB" to "R,G,B" decimal string for Qt color schemes
  hexToRgb =
    hex:
    let
      h = builtins.substring 1 6 hex;
      r = hexToInt (builtins.substring 0 2 h);
      g = hexToInt (builtins.substring 2 2 h);
      b = hexToInt (builtins.substring 4 2 h);
    in
    "${toString r},${toString g},${toString b}";
}
