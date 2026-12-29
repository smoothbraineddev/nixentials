{ lib, pkgs, ... }:
{
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = [ "JetBrainsMono Nerd Font" ];
  };

  programs.wezterm = {
    enable = true;
    # Both patches add an option, which the config below turns on. They make every WezTerm update
    # compile locally.
    package = pkgs.wezterm.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        ../../../patches/wezterm-extend-background.patch
        ../../../patches/wezterm-anchor-bottom.patch
      ];
    });
    extraConfig = lib.mkMerge [
      (lib.mkOrder 100 ''
        local config = wezterm.config_builder()

        config.default_prog = { 'zsh' }

        config.enable_wayland = true

        -- Window
        config.window_decorations = "NONE"
        -- With 4px at the bottom, 66 lines fit exactly on a 1080px high screen with 10px gaps
        config.window_padding = { left = 5, right = 5, top = 0, bottom = 4 }
        -- The colors at the ends of the prompt continue through the padding (patched in)
        config.extend_background_to_window_edge = true
        -- The prompt starts at the bottom, blank rows go above the text. A bottom row that starts
        -- with a background color, like the prompt, skips the bottom padding (patched in)
        config.anchor_text_to_bottom = true
        -- The pixels left over from whole rows go to the top
        config.window_content_alignment = { horizontal = 'Left', vertical = 'Bottom' }
        config.window_background_opacity = 1.0
        config.enable_tab_bar = false
        config.window_close_confirmation = 'NeverPrompt'
        config.adjust_window_size_when_changing_font_size = false

        -- Font
        config.font = wezterm.font('JetBrainsMono Nerd Font')
        config.font_size = 9.0

        -- Scrollback
        config.scrollback_lines = 3023

        -- Cursor
        config.default_cursor_style = 'BlinkingBlock'
        config.cursor_blink_rate = 500
        config.cursor_blink_ease_in = 'Constant'
        config.cursor_blink_ease_out = 'Constant'

        -- Mouse
        config.hide_mouse_cursor_when_typing = true

        -- Bell
        config.audible_bell = 'Disabled'

        -- Match alacritty: bold text does NOT substitute bright color variants
        config.bold_brightens_ansi_colors = false

        -- Keybindings
        config.keys = {
          { key = 'Return', mods = 'SHIFT', action = wezterm.action.SendString '\n' },

          -- Wayland clipboard offer is only delivered to the focused surface, so WezTerm
          -- window B never receives the offer from window A. Bypass PasteFrom entirely.
          -- Fix pending: https://github.com/wezterm/wezterm/pull/7034
          { key = 'V', mods = 'CTRL|SHIFT', action = wezterm.action_callback(function(_, pane)
              local success, stdout = wezterm.run_child_process({ 'wl-paste', '--no-newline' })
              if success then pane:send_text(stdout) end
            end) },

          -- New WezTerm window in the current pane's cwd. In a vmshell session whose
          -- hooks set the user vars vmshell (the instance) and vmshell_cwd (the guest
          -- directory), the new window opens a terminal in that VM and directory. In a
          -- dev shell, which zsh reports in the user vars devshell (the command) and
          -- devshell_dir (where it ran, for relative flake refs), the new window reruns
          -- the command there and the zsh inside changes to the pane's cwd.
          { key = 'N', mods = 'CTRL|SHIFT', action = wezterm.action_callback(function(window, pane)
              local vars = pane:get_user_vars()
              local url = pane:get_current_working_dir()
              local cwd = url and url.file_path or nil
              if vars.vmshell and vars.vmshell ~= "" then
                local args = { 'vmshell', vars.vmshell }
                if vars.vmshell_cwd and vars.vmshell_cwd ~= "" then
                  table.insert(args, '--cd')
                  table.insert(args, vars.vmshell_cwd)
                end
                window:perform_action(wezterm.action.SpawnCommandInNewWindow { args = args }, pane)
                return
              end
              if vars.devshell and vars.devshell ~= "" then
                window:perform_action(wezterm.action.SpawnCommandInNewWindow {
                  -- nix-your-shell's functions make the dev shell start zsh, as in the pane.
                  args = { 'zsh', '-c', 'eval "$(nix-your-shell zsh)" && cd -- "$DEVSHELL_DIR" && eval "$DEVSHELL_CMD"' },
                  cwd = cwd,
                  set_environment_variables = {
                    DEVSHELL_CMD = vars.devshell,
                    DEVSHELL_DIR = vars.devshell_dir,
                    DEVSHELL_CD = cwd,
                  },
                }, pane)
                return
              end
              window:perform_action(wezterm.action.SpawnCommandInNewWindow { cwd = cwd }, pane)
            end) },
        }
      '')
      (lib.mkOrder 9999 ''
        return config
      '')
    ];
  };
}
