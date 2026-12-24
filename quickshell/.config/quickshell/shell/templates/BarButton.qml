import QtQuick
import QtQuick.Layouts
import qs.templates

// a bar item. Hover and an open menu share one fill, the way a nav row does
Rectangle {
    id: root

    property string menu: "" // Globals.toggleMenu name; empty -> handle clicked() yourself
    property bool active: false // bind to the menu's open-state
    default property alias content: body.data
    signal clicked

    readonly property color contentColor: active || mouse.containsMouse ? Theme.foreground : Theme.mutedForeground

    implicitWidth: Theme.vertical ? Theme.barItem : Math.max(Theme.barItem, body.implicitWidth + 14)
    implicitHeight: Theme.vertical ? Math.max(Theme.barItem, body.implicitHeight + 12) : Theme.barItem
    Layout.alignment: Qt.AlignCenter
    radius: Math.min(width, height) / 2
    color: active ? Theme.hover : mouse.containsMouse ? Theme.muted : Qt.alpha(Theme.muted, 0)
    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }

    scale: mouse.pressed ? 0.94 : 1
    Behavior on scale {
        Ease {
            duration: Theme.press
        }
    }

    BarStack {
        id: body
        anchors.centerIn: parent
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.menu !== "") {
                Globals.toggleMenu(root.menu);
                return;
            }
            Globals.dismissPopup();
            root.clicked();
        }
    }
}
