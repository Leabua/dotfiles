import QtQuick
import qs.templates

// the ground under every text input
Rectangle {
    property bool focused: false

    radius: Theme.radiusControl
    color: focused ? Theme.hover : Theme.muted
}
