import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Modules.Control

PopupWindow {
    id: root

    required property Item target
    required property string title
    property bool locked: false
    property real originX: 0
    property real originY: 0

    signal lockToggled
    signal resetRequested
    signal hideRequested
    signal presetRequested
    signal done

    anchor.item: root.target
    anchor.rect.x: root.originX
    anchor.rect.y: root.originY
    anchor.rect.width: 1
    anchor.rect.height: 1
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    anchor.adjustment: PopupAdjustment.Slide
    grabFocus: true
    color: "transparent"
    implicitWidth: 232
    implicitHeight: col.implicitHeight + 28
    mask: Region {
        item: card
    }

    onVisibleChanged: {
        if (!visible) {
            enter.value = 0;
            enter.velocity = 0;
            done();
        }
    }

    Spring {
        id: enter

        target: root.visible ? 1 : 0
        token: Motion.spatialFast
    }

    Rectangle {
        id: card

        x: 6
        y: 6
        width: parent.width - 12
        height: parent.height - 12
        radius: 20
        color: Theme.glassInner(Theme.m3SurfaceContainer)
        border.width: 1
        border.color: Theme.m3OutlineVariant
        opacity: Motion.clamp01(enter.value * 1.5)
        scale: 0.9 + 0.1 * enter.value
        transformOrigin: Item.TopLeft

        ColumnLayout {
            id: col

            anchors.fill: parent
            anchors.margins: 8
            spacing: 2

            Text {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                text: root.title
                elide: Text.ElideRight
                color: Theme.m3OnSurfaceVariant
                font.family: Theme.fontUi
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            ListRow {
                Layout.fillWidth: true
                icon: root.locked ? "\uf09c" : "\uf023"
                label: root.locked ? "Unlock position" : "Lock position"
                onClicked: {
                    root.lockToggled();
                    root.done();
                }
            }

            ListRow {
                Layout.fillWidth: true
                icon: "\uf0e2"
                label: "Reset position"
                onClicked: {
                    root.resetRequested();
                    root.done();
                }
            }

            ListRow {
                Layout.fillWidth: true
                icon: "\uf0c7"
                label: "Save layout for wallpaper"
                onClicked: {
                    root.presetRequested();
                    root.done();
                }
            }

            ListRow {
                Layout.fillWidth: true
                icon: "\uf070"
                label: "Hide widget"
                onClicked: {
                    root.hideRequested();
                    root.done();
                }
            }
        }
    }
}
