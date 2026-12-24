import QtQuick
import QtQuick.Layouts
import qs.templates

Rectangle {
    id: root

    property string deviceName: ""
    property string iconName: ""
    property bool connected: false
    property bool busy: false
    property string statusText: busy ? "Connecting…" : connected ? "Connected" : "Not connected"
    property bool batteryAvailable: false
    property real battery: 0
    property bool showForget: false

    signal activated
    signal forgetRequested

    function iconFor(name: string): string {
        const value = (name || "").toLowerCase();
        if (value.includes("headset") || value.includes("headphone"))
            return "headphones";
        if (value.includes("mouse"))
            return "mouse";
        if (value.includes("keyboard"))
            return "keyboard";
        if (value.includes("phone"))
            return "phone";
        if (value.includes("computer") || value.includes("laptop"))
            return "computer";
        if (value.includes("watch"))
            return "watch";
        if (value.includes("gamepad") || value.includes("joystick") || value.includes("controller"))
            return "controller";
        if (value.includes("audio") || value.includes("speaker"))
            return "speaker";
        return "bluetooth";
    }

    Layout.fillWidth: true
    implicitHeight: 54
    radius: Theme.radiusControl
    activeFocusOnTab: true
    color: activeFocus ? Theme.hover : connected ? Theme.muted : area.containsMouse ? Theme.card : "transparent"
    Keys.onSpacePressed: if (!busy) activated()
    Keys.onReturnPressed: if (!busy) activated()
    scale: area.pressed ? 0.985 : 1
    Behavior on scale {
        Ease {
            duration: Theme.press
        }
    }

    RowLayout {
        z: 1
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 6
        spacing: 10

        MenuIcon {
            name: root.iconFor(root.iconName)
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            color: root.connected ? Theme.accent : Theme.mutedForeground
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: root.deviceName === "" ? "Unknown device" : root.deviceName
                textFormat: Text.PlainText
                color: Theme.foreground
                font: Theme.body
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: root.statusText
                color: Theme.subtleForeground
                font: Theme.label
                elide: Text.ElideRight
            }
        }

        Text {
            visible: root.connected && root.batteryAvailable
            text: Math.round(root.battery * 100) + "%"
            color: Theme.mutedForeground
            font: Theme.label
        }

        MenuButton {
            visible: root.showForget
            enabled: !root.busy
            icon: "trash"
            destructive: true
            onClicked: root.forgetRequested()
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: !root.busy
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
