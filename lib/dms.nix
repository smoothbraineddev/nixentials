# DMS config shipped as data. The dms-settings module sets barConfigs to [ bar ],
# dockConfigs to [ dock ], dashCards to dashCards null and lockScreenWidgetInstances to
# lockScreenWidgets, and a consumer replaces each list whole, so this is what a consumer builds
# its own bars, docks, dash and lock screen from, with `bar // { ... }`, `dock // { ... }`,
# `dashCards "gpu:<PCI address>"` and `map`.
let
  # What a bar reserves for its notch next to niri gaps of this size. That is half a gap less than
  # the notch is thick, so its edge is halfway between a window and the next one behind it. The
  # 36px are islandCompactThickness, 2px that DMS adds to it and the 2px of notchExtraWidth in
  # modules/dms-patches.nix.
  islandReserve = gaps: 36 - (gaps + 1) / 2;
in
{
  inherit islandReserve;

  bar = {
    autoHide = false;
    autoHideDelay = 250;
    barInsetPadding = 20;
    borderColor = "surfaceText";
    borderEnabled = false;
    borderOpacity = 1;
    borderThickness = 1;
    bottomGap = 0;
    clickThrough = false;
    dot = false;
    enabled = true;
    followInterfaceStyle = true;
    fontScale = 1;
    gothCornerRadiusOverride = false;
    gothCornerRadiusValue = 12;
    gothCornersEnabled = false;
    hoverPopoutDelay = 150;
    hoverPopouts = true;
    batteryColorMode = "lowcharging";
    id = "default";
    innerPadding = 4;
    island = true;
    islandAlongOffset = 0;
    islandCompactThickness = 32;
    islandDashTabs = false;
    islandReserveThickness = islandReserve 10; # the gaps in modules/niri/layout.nix
    islandFloating = false;
    islandHomeLayout = [
      {
        enabled = true;
        id = "media";
      }
      {
        enabled = true;
        id = "clock";
      }
      {
        enabled = true;
        id = "weather";
      }
      {
        enabled = false;
        id = "status";
      }
      {
        enabled = false;
        id = "volume";
      }
      {
        enabled = false;
        id = "brightness";
      }
      {
        enabled = false;
        id = "notifications";
      }
      {
        enabled = true;
        id = "privacy";
      }
    ];
    islandHoverCloseDelay = 150;
    islandHoverOpenDelay = 150;
    islandInteractionMode = "hybrid";
    islandMediaAutoSwitch = false;
    islandMediaClockVisible = true;
    islandMediaLyrics = true;
    islandNotch = true;
    islandNotificationExpand = true;
    islandNotificationPopups = false;
    islandOuterGap = 3;
    islandPalette = "default";
    islandPlacement = "edge";
    islandRouteLauncher = "island";
    islandRoutePowerMenu = "island";
    islandSatelliteBackground = false;
    islandSatelliteGap = 0;
    islandSatelliteGothCorners = false;
    islandSatellitePosition = "island";
    islandSystemOsd = true;
    leftWidgets = [
      {
        enabled = true;
        id = "appsDock";
        runningAppsCompactMode = true;
        appsDockEnlargeOnHover = true;
        appsDockIconSizePercentage = 100;
      }
      {
        enabled = true;
        id = "workspaceSwitcher";
        workspaceIndicatorCompact = true;
        workspaceFocusedBorderColor = "primary";
        workspaceFocusedBorderEnabled = true;
        workspaceFocusedBorderThickness = 1;
      }
      # Room above the island. islandSatelliteGap would add it below as well.
      {
        enabled = true;
        id = "spacer";
        size = 5;
      }
    ];
    maximizeDetection = true;
    maximizeWidgetIcons = false;
    maximizeWidgetText = false;
    name = "Main Bar";
    noBackground = true;
    openOnOverview = true;
    popupGapsAuto = true;
    popupGapsManual = 4;
    position = 3;
    rightWidgets = [
      {
        enabled = true;
        id = "systemTray";
        overflowMode = "section";
        trayUseInlineExpansion = true;
      }
      # Takes no space unless Caps Lock is on.
      {
        enabled = true;
        id = "capsLockIndicator";
      }
      {
        enabled = true;
        id = "sysmon";
        metrics = [
          {
            device = "cpu";
            vals = [ "usage" ];
          }
        ];
        popout = "processes";
      }
      {
        enabled = true;
        id = "sysmon";
        metrics = [
          {
            device = "memory";
            vals = [ "used" ];
          }
        ];
        popout = "processes";
      }
      {
        enabled = true;
        id = "controlCenterButton";
        showAudioIcon = false;
        showDoNotDisturbIcon = true;
        showIdleInhibitorIcon = true;
        showPrinterIcon = true;
      }
      {
        enabled = true;
        id = "battery";
        batteryStyle = "icon";
        batteryDirection = "vertical";
        showBatteryPercentOnlyOnBattery = true;
        showBatteryPowerCharging = true;
      }
    ];
    screenPreferences = [
      "all"
    ];
    scrollEnabled = false;
    scrollXBehavior = "none";
    scrollYBehavior = "focusWindow";
    shadowColorMode = "text";
    shadowCustomColor = "#000000";
    shadowIntensity = 0;
    shadowOpacity = 60;
    showOnLastDisplay = true;
    showOnWindowsOpen = true;
    spacing = 4;
    squareCorners = false;
    transparency = 1;
    visible = true;
    widgetFollowInterfaceStyle = true;
    widgetOutlineColor = "primary";
    widgetOutlineEnabled = false;
    widgetOutlineOpacity = 1;
    widgetOutlineThickness = 1;
    widgetPadding = 5;
    widgetTransparency = 1;
    islandRouteNotificationCenter = "island";
    islandRouteControlCenter = "bar";
    # The dash opens as the popout with its tabs instead of the island's overview.
    islandRouteDash = "bar";
    islandRouteMedia = "island";
    islandRouteWallpaper = "island";
    islandRouteWeather = "island";
    islandRouteClipboard = "island";
    islandHomeCompactTight = false;
    surfaceColor = "default";
    islandHighContrast = false;
    surfaceCustomColor = "#25003b";
    widgetStyle = "pills";
  };

  dock = {
    id = "dock";
    name = "Dock";
    enabled = true;
    notch = false;
    screenPreferences = [
      "all"
    ];
    showOnLastDisplay = true;
    position = 1;
    mode = "compact";
    taskbarAlign = "center";
    widgetExpansion = "inline";
    iconSize = 32;
    spacing = 4;
    itemSpacing = 4;
    margin = 8;
    bottomGap = 0;
    transparency = 0;
    followInterfaceStyle = false;
    autoHide = false;
    smartAutoHide = true;
    useOverlayLayer = true;
    editOnRightClick = false;
    showEditWidgetsInContextMenu = true;
    # Opens a new window instead of closing one
    middleClickAction = "launch";
    showOnFullscreen = true;
    openOnOverview = true;
    groupByApp = true;
    separatePinnedAndRunningApps = false;
    restoreSpecialWorkspaceOnClick = false;
    # Lists only the windows on the dock's own screen, so a pinned app with no window there launches
    # a new one, even with windows elsewhere (ApplicationStrip.qml in the package).
    isolateDisplays = true;
    indicatorStyle = "circle";
    borderEnabled = false;
    borderColor = "surfaceText";
    borderOpacity = 1;
    borderThickness = 1;
    launcherEnabled = false;
    launcherLogoMode = "os";
    launcherLogoCustomPath = "";
    launcherLogoColorOverride = "";
    launcherLogoSizeOffset = 0;
    launcherLogoBrightness = 0.5;
    launcherLogoContrast = 1;
    maxVisibleApps = 0;
    maxVisibleRunningApps = 0;
    showOverflowBadge = true;
    showRunningApps = true;
    showTrash = true;
    trashFileManager = "nautilus";
    trashCustomCommand = "";
    magnification = true;
    magnificationScale = 125;
    magnificationProfile = "parabolic";
    magnificationExpand = true;
    order = [ ];
    widgets = [
      {
        enabled = true;
        id = "dock_launcher";
        widgetId = "dockLauncher";
      }
      {
        appsDockColorizeActive = false;
        enabled = true;
        id = "dock_apps";
        runningAppsCurrentWorkspace = false;
        widgetId = "appsDock";
      }
      {
        enabled = true;
        id = "dock_trash";
        widgetId = "dockTrash";
      }
    ];
  };

  # The dash overview. gpu is the GPU's device key, "gpu:" and its PCI address as dgop's busId
  # reports it. DMS has no key for "any GPU", so null puts the network there.
  dashCards =
    gpu:
    let
      # A system monitor card with the graphs layout, two columns wide. The dash mirrors its columns
      # by the bar's side, so the last columns are the ones toward the middle of the screen.
      graph = row: name: device: vals: config: {
        id = "sysmon";
        instanceId = "graph-${name}";
        col = 6;
        inherit row;
        w = 2;
        h = 1;
        config = {
          layout = "graphs";
          legend = "inline";
          metrics = [
            {
              inherit device vals;
              graph = false;
              on = true;
            }
          ];
        }
        // config;
      };
    in
    [
      {
        id = "clock";
        col = 3;
        row = 0;
        w = 2;
        h = 1;
      }
      {
        id = "weather";
        col = 5;
        row = 0;
        w = 1;
        h = 1;
      }
      {
        id = "notifications";
        col = 0;
        row = 0;
        w = 3;
        h = 5;
      }
      {
        id = "calendar";
        col = 3;
        row = 1;
        w = 3;
        h = 4;
      }
      (graph 0 "cpu" "cpu" [ "usage" ] { style = "graph"; })
      (graph 1 "memory" "memory" [ "used" ] { })
      (
        if gpu == null then
          graph 2 "net" "net" [ "down" "up" ] { style = "graph"; }
        else
          graph 2 "gpu" gpu [ "usage" ] { style = "graph"; }
      )
      (graph 3 "disk" "disk" [ "space" ] { style = "graph"; })
      {
        id = "wellbeing";
        col = 6;
        row = 4;
        w = 2;
        h = 1;
      }
    ];

  lockScreenWidgets = [
    {
      config = {
        autoPosition = true;
        colorMode = "default";
        customColor = "#ffffff";
        displayPreferences = [
          "all"
        ];
        fontFamily = "";
        showAnalogNumbers = false;
        showAnalogSeconds = true;
        showDate = false;
        showDigitalSeconds = false;
        style = "expressive";
        syncPositionAcrossScreens = true;
        transparency = 0;
        twoTone = true;
        weight = 0;
      };
      enabled = true;
      id = "lock_clock";
      widgetType = "desktopClock";
    }
    {
      config = {
        colorMode = "default";
        customColor = "#ffffff";
        displayPreferences = [
          "all"
        ];
        format = "short";
        syncPositionAcrossScreens = true;
      };
      enabled = false;
      id = "lock_date";
      widgetType = "lockDate";
    }
    {
      config = {
        displayPreferences = [
          "all"
        ];
        passwordVisibility = "typing";
        profileVisibility = "typing";
        style = "minimal";
        syncPositionAcrossScreens = true;
      };
      enabled = true;
      id = "lock_auth";
      widgetType = "lockAuth";
    }
    {
      config = {
        displayPreferences = [
          "all"
        ];
        mode = 2;
        syncPositionAcrossScreens = true;
      };
      enabled = true;
      id = "lock_notifications";
      widgetType = "lockNotifications";
    }
    {
      config = {
        background = false;
        displayPreferences = [
          "all"
        ];
        showMediaPlayer = true;
        showWeather = true;
        syncPositionAcrossScreens = true;
      };
      enabled = true;
      id = "lock_status";
      widgetType = "lockStatus";
    }
    {
      config = {
        displayPreferences = [
          "all"
        ];
        shape = "round";
        syncPositionAcrossScreens = true;
      };
      enabled = false;
      id = "lock_power";
      widgetType = "lockPower";
    }
  ];
  # The greeter list as DMS builds it from the lock screen list while greeterFollowLockScreen
  # is on (greeterWidgetsFromLock in DCommon/Common/settings/SharedSettingsSpec.js): the lock
  # widgets the greeter can show, then the session picker.
  greeterWidgets =
    lockWidgets:
    builtins.filter (
      w:
      builtins.elem w.widgetType [
        "desktopClock"
        "lockDate"
        "lockAuth"
        "lockStatus"
        "lockPower"
      ]
    ) lockWidgets
    ++ [
      {
        config = {
          displayPreferences = [
            "all"
          ];
          syncPositionAcrossScreens = true;
        };
        enabled = true;
        id = "greeter_session";
        widgetType = "greeterSession";
      }
    ];
}
