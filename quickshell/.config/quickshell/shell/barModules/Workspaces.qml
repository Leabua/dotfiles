pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import qs.templates

// this output's workspaces as dots, the active one stretched into an accent pill along the bar.
// Switching is keyboard-driven and happens hundreds of times a day, so the stretch is instant on purpose
BarStack {
    id: root

    property string output: ""
    readonly property var workspaces: Compositor.workspacesOn(output)

    columnSpacing: 0
    rowSpacing: 0
    Layout.topMargin: Theme.vertical ? 4 : 0
    Layout.bottomMargin: Theme.vertical ? 4 : 0
    Layout.leftMargin: Theme.vertical ? 0 : 2
    Layout.rightMargin: Theme.vertical ? 0 : 2

    Repeater {
        model: root.workspaces.length // a count, so an event updates the dots instead of rebuilding them

        delegate: Item {
            id: cell
            required property int index
            readonly property var ws: root.workspaces[index] ?? ({})
            readonly property int long: ws.active ? Theme.workspaceDot * 2.6 : Theme.workspaceDot
            // the laptop panel reads in the accent, any other output in its companion
            readonly property color accent: (ws.output || "eDP").startsWith("eDP") ? Theme.accent : Theme.accentAlt

            // the hit area spans the bar, so the small dots are easy to click
            implicitWidth: Theme.vertical ? Theme.barItem : long + 8
            implicitHeight: Theme.vertical ? long + 8 : Theme.barItem

            Rectangle {
                anchors.centerIn: parent
                width: Theme.vertical ? Theme.workspaceDot : cell.long
                height: Theme.vertical ? cell.long : Theme.workspaceDot
                radius: Theme.workspaceDot / 2
                color: {
                    if (cell.ws.urgent)
                        return Theme.destructive;
                    if (cell.ws.active)
                        return cell.accent;
                    return Qt.alpha(Theme.foreground, (cell.ws.occupied ? 0.45 : 0.18) + (mouse.containsMouse ? 0.2 : 0));
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    Globals.dismissPopup();
                    Compositor.focusWorkspace(root.output, cell.ws.index);
                }
            }
        }
    }
}
