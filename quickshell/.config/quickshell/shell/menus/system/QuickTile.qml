import QtQuick
import QtQuick.Layouts
import qs.templates

// one cell of the system menu's quick row: icon, label and current state. One that opens another menu carries a
// chevron; a toggle that's on takes the accent
Rectangle {
    id: tile

    property string text: ""
    property string icon: ""
    property string detail: ""
    property bool opensMenu: false
    property bool active: false
    signal clicked

    Layout.fillWidth: true
    Layout.preferredWidth: 1 // equal columns whatever the labels
    implicitHeight: 56
    radius: Theme.radiusCard
    activeFocusOnTab: true
    color: active ? Theme.accent : mouse.containsMouse || activeFocus ? Theme.hover : Theme.card
    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }
    scale: mouse.pressed ? 0.97 : 1
    Behavior on scale {
        Ease {
            duration: Theme.press
        }
    }
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 10
        spacing: 11

        MenuIcon {
            Layout.preferredWidth: 20
            Layout.preferredHeight: 20
            name: tile.icon
            color: tile.active ? Theme.accentInk : Theme.mutedForeground
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: tile.text
                color: tile.active ? Theme.accentInk : Theme.foreground
                font: Theme.small
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: tile.detail !== ""
                text: tile.detail
                color: tile.active ? Qt.alpha(Theme.accentInk, 0.75) : Theme.subtleForeground
                font: Theme.label
                elide: Text.ElideRight
            }
        }

        MenuIcon {
            visible: tile.opensMenu
            name: "chevronRight"
            color: Theme.subtleForeground
            Layout.preferredWidth: 14
            Layout.preferredHeight: 14
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
}
