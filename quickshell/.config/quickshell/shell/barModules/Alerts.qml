import QtQuick
import qs.templates
import qs.osd

// cpu, memory, sound, battery and the session toggles live in the system menu; they reach the bar only when one
// needs attention or is switched on. Each opens the menu that can fix it, or switches itself back off
BarStack {
    id: root

    readonly property bool cpuAlert: Globals.cpuUsage > Globals.loadWarning
    readonly property bool memAlert: Globals.memUsage > Globals.loadWarning
    readonly property bool batteryAlert: Globals.batteryReady && (Globals.batteryCharging ? Globals.batteryPercent >= Globals.batteryFull : Globals.batteryPercent <= Globals.batteryLow)

    // an empty stack still reserves a gap next to its neighbours
    visible: cpuAlert || memAlert || batteryAlert || OsdState.volMuted || Globals.doNotDisturb || Globals.caffeinated

    BarButton {
        visible: root.cpuAlert
        menu: "engineRoom"
        active: Globals.engineRoomOpen

        BarValue {
            icon: "cpu"
            text: Globals.cpuUsage + "%"
            tint: Globals.loadTint(Globals.cpuUsage)
        }
    }

    BarButton {
        visible: root.memAlert
        menu: "engineRoom"
        active: Globals.engineRoomOpen

        BarValue {
            icon: "memory"
            text: Globals.memUsage + "%"
            tint: Globals.loadTint(Globals.memUsage)
        }
    }

    BarButton {
        visible: OsdState.volMuted
        menu: "audio"
        active: Globals.audioMenuOpen

        BarValue {
            icon: "speakerMuted"
            tint: Theme.warning
        }
    }

    BarButton {
        visible: root.batteryAlert
        menu: "powerProfiles"
        active: Globals.powerProfilesOpen

        BarValue {
            id: battery
            text: Globals.batteryPercent + "%"
            tint: Globals.batteryTint(Globals.batteryPercent, Globals.batteryCharging)

            BatteryGlyph {
                anchors.fill: parent
                level: Globals.batteryPercent / 100
                charging: Globals.batteryCharging
                color: battery.iconColor
                ground: Theme.nav
                strokeWidth: Theme.barIconStroke
            }
        }
    }

    BarButton {
        visible: Globals.doNotDisturb
        onClicked: Globals.doNotDisturb = false

        BarValue {
            icon: "bellOff"
        }
    }

    BarButton {
        visible: Globals.caffeinated
        onClicked: Globals.toggleCaffeine()

        BarValue {
            icon: "coffee"
        }
    }
}
