{ ... }:
let
  c = import ../../lib/colors.nix;
  # The edges between segments, slanted like the cut window corners
  r_edge = ""; # U+E0B8, the arrow is U+E0B0
  l_edge = ""; # U+E0BE, the arrow is U+E0B2
  # The end of the left prompt, before the cursor
  arrow = ""; # U+E0B0

  # The former colors, muted gruvbox segments with a yellow directory
  gruvbox = {
    ends = c.smoothbrained.warm_gray; # os and time
    on_ends = c.gruvbox.bg;
    dir = c.gruvbox.yellow;
    on_dir = c.smoothbrained.white;
    git = c.gruvbox.aqua;
    on_git = c.smoothbrained.white;
    lang = c.gruvbox.blue; # languages and nix shells
    on_lang = c.smoothbrained.white;
    env = c.smoothbrained.cool_gray; # direnv, docker and the duration
    on_env = c.smoothbrained.white;
    docker = c.gruvbox.bright_blue;
    back = c.smoothbrained.black; # status, host and VM name
    host = c.gruvbox.yellow;
    ok = c.gruvbox.green;
    bad = c.gruvbox.red;
    odd = c.gruvbox.orange;
  };
in
{
  programs.starship = {
    enable = true;
    enableNushellIntegration = false;
    settings = {
      "$schema" = "https://starship.rs/config-schema.json";

      format = "$os[${r_edge}](fg:ends bg:dir)$directory[${r_edge}](fg:dir bg:git)$git_branch$git_status[${r_edge}](fg:git bg:lang)$c$cpp$rust$golang$nodejs$php$java$kotlin$haskell$python\${env_var.IN_NIX_SHELL}[${r_edge}](fg:lang bg:env)$direnv$docker_context[${arrow}](fg:env) ";
      right_format = "$status$hostname\${env_var.VMSHELL_NAME}[${l_edge}](fg:env bg:back)$cmd_duration[${l_edge}](fg:ends bg:env)$time";
      add_newline = false;
      # The default 500 ms is too short for a first `rustc --version` in a fresh dev shell.
      command_timeout = 2000;

      line_break.disabled = false;

      palette = "black_ice";
      palettes = {
        inherit gruvbox;
        # The palette's own neon colors: purple directory, yellow git, cyan languages. The ends match
        # the terminal's text and the focus ring.
        black_ice = gruvbox // {
          ends = c.md3.on_surface;
          dir = c.smoothbrained.purple;
          git = c.smoothbrained.gold;
          on_git = c.smoothbrained.black;
          lang = c.smoothbrained.teal;
          on_lang = c.smoothbrained.black;
          host = c.smoothbrained.gold;
          ok = c.smoothbrained.green;
          bad = c.smoothbrained.red;
          odd = c.smoothbrained.orange;
        };
      };

      os = {
        disabled = false;
        style = "bg:ends fg:on_ends";
        format = "[ $symbol ]($style)";
        symbols = {
          NixOS = "";
          Arch = "󰣇";
          Fedora = "󰣛";
          Linux = "󰌽";
          Macos = "󰀵";
          Android = "";
          Windows = "󰍲";
        };
      };

      directory = {
        style = "fg:on_dir bg:dir";
        format = "[  $path ]($style)";
        truncation_length = 3;
        truncation_symbol = "…/";
      };

      git_branch = {
        symbol = "";
        style = "bg:git";
        format = "[[ $symbol $branch ](fg:on_git bg:git)]($style)";
      };

      git_status = {
        style = "bg:git";
        ahead = "⇡\${count}";
        diverged = "⇕⇡\${ahead_count}⇣\${behind_count}";
        behind = "⇣\${count}";
        format = "[[($all_status $ahead_behind)](fg:on_git bg:git)]($style)";
      };

      nodejs = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      c = {
        symbol = " ";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      cpp = {
        symbol = " ";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      rust = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      golang = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      php = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      java = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      kotlin = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      haskell = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };
      python = {
        symbol = "";
        style = "bg:lang";
        format = "[[ $symbol( $version) ](fg:on_lang bg:lang)]($style)";
      };

      direnv = {
        disabled = false;
        symbol = "󰲋 ";
        style = "bg:env";
        format = "[[ $symbol$loaded/$allowed ](fg:on_env bg:env)]($style)";
        allowed_msg = "✓";
        not_allowed_msg = "?";
        denied_msg = "✗";
        loaded_msg = "✓";
        unloaded_msg = "✗";
      };

      docker_context = {
        symbol = "";
        style = "bg:env";
        format = "[[ $symbol( $context) ](fg:docker bg:env)]($style)";
      };

      hostname = {
        ssh_only = true;
        ssh_symbol = "@";
        style = "bg:back";
        format = "[[ $ssh_symbol$hostname ](fg:host bg:back)]($style)";
      };

      status = {
        disabled = false;
        format = "$symbol";
        symbol = "[✗ ](bold fg:bad bg:back)";
        success_symbol = "[✓ ](bold fg:ok bg:back)";
        sigint_symbol = "[INT ✗ ](bold fg:bad bg:back)";
        not_found_symbol = "[? ](bold fg:odd bg:back)";
      };

      cmd_duration = {
        disabled = false;
        min_time = 2000;
        format = "[ took $duration  ](fg:on_env bg:env)";
        show_milliseconds = false;
      };

      time = {
        disabled = false;
        time_format = "%R";
        style = "bg:ends";
        format = "[[ at $time  ](fg:on_ends bg:ends)]($style)";
      };

      character = {
        disabled = false;
        success_symbol = "[❯](bold fg:ok)";
        error_symbol = "[❯](bold fg:bad)";
        vimcmd_symbol = "[❮](bold fg:ok)";
        vimcmd_replace_one_symbol = "[❮](bold fg:on_env)";
        vimcmd_replace_symbol = "[❮](bold fg:on_env)";
        vimcmd_visual_symbol = "[❮](bold fg:host)";
      };

      # Set only inside vmshell VMs, so the host never shows this segment.
      # vmshell can turn off hostname in a VM and replace this format with
      # the VM's own color; the yellow is a fallback.
      env_var.VMSHELL_NAME = {
        variable = "VMSHELL_NAME";
        style = "bg:back";
        format = "[[ vm:$env_value ](fg:host bg:back)]($style)";
      };

      env_var.IN_NIX_SHELL = {
        symbol = "";
        variable = "IN_NIX_SHELL";
        style = "bg:lang";
        format = "[[ $symbol $env_value ](fg:on_lang bg:lang)]($style)";
      };

    };
  };
}
