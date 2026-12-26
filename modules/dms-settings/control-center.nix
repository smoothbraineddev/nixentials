{ lib, ... }:
let
  tile =
    col: row: w: id: extra:
    {
      inherit
        col
        row
        w
        id
        ;
      enabled = true;
      h = 1;
    }
    // extra;
  small.small = true;
in
{
  programs.dank-material-shell.settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
    controlCenterColumns = 8;
    controlCenterWidgets = [
      (tile 0 0 4 "user" { shape = "circle"; })
      (tile 4 0 1 "airplaneMode" { })
      (tile 5 0 1 "settings" small)
      (tile 6 0 1 "lock" small)
      (tile 7 0 1 "power" small)
      (tile 0 1 4 "brightnessSlider" small)
      (tile 4 1 4 "volumeSlider" small)
      (tile 0 2 3 "wifi" { })
      (tile 3 2 1 "builtin_vpn" { })
      (tile 4 2 4 "bluetooth" { })
      (tile 0 3 4 "screenshot" { })
      (tile 4 3 4 "audioOutput" { })
      (tile 0 4 4 "colorPicker" { })
      (tile 4 4 4 "audioInput" { })
      (tile 0 5 4 "nightMode" { })
      (tile 4 5 4 "doNotDisturb" { })
      (tile 0 6 4 "diskUsage" {
        instanceId = "disk-root";
        mountPath = "/";
        showMountPath = true;
      })
      (tile 4 6 4 "idleInhibitor" { })
      (tile 0 7 7 "runningApps" small)
      (tile 7 7 1 "edit" { })
    ];
  };
}
