import QtQuick
import qs.templates

// a transport control; `primary` keeps a standing fill (play / pause)
Rectangle {
    id: button

    property string icon: ""
    property int size: 34
    property int iconSize: 18
    property bool primary: false
    signal clicked

    implicitWidth: size
    implicitHeight: size
    radius: primary ? size / 2 : Theme.radiusControl
    activeFocusOnTab: true
    opacity: enabled ? 1 : 0.4
    color: mouse.containsMouse || activeFocus ? Theme.track : primary ? Theme.hover : "transparent"
    scale: mouse.pressed ? 0.94 : 1

    Behavior on scale {
        Ease {
            duration: Theme.press
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: Theme.press
            easing.type: Easing.OutCubic
        }
    }
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()

    MenuIcon {
        anchors.centerIn: parent
        width: button.iconSize
        height: button.iconSize
        name: button.icon
        color: Theme.foreground
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
