{ pkgs, ... }:
let
  # For `m` alone, while the installed cmatrix stays stock: purple with about one symbol in 100
  # yellow. cmatrix only takes the terminal's eight colors, so magenta becomes 135 (#af5fff),
  # the 256-color purple closest to orchid.
  purpleMatrix = pkgs.cmatrix.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace cmatrix.c \
        --replace-fail "init_pair(COLOR_MAGENTA, COLOR_MAGENTA, -1)" \
          "init_pair(COLOR_MAGENTA, 135, -1)" \
        --replace-fail "COLOR_PAIR(mcolor)" \
          "COLOR_PAIR(mcolor == COLOR_MAGENTA && matrix[i][j].val > ' ' && (i * 7 + j * 13 + matrix[i][j].val) % 100 == 0 ? COLOR_YELLOW : mcolor)"
    '';
  });

  shared = {
    ":q" = "exit";

    # Tools
    cat = "bat";
    zed = "zeditor ./";

    # Misc
    m = "${purpleMatrix}/bin/cmatrix -abC magenta";
  };
in
{
  # The aliases and zsh's fzf-tab preview call these, so the hosts without them get them too.
  home.packages = with pkgs; [
    bat
    cmatrix
    eza
  ];

  programs.zsh.shellAliases = shared // {
    # Clear, then fastfetch with an empty line below, so the logo does not touch the prompt.
    # ./zsh.nix runs it at startup.
    c = "clear; (( $+commands[fastfetch] )) && { fastfetch; echo; }";
    x = "extract";

    ls = "eza";
    l = "eza -lh";
    lT = "eza -lhTL";
    la = "eza -lah";
    laT = "eza -lahTL";
  };

  programs.nushell.shellAliases = shared // {
    l = "ls -l";
    la = "ls -la";
  };
}
