pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.menus.engineRoom
import qs.menus.system
import qs.templates
import QtQuick
import QtQuick.Layouts

// everything about the machine behind one bar item: the engine room's readout, then a row of quick tiles
Scope {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink

    PwObjectTracker {
        objects: [root.sink]
    }

    IpcHandler {
        target: "systemMenu"
        function toggle(): void { Globals.toggleMenu("system"); }
        function show(): void { if (!Globals.systemMenuOpen) Globals.toggleMenu("system"); }
        function hide(): void { Globals.systemMenuOpen = false; }
    }

    PopupWindow {
        id: popup
        open: Globals.systemMenuOpen
        onDismissed: Globals.systemMenuOpen = false

        ColumnLayout {
            width: Math.min(680, popup.availableWidth)
            spacing: 12

            MenuHeader {
                title: "System"
                icon: "activity"
            }

            // only built while open -> the engine room samples (and spawns its gpu / temp probes) only while seen
            Loader {
                Layout.fillWidth: true
                active: Globals.systemMenuOpen
                sourceComponent: EngineView {
                    availableWidth: popup.availableWidth
                    live: Globals.systemMenuOpen
                    showHeader: false
                }
            }

            // ------- the two with chevrons swap this card for that menu -------
            GridLayout {
                Layout.fillWidth: true
                columns: width >= 560 ? 4 : 2
                columnSpacing: 8
                rowSpacing: 8

                QuickTile {
                    text: "Power"
                    icon: "bolt"
                    detail: Globals.profiles.find(p => p.value === Globals.activeProfile)?.label ?? ""
                    opensMenu: true
                    onClicked: Globals.toggleMenu("powerProfiles")
                }
                QuickTile {
                    text: "Audio"
                    icon: "headphones"
                    detail: root.sink?.ready ? (root.sink.nickname || root.sink.description || "") : "No output"
                    opensMenu: true
                    onClicked: Globals.toggleMenu("audio")
                }
                QuickTile {
                    text: "Do not disturb"
                    icon: Globals.doNotDisturb ? "bellOff" : "bell"
                    detail: Globals.doNotDisturb ? "On" : "Off"
                    active: Globals.doNotDisturb
                    onClicked: Globals.doNotDisturb = !Globals.doNotDisturb
                }
                QuickTile {
                    text: "Keep awake"
                    icon: Globals.caffeinated ? "coffee" : "cup"
                    detail: Globals.caffeinated ? "On" : "Off"
                    active: Globals.caffeinated
                    onClicked: Globals.toggleCaffeine()
                }
            }
        }
    }
}
