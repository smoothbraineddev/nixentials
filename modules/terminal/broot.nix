{ lib, ... }:
let
  colors = import ../../lib/colors.nix;
in
{
  programs.broot = {
    enable = true;
    enableZshIntegration = true;
    enableNushellIntegration = false; # Our PATH wrapper handles nushell; broot's integration may shadow it

    settings = {
      # The stock skin, dark-blue, has fixed 256-color blues. These are the terminal's ANSI slots.
      imports = lib.mkForce [ "verbs.hjson" ];
      skin = {
        default = "none none";
        directory = "rgb(${colors.hexToRgb colors.smoothbrained.hot_pink}) none bold"; # as in ls-colors.nix
        file = "none none";
        exe = "ansi(2)";
        link = "ansi(14)";
        parent = "ansi(12) none bold";
        tree = "ansi(8)";
        pruning = "ansi(8) none italic";
        selected_line = "none gray(3)";
        char_match = "ansi(5) none bold underlined";
        input = "ansi(15)";
        flag_label = "ansi(8)";
        flag_value = "ansi(3) none bold";
        status_normal = "ansi(7) gray(2)";
        status_bold = "ansi(3) gray(2) bold";
        status_italic = "ansi(3) gray(2) italic";
        status_code = "ansi(5) gray(2)";
        status_ellipsis = "ansi(8) gray(2)";
        status_job = "ansi(3) gray(2)";
        status_error = "ansi(15) ansi(1)";
        scrollbar_track = "ansi(8)";
        scrollbar_thumb = "ansi(3)";
        help_headers = "ansi(3) none bold";
        help_bold = "ansi(15) none bold";
        help_code = "ansi(5)";
        help_table_border = "ansi(8)";
        preview_title = "ansi(3)";
        preview_match = "none ansi(4)";
        git_branch = "ansi(5)";
        git_insertions = "ansi(2)";
        git_deletions = "ansi(1)";
        git_status_modified = "ansi(3)";
        git_status_new = "ansi(2) none bold";
        git_status_other = "ansi(5)";
        perm__ = "ansi(8)";
        perm_r = "ansi(3)";
        perm_w = "ansi(1)";
        perm_x = "ansi(2)";
        owner = "ansi(3)";
        group = "ansi(3)";
        dates = "ansi(4)";
        count = "ansi(5)";
        file_error = "ansi(1)";
      };

      verbs = [
        {
          invocation = "create {new_file}";
          execution = "edit {directory}/{new_file}";
          leave_broot = false;
        }
        {
          invocation = "edit";
          key = "F2";
          shortcut = "e";
          # `edit` (helix.nix) spawns into the running wezterm and swallows its own
          # output. broot splits `execution` on whitespace with no shell, so a
          # redirect can only live inside the script, not here.
          execution = "edit --cwd {root} {file}";
          apply_to = "file";
          leave_broot = false;
        }
        {
          key = "enter";
          execution = "edit --cwd {root} {file}";
          apply_to = "file";
          leave_broot = false;
        }
        {
          key = "alt-j";
          internal = "line_down";
        }
        {
          key = "alt-k";
          internal = "line_up";
        }
        {
          key = "alt-h";
          internal = "back";
        }
        {
          key = "alt-l";
          internal = "open_stay";
        }
      ];
    };
  };
}
