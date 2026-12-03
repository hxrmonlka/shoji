import QtQuick
import QtQuick.Effects
import qs.Commons
import qs.Modules.Media
import qs.Modules.Control

Item {
    id: root

    readonly property var warm: ({
            wallpapers: 3000
        })
    property int curIdx: ShellState.tabs.findIndex(t => t.id === ShellState.tab)
    property int prevIdx: curIdx

    Connections {
        target: ShellState

        function onTabChanged() {
            root.prevIdx = root.curIdx;
            root.curIdx = ShellState.tabs.findIndex(t => t.id === ShellState.tab);
        }
    }

    Spring {
        id: mediaBackSpring

        target: ShellState.tab === "media" ? 1 : 0
        token: Motion.effectsDefault
        epsilon: 0.002
    }

    Item {
        id: mediaBack

        anchors.fill: parent
        anchors.margins: 1
        opacity: Motion.clamp01(mediaBackSpring.value)
        visible: opacity > 0
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: mediaMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        MediaBackdrop {
            anchors.fill: parent
            viz: true
            vizMargin: 0
        }
    }

    Item {
        id: mediaMask

        anchors.fill: mediaBack
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            radius: Math.max(0, Settings.panelRadius - 1)
            color: "black"
        }
    }

    Spring {
        id: barSpring

        target: ShellState.tabOnly ? 0 : 1
        token: Motion.spatialDefault
        epsilon: 0.001
    }

    TabBar {
        id: bar

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        tabs: ShellState.tabs
        current: ShellState.tab
        opacity: Motion.clamp01(barSpring.value)
        visible: opacity > 0
        onPicked: tabId => ShellState.tab = tabId
    }

    Item {
        anchors.top: parent.top
        anchors.topMargin: Motion.lerp(16, 52, Math.max(0, barSpring.value))
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.bottomMargin: 16

        Repeater {
            model: ShellState.tabs

            delegate: Loader {
                id: slot

                required property var modelData
                required property int index
                readonly property bool current: ShellState.tab === modelData.id
                readonly property int warmDelay: root.warm[modelData.id] ?? 0
                readonly property int side: current ? (root.prevIdx < index ? 1 : -1) : (index < root.curIdx ? -1 : 1)
                readonly property real shift: (1 - Motion.clamp01(presence.value)) * side * (current ? 24 : 12)
                property bool kept: false

                anchors.fill: parent
                anchors.leftMargin: shift
                anchors.rightMargin: -shift
                opacity: Motion.clamp01(presence.value)
                active: kept || current || presence.value > 0.001
                visible: current || presence.value > 0.001
                sourceComponent: ({
                        calendar: calendarTab,
                        monitor: monitorTab,
                        wallpapers: wallpaperTab,
                        clipboard: clipboardTab,
                        color: colorTab,
                        media: mediaTab,
                        control: controlTab
                    })[modelData.id] ?? null
                onLoaded: if (warmDelay > 0 || modelData.keep)
                    kept = true

                Spring {
                    id: presence

                    target: slot.current ? 1 : 0
                    token: slot.current ? Motion.effectsDefault : Motion.effectsFast
                    epsilon: 0.002
                }

                Timer {
                    interval: slot.warmDelay
                    running: slot.warmDelay > 0
                    onTriggered: slot.kept = true
                }
            }
        }
    }

    Component {
        id: calendarTab

        CalendarTab {}
    }

    Component {
        id: monitorTab

        MonitorTab {}
    }

    Component {
        id: wallpaperTab

        WallpaperTab {}
    }

    Component {
        id: clipboardTab

        ClipboardTab {}
    }

    Component {
        id: colorTab

        ColorTab {}
    }

    Component {
        id: mediaTab

        MediaPanel {
            tabHost: true
        }
    }

    Component {
        id: controlTab

        ControlPanel {
            tabHost: true
        }
    }
}
