{ lib, ... }:
{
  programs.dank-material-shell.settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
    dashTabs = [
      {
        enabled = true;
        id = "overview";
      }
      {
        enabled = true;
        id = "media";
      }
      {
        enabled = true;
        id = "wallpaper";
      }
      {
        enabled = true;
        id = "weather";
      }
      {
        enabled = true;
        id = "wellbeing";
      }
      {
        enabled = true;
        id = "notifications";
      }
    ];
    dashCards = (import ../../lib/dms.nix).dashCards null;
    dashOptions = {
      calendar = {
        weekends = true;
      };
      overview = {
        panelColumns = 8;
      };
      wallpaper = {
        panelRows = 5;
      };
      clock = {
        seconds = false;
        weight = 900;
      };
      media = {
        artStyle = "circle";
        playerStyle = "material";
      };
      weather = {
        city = true;
        widgets = [
          {
            col = 0;
            graphics = true;
            h = 2;
            id = "conditions";
            row = 0;
            w = 2;
          }
          {
            col = 2;
            graphics = true;
            h = 2;
            id = "daily";
            row = 0;
            w = 2;
          }
          {
            col = 0;
            graphics = true;
            h = 2;
            id = "hourly";
            row = 2;
            w = 4;
          }
          {
            col = 1;
            graphics = true;
            h = 2;
            id = "humidity";
            row = 4;
            w = 1;
          }
          {
            col = 0;
            graphics = true;
            h = 2;
            id = "wind";
            row = 4;
            w = 1;
          }
          {
            col = 2;
            graphics = true;
            h = 2;
            id = "precipitation";
            row = 4;
            w = 1;
          }
          {
            col = 3;
            graphics = true;
            h = 2;
            id = "pressure";
            row = 4;
            w = 1;
          }
        ];
        panelColumns = 7;
      };
      wellbeing = {
        panelColumns = 5;
        panelRows = 5;
      };
    };
  };
}
