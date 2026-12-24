import QtQuick
import QtQuick.Layouts
import qs.templates

Rectangle {
    id: filter

    property string label: ""
    property int count: 0
    property bool active: false
    signal clicked

    implicitWidth: content.implicitWidth + 20
    implicitHeight: 28
    radius: Theme.radiusControl
    color: active ? Theme.selected : mouse.containsMouse ? Theme.card : "transparent"

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: 7

        Text {
            text: filter.label
            color: filter.active ? Theme.foreground : Theme.mutedForeground
            font: Theme.small
        }

        Text {
            text: filter.count
            color: filter.active ? Theme.mutedForeground : Theme.subtleForeground
            font: Theme.caption
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: filter.clicked()
    }
}
