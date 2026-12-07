pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

QtObject {
    id: root

    readonly property string path: Quickshell.env("HOME") + "/.local/state/shoji/widgets.json"
    readonly property var ids: ["clock", "disk", "weather", "profile", "temp"]
    readonly property var keys: ({
            clock: "widgetClock",
            disk: "widgetDisk",
            weather: "widgetWeather",
            profile: "widgetProfile",
            temp: "widgetTemp"
        })
    readonly property var titles: ({
            clock: "Clock",
            disk: "Disk usage",
            weather: "Weather",
            profile: "Profile",
            temp: "Temperature"
        })
    readonly property var defaults: ({
            clock: {
                x: 0.03,
                y: 0.9
            },
            disk: {
                x: 0.97,
                y: 0.9
            },
            weather: {
                x: 0.03,
                y: 0.55
            },
            profile: {
                x: 0.97,
                y: 0.5
            },
            temp: {
                x: 0.5,
                y: 0.92
            }
        })

    property var layout: ({})
    property var presets: ({})
    property bool loaded: false

    function clamp01(v) {
        return Math.max(0, Math.min(1, v));
    }

    function entry(screenName, id) {
        const d = defaults[id];
        const s = layout[screenName];
        const e = s ? s[id] : undefined;
        return {
            x: e && typeof e.x === "number" ? clamp01(e.x) : d.x,
            y: e && typeof e.y === "number" ? clamp01(e.y) : d.y,
            locked: !!(e && e.locked)
        };
    }

    function write(screenName, id, patch) {
        const next = Object.assign({}, layout);
        const screenMap = Object.assign({}, next[screenName] || {});
        screenMap[id] = Object.assign(entry(screenName, id), patch);
        next[screenName] = screenMap;
        layout = next;
        saver.restart();
    }

    function setPos(screenName, id, x, y) {
        write(screenName, id, {
            x: clamp01(x),
            y: clamp01(y)
        });
    }

    function setLocked(screenName, id, locked) {
        write(screenName, id, {
            locked: locked
        });
    }

    function setLockedEverywhere(id, locked) {
        Quickshell.screens.forEach(s => setLocked(s.name, id, locked));
    }

    function resetPos(screenName, id) {
        const d = defaults[id];
        write(screenName, id, {
            x: d.x,
            y: d.y
        });
    }

    function resetAll() {
        const next = Object.assign({}, layout);
        Quickshell.screens.forEach(s => {
            const m = Object.assign({}, next[s.name] || {});
            ids.forEach(id => {
                const cur = entry(s.name, id);
                if (!cur.locked)
                    m[id] = {
                        x: defaults[id].x,
                        y: defaults[id].y,
                        locked: false
                    };
            });
            next[s.name] = m;
        });
        layout = next;
        saver.restart();
    }

    function snapshot() {
        const out = {};
        Quickshell.screens.forEach(s => {
            const m = {};
            ids.forEach(id => {
                const e = entry(s.name, id);
                m[id] = {
                    x: e.x,
                    y: e.y
                };
            });
            out[s.name] = m;
        });
        return out;
    }

    function hasPreset(wallpaper) {
        return typeof wallpaper === "string" && wallpaper.length > 0 && presets[wallpaper] !== undefined;
    }

    function savePreset(wallpaper) {
        if (typeof wallpaper !== "string" || wallpaper.length === 0)
            return false;
        const next = Object.assign({}, presets);
        next[wallpaper] = snapshot();
        presets = next;
        saver.restart();
        return true;
    }

    function clearPreset(wallpaper) {
        if (!hasPreset(wallpaper))
            return false;
        const next = Object.assign({}, presets);
        delete next[wallpaper];
        presets = next;
        saver.restart();
        return true;
    }

    function applyPreset(wallpaper) {
        if (!hasPreset(wallpaper))
            return false;
        const preset = presets[wallpaper];
        const next = Object.assign({}, layout);
        Object.keys(preset).forEach(screenName => {
            const saved = preset[screenName];
            if (saved === null || typeof saved !== "object")
                return;
            const m = Object.assign({}, next[screenName] || {});
            ids.forEach(id => {
                const src = saved[id];
                if (!src || typeof src.x !== "number" || typeof src.y !== "number")
                    return;
                if (entry(screenName, id).locked)
                    return;
                m[id] = {
                    x: clamp01(src.x),
                    y: clamp01(src.y),
                    locked: false
                };
            });
            next[screenName] = m;
        });
        layout = next;
        saver.restart();
        return true;
    }

    function restore(raw) {
        try {
            const data = JSON.parse(raw);
            if (data !== null && typeof data === "object" && !Array.isArray(data)) {
                layout = data.layout !== null && typeof data.layout === "object" ? data.layout : ({});
                presets = data.presets !== null && typeof data.presets === "object" ? data.presets : ({});
            }
        } catch (e) {
            layout = ({});
            presets = ({});
        }
        loaded = true;
    }

    readonly property Timer saver: Timer {
        interval: 400
        onTriggered: {
            if (root.loaded)
                file.setText(JSON.stringify({
                    version: 1,
                    layout: root.layout,
                    presets: root.presets
                }, null, 2) + "\n");
        }
    }

    readonly property FileView file: FileView {
        path: root.path
        atomicWrites: true
        printErrors: false
        onLoaded: root.restore(text())
        onLoadFailed: root.loaded = true
    }

    readonly property Connections wallpaperWatch: Connections {
        target: Wallpapers

        function onCurrentChanged() {
            if (root.loaded && Settings.get("widgetPresetAuto"))
                root.applyPreset(Wallpapers.current);
        }
    }
}
