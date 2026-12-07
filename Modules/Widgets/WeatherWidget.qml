import QtQuick
import qs.Commons

Item {
    id: root

    readonly property var info: Weather.info
    readonly property bool waiting: !Weather.ready
    property bool armed: false

    implicitWidth: 264
    implicitHeight: 132

    Component.onCompleted: Weather.acquire()
    Component.onDestruction: Weather.release()

    Timer {
        interval: 80
        running: true
        onTriggered: root.armed = true
    }

    Spring {
        id: pop

        target: root.armed && Weather.ready ? 1 : 0
        token: Motion.spatialDefault
    }

    WidgetCard {
        anchors.fill: parent
    }

    Item {
        id: icon

        x: 18
        anchors.verticalCenter: parent.verticalCenter
        width: 84
        height: 84
        scale: 0.6 + 0.4 * pop.value
        opacity: Weather.failed && Weather.ready ? 0.5 : 1

        ShapeBlob {
            anchors.fill: parent
            size: 84
            kind: root.info.kind
            fill: Theme.m3PrimaryContainer
        }

        Text {
            anchors.centerIn: parent
            text: root.info.glyph
            color: Theme.m3OnPrimaryContainer
            font.family: Theme.fontIcon
            font.pixelSize: 38
        }
    }

    Column {
        anchors.left: icon.right
        anchors.leftMargin: 16
        anchors.right: parent.right
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1
        opacity: Weather.failed && Weather.ready ? 0.55 : 1

        Text {
            text: root.waiting ? (Weather.failed ? "Offline" : "...") : Weather.degrees(Weather.temp)
            color: Theme.m3OnSurface
            font.family: Theme.fontClock
            font.pixelSize: 40
            font.weight: Font.DemiBold
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: root.waiting ? "Weather unavailable" : root.info.text
            color: Theme.m3OnSurface
            font.family: Theme.fontUi
            font.pixelSize: 15
            font.weight: Font.Medium
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            visible: !root.waiting
            text: "Feels " + Weather.degrees(Weather.feels) + "  " + Math.round(Weather.wind) + " km/h  " + Math.round(Weather.humidity) + "%"
            color: Theme.m3OnSurfaceVariant
            font.family: Theme.fontUi
            font.pixelSize: 12
        }

        Text {
            width: parent.width
            elide: Text.ElideRight
            visible: !root.waiting && Weather.place.length > 0
            text: Weather.place
            color: Theme.m3Primary
            font.family: Theme.fontUi
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }
}
