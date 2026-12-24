import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs.templates
import qs.osd

// volume / brightness, floating in the top-right corner of the focused output for a second after a change.
// It overlays windows rather than pushing them, and takes no clicks
PanelWindow { // qmllint disable uncreatable-type
    id: root

    readonly property bool showing: OsdState.active !== ""

    // hold the last reading while fading out so it doesn't flip mid-fade
    property string kind: "volume"
    Connections {
        target: OsdState
        function onActiveChanged() {
            if (OsdState.active !== "")
                root.kind = OsdState.active;
        }
    }
    readonly property bool dimmed: kind === "volume" && OsdState.volMuted
    readonly property int percent: kind === "volume" ? OsdState.volPercent : OsdState.brightPercent

    screen: Compositor.focusedScreen
    color: "transparent"
    WlrLayershell.namespace: "shell-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}

    anchors {
        top: true
        right: true
    }
    margins {
        top: {
            if (Globals.toastsBottom > 0)
                return Globals.toastsBottom + Theme.menuGap;
            return Globals.barShown && !Theme.vertical ? Theme.edge + Theme.barThickness + Theme.menuGap : Theme.edge;
        }
        right: Theme.edge
    }

    // room left of and under the card for its shadow; top and right sit against the screen edge anyway
    readonly property int shadowRoom: 28
    implicitWidth: card.width + shadowRoom
    implicitHeight: card.height + shadowRoom
    visible: card.opacity > 0.01

    RectangularShadow {
        anchors.fill: card
        radius: card.radius
        offset.y: 6
        blur: 20
        spread: -6
        color: Qt.rgba(0, 0, 0, 0.6)
        opacity: card.opacity
        transform: drop
    }

    // drops in from just above and leaves with a plain fade. Volume keys repeat, so while it's showing new
    // readings only move the meter
    Rectangle {
        id: card
        anchors.right: parent.right
        anchors.top: parent.top
        width: 264
        height: 44
        radius: Theme.radiusSheet
        color: Theme.sheet

        opacity: root.showing ? 1 : 0
        Behavior on opacity {
            Ease {
                duration: root.showing ? Theme.normal : Theme.exit
            }
        }
        transform: Translate {
            id: drop
            y: root.showing ? 0 : -8
            Behavior on y {
                Ease {
                    duration: Theme.enter
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12

            MenuIcon {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                color: root.dimmed ? Theme.subtleForeground : Theme.foreground
                name: {
                    if (root.kind === "brightness")
                        return root.percent < 50 ? "sunDim" : "sun";
                    if (OsdState.volMuted || root.percent === 0)
                        return "speakerMuted";
                    return root.percent < 34 ? "speakerLow" : root.percent < 67 ? "speakerMedium" : "speaker";
                }
            }

            Meter {
                Layout.fillWidth: true
                implicitHeight: 6
                value: root.percent / 100
                fill: root.dimmed ? Theme.subtleForeground : Theme.accent
            }

            Text {
                Layout.preferredWidth: 32
                text: root.dimmed ? "Off" : root.percent
                color: Theme.foreground
                horizontalAlignment: Text.AlignRight
                font: Theme.body
            }
        }
    }
}
