import QtQuick
import qs.templates

Rectangle {
    id: entry

    property string title: ""
    property string detail: ""
    property bool selected: false
    property bool marked: false
    signal hovered
    signal clicked(int modifiers)

    implicitHeight: 54
    radius: Theme.radiusControl
    color: selected ? Theme.hover : marked ? Theme.muted : mouse.containsMouse ? Theme.card : "transparent"

    Column {
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.right: markBadge.visible ? markBadge.left : parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Text {
            width: parent.width
            text: entry.title
            textFormat: Text.PlainText
            color: Theme.foreground
            font: Theme.body
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: entry.detail
            textFormat: Text.PlainText
            color: Theme.subtleForeground
            font: Theme.label
            elide: Text.ElideRight
        }
    }

    // shown while the entry is part of a multi-selection
    Rectangle {
        id: markBadge
        visible: entry.marked
        width: 20
        height: 20
        radius: 10
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.accent

        MenuIcon {
            anchors.centerIn: parent
            width: 14
            height: 14
            name: "check"
            strokeWidth: 2.4
            color: Theme.accentInk
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: entry.hovered()
        onClicked: event => entry.clicked(event.modifiers)
    }
}
