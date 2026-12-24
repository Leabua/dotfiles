import QtQuick
import qs.templates

Rectangle {
    id: toggle
    property bool checked: false
    signal toggled

    implicitWidth: 36
    implicitHeight: 20
    radius: height / 2
    activeFocusOnTab: true
    opacity: enabled ? 1 : 0.4
    color: checked ? (activeFocus ? Qt.lighter(Theme.accent, 1.1) : Theme.accent) : Qt.alpha(Theme.mutedForeground, activeFocus ? 0.55 : 0.35)
    Behavior on color {
        ColorAnimation {
            duration: Theme.normal
        }
    }
    Keys.onSpacePressed: toggled()
    Keys.onReturnPressed: toggled()

    Rectangle {
        width: 16
        height: 16
        radius: 8
        anchors.verticalCenter: parent.verticalCenter
        x: toggle.checked ? toggle.width - width - 2 : 2
        color: toggle.checked ? Theme.accentInk : Theme.foreground
        Behavior on x {
            Ease {}
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -8
        cursorShape: Qt.PointingHandCursor
        onClicked: toggle.toggled()
    }
}
