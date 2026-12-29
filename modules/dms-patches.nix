# Patches the DMS package. The island bar in dms-settings and the popouts get two cut
# corners, small ones on the closed island, which also loses its flares at the screen edge. The island gets smaller gaps between its
# home groups and at its ends, and separate gaps around the clock. Its clock gets a fixed size and
# weight, its weather icon a fixed size and a small lift, and its temperature digits sit on
# the center line. It also polls system stats every 1s with the dash closed too, colors the
# system monitor's graphs, and sets the dash clock's font and color.
# Click-through desktop widgets move to the background layer, which niri/misc.nix puts in the
# backdrop. OSDs, the island's included, show only on the focused output. The dash overview
# mirrors its cards when it opens from a bar on the right edge, and a card then has a resize
# handle on either side. A closed dock folder draws its icons without offscreen textures.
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
  islandClockGapAbove = 6;
  islandClockGapBelow = 6;
  islandEdgeGapTop = 10;
  islandEdgeGapBottom = 8;
  # The 45-degree cuts in px, the size of the window cuts in lib/niri.nix. The popouts (dash,
  # control center, the bar's popouts) are cut top left and bottom right, like windows.
  cutSize = 12;
  # The notch has smaller cuts, at both corners away from the screen edge. While a popout (dash,
  # launcher) opens out of it, they change into the popouts' cuts.
  notchCutSize = 5;
  # Extra px on the side of a left or right bar's closed notch that faces the desktop. DMS puts
  # its content 1px off center, toward the desktop.
  notchExtraWidth = 2;
  # Corners of an island that is not a notch, in px. DMS uses Theme.windowRadius for the expanded
  # views and a pill radius for the compact face.
  islandCornerRadius = 4;
  # The shadow's shader only knows arcs. An arc of this radius comes closest to a cut of cutSize,
  # and the island scales it with its cuts.
  cutShadowRadius = 20;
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
  # Dash clock card digits. Only DMS's defaultFontFamily, "Google Sans Flex", gets the variable
  # face. Any other family gets the static face nearest to dashOptions.clock.weight in dms-settings.
  dashClockFontFamily = "Chakra Petch";
  dashClockColor = (import ../lib/colors.nix).smoothbrained.white;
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
            "notchRadius: 0"

        # GothCorner draws the flares of the dock and the bars as a triangle whose long side
        # is an arc. A line in place of the arc makes the cut. DMS's blur region keeps the arc.
        substituteInPlace $out/share/quickshell/dms/Modules/SurfaceWidgets/GothCorner.qml \
          --replace-fail 'A ''${rx} ''${ry} 0 0 1' 'L' \
          --replace-fail 'A ''${rx} ''${ry} 0 0 0' 'L'

        # A closed dock folder draws its icons directly. DMS rounds the tile's corners through
        # offscreen textures, which it draws once and keeps. On an NVIDIA card they went blank, and
        # the folder stayed empty. At a small corner radius the icons look the same without them.
        substituteInPlace $out/share/quickshell/dms/Widgets/AppFolderIcon.qml \
          --replace-fail 'ClippingRectangle {' 'Item {' \
          --replace-fail 'radius: root.shaped ? 0 : Theme.fullRadius(width, height)' "" \
          --replace-fail 'color: "transparent"' ""

        # The notch's outline, on the island's own rectangle, whose fill and border turn off for it.
        # The shape's antialiasing leaves its outermost pixel empty, so it runs past the screen edge,
        # by 2px, which edgeCut adds to a cut at that edge.
        install -m644 ${./dms-cut-rectangle.qml} $out/share/quickshell/dms/Common/CutRectangle.qml
        substituteInPlace $out/share/quickshell/dms/Modules/DIsland/DIslandSurface.qml \
          --replace-fail \
            "        color: root.embedded && !root.ownColor ? \"transparent\" : root.effectiveSurfaceColor
                border.width: root.notificationAccentColor" \
            "        color: root.notch ? \"transparent\" : island.fill
                border.width: root.notch ? 0 : island.edgeWidth
                border.color: island.edgeColor
                property color fill: root.embedded && !root.ownColor ? \"transparent\" : root.effectiveSurfaceColor
                readonly property real edgeWidth: root.notificationAccentColor" \
          --replace-fail \
            "        border.color: root.notificationAccentColor" \
            "        property color edgeColor: root.notificationAccentColor" \
          --replace-fail "Behavior on color {" "Behavior on fill {" \
          --replace-fail "Behavior on border.color {" "Behavior on edgeColor {" \
          --replace-fail \
            "        Rectangle {
                    anchors.fill: parent
                    visible: root.compactBackground" \
            "        CutRectangle {
                    id: islandCut
                    anchors.fill: parent
                    visible: root.notch
                    color: island.fill
                    borderColor: island.edgeColor
                    borderWidth: island.edgeWidth
                    readonly property real extraWidth: ${toString notchExtraWidth} * (1 - root.morphProgress)
                    anchors.leftMargin: !root.isVertical ? 0 : root.farEdge ? -extraWidth : -2
                    anchors.rightMargin: !root.isVertical ? 0 : root.farEdge ? -2 : -extraWidth
                    anchors.topMargin: !root.isVertical && !root.farEdge ? -2 : 0
                    anchors.bottomMargin: !root.isVertical && root.farEdge ? -2 : 0
                    readonly property real notchCut: ${toString notchCutSize} * (1 - root.morphProgress)
                    readonly property real popoutCut: ${toString cutSize} * root.morphProgress
                    readonly property real edgeCut: popoutCut + 2 * root.morphProgress
                    topLeftCut: root.farEdge ? notchCut + popoutCut : edgeCut
                    topRightCut: root.isVertical !== root.farEdge ? notchCut : 0
                    bottomRightCut: root.farEdge ? edgeCut : notchCut + popoutCut
                    bottomLeftCut: root.isVertical === root.farEdge ? notchCut : 0
                }

                Rectangle {
                    anchors.fill: parent
                    visible: root.compactBackground" \
          --replace-fail \
            "topLeftRadius: island.topLeftRadius" \
            "topLeftRadius: root.notch ? islandCut.topLeftCut * ${toString cutShadowRadius} / ${toString cutSize} : island.topLeftRadius" \
          --replace-fail \
            "topRightRadius: island.topRightRadius" \
            "topRightRadius: root.notch ? islandCut.topRightCut * ${toString cutShadowRadius} / ${toString cutSize} : island.topRightRadius" \
          --replace-fail \
            "bottomLeftRadius: island.bottomLeftRadius" \
            "bottomLeftRadius: root.notch ? islandCut.bottomLeftCut * ${toString cutShadowRadius} / ${toString cutSize} : island.bottomLeftRadius" \
          --replace-fail \
            "bottomRightRadius: island.bottomRightRadius" \
            "bottomRightRadius: root.notch ? islandCut.bottomRightCut * ${toString cutShadowRadius} / ${toString cutSize} : island.bottomRightRadius"

        # Popouts that do not join the bar. The first rectangle is the surface, the second the border
        # over it with the fluid motion effect, where the shadow draws the fill. That fill moves to a
        # rectangle of its own.
        substituteInPlace $out/share/quickshell/dms/Widgets/DPopoutHost.qml \
          --replace-fail \
            "            Rectangle {
                                y: -root.topOverflow
                                width: parent.width
                                height: parent.height + root.topOverflow + root.bottomOverflow
                                visible: !root._fluidMotionActive
                                radius: Theme.windowRadius
                                color: Theme.readableSurface
                                border.color: BlurService.borderColor
                                border.width: BlurService.borderWidth" \
            "            CutRectangle {
                                y: -root.topOverflow
                                width: parent.width
                                height: parent.height + root.topOverflow + root.bottomOverflow
                                visible: !root._fluidMotionActive
                                topLeftCut: ${toString cutSize}
                                bottomRightCut: ${toString cutSize}
                                color: Theme.readableSurface
                                borderColor: BlurService.borderColor
                                borderWidth: BlurService.borderWidth" \
          --replace-fail \
            "        Rectangle {
                            parent: root._fluidMotionActive ? chrome : contentClip.contentItem
                            width: chrome.chromeWidth" \
            "        CutRectangle {
                            parent: chrome
                            z: -1
                            width: chrome.chromeWidth
                            height: chrome.chromeHeight
                            x: chrome.chromeX
                            y: chrome.chromeY
                            opacity: chrome.chromeOpacity
                            visible: root._fluidMotionActive && contentWrapper.visible
                            topLeftCut: ${toString cutSize}
                            bottomRightCut: ${toString cutSize}
                            color: Theme.readableSurface
                        }

                        CutRectangle {
                            parent: root._fluidMotionActive ? chrome : contentClip.contentItem
                            width: chrome.chromeWidth" \
          --replace-fail \
            "            radius: Theme.windowRadius
                            color: \"transparent\"
                            border.color: BlurService.borderColor
                            border.width: BlurService.borderWidth" \
            "            topLeftCut: ${toString cutSize}
                            bottomRightCut: ${toString cutSize}
                            borderColor: BlurService.borderColor
                            borderWidth: BlurService.borderWidth" \
          --replace-fail \
            "targetRadius: Theme.windowRadius
                            targetColor: root._fluidMotionActive ? Theme.readableSurface : \"transparent\"" \
            "targetRadius: Theme.windowRadius
                            topLeftRadius: ${toString cutShadowRadius}
                            bottomRightRadius: ${toString cutShadowRadius}
                            targetColor: \"transparent\""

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

        # The graphs of the system monitor take the theme's tertiary color, and their dashed second
        # line takes primary, the other way round than in DMS.
        substituteInPlace $out/share/quickshell/dms/Modules/ProcessList/MetricChart.qml \
          --replace-fail "property color color: Theme.primary" "property color color: Theme.tertiary" \
          --replace-fail "property color secondaryColor: Theme.tertiary" "property color secondaryColor: Theme.primary"
        substituteInPlace $out/share/quickshell/dms/Modules/ProcessList/DeviceRow.qml \
          --replace-fail "property color sparkColor: Theme.primary" "property color sparkColor: Theme.tertiary" \
          --replace-fail "property color sparkSecondaryColor: Theme.tertiary" "property color sparkSecondaryColor: Theme.primary"
        substituteInPlace $out/share/quickshell/dms/Modules/ProcessList/DeviceRail.qml \
          --replace-fail "item.contentColor : Theme.primary" "item.contentColor : Theme.tertiary" \
          --replace-fail "item.supportingContentColor : Theme.tertiary" "item.supportingContentColor : Theme.primary"
        substituteInPlace $out/share/quickshell/dms/Modules/ProcessList/ChartLegendItem.qml \
          --replace-fail "property color swatchColor: Theme.primary" "property color swatchColor: Theme.tertiary"
        substituteInPlace $out/share/quickshell/dms/Modules/ProcessList/ChartCard.qml \
          --replace-fail \
            ": root.valueText
                            swatchColor: Theme.primary" \
            ": root.valueText
                            swatchColor: Theme.tertiary" \
          --replace-fail \
            ": root.secondaryValueText
                            swatchColor: Theme.tertiary" \
            ": root.secondaryValueText
                            swatchColor: Theme.primary"
        substituteInPlace $out/share/quickshell/dms/Modules/ProcessList/DevicePane.qml \
          --replace-fail "swatchColor: Theme.tertiary" "swatchColor: Theme.primary"

        # DClockFace has fontFamily and rounded properties that ClockCard does not set. rounded: false
        # sets the font's ROND axis to 20 (squarer corners) instead of 100. The digits are
        # white, which none of the card's tones offers.
        substituteInPlace $out/share/quickshell/dms/Modules/DDash/Overview/ClockCard.qml \
          --replace-fail \
            "DClockFace {" \
            "DClockFace {
                    fontFamily: \"${dashClockFontFamily}\"
                    rounded: false" \
          --replace-fail \
            "color: root.accentColor
                    supportingColor" \
            "color: \"${dashClockColor}\"
                    supportingColor"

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

        # DMS puts the resize handle on the right and widens a card toward the higher columns, which
        # are on the left of the mirrored grid. There the cards get the edit chrome's second handle, on
        # the left, and either handle widens the card toward its own side. Toward the lower columns
        # that keeps the card's last column and moves the first.
        substituteInPlace $out/share/quickshell/dms/Widgets/DEditableGridSlot.qml \
          --replace-fail \
            "    property var resizeOrigin: null" \
            "    property var resizeOrigin: null
            property int resizeDirection: I18n.isRtl ? -1 : 1" \
          --replace-fail \
            "(point.x - resizeOrigin.x) * (I18n.isRtl ? -1 : 1)" \
            "(point.x - resizeOrigin.x) * resizeDirection"
        substituteInPlace $out/share/quickshell/dms/Modules/DDash/Overview/DashCardSlot.qml \
          --replace-fail \
            "    function startResize(px, py) {" \
            "    function startResize(px, py, signX) {
                resizeDirection = I18n.isRtl ? -signX : signX;" \
          --replace-fail \
            "onResizeStarted: (px, py) => root.startResize(px, py)" \
            "edgeResize: root.grid.mirrored !== I18n.isRtl
                    onResizeStarted: (px, py, signX) => root.startResize(px, py, signX)" \
          --replace-fail \
            "        const want = {
                    \"w\": Math.max(1, Math.min(w, grid.columnCap - resizeStartCol))," \
            "        if ((resizeDirection > 0) === grid.mirrored) {
                    const fitted = grid.fittedTowardStart(index, resizeStartCol + resizeStartColumns, w, h);
                    if (fitted)
                        grid.previewSize(index, fitted);
                    return;
                }
                const want = {
                    \"w\": Math.max(1, Math.min(w, grid.columnCap - resizeStartCol)),"
        substituteInPlace $out/share/quickshell/dms/Modules/DDash/Overview/DashCardGrid.qml \
          --replace-fail \
            "    function cardItemFor(id) {" \
            "    // The widest size up to w that fits with the card's last column in place.
            function fittedTowardStart(index, endCol, w, h) {
                const id = sourceItems[index].id;
                for (let cols = Math.max(1, Math.min(w, endCol)); cols >= 1; cols--) {
                    const col = endCol - cols;
                    const moved = pinnedItems.map((item, i) => i === index ? Object.assign({}, item, {
                            \"col\": col
                        }) : item);
                    const size = GridUtils.fitResize(moved, placementOrder, DashMetrics.gridColumns, rowBudget, index, DashRegistry.clampSize(id, cols, h), DashRegistry.minSize(id), DashRegistry.isCardAvailable);
                    if (size?.w === cols)
                        return Object.assign({
                            \"col\": col
                        }, size);
                }
                return null;
            }

            function cardItemFor(id) {"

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
