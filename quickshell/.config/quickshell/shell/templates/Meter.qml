import QtQuick
import qs.templates

// a level: accent up to the value, quiet track after it. New readings glide rather than jump
Rectangle {
    id: root

    property real value: 0 // 0..1
    property color fill: Theme.accent

    implicitHeight: 4
    radius: height / 2
    color: Theme.track

    Rectangle {
        property real shown: Math.max(0, Math.min(1, root.value))
        Behavior on shown {
            Ease {
                duration: 280
            }
        }
        width: shown > 0 ? Math.max(height, shown * parent.width) : 0
        height: parent.height
        radius: parent.radius
        color: root.fill
    }
}
