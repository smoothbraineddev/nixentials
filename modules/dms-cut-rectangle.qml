import QtQuick
import QtQuick.Shapes

// A rectangle with 45-degree cuts in place of some corners, each cut in px along both edges.
Shape {
    id: root

    property color color: "transparent"
    property color borderColor: "transparent"
    property real borderWidth: 0
    property real topLeftCut: 0
    property real topRightCut: 0
    property real bottomRightCut: 0
    property real bottomLeftCut: 0

    readonly property string outline: {
        const i = borderWidth / 2;
        const w = width - i;
        const h = height - i;
        const cut = c => Math.max(0, Math.min(c, width / 2, height / 2));
        const tl = cut(topLeftCut), tr = cut(topRightCut), br = cut(bottomRightCut), bl = cut(bottomLeftCut);
        if (w <= i || h <= i)
            return "";
        return `M ${i + tl} ${i} L ${w - tr} ${i} L ${w} ${i + tr} L ${w} ${h - br} L ${w - br} ${h} L ${i + bl} ${h} L ${i} ${h - bl} L ${i} ${i + tl} Z`;
    }

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: root.color
        strokeColor: root.borderWidth > 0 ? root.borderColor : "transparent"
        strokeWidth: root.borderWidth > 0 ? root.borderWidth : -1
        joinStyle: ShapePath.MiterJoin

        PathSvg {
            path: root.outline
        }
    }
}
