# Patches the DMS package. The island bar in dms-settings gets its own corner radius, smaller
# gaps between its home groups and at its ends, and separate gaps around the clock. Its clock gets a fixed size and
# weight, its weather icon a fixed size and a small lift, and its temperature digits sit on
# the center line. It also polls system stats every 1s with the dash closed too, and sets the
# dash clock font.
# Click-through desktop widgets move to the background layer, which niri/misc.nix puts in the
# backdrop. OSDs, the island's included, show only on the focused output. The dash overview
# mirrors its cards when it opens from a bar on the right edge.
# All of these live in DMS's QML with no setting. The patch uses --replace-fail, so a DMS
# update that moves those lines fails the build. Needs the dank-material-shell home module.
{ options, ... }:
let
  # Gaps in the vertical island, in px. DMS uses Theme.spacingM (12px) for all of them and has no
  # setting; "Compact" also shrinks text and slots. islandGroupGap is the gap between groups,
  # except next to the clock, which has its own gap above (media) and below (weather).
  # islandEdgeGapTop and islandEdgeGapBottom are the space between the first and last group and
  # the island's ends.
  islandGroupGap = 4;
  islandClockGapAbove = 4;
  islandClockGapBelow = 4;
  islandEdgeGapTop = 4;
  islandEdgeGapBottom = 4;
  # Island corners in px: the expanded views, the compact face and the flare where the notch
  # meets the screen edge. DMS uses Theme.windowRadius for the views and the flare, and a pill
  # radius for the face, which pillTarget caps at half the island's thickness.
  islandCornerRadius = 12;
  # Island clock and date in px, independent of fontScale (14 is fontSizeMedium at scale 1).
  islandClockFontSize = 13;
  islandClockFontWeight = 900;
  # Island weather icon in px. DMS sizes it as the text size plus 2, so fontScale 0.85 gives 14.
  # The temperature below it is padded left by the width of its trailing "°", so the digits sit
  # on the center line.
  islandWeatherIconSize = 16;
  # Moves the island's weather icon and temperature up, in px. The groups' boxes are islandGroupGap
  # apart, but the icon's own padding makes the visible gap above it larger than the clock's gaps.
  islandWeatherLift = 0;
  # Moves the island's temperature right, in px, after the "°" padding has centered its digits.
  # The Grid centers the padded text, so the padding changes by twice this.
  islandTempShift = -1;
  # Dash clock card digits. "Google Sans Flex" equals DMS's defaultFontFamily, so DClockFace uses
  # the variable face and sets the weight (dashOptions.clock.weight in dms-settings) through its
  # wght axis. Any other family gets a static face.
  dashClockFontFamily = "Google Sans Flex";
