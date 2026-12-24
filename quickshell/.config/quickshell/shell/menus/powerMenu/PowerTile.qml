import QtQuick
import QtQuick.Layouts
import qs.templates

// one large power action.
// `hold` actions only fire after a press is held for holdMs: a fill sweeps across slowly and linearly while
// you decide, and snaps back fast if you let go early. A plain click works for the rest
Rectangle {
    id: tile

    property string label: ""
    property string icon: ""
    property bool hold: false
    property bool danger: false
    property bool selected: false
    property int holdMs: 800
    property real progress: 0
    signal activated
    signal hovered

    readonly property bool lit: selected || mouse.containsMouse
    readonly property color content: danger && lit ? Theme.destructive : Theme.foreground

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    implicitHeight: 88
    radius: Theme.radiusCard
    color: !lit ? Theme.card : danger ? Qt.tint(Theme.sheet, Qt.alpha(Theme.destructive, 0.16)) : Theme.hover

    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }
    scale: mouse.pressed && !tile.hold ? 0.97 : 1
    Behavior on scale {
        Ease {
            duration: Theme.press
        }
    }

    // hold-to-confirm fill
    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: tile.progress * tile.width
        radius: Math.min(tile.radius, width / 2)
        color: tile.content
        opacity: 0.16
        visible: tile.progress > 0
    }

    // press: slow and linear while deciding. release: fast and eased, the system answering
    NumberAnimation {
        id: fill
        target: tile
        property: "progress"
        to: 1
        duration: tile.holdMs * (1 - tile.progress)
        onFinished: if (tile.progress >= 1)
            tile.activated()
    }
    Ease {
        id: release
        target: tile
        property: "progress"
        to: 0
        duration: 200
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 8

        MenuIcon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            name: tile.icon
            color: tile.content
            strokeWidth: 1.7
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: tile.label
            color: tile.content
            font: Theme.small
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: tile.hovered()
        onPressed: {
            if (!tile.hold)
                return;
            release.stop();
            fill.start();
        }
        onReleased: {
            if (!tile.hold || tile.progress >= 1)
                return;
            fill.stop();
            release.start();
        }
        onCanceled: {
            fill.stop();
            release.start();
        }
        onClicked: if (!tile.hold)
            tile.activated()
    }

    // a fresh menu never opens mid-sweep
    function reset(): void {
        fill.stop();
        release.stop();
        progress = 0;
    }
}
