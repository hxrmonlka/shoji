import QtQuick
import Quickshell
import qs.Commons

Item {
    id: slot

    required property string widgetId
    required property string screenName
    required property Item area
    required property Component sourceComponent

    readonly property string settingKey: WidgetLayout.keys[widgetId]
    readonly property bool want: Settings.get("widgetsEnabled") && Settings.get(settingKey)
    readonly property bool alive: want || reveal.value > 0.01
    readonly property var entry: WidgetLayout.entry(screenName, widgetId)
    readonly property bool locked: entry.locked
    readonly property real maxX: Math.max(0, area.width - width)
    readonly property real maxY: Math.max(0, area.height - height)
    readonly property real homeX: entry.x * maxX
    readonly property real homeY: entry.y * maxY

    property bool placed: false
    property bool dragging: false
    property bool menuOpen: false
    property real menuX: 0
    property real menuY: 0
    property real dragX: 0
    property real dragY: 0

    function rubber(v, lo, hi) {
        const size = 120;
        const top = Math.max(lo, hi);
        if (v < lo)
            return lo - (1 - 1 / ((lo - v) * 0.55 / size + 1)) * size;
        if (v > top)
            return top + (1 - 1 / ((v - top) * 0.55 / size + 1)) * size;
        return v;
    }

    function finishDrag() {
        if (!dragging)
            return;
        dragging = false;
        let nx = Math.max(0, Math.min(maxX, dragX));
        let ny = Math.max(0, Math.min(maxY, dragY));
        if (Settings.get("widgetSnap")) {
            nx = Math.max(0, Math.min(maxX, Math.round(nx / 8) * 8));
            ny = Math.max(0, Math.min(maxY, Math.round(ny / 8) * 8));
        }
        WidgetLayout.setPos(screenName, widgetId, maxX > 0 ? nx / maxX : 0.5, maxY > 0 ? ny / maxY : 0.5);
    }

    function tap() {
        if (loader.item && loader.item.tap)
            loader.item.tap();
    }

    width: loader.item ? loader.item.implicitWidth : 0
    height: loader.item ? loader.item.implicitHeight : 0
    x: placed ? sx.value : homeX
    y: placed ? sy.value : homeY
    z: dragging ? 2 : 1
    opacity: Motion.clamp01(reveal.value * 1.5)
    scale: (0.82 + 0.18 * reveal.value) * (1 + 0.035 * lift.value)
    transformOrigin: Item.Center

    onPlacedChanged: {
        if (!placed)
            return;
        sx.value = homeX;
        sx.velocity = 0;
        sy.value = homeY;
        sy.velocity = 0;
    }

    Timer {
        interval: 150
        running: true
        onTriggered: slot.placed = true
    }

    Spring {
        id: sx

        target: slot.dragging ? slot.dragX : slot.homeX
        token: slot.dragging ? Motion.effectsFast : Motion.settle
    }

    Spring {
        id: sy

        target: slot.dragging ? slot.dragY : slot.homeY
        token: slot.dragging ? Motion.effectsFast : Motion.settle
    }

    Spring {
        id: reveal

        target: slot.want ? 1 : 0
        token: slot.want ? Motion.spatialDefault : Motion.effectsFast
    }

    Spring {
        id: lift

        target: slot.dragging ? 1 : 0
        token: Motion.spatialFast
    }

    Loader {
        id: loader

        anchors.fill: parent
        active: slot.alive
        sourceComponent: slot.sourceComponent
    }

    MouseArea {
        id: pointer

        property real startX: 0
        property real startY: 0
        property real originX: 0
        property real originY: 0
        property bool moved: false

        anchors.fill: parent
        enabled: slot.alive
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: slot.locked ? Qt.ArrowCursor : slot.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        onPressed: mouse => {
            if (mouse.button === Qt.RightButton) {
                slot.menuX = mouse.x;
                slot.menuY = mouse.y;
                slot.menuOpen = true;
                return;
            }
            const p = mapToItem(slot.parent, mouse.x, mouse.y);
            originX = p.x;
            originY = p.y;
            startX = sx.value;
            startY = sy.value;
            moved = false;
        }
        onPositionChanged: mouse => {
            if (!(mouse.buttons & Qt.LeftButton) || slot.locked)
                return;
            const p = mapToItem(slot.parent, mouse.x, mouse.y);
            const dx = p.x - originX;
            const dy = p.y - originY;
            if (!moved && Math.abs(dx) + Math.abs(dy) < 5)
                return;
            moved = true;
            slot.dragging = true;
            slot.dragX = slot.rubber(startX + dx, 0, slot.maxX);
            slot.dragY = slot.rubber(startY + dy, 0, slot.maxY);
        }
        onReleased: mouse => {
            if (mouse.button !== Qt.LeftButton)
                return;
            if (slot.dragging)
                slot.finishDrag();
            else if (!moved)
                slot.tap();
        }
        onCanceled: slot.finishDrag()
    }

    WidgetMenu {
        target: slot
        title: WidgetLayout.titles[slot.widgetId]
        locked: slot.locked
        originX: slot.menuX
        originY: slot.menuY
        visible: slot.menuOpen
        onDone: slot.menuOpen = false
        onLockToggled: WidgetLayout.setLocked(slot.screenName, slot.widgetId, !slot.locked)
        onResetRequested: WidgetLayout.resetPos(slot.screenName, slot.widgetId)
        onHideRequested: Settings.set(slot.settingKey, false)
        onPresetRequested: WidgetLayout.savePreset(Wallpapers.current)
    }
}
