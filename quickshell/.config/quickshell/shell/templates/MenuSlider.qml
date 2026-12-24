import QtQuick
import QtQuick.Controls
import qs.templates

// a thin track with a round handle. `dimmed` (muted) greys the filled side out
Slider {
    id: control

    property bool dimmed: false
    readonly property color activeColor: dimmed ? Theme.subtleForeground : Theme.accent

    implicitHeight: 28
    padding: 0

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        width: control.availableWidth
        height: 4
        radius: 2
        color: Theme.track

        Rectangle {
            width: control.visualPosition * (parent.width - control.handle.width) + control.handle.width / 2
            height: parent.height
            radius: parent.radius
            color: control.activeColor
        }
    }

    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + (control.availableHeight - height) / 2
        implicitWidth: 14
        implicitHeight: 14
        radius: 7
        color: control.dimmed ? Theme.mutedForeground : Theme.foreground
        scale: control.pressed ? 1.15 : 1
        Behavior on scale {
            Ease {
                duration: Theme.press
            }
        }
    }
}
