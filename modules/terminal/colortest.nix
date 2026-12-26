# colortest prints output that uses most of the terminal palette, to judge a color change.
{ pkgs, ... }:
{
  home.packages = [
    (pkgs.writeShellApplication {
      name = "colortest";
      # No errexit or pipefail: head closes the pipe early, and git diff exits 1 on a difference
      bashOptions = [ "nounset" ];
      runtimeInputs = with pkgs; [
        bat
        eza
        fd
        git
      ];
      text = ''
        section() { printf '\n\e[1m== %s\e[0m\n' "$1"; }
        section "palette 0-15"
        for i in {0..15}; do printf '\e[48;5;%sm %2s \e[0m' "$i" "$i"; done
        echo
        for i in {0..15}; do printf '\e[38;5;%sm %2s \e[0m' "$i" "$i"; done
        echo
        section "eza -la /etc"
        eza -la --color=always /etc | head -20
        section "fd /etc"
        fd --color=always . /etc | head -20
        section "bat"
        bat --color=always --paging=never /etc/os-release
        section "git diff"
        git --no-pager diff --no-index --color=always --stat -p /etc/hostname /etc/os-release | head -15
        if command -v journalctl >/dev/null; then
          section "journalctl warnings"
          journalctl -b -p warning --no-pager | tail -15
          section "systemctl status"
          SYSTEMD_COLORS=1 systemctl status --no-pager | head -20
        fi
        if git rev-parse --git-dir >/dev/null 2>&1; then
          section "git log"
          git --no-pager log --graph --oneline --decorate --all --color=always | head -20
        fi
      '';
    })
  ];
}
