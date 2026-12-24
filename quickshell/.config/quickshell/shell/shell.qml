import Quickshell
import Quickshell.Io
import QtQuick
import qs.templates
import qs.barModules
import qs.osd
// registered here so the path-loaded menus can import their siblings
import qs.menus.wifi
import qs.menus.audio
import qs.menus.engineRoom
import qs.menus.launcher
import qs.menus.clipboard
import qs.menus.reminders
import qs.menus.preview
import qs.menus.system
import qs.menus.powerMenu

// one shell for both compositors: a rail down the left edge on niri, the same bar along the top on Hyprland.
// templates/Theme.qml decides how it looks, templates/Compositor.qml talks to whichever one is running
ShellRoot {
    id: root

    // bundled, so the shell looks the same on a machine without them installed
    FontLoader {
        source: Quickshell.shellPath("fonts/InterVariable.ttf")
    }
    FontLoader {
        source: Quickshell.shellPath("fonts/Figtree.ttf")
    }

    // ------- one bar per output -------
    Variants {
        id: bars
        model: Quickshell.screens
        Bar {}
    }
    Binding {
        target: Globals
        property: "barWindows"
        value: bars.instances
    }

    OsdOverlay {}

    // ------- single instances, not per screen -------
    BatteryWarnings {}
    AirplaneWatcher {}
    LazyLoader {
        active: Compositor.isHyprland
        PopupInput {}
    }

    // ------- menus: mounted once, opened from the bar or over ipc -------
    Variants {
        model: ["audio/AudioMenu", "clipboard/Clipboard", "engineRoom/EngineRoom", "launcher/Launcher", "notifications/Notifications", "powerProfiles/PowerProfiles", "powerMenu/PowerMenu", "preview/Preview", "reminders/Reminders", "system/SystemMenu", "wifi/WifiMenu"]
        LazyLoader {
            required property string modelData
            source: "menus/" + modelData + ".qml"
            active: true
        }
    }

    // ------- the whole bar -> super + shift + space -------
    IpcHandler {
        target: "bar"
        function toggle(): void {
            Globals.barShown = !Globals.barShown;
        }
        function show(): void {
            Globals.barShown = true;
        }
        function hide(): void {
            Globals.barShown = false;
        }
    }

    // ------- just the wifi + system items -> super + alt + space -------
    IpcHandler {
        target: "rightIsland"
        function toggle(): void {
            Globals.statusShown = !Globals.statusShown;
        }
        function show(): void {
            Globals.statusShown = true;
        }
        function hide(): void {
            Globals.statusShown = false;
        }
    }
}
