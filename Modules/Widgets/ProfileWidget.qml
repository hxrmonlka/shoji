import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Modules.Lock

Item {
    id: root

    property string os: ""
    property string kernel: ""
    property real uptime: 0
    readonly property string user: Quickshell.env("USER")
    readonly property string desktop: Quickshell.env("XDG_CURRENT_DESKTOP") || Quickshell.env("XDG_SESSION_DESKTOP") || "Wayland"

    implicitWidth: 288
    implicitHeight: card.implicitHeight + 36

    function span(seconds) {
        const m = Math.floor(seconds / 60) % 60;
        const h = Math.floor(seconds / 3600) % 24;
        const d = Math.floor(seconds / 86400);
        if (d > 0)
            return d + "d " + h + "h";
        if (h > 0)
            return h + "h " + m + "m";
        return m + "m";
    }

    function ingest(text) {
        const lines = text.trim().split("\n");
        os = lines[0] ?? "";
        kernel = lines[1] ?? "";
        const up = Number(lines[2]);
        uptime = isFinite(up) ? up : 0;
    }

    function refresh() {
        if (!probe.running)
            probe.exec(["sh", "-c", ". /etc/os-release 2>/dev/null; echo \"${PRETTY_NAME:-Linux}\"; uname -r; cut -d' ' -f1 /proc/uptime"]);
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 60000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Process {
        id: probe

        stdout: StdioCollector {
            onStreamFinished: root.ingest(text)
        }
    }

    WidgetCard {
        anchors.fill: parent
    }

    ColumnLayout {
        id: card

        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            Avatar {
                size: 72
                kind: 3
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.user
                    color: Theme.m3OnSurface
                    font.family: Theme.fontClock
                    font.pixelSize: 22
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: "@" + Hostname.name
                    color: Theme.m3Primary
                    font.family: Theme.fontUi
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }
            }
        }

        Repeater {
            model: [
                {
                    label: "OS",
                    value: root.os
                },
                {
                    label: "Kernel",
                    value: root.kernel
                },
                {
                    label: "Desktop",
                    value: root.desktop
                },
                {
                    label: "Uptime",
                    value: root.uptime > 0 ? root.span(root.uptime) : ""
                }
            ]

            RowLayout {
                required property var modelData

                Layout.fillWidth: true
                spacing: 8

                Text {
                    Layout.preferredWidth: 58
                    text: modelData.label
                    color: Theme.m3OnSurfaceVariant
                    font.family: Theme.fontUi
                    font.pixelSize: 12
                }

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: modelData.value
                    color: Theme.m3OnSurface
                    font.family: Theme.fontUi
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }
        }
    }
}
