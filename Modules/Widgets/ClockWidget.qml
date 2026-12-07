import QtQuick
import Quickshell
import qs.Commons

Item {
    id: root

    readonly property bool analog: Settings.get("widgetClockStyle") === "analog"
    readonly property bool h24: Settings.get("widgetClock24h")
    readonly property var now: clock.date
    readonly property string hours: h24 ? Qt.formatTime(now, "HH") : Qt.formatTime(now, "hh")
    readonly property string minutes: Qt.formatTime(now, "mm")
    readonly property real minuteTotal: Math.floor(now.getTime() / 60000) - now.getTimezoneOffset()

    implicitWidth: 208
    implicitHeight: 208

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Spring {
        id: minuteHand

        target: root.minuteTotal * 6
        token: Motion.spatialDefault
    }

    Spring {
        id: hourHand

        target: root.minuteTotal * 0.5
        token: Motion.spatialDefault
    }

    ShapeBlob {
        anchors.fill: parent
        size: parent.width
        kind: 3
        fill: Theme.m3PrimaryContainer
    }

    component Digit: Item {
        id: digit

        property string value: "0"
        property string shown: value
        property string old: value
        property real size: 58

        implicitWidth: size * 0.62
        implicitHeight: size * 1.15
        clip: true
        onValueChanged: {
            old = shown;
            shown = value;
            roll.value = 0;
            roll.velocity = 0;
            roll.kick();
        }

        Spring {
            id: roll

            target: 1
            token: Motion.spatialDefault
        }

        Text {
            width: parent.width
            height: parent.height
            y: -roll.value * digit.height
            opacity: 1 - Motion.clamp01(roll.value * 2)
            text: digit.old
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: Theme.m3OnPrimaryContainer
            font.family: Theme.fontClock
            font.pixelSize: digit.size
            font.weight: Font.DemiBold
        }

        Text {
            width: parent.width
            height: parent.height
            y: (1 - roll.value) * digit.height
            opacity: Motion.clamp01(roll.value * 2)
            text: digit.shown
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: Theme.m3OnPrimaryContainer
            font.family: Theme.fontClock
            font.pixelSize: digit.size
            font.weight: Font.DemiBold
        }
    }

    Column {
        anchors.centerIn: parent
        visible: !root.analog
        spacing: 0

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0

            Digit {
                value: root.hours.charAt(0)
            }

            Digit {
                value: root.hours.charAt(1)
            }

            Text {
                height: 67
                text: ":"
                verticalAlignment: Text.AlignVCenter
                color: Theme.m3OnPrimaryContainer
                opacity: 0.7
                font.family: Theme.fontClock
                font.pixelSize: 50
            }

            Digit {
                value: root.minutes.charAt(0)
            }

            Digit {
                value: root.minutes.charAt(1)
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "ddd d MMM")
            color: Theme.m3OnPrimaryContainer
            opacity: 0.75
            font.family: Theme.fontUi
            font.pixelSize: 15
            font.weight: Font.Medium
        }
    }

    Item {
        anchors.fill: parent
        visible: root.analog

        Repeater {
            model: 12

            Rectangle {
                required property int index

                width: index % 3 === 0 ? 5 : 3
                height: index % 3 === 0 ? 14 : 8
                radius: width / 2
                color: Theme.m3OnPrimaryContainer
                opacity: index % 3 === 0 ? 0.8 : 0.45
                x: root.width / 2 - width / 2
                y: root.height / 2 - 78
                transform: Rotation {
                    origin.x: width / 2
                    origin.y: 78
                    angle: index * 30
                }
            }
        }

        Rectangle {
            width: 7
            height: 50
            radius: 3.5
            color: Theme.m3OnPrimaryContainer
            x: root.width / 2 - width / 2
            y: root.height / 2 - height
            transformOrigin: Item.Bottom
            rotation: hourHand.value
        }

        Rectangle {
            width: 5
            height: 72
            radius: 2.5
            color: Theme.m3Primary
            x: root.width / 2 - width / 2
            y: root.height / 2 - height
            transformOrigin: Item.Bottom
            rotation: minuteHand.value
        }

        Rectangle {
            width: 14
            height: 14
            radius: 7
            color: Theme.m3Primary
            anchors.centerIn: parent
        }
    }
}
