# A notification when a system or user unit fails, or when systemd cannot load one. systemd
# only logs both, and OnFailure= never runs for a unit that does not load, such as a timer
# with a bad OnCalendar=. Each unit is reported once, until it has recovered and fails again.
{ lib, pkgs, ... }:
let
  check = pkgs.writeShellApplication {
    name = "failed-units";
    runtimeInputs = with pkgs; [
      coreutils
      gawk
      libnotify
      systemd
    ];
    text = ''
      cd "$STATE_DIRECTORY"
      units() {
        systemctl "$@" list-units --all --plain --no-legend --state=failed,bad-setting,error
      }
      { units; units --user; } | awk '{ print $1 }' | sort -u > now
      touch last
      new=$(comm -13 last now)
      [[ -z $new ]] || notify-send --app-name=systemd "Failed units" "$new"
      mv now last
    '';
  };
in
{
  systemd.user.services.failed-units = {
    Unit.Description = "Report units that failed or do not load";
    Service = {
      Type = "oneshot";
      StateDirectory = "failed-units";
      ExecStart = lib.getExe check;
    };
  };

  systemd.user.timers.failed-units = {
    Unit.Description = "Look for failed units every 15 minutes";
    Timer = {
      OnStartupSec = "2min";
      OnUnitActiveSec = "15min";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
