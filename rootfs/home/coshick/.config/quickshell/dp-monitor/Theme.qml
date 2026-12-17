pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property color background: "#161217"
    property color surface: "#1f1a20"
    property color surfaceContainer: "#272129"
    property color primary: "#e4b7f3"
    property color fgPrimary: "#442253"
    property color primaryContainer: "#5d386b"
    property color fgPrimaryContainer: "#f8d8ff"
    property color fgSurface: "#e9e0e7"
    property color fgSurfaceVariant: "#cec3cd"
    property color outline: "#978e97"
    property color outlineVariant: "#4c444d"
    property color error: "#ffb4ab"
    property string wallpaper: ""

    readonly property string homeDir: Quickshell.env("HOME") || "/home/alarm"

    Process {
        id: loadThemeProc
        running: true
        command: ["python3", "-c",
            "import json, os; from pathlib import Path; h = Path.home(); " +
            "c_p = h / '.local/state/quickshell/user/generated/colors.json'; " +
            "cfg_p = h / '.config/illogical-impulse/config.json'; " +
            "out = {}; " +
            "out.update(json.loads(c_p.read_text())) if c_p.exists() else None; " +
            "cfg = json.loads(cfg_p.read_text()) if cfg_p.exists() else {}; " +
            "out['wallpaper'] = cfg.get('background', {}).get('wallpaperPath', ''); " +
            "print(json.dumps(out))"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text);
                    if (d.background) root.background = d.background;
                    if (d.primary) root.primary = d.primary;
                    if (d.on_primary) root.fgPrimary = d.on_primary;
                    if (d.primary_container) root.primaryContainer = d.primary_container;
                    if (d.on_primary_container) root.fgPrimaryContainer = d.on_primary_container;
                    if (d.on_surface) root.fgSurface = d.on_surface;
                    if (d.on_surface_variant) root.fgSurfaceVariant = d.on_surface_variant;
                    if (d.outline) root.outline = d.outline;
                    if (d.outline_variant) root.outlineVariant = d.outline_variant;
                    if (d.error) root.error = d.error;
                    if (d.wallpaper) root.wallpaper = d.wallpaper;
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 15000
        running: true
        repeat: true
        onTriggered: loadThemeProc.running = true
    }
}
