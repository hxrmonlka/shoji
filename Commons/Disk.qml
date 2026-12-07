pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property int users: 0
    property bool ready: false
    property var mounts: []
    readonly property string wanted: Settings.get("widgetDiskMount")
    readonly property var current: {
        const list = mounts;
        const hit = list.find(m => m.mount === wanted) ?? list.find(m => m.mount === "/") ?? list[0];
        return hit ?? null;
    }
    readonly property real frac: current !== null && current.size > 0 ? Math.max(0, Math.min(1, current.used / current.size)) : 0

    function acquire() {
        users++;
        if (users === 1)
            refresh();
    }

    function release() {
        users = Math.max(0, users - 1);
    }

    function refresh() {
        if (probe.running)
            return;
        probe.exec(["env", "LC_ALL=C", "df", "-P", "-B1", "-x", "tmpfs", "-x", "devtmpfs", "-x", "squashfs", "-x", "overlay", "-x", "efivarfs", "-x", "ramfs"]);
    }

    function next() {
        if (mounts.length < 2)
            return;
        const at = current === null ? -1 : mounts.findIndex(m => m.mount === current.mount);
        Settings.set("widgetDiskMount", mounts[(at + 1) % mounts.length].mount);
    }

    function ingest(text) {
        const byDevice = {};
        text.trim().split("\n").slice(1).forEach(line => {
            const f = line.trim().split(/\s+/);
            if (f.length < 6)
                return;
            const size = Number(f[1]);
            const used = Number(f[2]);
            const avail = Number(f[3]);
            const mount = f.slice(5).join(" ");
            if (!(size > 0) || !isFinite(used) || !isFinite(avail))
                return;
            const key = f[0] + ":" + size;
            const seen = byDevice[key];
            if (seen === undefined || mount.length < seen.mount.length)
                byDevice[key] = {
                    mount: mount,
                    size: size,
                    used: used,
                    avail: avail
                };
        });
        mounts = Object.values(byDevice).sort((a, b) => a.mount.length - b.mount.length);
        ready = true;
    }

    readonly property Process probe: Process {
        stdout: StdioCollector {
            onStreamFinished: root.ingest(text)
        }
    }

    readonly property Timer poll: Timer {
        interval: 30000
        repeat: true
        running: root.users > 0
        onTriggered: root.refresh()
    }
}
