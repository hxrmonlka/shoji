pragma Singleton

import QtQuick
import Quickshell

QtObject {
    id: root

    readonly property real refreshMs: 900000
    readonly property real retryMs: 60000
    readonly property real locationTtlMs: 86400000

    property int users: 0
    property bool ready: false
    property bool failed: false
    property bool busy: false
    property real temp: 0
    property real feels: 0
    property real wind: 0
    property real humidity: 0
    property int code: 0
    property bool day: true
    property string place: ""
    property real updated: 0
    property real lat: NaN
    property real lon: NaN
    property real locatedAt: 0
    readonly property string manualKey: Settings.get("widgetWeatherLat") + "," + Settings.get("widgetWeatherLon")
    readonly property bool fahrenheit: Settings.get("widgetWeatherUnit") === "fahrenheit"
    readonly property var info: describe(code, day)

    function acquire() {
        users++;
        if (users === 1 && (!ready || Date.now() - updated > 600000))
            refresh();
    }

    function release() {
        users = Math.max(0, users - 1);
    }

    function degrees(c) {
        return Math.round(fahrenheit ? c * 9 / 5 + 32 : c) + "\u00b0";
    }

    function describe(c, isDay) {
        if (c === 0)
            return isDay ? {
                text: "Clear",
                glyph: "\ue30d",
                kind: 3
            } : {
                text: "Clear",
                glyph: "\ue32b",
                kind: 7
            };
        if (c <= 2)
            return {
                text: "Partly cloudy",
                glyph: isDay ? "\ue302" : "\ue37e",
                kind: 0
            };
        if (c === 3)
            return {
                text: "Overcast",
                glyph: "\ue312",
                kind: 5
            };
        if (c === 45 || c === 48)
            return {
                text: "Fog",
                glyph: "\ue313",
                kind: 5
            };
        if (c >= 51 && c <= 57)
            return {
                text: "Drizzle",
                glyph: "\ue319",
                kind: 1
            };
        if (c === 66 || c === 67)
            return {
                text: "Freezing rain",
                glyph: "\ue318",
                kind: 1
            };
        if ((c >= 61 && c <= 65) || (c >= 80 && c <= 82))
            return {
                text: "Rain",
                glyph: "\ue318",
                kind: 1
            };
        if ((c >= 71 && c <= 77) || c === 85 || c === 86)
            return {
                text: "Snow",
                glyph: "\ue31a",
                kind: 12
            };
        if (c >= 95)
            return {
                text: "Thunderstorm",
                glyph: "\ue31d",
                kind: 4
            };
        return {
            text: "Unknown",
            glyph: "\ue312",
            kind: 5
        };
    }

    function manual() {
        const la = parseFloat(Settings.get("widgetWeatherLat"));
        const lo = parseFloat(Settings.get("widgetWeatherLon"));
        if (isFinite(la) && isFinite(lo) && la >= -90 && la <= 90 && lo >= -180 && lo <= 180)
            return {
                lat: la,
                lon: lo
            };
        return null;
    }

    function request(url, done) {
        const xhr = new XMLHttpRequest();
        xhr.timeout = 15000;
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            let data = null;
            if (xhr.status === 200) {
                try {
                    data = JSON.parse(xhr.responseText);
                } catch (e) {
                    data = null;
                }
            }
            done(data);
        };
        xhr.open("GET", url);
        xhr.send();
    }

    function fail() {
        failed = true;
        busy = false;
    }

    function refresh() {
        if (busy)
            return;
        busy = true;
        const m = manual();
        if (m !== null) {
            place = "";
            lat = m.lat;
            lon = m.lon;
            forecast();
            return;
        }
        if (isFinite(lat) && isFinite(lon) && Date.now() - locatedAt < locationTtlMs) {
            forecast();
            return;
        }
        request("https://ipwho.is/?fields=success,latitude,longitude,city", data => {
            if (data === null || data.success === false || !isFinite(data.latitude) || !isFinite(data.longitude)) {
                fail();
                return;
            }
            lat = data.latitude;
            lon = data.longitude;
            place = typeof data.city === "string" ? data.city : "";
            locatedAt = Date.now();
            forecast();
        });
    }

    function forecast() {
        const url = "https://api.open-meteo.com/v1/forecast?latitude=" + lat.toFixed(2) + "&longitude=" + lon.toFixed(2) + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m,is_day&timezone=auto";
        request(url, data => {
            const c = data !== null ? data.current : null;
            if (c === null || c === undefined || !isFinite(c.temperature_2m)) {
                fail();
                return;
            }
            temp = c.temperature_2m;
            feels = isFinite(c.apparent_temperature) ? c.apparent_temperature : c.temperature_2m;
            humidity = isFinite(c.relative_humidity_2m) ? c.relative_humidity_2m : 0;
            wind = isFinite(c.wind_speed_10m) ? c.wind_speed_10m : 0;
            code = isFinite(c.weather_code) ? c.weather_code : 0;
            day = c.is_day !== 0;
            updated = Date.now();
            ready = true;
            failed = false;
            busy = false;
        });
    }

    onManualKeyChanged: {
        if (users > 0) {
            locatedAt = 0;
            refresh();
        }
    }

    readonly property Timer poll: Timer {
        interval: root.failed ? root.retryMs : root.refreshMs
        repeat: true
        running: root.users > 0
        onTriggered: root.refresh()
    }
}
