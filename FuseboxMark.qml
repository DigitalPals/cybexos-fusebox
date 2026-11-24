import QtQuick
import QtQuick.Shapes

// The Fusebox mark (assets/brands/fusebox.svg, 48×56) in one ink, for the
// menu bar. Drawn as vector paths rather than a tinted image, so the ink is
// exact and needs no graphics effect.
Item {
    id: root

    property color color: Theme.icon
    readonly property real unit: Math.min(width / 48, height / 56)

    implicitWidth: Theme.iconMedium
    implicitHeight: Theme.iconMedium
    Accessible.ignored: true

    Shape {
        x: (root.width - 48 * root.unit) / 2
        y: (root.height - 56 * root.unit) / 2
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            scale: Qt.size(root.unit, root.unit)
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: root.color
            PathSvg { path: "M0 0H16V8H8V48H16V56H0ZM48 0H32V8H40V48H32V56H48ZM16 24H32V32H16Z" }
        }
    }
}
