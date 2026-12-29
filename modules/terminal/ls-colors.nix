# Directory names in the accent pink, like the directory in the prompt, and eza's dates in cyan.
# Both are ANSI blue by default, a purple in this palette. eza, fd and the completion read
# LS_COLORS, and only eza reads EZA_COLORS.
{ lib, ... }:
let
  colors = import ../../lib/colors.nix;
  pink = lib.replaceStrings [ "," ] [ ";" ] (colors.hexToRgb colors.smoothbrained.hot_pink);
in
{
  # Before oh-my-zsh, which copies LS_COLORS for the completion
  programs.zsh.initContent = lib.mkBefore ''
    export LS_COLORS="di=1;38;2;${pink}:"''${(j.:.)''${(s.:.)LS_COLORS}:#di=*}
    export EZA_COLORS="da=96"
  '';
}
