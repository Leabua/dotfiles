import QtQuick
import QtQuick.Layouts
import qs.templates

// a choice in a list: icon, label, and a tick on the current one. Hover and keyboard selection fill the row
Rectangle {
    id: row

    property string text: ""
    property string icon: ""
    property bool active: false
    property bool selected: false
    signal clicked
    signal hovered

    Layout.fillWidth: true
    implicitHeight: 40
    radius: Theme.radiusControl
    activeFocusOnTab: true
    opacity: enabled ? 1 : 0.4
    color: selected || activeFocus || mouse.containsMouse ? Theme.hover : "transparent"
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 10

        MenuIcon {
            visible: row.icon !== ""
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            name: row.icon
            color: row.active ? Theme.foreground : Theme.mutedForeground
        }

        Text {
            Layout.fillWidth: true
            text: row.text
            textFormat: Text.PlainText
            color: row.active ? Theme.foreground : Theme.mutedForeground
            font: Theme.body
            elide: Text.ElideRight
        }

        MenuIcon {
            visible: row.active
            name: "check"
            color: Theme.accent
            strokeWidth: 2
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: row.hovered()
        onClicked: row.clicked()
    }
}
