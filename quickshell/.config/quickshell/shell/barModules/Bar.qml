import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.templates
import qs.barModules

// one bar per output, floating against its edge and centred on it:
// clock -> workspaces -> alerts -> wifi + system -> power
PanelWindow { // qmllint disable uncreatable-type
    id: bar

    property var modelData
    screen: modelData
    color: "transparent"
    visible: Globals.barShown
    WlrLayershell.namespace: "shell-bar"

    anchors {
        top: true
        left: true
        bottom: Theme.vertical
        right: !Theme.vertical
    }
    margins {
        left: Theme.vertical ? Theme.edge : 0
        right: Theme.vertical ? Theme.windowGap : 0
        top: Theme.vertical ? 0 : Theme.edge
        bottom: Theme.vertical ? 0 : Theme.windowGap
    }
    implicitWidth: Theme.barThickness
    implicitHeight: Theme.barThickness

    // empty space beside the bar dismisses the open menu
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: Globals.dismissPopup()
    }

    BarIsland {
        anchors.centerIn: parent

        Clock {}
        Workspaces {
            output: bar.modelData.name
        }
        Alerts {}
        BarStack {
            visible: Globals.statusShown // super + alt + space

            Wifi {}
            BarButton {
                menu: "system"
                active: Globals.systemMenuOpen

                BarValue {
                    icon: "activity"
                }
            }
        }
        Logo {}
    }
}
