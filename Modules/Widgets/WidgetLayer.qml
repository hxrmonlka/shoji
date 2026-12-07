import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons

PanelWindow {
    id: win

    readonly property bool onThisScreen: Settings.get("widgetsAllScreens") || screen === Quickshell.screens[0]
    readonly property bool anyAlive: clock.alive || disk.alive || weather.alive || profile.alive || temp.alive

    visible: onThisScreen && (Settings.get("widgetsEnabled") || anyAlive)
    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {
        Region {
            item: clock
        }

        Region {
            item: disk
        }

        Region {
            item: weather
        }

        Region {
            item: profile
        }

        Region {
            item: temp
        }
    }

    WlrLayershell.namespace: "shoji-widgets"
    WlrLayershell.layer: WlrLayer.Bottom

    Item {
        id: canvas

        anchors.fill: parent

        WidgetSlot {
            id: clock

            widgetId: "clock"
            screenName: win.screen.name
            area: canvas
            sourceComponent: Component {
                ClockWidget {}
            }
        }

        WidgetSlot {
            id: disk

            widgetId: "disk"
            screenName: win.screen.name
            area: canvas
            sourceComponent: Component {
                DiskWidget {}
            }
        }

        WidgetSlot {
            id: weather

            widgetId: "weather"
            screenName: win.screen.name
            area: canvas
            sourceComponent: Component {
                WeatherWidget {}
            }
        }

        WidgetSlot {
            id: profile

            widgetId: "profile"
            screenName: win.screen.name
            area: canvas
            sourceComponent: Component {
                ProfileWidget {}
            }
        }

        WidgetSlot {
            id: temp

            widgetId: "temp"
            screenName: win.screen.name
            area: canvas
            sourceComponent: Component {
                TempWidget {}
            }
        }
    }
}
