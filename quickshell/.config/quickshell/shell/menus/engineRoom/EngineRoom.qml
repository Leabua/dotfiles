import Quickshell
import Quickshell.Io
import qs.menus.engineRoom
import qs.templates

import QtQuick

// Host for the "Engine Room" system-monitor card. Opened from the CPU or Memory
// bar rows (they toggle Globals.engineRoomOpen), or via the "engineRoom" IPC.
Scope {
    id: root

    IpcHandler {
        target: "engineRoom"
        function toggle(): void {
            Globals.toggleMenu("engineRoom");
        }
        function show(): void {
            Globals.engineRoomOpen = true;
        }
        function hide(): void {
            Globals.engineRoomOpen = false;
        }
    }

    PopupWindow {
        id: popup
        open: Globals.engineRoomOpen
        onDismissed: Globals.engineRoomOpen = false
        Loader {
            sourceComponent: engineComponent
        }

        Component {
            id: engineComponent
            EngineView {
                availableWidth: popup.availableWidth
            }
        }
    }
}
