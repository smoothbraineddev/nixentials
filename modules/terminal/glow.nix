# glow's Markdown style, in ANSI slots so it follows the terminal's palette. Code blocks need hex
# colors, since chroma does not know the slots.
{ pkgs, ... }:
let
  c = (import ../../lib/colors.nix).beans;
  style = (pkgs.formats.json { }).generate "glow-style.json" {
    document = {
      block_prefix = "\n";
      block_suffix = "\n";
      margin = 2;
    };
    block_quote = {
      color = "12";
      indent = 1;
      indent_token = "│ ";
    };
    list.level_indent = 2;
    heading = {
      block_suffix = "\n";
      color = "3";
      bold = true;
    };
    h1 = {
      prefix = " ";
      suffix = " ";
      color = "0";
      background_color = "3";
      bold = true;
    };
    h2.prefix = "## ";
    h3.prefix = "### ";
    h4.prefix = "#### ";
    h5.prefix = "##### ";
    h6 = {
      prefix = "###### ";
      bold = false;
    };
    strikethrough.crossed_out = true;
    emph.italic = true;
    strong = {
      color = "15";
      bold = true;
    };
    hr = {
      color = "8";
      format = "\n--------\n";
    };
    item.block_prefix = "• ";
    enumeration.block_prefix = ". ";
    task = {
      ticked = "[✓] ";
      unticked = "[ ] ";
    };
    link = {
      color = "14";
      underline = true;
    };
    link_text = {
      color = "4";
      bold = true;
    };
    image = {
      color = "14";
      underline = true;
    };
    image_text = {
      color = "8";
      format = "Image: {{.text}} →";
    };
    code = {
      color = "5";
    };
    code_block = {
      color = "7";
      margin = 2;
      chroma = {
        comment.color = c.light_gray;
        keyword.color = c.mid_blue;
        keyword_type.color = c.light_blue;
        operator.color = c.light_purple;
        punctuation.color = c.mid_blue;
        name_function.color = c.yellow;
        name_builtin.color = c.green;
        name_tag.color = c.light_blue;
        name_attribute.color = c.green;
        literal_number.color = c.dark_orange;
        literal_string.color = c.dark_green;
        generic_deleted.color = c.red_accent;
        generic_inserted.color = c.diff_plus;
      };
    };
    table = { };
    definition_description.block_prefix = "\n→ ";
  };
in
{
  xdg.configFile."glow/glow.yml".text = ''
    style: "${style}"
    mouse: false
    pager: false
    width: 100
  '';
}
