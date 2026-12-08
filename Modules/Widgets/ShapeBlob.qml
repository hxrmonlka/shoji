import QtQuick
import QtQuick.Shapes
import qs.Commons

Item {
    id: root

    property int kind: 3
    property string path: ""
    property real size: 100
    property color fill: Theme.m3PrimaryContainer

    width: size
    height: size

    Item {
        width: 100
        height: 100
        scale: root.size / 100
        transformOrigin: Item.TopLeft

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "transparent"
                fillColor: root.fill

                PathSvg {
                    path: root.path.length > 0 ? root.path : MaterialShapes.build(root.kind)
                }
            }
        }
    }
}
