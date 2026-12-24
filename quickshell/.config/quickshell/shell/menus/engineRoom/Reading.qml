import QtQuick
import QtQuick.Layouts
import qs.templates

// one engine room reading: what it is, the number, and a bar tinted by load
ColumnLayout {
    id: reading

    property string label: ""
    property string detail: ""
    property string icon: "cpu"
    property real value: 0
    property bool available: true
    property color accent: Theme.accent
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        MenuIcon {
            name: reading.icon
            color: Theme.mutedForeground
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
        }
        Text {
            Layout.fillWidth: true
            text: reading.label
            color: Theme.mutedForeground
            font: Theme.small
        }
        Text {
            visible: reading.detail !== ""
            text: reading.detail
            color: Theme.subtleForeground
            font: Theme.caption
        }
    }

    Text {
        text: reading.available ? Math.round(reading.value * 100) + "%" : "n/a"
        color: reading.available ? Theme.foreground : Theme.subtleForeground
        font: Theme.display
    }

    Meter {
        Layout.fillWidth: true
        value: reading.available ? reading.value : 0
        fill: reading.accent
    }
}
