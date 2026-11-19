.pragma library
// macOS Tahoe System Settings, dark appearance. Shared constants for the settings views.

var font = "Inter";
var bg = "#1e1e1e";                     // window
var sidebar = Qt.rgba(1, 1, 1, 0.055);  // floating glass sidebar over bg
var card = Qt.rgba(1, 1, 1, 0.05);
var cardBorder = Qt.rgba(1, 1, 1, 0.06);
var sep = Qt.rgba(1, 1, 1, 0.08);
var ink = Qt.rgba(1, 1, 1, 0.86);
var dim = Qt.rgba(1, 1, 1, 0.5);
var faint = Qt.rgba(1, 1, 1, 0.28);
var field = Qt.rgba(1, 1, 1, 0.08);
var control = Qt.rgba(1, 1, 1, 0.14);
var green = "#30d158";

// gsettings accent-color -> the macOS accent it stands for (slate is Graphite).
var accents = { blue: "#0a84ff", purple: "#bf5af2", pink: "#ff375f", red: "#ff453a", orange: "#ff9f0a",
                yellow: "#ffd60a", green: "#30d158", teal: "#40c8e0", slate: "#8c8c8c" };
function accent(name) { return accents[name] || accents.blue; }

function icon(name) { return Qt.resolvedUrl("icons/" + name + ".svg"); }

function bytes(n) {
    if (n >= 1e12) return (n / 1e12).toFixed(2) + " TB";
    if (n >= 1e9) return (n / 1e9).toFixed(1) + " GB";
    return Math.round(n / 1e6) + " MB";
}

function duration(s) {
    if (!s) return "Never";
    if (s < 3600) return (s / 60) + (s === 60 ? " minute" : " minutes");
    return (s / 3600) + (s === 3600 ? " hour" : " hours");
}
