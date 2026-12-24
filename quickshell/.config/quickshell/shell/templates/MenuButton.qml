import QtQuick
import QtQuick.Layouts
import qs.templates

// the one button. Labelled it's a quiet filled control, `primary` fills it with the accent, and without a label
// it's an icon that only shows its ground on hover. Destructive ones turn red as you reach for them
Rectangle {
    id: button

    property string text: ""
    property string icon: ""
    property bool primary: false
    property bool destructive: false
    property int size: 32
    property int iconSize: 16
    signal clicked

    readonly property bool iconOnly: text === ""
    readonly property bool lit: mouse.containsMouse || activeFocus
    readonly property color foreground: primary ? Theme.accentInk : destructive && lit ? Theme.destructive : iconOnly && !lit ? Theme.mutedForeground : Theme.foreground

    implicitWidth: iconOnly ? size : content.implicitWidth + 24
    implicitHeight: size
    radius: Theme.radiusControl
    activeFocusOnTab: true
    opacity: enabled ? 1 : 0.4
    color: {
        if (primary)
            return lit ? Qt.lighter(Theme.accent, 1.08) : Theme.accent;
        if (destructive && lit)
            return Qt.tint(Theme.sheet, Qt.alpha(Theme.destructive, 0.16));
        return lit ? Theme.track : iconOnly ? Qt.alpha(Theme.muted, 0) : Theme.muted;
    }
    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }
    scale: mouse.pressed ? 0.96 : 1
    Behavior on scale {
        Ease {
            duration: Theme.press
        }
    }
    Keys.onSpacePressed: clicked()
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()

    RowLayout {
        id: content
        anchors.centerIn: parent
        spacing: 7

        MenuIcon {
            visible: button.icon !== ""
            name: button.icon
            color: button.foreground
            Layout.preferredWidth: button.iconSize
            Layout.preferredHeight: button.iconSize
        }

        Text {
            visible: button.text !== ""
            text: button.text
            color: button.foreground
            font: Theme.small
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
