pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

QtObject {
    id: root

    property bool started: false
    property string phase: "idle"
    property bool externalIdleInhibited: false

    readonly property bool monitorEnabled: started && Settings.loaded && Settings.idleEnabled
    readonly property bool inhibited: KeepAwake.active || Media.anyPlaying || externalIdleInhibited

    function start(): void {
        if (started)
            return;
        started = true;
        console.log("IdleManager: started (ext-idle-notify-v1 required)");
        if (monitorEnabled && activity.isIdle) {
            refreshExternalInhibitors();
            if (!inhibited)
                lockTimer.restart();
        }
    }

    function refreshExternalInhibitors(): void {
        if (!monitorEnabled || inhibitProc.running)
            return;
        inhibitProc.running = true;
    }

    function parseExternalInhibitors(text: string): void {
        const trimmed = text.trim();
        if (!trimmed) {
            externalIdleInhibited = false;
            return;
        }
        try {
            const list = JSON.parse(trimmed);
            if (!Array.isArray(list)) {
                externalIdleInhibited = false;
                return;
            }
            externalIdleInhibited = list.some(item => {
                if (!item || item.mode !== "block" || item.who === "shoji")
                    return false;
                const what = String(item.what || "").split(":");
                return what.includes("idle");
            });
        } catch (e) {
            externalIdleInhibited = false;
        }
    }

    function stopTimers(): void {
        lockTimer.stop();
        secureWaitTimer.stop();
        sleepTimer.stop();
    }

    function resetToMonitor(): void {
        stopTimers();
        phase = "idle";
        if (monitorEnabled && activity.isIdle && !inhibited)
            lockTimer.restart();
    }

    function cancelPending(): void {
        if (phase === "suspending") {
            lockTimer.stop();
            secureWaitTimer.stop();
            sleepTimer.stop();
            return;
        }
        resetToMonitor();
    }

    function beginLock(): void {
        if (phase !== "idle" || !monitorEnabled)
            return;
        if (inhibited) {
            resetToMonitor();
            return;
        }
        phase = "locking";
        lockTimer.stop();
        LockState.lock();
        if (LockState.sessionSecure)
            onLockConfirmed();
        else
            secureWaitTimer.restart();
    }

    function onLockConfirmed(): void {
        if (phase !== "locking")
            return;
        secureWaitTimer.stop();
        if (inhibited) {
            resetToMonitor();
            return;
        }
        phase = "waitingSleep";
        if (Settings.idleSleep <= 0)
            requestSuspend();
        else
            sleepTimer.restart();
    }

    function requestSuspend(): void {
        if (phase !== "waitingSleep")
            return;
        if (inhibited) {
            resetToMonitor();
            return;
        }
        phase = "suspending";
        if (Quickshell.env("SHOJI_IDLE_DRY_RUN") === "1") {
            console.log("IdleManager: SHOJI_IDLE_DRY_RUN=1, skip systemctl suspend");
            resetToMonitor();
            return;
        }
        if (suspendProc.running)
            return;
        suspendProc.running = true;
    }

    onMonitorEnabledChanged: {
        if (!monitorEnabled) {
            stopTimers();
            externalIdleInhibited = false;
            phase = "idle";
            return;
        }
        if (activity.isIdle) {
            refreshExternalInhibitors();
            if (!inhibited && phase === "idle")
                lockTimer.restart();
        }
    }

    onInhibitedChanged: {
        if (inhibited) {
            cancelPending();
            return;
        }
        if (monitorEnabled && activity.isIdle && phase === "idle")
            lockTimer.restart();
    }

    readonly property IdleMonitor activity: IdleMonitor {
        timeout: 1
        respectInhibitors: true
        enabled: root.monitorEnabled

        onIsIdleChanged: {
            if (!root.monitorEnabled)
                return;
            if (isIdle) {
                if (!root.inhibited && root.phase === "idle")
                    lockTimer.restart();
            } else {
                root.cancelPending();
            }
        }
    }

    readonly property Timer lockTimer: Timer {
        interval: Settings.idleTimeout * 1000
        repeat: false
        onTriggered: root.beginLock()
    }

    readonly property Timer secureWaitTimer: Timer {
        interval: 5000
        repeat: false
        onTriggered: {
            if (root.phase !== "locking")
                return;
            if (LockState.sessionSecure) {
                root.onLockConfirmed();
                return;
            }
            console.warn("IdleManager: session lock was not confirmed; abort suspend");
            root.resetToMonitor();
        }
    }

    readonly property Timer sleepTimer: Timer {
        interval: Settings.idleSleep * 1000
        repeat: false
        onTriggered: {
            if (root.phase !== "waitingSleep")
                return;
            root.requestSuspend();
        }
    }

    readonly property Process suspendProc: Process {
        command: ["systemctl", "suspend"]
        onExited: (code, status) => {
            if (root.phase !== "suspending" && !running)
                return;
            if (code !== 0)
                console.warn("IdleManager: systemctl suspend failed", code, status);
            root.resetToMonitor();
        }
    }

    readonly property Timer inhibitPollTimer: Timer {
        interval: 15000
        repeat: true
        triggeredOnStart: true
        running: root.monitorEnabled && root.activity.isIdle
        onTriggered: root.refreshExternalInhibitors()
    }

    readonly property Process inhibitProc: Process {
        command: ["systemd-inhibit", "--list", "--json=short"]
        stdout: StdioCollector {
            onStreamFinished: root.parseExternalInhibitors(text)
        }
        onExited: code => {
            if (code !== 0)
                root.externalIdleInhibited = false;
        }
    }

    readonly property Connections lockWatch: Connections {
        target: LockState

        function onSessionSecureChanged() {
            if (root.phase === "locking" && LockState.sessionSecure)
                root.onLockConfirmed();
            else if ((root.phase === "locking" || root.phase === "waitingSleep") && !LockState.sessionSecure)
                root.cancelPending();
        }
    }
}
