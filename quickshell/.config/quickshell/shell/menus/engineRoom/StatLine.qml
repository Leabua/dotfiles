import QtQuick
import QtQuick.Layouts
import qs.templates

// a quiet label with its reading on the section's right edge
RowLayout {
    id: root

    property string key: ""
    property string val: ""
    property color valColor: Theme.foreground

    Layout.fillWidth: true
    spacing: 8

    Text {
        Layout.fillWidth: true
        text: root.key
        color: Theme.subtleForeground
        font: Theme.label
    }
    Text {
        text: root.val
        color: root.valColor
        font: Theme.label
    }
}
