pragma Singleton

import QtQuick
import Quickshell

QtObject {
    id: root

    property bool expanded: false
    property bool glance: false
    property bool spotlight: false
    property bool media: false
    property bool control: false
    property bool power: false
    property bool settingsOpen: false
    property string settingsCategory: ""
    property string tab: "calendar"
    property bool tabOnly: false

    signal reclaimFocus

    property bool controlDetail: false
    property int pointersInside: 0
    property int holds: 0
    property bool pinned: false
    property bool scrolling: false
    property string osdKind: "volume"

    readonly property bool panelsOpen: expanded || glance || media || control || power || spotlight

    readonly property var baseTabs: [
        {
            id: "calendar",
            label: "Calendar",
            icon: "\uf073"
        },
        {
            id: "monitor",
            label: "Monitor",
            icon: "\uf200",
            w: 820,
            h: 500,
            keep: true
        },
        {
            id: "wallpapers",
            label: "Wallpapers",
            icon: "\uf03e"
        },
        {
            id: "clipboard",
            label: "Clipboard",
            icon: "\uf0ea"
        },
        {
            id: "color",
            label: "Color",
            icon: "\uf1fb"
        }
    ]

    readonly property var tabs: Settings.mergeCircles ? baseTabs.concat([
        {
            id: "media",
            label: "Media",
            icon: "\uf001",
            w: Settings.mediaPanelWidth + 32,
            h: Settings.mediaPanelHeight + 68
        },
        {
            id: "control",
            label: "Control",
            icon: "\uf1de",
            w: Settings.controlSideWidth + Settings.controlPanelWidth + 32,
            h: Settings.controlPanelHeight + 68
        }
    ]) : baseTabs

    function hidePanels(): void {
        expanded = false;
        glance = false;
        media = false;
        control = false;
        power = false;
        spotlight = false;
    }

    function openSettings(category): void {
        hidePanels();
        spotlight = false;
        settingsCategory = "";
        settingsCategory = category || "";
        settingsOpen = true;
    }

    function closeSettings(): void {
        settingsOpen = false;
    }

    function toggleSettings(): void {
        if (settingsOpen)
            closeSettings();
        else
            openSettings();
    }

    function openGlance(): void {
        if (expanded || media || control || power)
            return;
        glance = true;
        pin();
    }

    function openControl(): void {
        if (Settings.mergeCircles) {
            openTabSolo("control");
            return;
        }
        control = true;
        pin();
    }

    function openMedia(): void {
        if (Settings.mergeCircles) {
            openTab("media");
            return;
        }
        media = true;
        pin();
    }

    property real wheelAcc: 0

    function stepVolume(dy: real): void {
        if (dy === 0 || !Audio.ready)
            return;
        if (wheelAcc * dy < 0)
            wheelAcc = 0;
        wheelAcc += dy;
        const notches = Math.trunc(wheelAcc / 120);
        if (notches === 0)
            return;
        wheelAcc -= notches * 120;
        const step = Math.max(1, Settings.scrollStep);
        const current = Math.round(Audio.volume * 100);
        const base = notches > 0 ? Math.floor(current / step) : Math.ceil(current / step);
        Audio.setVolume(Math.max(0, (base + notches) * step) / 100);
    }

    function toggleGlance(): void {
        if (glance)
            glance = false;
        else
            openGlance();
    }

    function openTab(id: string): void {
        if (id === "launcher") {
            spotlight = true;
            return;
        }
        if (!tabs.some(t => t.id === id))
            return;
        tabOnly = false;
        tab = id;
        expanded = true;
        pin();
    }

    function openTabSolo(id: string): void {
        openTab(id);
        if (tabs.some(t => t.id === id))
            tabOnly = Settings.ipcTabOnly;
    }

    function toggleTabSolo(id: string): void {
        if (expanded && tab === id)
            expanded = false;
        else
            openTabSolo(id);
    }

    function closeTab(id: string): void {
        if (expanded && tab === id)
            expanded = false;
    }

    function toggleTab(id: string): void {
        if (expanded && tab === id)
            expanded = false;
        else
            openTab(id);
    }

    function pointerEntered(): void {
        pointersInside++;
        root.syncAutoHide();
    }

    function pointerExited(): void {
        pointersInside = Math.max(0, pointersInside - 1);
        if (pointersInside === 0)
            pinned = false;
        root.syncAutoHide();
    }

    function adjust(kind: string, dy: real): void {
        if (dy === 0)
            return;
        const delta = dy / 120 * Settings.scrollStep / 100;
        if (kind === "volume") {
            if (!Audio.ready)
                return;
            Audio.setVolume(Audio.volume + delta);
        } else {
            if (!Brightness.available) {
                Brightness.refresh();
                return;
            }
            Brightness.nudge(delta);
        }
        markScroll(kind);
    }

    function markScroll(kind: string): void {
        if (!Settings.osd)
            return;
        osdKind = kind;
        scrolling = true;
        scrollTimer.restart();
    }

    function hold(on: bool): void {
        holds = Math.max(0, holds + (on ? 1 : -1));
        root.syncAutoHide();
    }

    function pin(): void {
        pinned = panelsOpen;
        root.syncAutoHide();
    }

    function syncAutoHide(): void {
        if (panelsOpen && !power && !spotlight && !pinned && pointersInside === 0 && holds === 0)
            autoHide.restart();
        else
            autoHide.stop();
    }

    onPanelsOpenChanged: {
        if (!panelsOpen)
            pinned = false;
        root.syncAutoHide();
    }

    onGlanceChanged: {
        if (glance) {
            expanded = false;
            media = false;
            control = false;
            power = false;
            spotlight = false;
        }
    }

    onExpandedChanged: {
        if (expanded) {
            glance = false;
            tabOnly = false;
            media = false;
            control = false;
            power = false;
            spotlight = false;
        }
    }

    onMediaChanged: {
        if (media) {
            glance = false;
            expanded = false;
            control = false;
            power = false;
            spotlight = false;
        }
    }

    onControlChanged: {
        if (control) {
            glance = false;
            expanded = false;
            media = false;
            power = false;
            spotlight = false;
            Brightness.refresh();
        }
    }

    onSpotlightChanged: {
        if (spotlight) {
            glance = false;
            expanded = false;
            media = false;
            control = false;
            power = false;
        }
    }

    onPowerChanged: {
        if (power) {
            glance = false;
            expanded = false;
            media = false;
            control = false;
            spotlight = false;
        }
    }

    readonly property Timer scrollTimer: Timer {
        interval: 900
        onTriggered: root.scrolling = false
    }

    readonly property Timer autoHide: Timer {
        interval: Settings.autoHideDelay
        onTriggered: root.hidePanels()
    }

    readonly property SystemClock clock: SystemClock {
        precision: SystemClock.Minutes
    }
}
