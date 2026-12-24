pragma ComponentBehavior: Bound
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import qs.templates

// the power menu's trigger at the end of the bar: the distro mark on a scalloped cookie, the shell's one playful
// shape. It turns a little on hover and a little more while its menu is open; the mark stays upright
Item {
    id: root

    property string distroId: ""
    readonly property var glyphs: ({
            "arch": "󰣇",
            "ubuntu": "󰕈",
            "fedora": "󰣛",
            "debian": "󰣚",
            "manjaro": "󱘊",
            "nixos": "󱄅",
            "opensuse-tumbleweed": "󰮤",
            "opensuse-leap": "󰮤",
            "gentoo": "󰣨",
            "endeavouros": "󰣇",
            "pop": "󰣇"
        })

    readonly property bool open: Globals.powerMenuOpen

    implicitWidth: Theme.barItem
    implicitHeight: Theme.barItem
    Layout.alignment: Qt.AlignCenter

    scale: mouse.pressed ? 0.9 : 1
    Behavior on scale {
        Ease {
            duration: Theme.press
        }
    }

    Shape {
        id: cookie
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        rotation: root.open ? 40 : mouse.containsMouse ? 20 : 0
        Behavior on rotation {
            Ease {
                duration: 280
            }
        }

        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillColor: root.open ? Theme.accent : mouse.containsMouse ? Theme.track : Theme.hover
            Behavior on fillColor {
                ColorAnimation {
                    duration: Theme.fast
                }
            }

            PathPolyline {
                // r(t) = R (1 + a cos(9t)) -> nine soft lobes
                path: {
                    const pts = [];
                    const c = cookie.width / 2;
                    const R = c / 1.09;
                    for (let i = 0; i <= 180; i++) {
                        const t = i / 180 * Math.PI * 2;
                        const r = R * (1 + 0.09 * Math.cos(9 * t));
                        pts.push(Qt.point(c + r * Math.cos(t), c + r * Math.sin(t)));
                    }
                    return pts;
                }
            }
        }
    }

    Text {
        anchors.centerIn: parent
        text: root.glyphs[root.distroId] ?? "󰻀"
        color: root.open ? Theme.accentInk : Theme.foreground
        font.family: Theme.glyphFamily // nerd glyph -> a non-Mono NF face keeps it full width
        font.pixelSize: Theme.vertical ? 18 : 14
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Globals.toggleMenu("powerMenu")
    }

    Process {
        command: ["sh", "-c", ". /etc/os-release && echo $ID"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.distroId = text.trim()
        }
    }
}
