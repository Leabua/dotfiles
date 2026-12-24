pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.templates

// Shared state: which menus are open, the live readings and the session toggles. Looks live in Theme
Singleton {
    id: root

    // ------- bar visibility -------
    property bool barShown: true
    property bool statusShown: true // wifi + system items (super + alt + space folds them away)
    property var barWindows: [] // Hyprland: panels that keep their input while a menu is open

    // ------- menus -------
    property bool wifiMenuOpen: false
    property bool audioMenuOpen: false
    property string audioMenuView: "audio" // "audio" | "bluetooth" -> which card the audio menu shows
    property bool engineRoomOpen: false
    property bool powerProfilesOpen: false
    property bool powerMenuOpen: false
    property bool systemMenuOpen: false
    property bool remindersOpen: false

    // one bar menu open at a time; clicking another bar item switches
    readonly property var barMenus: ({
            wifi: "wifiMenuOpen",
            audio: "audioMenuOpen",
            engineRoom: "engineRoomOpen",
            powerProfiles: "powerProfilesOpen",
            powerMenu: "powerMenuOpen",
            system: "systemMenuOpen"
        })

    function toggleMenu(name: string): void {
        const wasOpen = root[barMenus[name]];
        for (const key in barMenus)
            root[barMenus[key]] = false;
        if (!wasOpen)
            root[barMenus[name]] = true;
    }

    property var activePopup: null
    property bool popupClickThrough: false // Hyprland: set once the press observer is installed (PopupInput)
    property rect menuCardRect: Qt.rect(0, 0, 0, 0) // open card on screen -> toasts drop below it; zero-width = none
    property real toastsBottom: 0 // foot of the toast column, 0 with none showing -> the OSD drops below it

    function dismissPopup(): void {
        if (activePopup)
            activePopup.dismissed();
    }

    // ------- readings, polled once here for the bar alerts and the battery toasts -------
    property int cpuUsage: 0
    property int memUsage: 0
    property real lastCpuIdle: 0
    property real lastCpuTotal: 0

    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            cpuFile.reload();
            memFile.reload();
        }
    }

    // /proc through FileView -> no subprocess per tick
    FileView {
        id: cpuFile
        path: "/proc/stat"
        blockLoading: true
        onLoaded: {
            const p = text().split("\n")[0].trim().split(/\s+/); // aggregate "cpu ..." line
            const idle = parseInt(p[4]) + parseInt(p[5]);
            const total = p.slice(1, 9).reduce((a, b) => a + parseInt(b), 0);
            if (root.lastCpuTotal && total > root.lastCpuTotal)
                root.cpuUsage = Math.round(100 - (idle - root.lastCpuIdle) / (total - root.lastCpuTotal) * 100);
            root.lastCpuIdle = idle;
            root.lastCpuTotal = total;
        }
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        blockLoading: true
        onLoaded: {
            const t = text();
            const total = t.match(/MemTotal:\s+(\d+)/);
            const available = t.match(/MemAvailable:\s+(\d+)/);
            if (total && available)
                root.memUsage = Math.round((parseInt(total[1]) - parseInt(available[1])) / parseInt(total[1]) * 100);
        }
    }

    readonly property var battery: UPower.displayDevice
    readonly property bool batteryReady: battery !== null && battery.ready
    readonly property int batteryPercent: batteryReady ? Math.round(battery.percentage * 100) : 0
    // UPower drops out of "Charging" once full (FullyCharged) or trickle-charging (PendingCharge) -> still plugged in
    readonly property bool batteryCharging: batteryReady && [UPowerDeviceState.Charging, UPowerDeviceState.FullyCharged, UPowerDeviceState.PendingCharge].includes(battery.state)

    // ------- thresholds -------
    readonly property int loadWarning: 70
    readonly property int loadCritical: 85
    readonly property int batteryLow: 20
    readonly property int batteryCritical: 10
    readonly property int batteryFull: 80 // charging past this reads as healthy

    function loadTint(percent: int): color {
        return percent > loadCritical ? Theme.destructive : percent > loadWarning ? Theme.warning : Theme.accent;
    }

    function batteryTint(percent: int, charging: bool): color {
        if (charging)
            return percent >= batteryFull ? Theme.positive : Theme.accent;
        return percent <= batteryCritical ? Theme.destructive : percent <= batteryLow ? Theme.warning : Theme.accent;
    }

    // ------- power profiles, live from power-profiles-daemon -------
    readonly property var profiles: [
        { value: PowerProfile.PowerSaver, label: "Power saver", icon: "leaf" },
        { value: PowerProfile.Balanced, label: "Balanced", icon: "balanced" },
        { value: PowerProfile.Performance, label: "Performance", icon: "bolt" }
    ].filter(p => p.value !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)
    readonly property int activeProfile: PowerProfiles.profile

    function setProfile(value: int): void {
        PowerProfiles.profile = value;
    }

    // ------- session toggles: off at every start, and shown on the bar while on -------
    property bool doNotDisturb: false // toasts go straight to the notification centre; critical ones still show
    property bool caffeinated: false

    function toggleCaffeine(): void {
        caffeinated = !caffeinated;
        Quickshell.execDetached(["notify-send", "-a", "Keep awake", caffeinated ? "Keep awake on" : "Keep awake off", caffeinated ? "The session will stay awake" : "The session can sleep again"]);
    }

    // hypridle honours logind idle / sleep inhibitors -> holding one keeps the session awake
    Process {
        command: ["systemd-inhibit", "--what=idle:sleep", "--who=quickshell", "--why=keep awake", "sleep", "infinity"]
        running: root.caffeinated
    }
}
