import Quickshell
import Quickshell.Io
import QtQuick

// ----- airplane-mode notifier: `rfkill event` streams every block/unblock; on each change we re-read the state -----
// airplane mode == every radio (wifi + bluetooth) blocked, soft or hard
Scope {
    id: root

    property bool airplane: false
    property bool ready: false // first read just records state, no toast at startup

    Process {
        id: events
        command: ["rfkill", "event"]
        running: true
        stdout: SplitParser {
            onRead: debounce.restart()
        }
        // restart if rfkill dies so we don't silently stop notifying
        onExited: restart.start()
    }

    Timer {
        id: restart
        interval: 2000
        onTriggered: events.running = true
    }

    // a single toggle emits one event per radio -> wait for them to settle
    Timer {
        id: debounce
        interval: 300
        onTriggered: query.running = true
    }

    Process {
        id: query
        command: ["rfkill", "--json"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                let devices = [];
                try {
                    const data = JSON.parse(text);
                    devices = data.rfkilldevices || [];
                } catch (e) {
                    return;
                }
                const radios = devices.filter(d => d.type === "wlan" || d.type === "bluetooth");
                if (radios.length === 0)
                    return;
                const on = radios.every(d => d.soft === "blocked" || d.hard === "blocked");
                if (root.ready && on !== root.airplane)
                    notify.send(on);
                root.airplane = on;
                root.ready = true;
            }
        }
    }

    Process {
        id: notify
        function send(on: bool): void {
            command = ["notify-send", "-a", "Airplane mode", "-t", "3000", on ? "Airplane mode on" : "Airplane mode off", on ? "Wi-Fi and Bluetooth are off." : "Wi-Fi and Bluetooth can be used again."];
            running = true;
        }
    }
}
