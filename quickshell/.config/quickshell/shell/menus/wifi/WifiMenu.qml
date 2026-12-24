import Quickshell
import Quickshell.Io
import qs.menus.wifi
import qs.templates

import QtQuick

Scope {
    id: root

    IpcHandler {
        target: "wifiMenu"
        function toggle(): void {
            Globals.toggleMenu("wifi");
        }
        function show(): void {
            Globals.wifiMenuOpen = true;
        }
        function hide(): void {
            Globals.wifiMenuOpen = false;
        }
    }

    PopupWindow {
        id: popup
        open: Globals.wifiMenuOpen
        onDismissed: Globals.wifiMenuOpen = false
        onKeyDown: event => wifiView.handleKey(event)

        WifiView {
            id: wifiView
            availableWidth: popup.availableWidth
            onFocusMenu: popup.focusMenu()
        }
    }
}
