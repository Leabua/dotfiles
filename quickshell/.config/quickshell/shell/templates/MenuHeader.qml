import QtQuick
import QtQuick.Layouts
import qs.templates

// a menu's title line: glyph, name, then an optional action and switch. No close button: Escape, a click outside
// or the trigger again all dismiss a menu
RowLayout {
    id: header

    property string title: ""
    property string icon: ""
    property string actionText: ""
    property string actionIcon: ""
    property bool actionDestructive: false
    property bool actionEnabled: true
    property bool showToggle: false
    property bool toggleEnabled: true
    property bool checked: false
    signal actionClicked
    signal toggleRequested

    Layout.fillWidth: true
    Layout.minimumHeight: 32 // the same line with or without an action
    spacing: 10

    MenuIcon {
        name: header.icon
        color: Theme.mutedForeground
        Layout.preferredWidth: 20
        Layout.preferredHeight: 20
    }

    Text {
        Layout.fillWidth: true
        text: header.title
        textFormat: Text.PlainText
        color: Theme.foreground
        font: Theme.title
        elide: Text.ElideRight
    }

    MenuButton {
        visible: header.actionText !== ""
        text: header.actionText
        icon: header.actionIcon
        destructive: header.actionDestructive
        enabled: header.actionEnabled
        onClicked: header.actionClicked()
    }

    MenuToggle {
        visible: header.showToggle
        enabled: header.toggleEnabled
        checked: header.checked
        onToggled: header.toggleRequested()
    }
}
