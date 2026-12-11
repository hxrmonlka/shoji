pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    readonly property string path: Quickshell.env("HOME") + "/.local/state/shoji/settings.json"

    readonly property var categories: [
        {
            id: "island",
            title: "Island",
            icon: "\uf2d0"
        },
        {
            id: "circles",
            title: "Circles",
            icon: "\uf111"
        },
        {
            id: "display",
            title: "Display",
            icon: "\uf108"
        },
        {
            id: "features",
            title: "Features",
            icon: "\uf205"
        },
        {
            id: "widgets",
            title: "Widgets",
            icon: "\uf009"
        },
        {
            id: "colors",
            title: "Colors",
            icon: "\uf043"
        },
        {
            id: "theming",
            title: "App theming",
            icon: "\uf1fc"
        },
        {
            id: "lock",
            title: "Lock screen",
            icon: "\uf023"
        },
        {
            id: "system",
            title: "System",
            icon: "\uf085"
        }
    ]

    readonly property var schema: [
        {
            key: "pillHeight",
            cat: "island",
            section: "Pill",
            label: "Pill height",
            min: 32,
            max: 72,
            step: 1,
            def: 44
        },
        {
            key: "pillPadding",
            cat: "island",
            section: "Pill",
            label: "Pill padding",
            min: 8,
            max: 40,
            step: 1,
            def: 16
        },
        {
            key: "pillSpacing",
            cat: "island",
            section: "Pill",
            label: "Pill spacing",
            min: 6,
            max: 28,
            step: 1,
            def: 14
        },
        {
            key: "topMargin",
            cat: "island",
            section: "Pill",
            label: "Top margin",
            min: 0,
            max: 40,
            step: 1,
            def: 8
        },
        {
            key: "panelWidth",
            cat: "island",
            section: "Panel",
            label: "Panel width",
            min: 560,
            max: 1000,
            step: 10,
            def: 720
        },
        {
            key: "panelHeight",
            cat: "island",
            section: "Panel",
            label: "Panel height",
            min: 360,
            max: 700,
            step: 10,
            def: 460
        },
        {
            key: "panelRadius",
            cat: "island",
            section: "Panel",
            label: "Panel radius",
            min: 12,
            max: 48,
            step: 1,
            def: 32
        },
        {
            key: "autoHideDelay",
            cat: "island",
            section: "Behavior",
            label: "Auto-hide delay (ms)",
            min: 200,
            max: 10000,
            step: 250,
            def: 2000
        },
        {
            key: "hoverOpenDelay",
            cat: "island",
            section: "Behavior",
            label: "Hover to open (ms)",
            desc: "0 turns hover opening off.",
            min: 0,
            max: 2000,
            step: 50,
            def: 500
        },
        {
            key: "scrollStep",
            cat: "island",
            section: "Behavior",
            label: "Scroll step (%)",
            desc: "Volume and brightness change per scroll notch.",
            min: 1,
            max: 20,
            step: 1,
            def: 2
        },
        {
            key: "circleSize",
            cat: "circles",
            section: "Buttons",
            label: "Circle size",
            min: 32,
            max: 72,
            step: 1,
            def: 44
        },
        {
            key: "circleGap",
            cat: "circles",
            section: "Buttons",
            label: "Circle gap",
            min: 4,
            max: 32,
            step: 1,
            def: 10
        },
        {
            key: "mediaPanelWidth",
            cat: "circles",
            section: "Media panel",
            label: "Media width",
            min: 400,
            max: 900,
            step: 10,
            def: 600
        },
        {
            key: "mediaPanelHeight",
            cat: "circles",
            section: "Media panel",
            label: "Media height",
            min: 240,
            max: 520,
            step: 10,
            def: 300
        },
        {
            key: "controlPanelWidth",
            cat: "circles",
            section: "Control panel",
            label: "Control width",
            min: 320,
            max: 560,
            step: 10,
            def: 380
        },
        {
            key: "controlSideWidth",
            cat: "circles",
            section: "Control panel",
            label: "Control side width",
            min: 240,
            max: 480,
            step: 10,
            def: 300
        },
        {
            key: "controlPanelHeight",
            cat: "circles",
            section: "Control panel",
            label: "Control height",
            min: 360,
            max: 640,
            step: 10,
            def: 500
        },
        {
            key: "nightTemperature",
            cat: "display",
            section: "Night mode",
            label: "Night temperature (K)",
            min: 2500,
            max: 6000,
            step: 100,
            def: 4000
        },
        {
            key: "nightCommand",
            cat: "display",
            section: "Night mode",
            label: "Night command",
            desc: "Use {temp} for the temperature.",
            type: "string",
            def: "gammastep -m wayland -O {temp}"
        },
        {
            key: "updateStar",
            cat: "features",
            section: "Island",
            label: "Update star",
            desc: "Show the Lumina update star in the pill.",
            type: "bool",
            def: true
        },
        {
            key: "pillIndicators",
            cat: "features",
            section: "Island",
            label: "Mic and screen share icons",
            desc: "Show an icon in the pill while the microphone is muted or the screen is being shared or recorded.",
            type: "bool",
            def: true
        },
        {
            key: "showWorkspaces",
            cat: "features",
            section: "Island",
            label: "Workspaces in Glance",
            desc: "Show the workspace switcher in Glance, next to the status icons.",
            type: "bool",
            def: true
        },
        {
            key: "mergeCircles",
            cat: "features",
            section: "Island",
            label: "Merge media and controls into the island",
            desc: "Hide the two circles. Media and Control open from the island and join the tab strip.",
            type: "bool",
            def: false
        },
        {
            key: "ipcTabOnly",
            cat: "features",
            section: "Island",
            label: "Tab-only view for IPC",
            desc: "Hide the tab strip when a tab is opened with qs ipc.",
            type: "bool",
            def: false
        },
        {
            key: "notificationPopups",
            cat: "features",
            section: "Overlays",
            label: "Notification pop-ups",
            desc: "Notifications still reach the notification center when off.",
            type: "bool",
            def: true
        },
        {
            key: "osd",
            cat: "features",
            section: "Overlays",
            label: "Volume and brightness bar",
            desc: "Show the bar while scrolling with Ctrl or Alt.",
            type: "bool",
            def: true
        },
        {
            key: "trayIcons",
            cat: "features",
            section: "Panels",
            label: "System tray",
            desc: "Show tray icons in the Control Panel.",
            type: "bool",
            def: true
        },
        {
            key: "visualizer",
            cat: "features",
            section: "Panels",
            label: "Audio visualizer",
            desc: "Run cava for the media panel bars and the island pill bars.",
            type: "bool",
            def: true
        },
        {
            key: "visualizerGain",
            cat: "features",
            section: "Panels",
            label: "Visualizer intensity (%)",
            desc: "Scales the bar height of the audio visualizer.",
            min: 50,
            max: 600,
            step: 10,
            def: 180
        },
        {
            key: "clipboardHistory",
            cat: "features",
            section: "Background",
            label: "Clipboard history",
            desc: "Record copied text, images and files with cliphist.",
            type: "bool",
            def: true
        },
        {
            key: "laptopMode",
            cat: "features",
            section: "System",
            label: "Laptop mode",
            desc: "Show the battery indicator in Glance and allow power profile switching. Turning it off selects Performance.",
            type: "bool",
            def: false
        },
        {
            key: "batteryWarningLevel",
            cat: "features",
            section: "System",
            label: "Battery warning level (%)",
            desc: "Laptop mode warns once when the battery falls to this level while discharging.",
            min: 5,
            max: 50,
            step: 5,
            def: 25
        },
        {
            key: "ripple",
            cat: "features",
            section: "Interface",
            label: "Ripple Effect",
            desc: "Show a ripple from the pointer when a button is pressed.",
            type: "bool",
            def: true
        },
        {
            key: "searchEngine",
            cat: "features",
            section: "Spotlight",
            label: "Web search engine",
            desc: "Used by the >w prefix. Results open in the default browser.",
            type: "choice",
            options: [
                {
                    value: "kagi",
                    label: "Kagi"
                },
                {
                    value: "google",
                    label: "Google"
                }
            ],
            def: "kagi"
        },
        {
            key: "spotlightView",
            cat: "features",
            section: "Spotlight",
            label: "Default view",
            desc: "How apps are shown when Spotlight opens. The buttons beside the search field switch the view until Spotlight closes.",
            type: "choice",
            options: [
                {
                    value: "grid",
                    label: "Grid"
                },
                {
                    value: "list",
                    label: "List"
                }
            ],
            def: "grid"
        },
        {
            key: "spotlightFrecency",
            cat: "features",
            section: "Spotlight",
            label: "Frecency ordering",
            desc: "Show your most used apps first when Spotlight opens, and rank equal matches by use. Turning it off also stops recording launches.",
            type: "bool",
            def: true
        },
        {
            key: "themeScheme",
            cat: "colors",
            section: "Palette",
            label: "Color scheme",
            desc: "Algorithm matugen uses to build the palette from the wallpaper.",
            type: "scheme",
            def: "scheme-tonal-spot"
        },
        {
            key: "themeMode",
            cat: "colors",
            section: "Palette",
            label: "Mode",
            desc: "Dark or light colors for the shell and every themed app.",
            type: "choice",
            options: [
                {
                    value: "dark",
                    label: "Dark"
                },
                {
                    value: "light",
                    label: "Light"
                }
            ],
            def: "dark"
        },
        {
            key: "surfaceOpacity",
            cat: "colors",
            section: "Translucency",
            label: "Surface opacity (%)",
            desc: "How opaque panels and menus are. Lower values show more of the blurred background. The media panel is always opaque.",
            min: 55,
            max: 100,
            step: 1,
            def: 100
        },
        {
            key: "blurEnabled",
            cat: "colors",
            section: "Translucency",
            label: "Background blur",
            desc: "Writes blur options to mango/shoji/colors.conf. Needs MangoWM theming turned on.",
            type: "bool",
            def: true
        },
        {
            key: "themeMango",
            cat: "theming",
            section: "Apps",
            label: "MangoWM",
            desc: "Border, bar and shadow colors in mango/shoji/colors.conf.",
            type: "bool",
            def: true
        },
        {
            key: "themeKitty",
            cat: "theming",
            section: "Apps",
            label: "kitty",
            desc: "Terminal and tab colors in kitty/shoji-theme.conf.",
            type: "bool",
            def: true
        },
        {
            key: "themeBtop",
            cat: "theming",
            section: "Apps",
            label: "btop",
            desc: "Theme file btop/themes/shoji.theme.",
            type: "bool",
            def: true
        },
        {
            key: "themeEquicord",
            cat: "theming",
            section: "Apps",
            label: "Equicord",
            desc: "Theme file Equicord/themes/shoji-equicord.css.",
            type: "bool",
            def: true
        },
        {
            key: "themeGtk",
            cat: "theming",
            section: "Apps",
            label: "GTK 3 and 4",
            desc: "Colors and shapes for GTK apps, including Thunar.",
            type: "bool",
            def: true
        },
        {
            key: "themeHelium",
            cat: "theming",
            section: "Apps",
            label: "Helium",
            desc: "Needs a writable /etc/chromium/policies/managed/shoji-color.json.",
            type: "bool",
            def: true
        },
        {
            key: "themeSpotify",
            cat: "theming",
            section: "Apps",
            label: "Spotify",
            desc: "Uses the Shoji Matugen palette with the upstream Spicetify Text theme.",
            type: "bool",
            def: true
        },
        {
            key: "themeZed",
            cat: "theming",
            section: "Apps",
            label: "Zed",
            desc: "Four themes in zed/themes/shoji.json: Shoji Dark, Light and their Transparent variants.",
            type: "bool",
            def: true
        },
        {
            key: "themeZen",
            cat: "theming",
            section: "Apps",
            label: "Zen Browser",
            desc: "Writes shoji-zen.css into the default profile of each Zen install and manages a marked block in userChrome.css and user.js. Restart Zen to load changes.",
            type: "bool",
            def: false
        },
        {
            key: "themeRadius",
            cat: "theming",
            section: "Shape",
            label: "GTK corner radius",
            desc: "Cards and menus use this radius. Buttons and fields use two thirds of it.",
            min: 4,
            max: 24,
            step: 1,
            def: 12
        },
        {
            key: "shufflePasswordShapes",
            cat: "lock",
            section: "Password",
            label: "Shuffle password shapes",
            desc: "Randomize the shape order on each new password entry while keeping every sequence boundary distinct.",
            type: "bool",
            def: true
        },
        {
            key: "materialPasswordShapes",
            cat: "lock",
            section: "Password",
            label: "Enable Material shapes for random password characters",
            desc: "Off shows simple circles. The enter button always cycles Material shapes.",
            type: "bool",
            def: false
        },
        {
            key: "lockPamConfig",
            cat: "lock",
            section: "Authentication",
            label: "PAM service",
            desc: "Name of the PAM config used to check the password.",
            type: "string",
            def: "login"
        },
        {
            key: "logoutCommand",
            cat: "lock",
            section: "Power menu",
            label: "Logout command",
            desc: "Run by the Logout entry on the lock screen.",
            type: "string",
            def: "loginctl terminate-session \"$XDG_SESSION_ID\""
        },
        {
            key: "screenshotDir",
            cat: "system",
            section: "Paths",
            label: "Screenshot folder",
            type: "string",
            def: "~/Pictures/Screenshots"
        },
        {
            key: "aliceDotfiles",
            cat: "system",
            section: "Paths",
            label: "Alice dotfiles path",
            desc: "Used by the Lumina update check as ALICE_DOTFILES.",
            type: "string",
            def: ""
        },
        {
            key: "idleEnabled",
            cat: "system",
            section: "Idle",
            label: "Idle lock and suspend",
            desc: "Lock after idleTimeout, then suspend after idleSleep. Keep awake still blocks this.",
            type: "bool",
            def: true
        },
        {
            key: "idleTimeout",
            cat: "system",
            section: "Idle",
            label: "Idle timeout (s)",
            desc: "Seconds with no input before the session locks. Does not count while Keep awake is on.",
            min: 1,
            max: 86400,
            step: 30,
            def: 900
        },
        {
            key: "idleSleep",
            cat: "system",
            section: "Idle",
            label: "Suspend after lock (s)",
            desc: "Seconds to wait after a confirmed lock before suspend. 0 suspends at once.",
            min: 0,
            max: 86400,
            step: 1,
            def: 0
        },
        {
            key: "widgetsEnabled",
            cat: "widgets",
            section: "Desktop widgets",
            label: "Show desktop widgets",
            desc: "Master switch for every widget on the desktop.",
            type: "bool",
            def: true
        },
        {
            key: "widgetsAllScreens",
            cat: "widgets",
            section: "Desktop widgets",
            label: "Show on every screen",
            desc: "Off keeps the widgets on the first screen only.",
            type: "bool",
            def: false
        },
        {
            key: "widgetSnap",
            cat: "widgets",
            section: "Desktop widgets",
            label: "Snap to grid",
            desc: "Snap a dropped widget to an 8 px grid.",
            type: "bool",
            def: true
        },
        {
            key: "widgetPresetAuto",
            cat: "widgets",
            section: "Wallpaper layouts",
            label: "Apply layout with wallpaper",
            desc: "Move the widgets to the layout saved for a wallpaper when that wallpaper is set. Locked widgets stay in place.",
            type: "bool",
            def: true
        },
        {
            key: "widgetPresets",
            cat: "widgets",
            section: "Wallpaper layouts",
            label: "Layout for this wallpaper",
            desc: "Save where the widgets sit now for the current wallpaper, or clear it.",
            type: "widgetpresets",
            def: ""
        },
        {
            key: "widgetClock",
            cat: "widgets",
            section: "Clock",
            label: "Clock widget",
            desc: "Show the clock widget.",
            type: "bool",
            def: true
        },
        {
            key: "widgetClockStyle",
            cat: "widgets",
            section: "Clock",
            label: "Style",
            desc: "Analog (Pixel style) or digital face.",
            type: "choice",
            options: [
                {
                    value: "digital",
                    label: "Digital"
                },
                {
                    value: "analog",
                    label: "Analog"
                }
            ],
            def: "analog"
        },
        {
            key: "widgetClock24h",
            cat: "widgets",
            section: "Clock",
            label: "24-hour time",
            desc: "Use 24-hour time on the digital face.",
            type: "bool",
            def: true
        },
        {
            key: "widgetDisk",
            cat: "widgets",
            section: "Disk usage",
            label: "Disk widget",
            desc: "Show the disk usage widget. Disk polling runs only while it is shown.",
            type: "bool",
            def: true
        },
        {
            key: "widgetDiskMount",
            cat: "widgets",
            section: "Disk usage",
            label: "Mount point",
            desc: "Mount point to show. Click the widget to cycle through mounts. Mounts that share a device with a shorter mount are merged.",
            type: "string",
            def: "/"
        },
        {
            key: "widgetWeather",
            cat: "widgets",
            section: "Weather",
            label: "Weather widget",
            desc: "Show the weather widget. Weather data is fetched only while it is shown.",
            type: "bool",
            def: true
        },
        {
            key: "widgetWeatherUnit",
            cat: "widgets",
            section: "Weather",
            label: "Temperature unit",
            desc: "Unit used by the weather widget.",
            type: "choice",
            options: [
                {
                    value: "celsius",
                    label: "Celsius"
                },
                {
                    value: "fahrenheit",
                    label: "Fahrenheit"
                }
            ],
            def: "celsius"
        },
        {
            key: "widgetWeatherLat",
            cat: "widgets",
            section: "Weather",
            label: "Latitude override",
            desc: "Leave empty to locate by IP address. Set both latitude and longitude to skip the IP lookup.",
            type: "string",
            def: ""
        },
        {
            key: "widgetWeatherLon",
            cat: "widgets",
            section: "Weather",
            label: "Longitude override",
            desc: "Leave empty to locate by IP address.",
            type: "string",
            def: ""
        },
        {
            key: "widgetProfile",
            cat: "widgets",
            section: "Profile",
            label: "Profile widget",
            desc: "Show the user and system details widget.",
            type: "bool",
            def: true
        },
        {
            key: "widgetTemp",
            cat: "widgets",
            section: "Temperature",
            label: "Temperature widget",
            desc: "Show CPU and GPU temperatures. Sensors are read only while it is shown.",
            type: "bool",
            def: true
        },
        {
            key: "widgetTempUnit",
            cat: "widgets",
            section: "Temperature",
            label: "Temperature unit",
            desc: "Unit used by the temperature widget.",
            type: "choice",
            options: [
                {
                    value: "celsius",
                    label: "Celsius"
                },
                {
                    value: "fahrenheit",
                    label: "Fahrenheit"
                }
            ],
            def: "celsius"
        }
    ]

    readonly property var defs: schema.reduce((m, e) => {
        m[e.key] = e;
        return m;
    }, {})

    property var values: ({})
    property bool loaded: false

    readonly property int pillHeight: get("pillHeight")
    readonly property int pillPadding: get("pillPadding")
    readonly property int pillSpacing: get("pillSpacing")
    readonly property int topMargin: get("topMargin")
    readonly property int panelWidth: get("panelWidth")
    readonly property int panelHeight: get("panelHeight")
    readonly property int panelRadius: get("panelRadius")
    readonly property int autoHideDelay: get("autoHideDelay")
    readonly property int hoverOpenDelay: get("hoverOpenDelay")
    readonly property int scrollStep: get("scrollStep")
    readonly property int circleSize: get("circleSize")
    readonly property int circleGap: get("circleGap")
    readonly property int mediaPanelWidth: get("mediaPanelWidth")
    readonly property int mediaPanelHeight: get("mediaPanelHeight")
    readonly property int controlPanelWidth: get("controlPanelWidth")
    readonly property int controlSideWidth: get("controlSideWidth")
    readonly property int controlPanelHeight: get("controlPanelHeight")
    readonly property int nightTemperature: get("nightTemperature")
    readonly property bool updateStar: get("updateStar")
    readonly property bool pillIndicators: get("pillIndicators")
    readonly property bool showWorkspaces: get("showWorkspaces")
    readonly property bool ipcTabOnly: get("ipcTabOnly")
    readonly property bool mergeCircles: get("mergeCircles")
    readonly property bool notificationPopups: get("notificationPopups")
    readonly property bool osd: get("osd")
    readonly property bool trayIcons: get("trayIcons")
    readonly property bool visualizer: get("visualizer")
    readonly property int visualizerGain: get("visualizerGain")
    readonly property bool clipboardHistory: get("clipboardHistory")
    readonly property bool laptopMode: get("laptopMode")
    readonly property int batteryWarningLevel: get("batteryWarningLevel")
    readonly property bool ripple: get("ripple")
    readonly property string searchEngine: get("searchEngine")
    readonly property string spotlightView: get("spotlightView")
    readonly property bool spotlightFrecency: get("spotlightFrecency")
    readonly property string themeScheme: get("themeScheme")
    readonly property string themeMode: get("themeMode")
    readonly property int surfaceOpacity: get("surfaceOpacity")
    readonly property bool blurEnabled: get("blurEnabled")
    readonly property bool themeMango: get("themeMango")
    readonly property bool themeKitty: get("themeKitty")
    readonly property bool themeBtop: get("themeBtop")
    readonly property bool themeEquicord: get("themeEquicord")
    readonly property bool themeGtk: get("themeGtk")
    readonly property bool themeHelium: get("themeHelium")
    readonly property bool themeSpotify: get("themeSpotify")
    readonly property bool themeZed: get("themeZed")
    readonly property bool themeZen: get("themeZen")
    readonly property int themeRadius: get("themeRadius")
    readonly property bool shufflePasswordShapes: get("shufflePasswordShapes")
    readonly property bool materialPasswordShapes: get("materialPasswordShapes")
    readonly property string lockPamConfig: get("lockPamConfig")
    readonly property string logoutCommand: get("logoutCommand")
    readonly property string screenshotDir: get("screenshotDir")
    readonly property string nightCommand: get("nightCommand")
    readonly property string aliceDotfiles: get("aliceDotfiles")
    readonly property bool idleEnabled: get("idleEnabled")
    readonly property int idleTimeout: get("idleTimeout")
    readonly property int idleSleep: get("idleSleep")

    function get(key) {
        const d = defs[key];
        const v = values[key];
        if (d.type === "choice") {
            if (typeof v === "string" && d.options.some(o => o.value === v))
                return v;
            return d.def;
        }
        if (d.type === "string" || d.type === "scheme" || d.type === "widgetpresets")
            return typeof v === "string" ? v : d.def;
        if (d.type === "bool")
            return typeof v === "boolean" ? v : d.def;
        const n = typeof v === "number" && isFinite(v) ? v : d.def;
        return Math.round(Math.max(d.min, Math.min(d.max, n)));
    }

    function set(key, raw) {
        const d = defs[key];
        if (!d || d.type === "widgetpresets")
            return false;
        let v;
        if (d.type === "choice") {
            v = String(raw);
            if (!d.options.some(o => o.value === v))
                return false;
        } else if (d.type === "string" || d.type === "scheme") {
            v = String(raw);
        } else if (d.type === "bool") {
            if (typeof raw === "boolean") {
                v = raw;
            } else {
                const t = String(raw).toLowerCase();
                if (t === "true" || t === "1" || t === "on" || t === "yes")
                    v = true;
                else if (t === "false" || t === "0" || t === "off" || t === "no")
                    v = false;
                else
                    return false;
            }
        } else {
            const t = String(raw).trim();
            if (t === "")
                return false;
            v = Number(t);
            if (!isFinite(v))
                return false;
            if (typeof d.min === "number" && v < d.min)
                return false;
            if (typeof d.max === "number" && v > d.max)
                return false;
        }
        const next = Object.assign({}, values);
        next[key] = v;
        values = next;
        saver.restart();
        return true;
    }

    function catTitle(id) {
        const c = categories.find(e => e.id === id);
        return c ? c.title : id;
    }

    function jsonList() {
        const rows = [];
        schema.forEach(d => {
            const e = {
                key: d.key,
                category: d.cat,
                section: d.section,
                label: d.label,
                type: d.type || "int",
                default: d.def,
                value: get(d.key)
            };
            if (d.desc !== undefined)
                e.description = d.desc;
            if (d.type === "choice") {
                e.options = d.options.map(o => o.value);
            } else if (!d.type) {
                e.min = d.min;
                e.max = d.max;
                e.step = d.step;
            }
            rows.push(e);
        });
        return JSON.stringify({
            categories: categories.map(c => ({
                        id: c.id,
                        title: c.title
                    })),
            settings: rows
        });
    }

    function jsonDump() {
        const out = {};
        schema.forEach(d => {
            out[d.key] = get(d.key);
        });
        return JSON.stringify(out);
    }

    function jsonExport() {
        return JSON.stringify(values);
    }

    function resetCategory(id) {
        const next = Object.assign({}, values);
        schema.forEach(e => {
            if (e.cat === id)
                delete next[e.key];
        });
        values = next;
        saver.restart();
    }

    function reset() {
        values = ({});
        saver.restart();
    }

    function restore(raw) {
        try {
            const data = JSON.parse(raw);
            values = data !== null && typeof data === "object" && !Array.isArray(data) ? data : ({});
        } catch (e) {
            values = ({});
        }
        loaded = true;
    }

    function reload() {
        file.reload();
    }

    readonly property Timer saver: Timer {
        interval: 250
        onTriggered: file.setText(JSON.stringify(root.values, null, 2) + "\n")
    }

    readonly property FileView file: FileView {
        path: root.path
        atomicWrites: true
        printErrors: false
        onLoaded: root.restore(text())
        onLoadFailed: root.loaded = true
    }
}
