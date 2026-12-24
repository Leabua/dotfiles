import Quickshell
import Quickshell.Io
import qs.menus.audio
import qs.templates

import QtQuick

Scope {
    id: root

    IpcHandler {
        target: "audioMenu"
        function toggle(): void {
            Globals.toggleMenu("audio");
        }
        function show(): void {
            Globals.audioMenuOpen = true;
        }
        function hide(): void {
            Globals.audioMenuOpen = false;
        }
    }

    // always reopen on the audio card, never wherever it was last left
    Connections {
        target: Globals
        function onAudioMenuOpenChanged(): void {
            if (Globals.audioMenuOpen)
                Globals.audioMenuView = "audio";
        }
    }

    PopupWindow {
        id: popup
        open: Globals.audioMenuOpen
        onDismissed: Globals.audioMenuOpen = false

        // only the active card is instantiated, so it owns its own service bindings and the card resizes cleanly between the two

        Loader {
            sourceComponent: Globals.audioMenuView === "bluetooth" ? bluetoothComponent : audioComponent
        }

        Component {
            id: audioComponent
            AudioView {
                availableWidth: popup.availableWidth
            }
        }

        Component {
            id: bluetoothComponent
            BluetoothView {
                availableWidth: popup.availableWidth
            }
        }
    }
}
