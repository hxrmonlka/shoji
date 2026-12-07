import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Modules.ColorPicker
import qs.Modules.Island
import qs.Modules.Lock
import qs.Modules.Screenshot
import qs.Modules.Settings
import qs.Modules.Wallpaper
import qs.Modules.Widgets

ShellRoot {
    Component.onCompleted: {
        Apps.warm();
        AppTheme.start();
        Brightness.refresh();
        Display.restore();
        Notifs.hidePopup();
        ClipboardHistory.start();
        IdleManager.start();
        Power.start();
    }

    Variants {
        model: Quickshell.screens

        Scope {
            id: scope

            required property var modelData

            Backdrop {
                screen: scope.modelData
            }

            Island {
                screen: scope.modelData
            }
        }
    }

    Variants {
        model: Quickshell.screens

        Wallpaper {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: Quickshell.screens

        WidgetLayer {
            required property var modelData
            screen: modelData
        }
    }

    Lock {}

    LazyLoader {
        active: ShellState.settingsOpen

        SettingsWindow {}
    }

    Variants {
        model: Quickshell.screens

        PickerOverlay {}
    }

    Variants {
        model: Quickshell.screens

        RegionSelector {}
    }

    IpcHandler {
        target: "screenshot"

        function fullscreen(): void {
            Screenshot.fullscreen("");
        }

        function output(name: string): void {
            Screenshot.fullscreen(name);
        }

        function window(): void {
            Screenshot.window();
        }

        function region(): void {
            Screenshot.region();
        }
    }

    IpcHandler {
        target: "awake"

        function toggle(): void {
            KeepAwake.toggle();
        }

        function on(minutes: int): void {
            KeepAwake.start(minutes);
        }

        function off(): void {
            KeepAwake.stop();
        }
    }

    IpcHandler {
        target: "lock"

        function activate(): void {
            LockState.lock();
        }
    }

    IpcHandler {
        target: "spotlight"

        function toggle(): void {
            ShellState.spotlight = !ShellState.spotlight;
        }

        function open(): void {
            ShellState.spotlight = true;
        }

        function close(): void {
            ShellState.spotlight = false;
        }
    }

    IpcHandler {
        target: "wallpaper"

        function set(path: string): void {
            Wallpapers.apply(path);
        }

        function next(): void {
            Wallpapers.cycle(1);
        }

        function previous(): void {
            Wallpapers.cycle(-1);
        }

        function random(): void {
            Wallpapers.random();
        }

        function toggle(): void {
            ShellState.toggleTabSolo("wallpapers");
        }

        function open(): void {
            ShellState.openTabSolo("wallpapers");
        }

        function close(): void {
            ShellState.closeTab("wallpapers");
        }
    }

    IpcHandler {
        target: "media"

        function toggle(): void {
            if (Settings.mergeCircles) {
                ShellState.toggleTabSolo("media");
                return;
            }
            ShellState.media = !ShellState.media;
            ShellState.pin();
        }

        function open(): void {
            if (Settings.mergeCircles) {
                ShellState.openTabSolo("media");
                return;
            }
            ShellState.media = true;
            ShellState.pin();
        }

        function close(): void {
            if (Settings.mergeCircles) {
                ShellState.closeTab("media");
                return;
            }
            ShellState.media = false;
        }

        function playPause(): void {
            if (Media.player)
                Media.player.togglePlaying();
        }

        function next(): void {
            if (Media.player)
                Media.player.next();
        }

        function previous(): void {
            if (Media.player)
                Media.player.previous();
        }

        function playerNext(): void {
            Media.step(1);
        }

        function playerPrevious(): void {
            Media.step(-1);
        }
    }

    IpcHandler {
        target: "control"

        function toggle(): void {
            if (Settings.mergeCircles) {
                ShellState.toggleTabSolo("control");
                return;
            }
            ShellState.control = !ShellState.control;
            ShellState.pin();
        }

        function open(): void {
            ShellState.openControl();
        }

        function close(): void {
            if (Settings.mergeCircles) {
                ShellState.closeTab("control");
                return;
            }
            ShellState.control = false;
        }
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            ShellState.power = !ShellState.power;
        }

        function open(): void {
            ShellState.power = true;
        }

        function close(): void {
            ShellState.power = false;
        }
    }

    IpcHandler {
        target: "notifications"

        function toggleDnd(): void {
            Notifs.toggleDnd();
        }

        function dnd(on: bool): void {
            Notifs.setDnd(on);
        }

        function clear(): void {
            Notifs.clear();
        }

        function hidePopup(): void {
            Notifs.hidePopup();
        }
    }

    IpcHandler {
        target: "osd"

        function volume(steps: int): void {
            ShellState.adjust("volume", steps * 120);
        }

        function brightness(steps: real): void {
            ShellState.adjust("brightness", steps * 120);
        }
    }

    IpcHandler {
        target: "widgets"

        function toggle(): void {
            Settings.set("widgetsEnabled", !Settings.get("widgetsEnabled"));
        }

        function show(id: string): bool {
            const key = WidgetLayout.keys[id];
            return key !== undefined && Settings.set(key, true);
        }

        function hide(id: string): bool {
            const key = WidgetLayout.keys[id];
            return key !== undefined && Settings.set(key, false);
        }

        function lock(id: string): bool {
            if (WidgetLayout.keys[id] === undefined)
                return false;
            WidgetLayout.setLockedEverywhere(id, true);
            return true;
        }

        function unlock(id: string): bool {
            if (WidgetLayout.keys[id] === undefined)
                return false;
            WidgetLayout.setLockedEverywhere(id, false);
            return true;
        }

        function reset(): void {
            WidgetLayout.resetAll();
        }

        function presetSave(): bool {
            return WidgetLayout.savePreset(Wallpapers.current);
        }

        function presetApply(): bool {
            return WidgetLayout.applyPreset(Wallpapers.current);
        }

        function presetClear(): bool {
            return WidgetLayout.clearPreset(Wallpapers.current);
        }
    }

    IpcHandler {
        target: "settings"

        function set(key: string, value: string): bool {
            return Settings.set(key, value);
        }

        function get(key: string): string {
            return Settings.defs[key] ? String(Settings.get(key)) : "";
        }

        function list(): string {
            return Settings.jsonList();
        }

        function dump(): string {
            return Settings.jsonDump();
        }

        function exportOverrides(): string {
            return Settings.jsonExport();
        }

        function reset(): void {
            Settings.reset();
        }

        function reload(): void {
            Settings.reload();
        }

        function open(): void {
            ShellState.openSettings();
        }

        function close(): void {
            ShellState.closeSettings();
        }

        function toggle(): void {
            ShellState.toggleSettings();
        }
    }

    IpcHandler {
        target: "theme"

        function scheme(name: string): bool {
            return Schemes.setScheme(name);
        }

        function mode(name: string): bool {
            return Schemes.setMode(name);
        }

        function current(): string {
            return Schemes.scheme + " " + Schemes.mode;
        }

        function list(): string {
            return Schemes.values.join(" ");
        }

        function preview(): void {
            Schemes.retry();
        }
    }

    IpcHandler {
        target: "clipboard"

        function toggle(): void {
            ShellState.toggleTabSolo("clipboard");
        }

        function open(): void {
            ShellState.openTabSolo("clipboard");
        }

        function close(): void {
            ShellState.closeTab("clipboard");
        }
    }

    IpcHandler {
        target: "monitor"

        function toggle(): void {
            ShellState.toggleTabSolo("monitor");
        }

        function open(): void {
            ShellState.openTabSolo("monitor");
        }

        function close(): void {
            ShellState.closeTab("monitor");
        }
    }

    IpcHandler {
        target: "colorpicker"

        function copy(): void {
            ColorPicker.begin("copy");
        }

        function pick(): void {
            ColorPicker.begin("gui");
        }

        function gui(): void {
            ShellState.toggleTabSolo("color");
        }

        function cancel(): void {
            ColorPicker.cancel();
        }

        function hex(): string {
            return ColorPicker.hex;
        }
    }

    IpcHandler {
        target: "mic"

        function toggle(): void {
            Audio.toggleMicMute();
        }

        function mute(): void {
            Audio.setMicMuted(true);
        }

        function unmute(): void {
            Audio.setMicMuted(false);
        }

        function state(): string {
            return Audio.micMuted ? "muted" : "unmuted";
        }
    }

    IpcHandler {
        target: "island"

        function toggle(): void {
            ShellState.expanded = !ShellState.expanded;
            ShellState.pin();
        }

        function open(): void {
            ShellState.expanded = true;
            ShellState.pin();
        }

        function close(): void {
            ShellState.expanded = false;
        }

        function tab(name: string): void {
            ShellState.openTab(name);
        }

        function glance(): void {
            ShellState.toggleGlance();
        }
    }
}