in
{
  programs.dank-material-shell = {
    package = options.programs.dank-material-shell.package.default.overrideAttrs (old: {
      postInstall = old.postInstall + ''
        substituteInPlace $out/share/quickshell/dms/Modules/DIsland/Activities/HomeCompact.qml \
          --replace-fail \
            "spacing: root.groupSpacing" \
            "spacing: ${toString islandGroupGap}" \
          --replace-fail \
            ": root.groupSpacing / 2" \
            ": ${toString islandGroupGap} / 2" \
          --replace-fail \
            "fontSize: root.textSize
                availableWidth: root.width" \
            "fontSize: ${toString islandClockFontSize}
                fontWeight: ${toString islandClockFontWeight}
                availableWidth: root.width" \
          --replace-fail \
            "name: WeatherService.getWeatherIcon(WeatherService.weather.wCode)
                        size: root.statusIconSize" \
            "name: WeatherService.getWeatherIcon(WeatherService.weather.wCode)
                        size: ${toString islandWeatherIconSize}" \
          --replace-fail \
            "id: content

                    anchors.centerIn: parent" \
            "id: content

                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: (group.clockLead - group.clockTrail) / 2 - (group.vertical && group.isWeather ? ${toString islandWeatherLift} : 0)" \
          --replace-fail \
            "readonly property bool isClock: group.groupId === \"clock\"" \
            "readonly property bool isClock: group.groupId === \"clock\"
                readonly property real clockLead: group.vertical && group.isClock && group.slotIndex > 0 ? ${toString islandClockGapAbove} - ${toString islandGroupGap} : 0
                readonly property real clockTrail: group.vertical && group.isClock && group.slotIndex < root.slots.length - 1 ? ${toString islandClockGapBelow} - ${toString islandGroupGap} : 0" \
          --replace-fail \
            "height: group.vertical ? content.implicitHeight : root.slotSize" \
            "height: group.vertical ? content.implicitHeight + group.clockLead + group.clockTrail : root.slotSize" \
          --replace-fail \
            "text: WeatherService.currentTempText()" \
            "text: WeatherService.currentTempText()
                id: islandTempText
                leftPadding: degreeMetrics.advanceWidth + 2 * ${toString islandTempShift}

                TextMetrics {
                    id: degreeMetrics
                    font: islandTempText.font
                    text: \"°\"
                }"

        substituteInPlace $out/share/quickshell/dms/Modules/DIsland/IslandBarHost.qml \
          --replace-fail \
            "cornerRadius: root.connectedChrome ? Theme.connectedSurfaceRadius : Theme.windowRadius" \
            "cornerRadius: ${toString islandCornerRadius}" \
          --replace-fail \
            "pillRadius: root.setting(\"islandPillShape\") ? root.compactThickness / 2 : BarMetrics.pillRadius(root.compactThickness, root.barConfig?.widgetStyle ?? \"pills\")" \
            "pillRadius: root.setting(\"islandPillShape\") ? root.compactThickness / 2 : ${toString islandCornerRadius}" \
          --replace-fail \
            "notchRadius: BarMetrics.gothRadius(root.barConfig)" \
            "notchRadius: ${toString islandCornerRadius}"

        # homeSlotMargin pads both ends of the island equally, so it takes the mean of the two edge
        # gaps and the column moves by half their difference. HomeCompact's groupSpacing, now read
        # only by edgePad, follows it.
        substituteInPlace $out/share/quickshell/dms/Modules/DIsland/IslandController.qml \
          --replace-fail \
            "readonly property real homeSlotMargin: homeCompactTight ? Theme.spacingS : Theme.spacingM" \
            "readonly property real homeSlotMargin: (${toString islandEdgeGapTop} + ${toString islandEdgeGapBottom}) / 2"
        substituteInPlace $out/share/quickshell/dms/Modules/DIsland/Activities/HomeCompact.qml \
          --replace-fail \
            "id: compactColumn

                anchors.centerIn: parent" \
            "id: compactColumn

                anchors.centerIn: parent
                anchors.verticalCenterOffset: (${toString islandEdgeGapTop} - ${toString islandEdgeGapBottom}) / 2"

        # ClockContent has no weight property; 0 keeps the global weight for the bar clock.
        substituteInPlace $out/share/quickshell/dms/Widgets/ClockContent.qml \
          --replace-fail \
            "property real fontSize: Theme.fontSizeMedium" \
            "property real fontSize: Theme.fontSizeMedium
            property int fontWeight: 0" \
          --replace-fail \
            "font.pixelSize: root.fontSize" \
            "font.pixelSize: root.fontSize
                        font.weight: root.fontWeight > 0 ? root.fontWeight : Theme.fontWeight"

        # Poll system stats every 1s instead of 3s (6s on power saver), and fetch the second
        # sample 250ms after a dash card subscribes instead of 1s, so network and disk rates show sooner.
        # A permanent ref keeps the dash metrics polling with the dash closed. Without it, polling
        # stops when the dash closes, and the sparklines show a gap for that time on the next open.
        substituteInPlace $out/share/quickshell/dms/Services/DgopService.qml \
          --replace-fail \
            "updateInterval: powerSaver ? 6000 : 3000" \
            "updateInterval: powerSaver ? 3000 : 1000" \
          --replace-fail \
            "interval: Timing.second" \
            "interval: 250" \
          --replace-fail \
            "    onDgopAvailableChanged: {" \
            "    Component.onCompleted: addRef([\"cpu\", \"memory\", \"network\", \"disk\"])${"\n\n    "}onDgopAvailableChanged: {"

        # DClockFace has fontFamily and rounded properties that ClockCard does not set. rounded: false
        # sets the font's ROND axis to 20 (squarer corners) instead of 100.
        substituteInPlace $out/share/quickshell/dms/Modules/DDash/Overview/ClockCard.qml \
          --replace-fail \
            "DClockFace {" \
            "DClockFace {
                    fontFamily: \"${dashClockFontFamily}\"
                    rounded: false"

        # Click-through desktop widgets go on the background layer, so niri's place-within-backdrop
        # rule in niri/misc.nix can put them in the backdrop with the wallpaper. On the bottom layer
        # niri draws them on every workspace and moves them with it. The backdrop takes no input,
        # so a widget that is not click-through stays on the bottom layer, where it can be dragged.
        substituteInPlace $out/share/quickshell/dms/Modules/Plugins/DesktopPluginWrapper.qml \
          --replace-fail \
            "            return WlrLayer.Bottom;" \
            "            return root.clickThrough ? WlrLayer.Background : WlrLayer.Bottom;"

        # The dash overview mirrors its cards when it opens from a bar on the right edge, so the
        # cards in column 0 (the notifications in dms-settings) sit at the bar's edge on either
        # side. DMS mirrors the grid only for right-to-left languages. GridLayout.js mirrors the
        # card positions and the drop targets; the cards' contents keep their direction. The
        # overview opens in the dash popout (DashTabHost) or, on an island bar, in the island
        # (HomeExpanded); each passes its own edge.
        substituteInPlace $out/share/quickshell/dms/Modules/DDash/DashTabHost.qml \
          --replace-fail \
            "        if (\"columnCap\" in target)
                    target.columnCap = Qt.binding(() => root.dashHost.columnCap);" \
            "        if (\"columnCap\" in target)
                    target.columnCap = Qt.binding(() => root.dashHost.columnCap);
                if (\"barOnRight\" in target)
                    target.barOnRight = Qt.binding(() => root.dashHost.effectiveBarPosition % 4 === SettingsData.Right);"
        substituteInPlace $out/share/quickshell/dms/Modules/DDash/OverviewTab.qml \
          --replace-fail \
            "    property string preferredFocusId: \"calendar\"" \
            "    property string preferredFocusId: \"calendar\"
            property bool barOnRight: false" \
          --replace-fail \
            "        rowBudget: root.rowBudget" \
            "        rowBudget: root.rowBudget
                mirrored: I18n.isRtl !== root.barOnRight"
        substituteInPlace $out/share/quickshell/dms/Modules/DDash/Overview/DashCardGrid.qml \
          --replace-fail \
            "    property bool live: true" \
            "    property bool live: true
            property bool mirrored: I18n.isRtl" \
          --replace-fail \
            "DashMetrics.gridRowUnit, I18n.isRtl, DashRegistry.isCardAvailable)" \
            "DashMetrics.gridRowUnit, root.mirrored, DashRegistry.isCardAvailable)" \
          --replace-fail \
            "(I18n.isRtl ? b.x - a.x : a.x - b.x)" \
            "(root.mirrored ? b.x - a.x : a.x - b.x)"
        substituteInPlace $out/share/quickshell/dms/Modules/DIsland/Activities/HomeExpanded.qml \
          --replace-fail \
            "            rowBudget: root.controller.dashboardRowBudget" \
            "            rowBudget: root.controller.dashboardRowBudget
                    barOnRight: root.controller.edge === \"right\""

        # OSDs show only on the focused output. DMS shows them on every screen, and redrawing an
        # idle screen wakes an OLED that has blanked itself to prevent burn-in. With no focused
        # output reported, every screen still shows them.
        substituteInPlace $out/share/quickshell/dms/Widgets/DOSD.qml \
          --replace-fail \
            "        if (SessionData.suppressOSD || expanded)
                    return;" \
            "        if (SessionData.suppressOSD || expanded)
                    return;
                const focusedScreen = CompositorService.getFocusedScreenName();
                if (focusedScreen && focusedScreen !== screen?.name)
                    return;"
        substituteInPlace $out/share/quickshell/dms/Modules/DIsland/IslandSystemSource.qml \
          --replace-fail \
            "        if (!enabled || SessionData.suppressOSD)
                    return false;
                return open(activityKind);" \
            "        if (!enabled || SessionData.suppressOSD)
                    return false;
                const focusedScreen = CompositorService.getFocusedScreenName();
                if (focusedScreen && focusedScreen !== controller.screen?.name)
                    return false;
                return open(activityKind);"
      '';
    });
  };
}
