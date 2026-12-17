pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string cpuText: "CPU --%"
    property string ramText: "RAM --"
    property string tempText: "--°C"
    property string batText: "BAT --%"
    property string volText: "VOL --%"
    property bool muted: false
    property string netText: "NET"
    property bool mirrorMode: false

    Process {
        id: statsProc
        running: true
        command: ["sh", "-c",
            "read -r _ u1 n1 s1 i1 _ < /proc/stat; " +
            "sleep 0.2; " +
            "read -r _ u2 n2 s2 i2 _ < /proc/stat; " +
            "dt=$(( (u2+n2+s2+i2) - (u1+n1+s1+i1) )); " +
            "di=$(( i2 - i1 )); " +
            "cpu=$(( dt > 0 ? (100 * (dt - di) / dt) : 0 )); " +
            "mem=$(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf \"%.1fG\", (t-a)/1048576}' /proc/meminfo); " +
            "temp=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null | awk '{printf \"%d°C\", $1/1000}'); " +
            "bat=$(cat /sys/class/power_supply/max170xx_battery/capacity 2>/dev/null || echo '?'); " +
            "bst=$(cat /sys/class/power_supply/max170xx_battery/status 2>/dev/null | cut -c1); " +
            "vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null); " +
            "net=$(cat /sys/class/net/wlan0/operstate 2>/dev/null); " +
            "eth=$(cat /sys/class/net/enu*/operstate 2>/dev/null | head -n 1); " +
            "echo \"CPU=${cpu}%|RAM=${mem}|TEMP=${temp}|BAT=${bat}%${bst}|VOL=${vol}|NET=${eth}:${net}\""
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split("|");
                for (const p of parts) {
                    const idx = p.indexOf("=");
                    if (idx < 0) continue;
                    const k = p.slice(0, idx);
                    const v = p.slice(idx + 1);
                    if (k === "CPU") root.cpuText = "CPU " + v;
                    else if (k === "RAM") root.ramText = "RAM " + v;
                    else if (k === "TEMP") root.tempText = v || "--°C";
                    else if (k === "BAT") root.batText = "BAT " + v;
                    else if (k === "VOL") {
                        root.muted = v.indexOf("MUTED") >= 0;
                        const m = v.match(/Volume:\s*([0-9.]+)/);
                        const pct = m ? Math.round(parseFloat(m[1]) * 100) : 0;
                        root.volText = root.muted ? "MUTE" : ("VOL " + pct + "%");
                    } else if (k === "NET") {
                        const [e, w] = v.split(":");
                        root.netText = e === "up" ? "ETH" : (w === "up" ? "WiFi" : "OFF");
                    }
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: statsProc.running = true
    }

    function run(cmd) {
        Quickshell.execDetached(cmd);
    }

    function toggleMute() {
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        statsProc.running = true;
    }

    function stepVolume(delta) {
        const arg = delta > 0 ? "5%+" : "5%-";
        Quickshell.execDetached(["wpctl", "set-volume", "-l", "1.5", "@DEFAULT_AUDIO_SINK@", arg]);
        statsProc.running = true;
    }

    function toggleMirror(screenName) {
        root.mirrorMode = !root.mirrorMode;
        if (root.mirrorMode) {
            Quickshell.execDetached(["hyprctl", "keyword", "monitor", screenName + ",preferred,auto,1,mirror,DSI-1"]);
        } else {
            Quickshell.execDetached(["hyprctl", "keyword", "monitor", screenName + ",preferred,auto,1"]);
        }
    }
}
