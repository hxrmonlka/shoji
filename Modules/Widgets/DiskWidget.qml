import QtQuick
import QtQuick.Shapes
import qs.Commons

Item {
    id: root

    readonly property var mount: Disk.current
    readonly property real frac: Disk.frac
    readonly property real stroke: 18
    readonly property real gap: 16
    property bool armed: false

    implicitWidth: 208
    implicitHeight: 208

    function tap() {
        Disk.next();
    }

    function human(bytes) {
        if (bytes >= 1e12)
            return (bytes / 1e12).toFixed(bytes >= 1e13 ? 0 : 1) + " TB";
        return Math.round(bytes / 1e9) + " GB";
    }

    Component.onCompleted: Disk.acquire()
    Component.onDestruction: Disk.release()

    Timer {
        interval: 80
        running: true
        onTriggered: root.armed = true
    }

    Spring {
        id: sweep

        target: root.armed ? root.frac : 0
        token: Motion.spatialSlow
    }

    WidgetCard {
        anchors.fill: parent
        radius: 36
    }

    Shape {
        id: donut

        anchors.centerIn: parent
        width: 168
        height: 168
        preferredRendererType: Shape.CurveRenderer

        readonly property real used: Math.max(0, Math.min(1, sweep.value))
        readonly property real usedSweep: Math.max(0, used * 360 - root.gap)
        readonly property real freeSweep: Math.max(0, (1 - used) * 360 - root.gap)

        ShapePath {
            strokeColor: Theme.m3SurfaceContainerHighest
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: donut.width / 2
                centerY: donut.height / 2
                radiusX: donut.width / 2 - root.stroke / 2
                radiusY: radiusX
                startAngle: -90 + donut.used * 360 + root.gap / 2
                sweepAngle: donut.freeSweep
            }
        }

        ShapePath {
            strokeColor: Theme.m3Primary
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: donut.width / 2
                centerY: donut.height / 2
                radiusX: donut.width / 2 - root.stroke / 2
                radiusY: radiusX
                startAngle: -90 + root.gap / 2
                sweepAngle: donut.usedSweep
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 0

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.mount ? root.human(root.mount.avail) : "--"
            color: Theme.m3OnSurface
            font.family: Theme.fontClock
            font.pixelSize: 26
            font.weight: Font.DemiBold
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.mount ? "free of " + root.human(root.mount.size) : "reading"
            color: Theme.m3OnSurfaceVariant
            font.family: Theme.fontUi
            font.pixelSize: 12
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 86
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideMiddle
            text: root.mount ? root.mount.mount : ""
            color: Theme.m3Primary
            font.family: Theme.fontUi
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }
}
