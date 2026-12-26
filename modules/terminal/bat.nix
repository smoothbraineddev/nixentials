# bat with the code colors of Helix and Zed.
{ lib, pkgs, ... }:
let
  colors = import ../../lib/colors.nix;
  c = colors.beans;

  rule = scope: foreground: {
    inherit scope;
    settings = { inherit foreground; };
  };

  theme = {
    name = "smoothbrained";
    settings = [
      {
        settings = {
          background = colors.md3.background;
          foreground = c.light_yellow;
          caret = c.dark_blue;
          lineHighlight = colors.md3.surface_container_highest;
          gutterForeground = colors.md3.outline_variant;
        };
      }
      (rule "comment, punctuation.definition.comment" c.light_gray)
      (rule "string, punctuation.definition.string, markup.raw" c.dark_green)
      (rule "string.regexp, constant.character.escape" c.light_purple)
      (rule "constant, constant.numeric" c.dark_orange)
      (rule "constant.language" c.yellow)
      (rule "keyword, storage, storage.type, storage.modifier, punctuation" c.mid_blue)
      (rule "keyword.operator, variable.other.member, support.type.property-name, meta.mapping.key string" c.light_purple)
      (rule "entity.name.function, support.function, variable.function, variable.parameter" c.yellow)
      (rule "support.macro, entity.name.macro, meta.annotation, variable.annotation, entity.other.attribute-name" c.green)
      (rule "entity.name.type, entity.name.class, entity.name.struct, entity.name.enum, entity.name.trait, entity.name.impl, support.type, support.class, entity.name.tag, storage.type.numeric" c.light_blue)
      (rule "entity.name.namespace, entity.name.module" c.light_purple)
      (rule "markup.heading, entity.name.section" c.yellow)
      (rule "markup.underline.link" c.light_blue)
      (rule "markup.inserted, markup.inserted.diff" c.diff_plus)
      (rule "markup.deleted, markup.deleted.diff, invalid" c.red_accent)
      (rule "markup.changed, meta.diff.range" c.light_purple)
    ];
  };
in
{
  programs.bat = {
    enable = true;
    config.theme = "smoothbrained";
    themes.smoothbrained.src = pkgs.writeText "smoothbrained.tmTheme" (
      lib.generators.toPlist { escape = true; } theme
    );
  };
}
