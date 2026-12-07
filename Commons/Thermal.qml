pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property int users: 0
    property bool ready: false
    property real cpu: NaN
    property real gpu: NaN
    readonly property bool hasCpu: isFinite(cpu)
    readonly property bool hasGpu: isFinite(gpu)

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
        probe.exec(["sh", Quickshell.shellPath("scripts/thermal.sh")]);
    }

    function ingest(text) {
        const found = {};
        text.trim().split("\n").forEach(line => {
            const a = line.trim().split(/\s+/);
            if (a.length >= 2)
                found[a[0]] = a[1];
        });
        const c = Number(found.cpu);
        const g = Number(found.gpu);
        cpu = found.cpu !== undefined && found.cpu !== "none" && isFinite(c) && c > 0 ? c / 1000 : NaN;
        gpu = found.gpu !== undefined && found.gpu !== "none" && isFinite(g) && g > 0 ? g / 1000 : NaN;
        ready = true;
    }

    readonly property Process probe: Process {
        stdout: StdioCollector {
            onStreamFinished: root.ingest(text)
        }
    }

    readonly property Timer poll: Timer {
        interval: 3000
        repeat: true
        running: root.users > 0
        onTriggered: root.refresh()
    }
}
