pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import qs.menus.engineRoom
import qs.templates
import QtQuick
import QtQuick.Layouts

Scope {
    id: root

    property int selectedIndex: -1

    function handleKey(event): void {
        const k = event.key;
        const count = Globals.profiles.length;
        const base = root.selectedIndex >= 0 ? root.selectedIndex : Math.max(0, Globals.profiles.findIndex(p => p.value === Globals.activeProfile));
        if (k === Qt.Key_Down || k === Qt.Key_Right || (k === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier)))
            root.selectedIndex = (base + 1) % count;
        else if (k === Qt.Key_Up || k === Qt.Key_Left || k === Qt.Key_Backtab || k === Qt.Key_Tab)
            root.selectedIndex = (base + count - 1) % count;
        else if (k >= Qt.Key_1 && k < Qt.Key_1 + count)
            root.selectedIndex = k - Qt.Key_1;
        else if ((k === Qt.Key_Return || k === Qt.Key_Enter) && root.selectedIndex >= 0)
            Globals.setProfile(Globals.profiles[root.selectedIndex].value);
        else
            return;
        event.accepted = true;
    }

    IpcHandler {
        target: "powerProfiles"
        function toggle(): void { Globals.toggleMenu("powerProfiles"); }
        function show(): void { Globals.powerProfilesOpen = true; }
        function hide(): void { Globals.powerProfilesOpen = false; }
    }

    PopupWindow {
        id: popup
        open: Globals.powerProfilesOpen
        onOpenChanged: root.selectedIndex = -1
        onDismissed: Globals.powerProfilesOpen = false
        onKeyDown: event => root.handleKey(event)

        ColumnLayout {
            width: Math.min(320, popup.availableWidth)
            spacing: 12

            MenuHeader {
                title: "Power"
                icon: "bolt"
            }

            // opened from the battery icon, so the charge reads first
            BatteryCard {
                compact: true
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Repeater {
                    model: Globals.profiles
                    delegate: MenuActionRow {
                        required property var modelData
                        required property int index

                        text: modelData.label
                        icon: modelData.icon
                        active: Globals.activeProfile === modelData.value
                        selected: root.selectedIndex === index
                        onHovered: root.selectedIndex = index
                        onClicked: Globals.setProfile(modelData.value)
                    }
                }
            }
        }
    }
}
