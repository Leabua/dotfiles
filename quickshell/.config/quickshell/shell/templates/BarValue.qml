import QtQuick
import QtQuick.Layouts
import qs.templates

// one reading: a line icon with an optional value, under it on the rail and beside it along the top
BarStack {
    id: root

    property string icon: "" // MenuIcon name
    property string text: ""
    property color tint: "transparent" // status colour; transparent -> follow the item it sits in
    // drawn icons (battery, wifi) go here instead of a MenuIcon name; colour them with iconColor
    default property alias glyph: glyphSlot.data

    readonly property Item host: {
        let p = parent;
        while (p && p.contentColor === undefined)
            p = p.parent;
        return p;
    }
    readonly property color iconColor: tint.a > 0 ? tint : host ? host.contentColor : Theme.mutedForeground

    rowSpacing: 2

    MenuIcon {
        visible: root.icon !== ""
        name: root.icon
        color: root.iconColor
        strokeWidth: Theme.barIconStroke
        Layout.alignment: Qt.AlignCenter
        Layout.preferredWidth: Theme.barIcon
        Layout.preferredHeight: Theme.barIcon
    }

    Item {
        id: glyphSlot
        visible: root.icon === "" && children.length > 0
        Layout.alignment: Qt.AlignCenter
        Layout.preferredWidth: Theme.barIcon
        Layout.preferredHeight: Theme.barIcon
    }

    Text {
        visible: root.text !== ""
        text: root.text
        font: Theme.vertical ? Theme.caption : Theme.label
        color: root.iconColor
        Layout.alignment: Qt.AlignCenter
    }
}
