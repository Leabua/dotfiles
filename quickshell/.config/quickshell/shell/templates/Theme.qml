pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.templates

// Penelope's design language, for the desktop. Token names match its app.css so the two stay easy to compare:
// one dark palette, surfaces that are steps of the text colour over the sheet, and a single accent.
// The accent is the only colour the wallpaper sets
Singleton {
    id: root

    // ------- orientation: a rail down the left edge on niri, a bar along the top on Hyprland -------
    // QS_BAR_EDGE=left | top overrides it
    readonly property bool vertical: (Quickshell.env("QS_BAR_EDGE") || (Compositor.isNiri ? "left" : "top")) === "left"

    // ------- accent, written by matugen (~/.config/matugen/templates/quickshellTemplate.json) -------
    FileView {
        path: Quickshell.env("HOME") + "/.cache/quickshell/colors.json"
        watchChanges: true
        onFileChanged: reload()

        // Penelope's own ocean teal until matugen has run
        JsonAdapter {
            id: wallpaper
            property string accent: "#86d4ea"
            property string accent_alt: "#bfc4eb"
        }
    }
    readonly property color accent: wallpaper.accent
    readonly property color accentInk: nav // text and icons on an accent fill: the accent is always light enough
    readonly property color accentAlt: wallpaper.accent_alt // second monitor's workspace

    // ------- palette -------
    readonly property color foreground: "#e9f2f3"
    readonly property color mutedForeground: "#a6aeb0"
    readonly property color subtleForeground: "#899092"
    readonly property color background: "#070c0e" // wells: preview panes, code
    readonly property color nav: "#0d1315" // the bar
    readonly property color sheet: "#11181b" // menus, toasts, OSD
    readonly property color border: "#273033" // divider lines only; nothing is outlined
    readonly property color positive: "#4fce74"
    readonly property color warning: "#e5b96c"
    readonly property color destructive: "#fb605c"

    // fills on a sheet, quietest first
    readonly property color card: step(sheet, 0.045)
    readonly property color muted: step(sheet, 0.075)
    readonly property color hover: step(sheet, 0.10) // hover, and the selected row of a list
    readonly property color selected: step(sheet, 0.15) // chips and segments
    readonly property color track: step(sheet, 0.13) // unfilled part of a meter or slider

    function step(base: color, amount: real): color {
        return Qt.tint(base, Qt.alpha(foreground, amount));
    }

    // ------- type: Figtree for titles and big numbers, Inter at 500 for everything else -------
    readonly property font display: face("Figtree", 30, Font.DemiBold)
    readonly property font figure: face("Figtree", 22, Font.DemiBold)
    readonly property font title: face("Figtree", 18, Font.DemiBold)
    readonly property font body: face("Inter Variable", 14, Font.Medium)
    readonly property font small: face("Inter Variable", 13, Font.Medium)
    readonly property font label: face("Inter Variable", 12, Font.Medium)
    readonly property font caption: face("Inter Variable", 11, Font.Medium)
    readonly property font clock: face("Figtree", vertical ? 21 : 15, Font.DemiBold)
    readonly property string glyphFamily: "Maple Mono NF" // the distro mark, and code in previews

    function face(family: string, size: int, weight: int): font {
        return Qt.font({
            family: family,
            pixelSize: size,
            weight: weight,
            letterSpacing: size * -0.01,
            // both files are variable fonts, and Qt only follows the weight when the axis is set outright
            variableAxes: {
                "wght": weight
            },
            features: {
                "tnum": 1 // figures keep their width as they change
            }
        });
    }

    // ------- shape: round, and never outlined. The bar and its items are full pills -------
    readonly property int radiusSheet: 28 // menus, toasts, OSD
    readonly property int radiusCard: 18
    readonly property int radiusControl: 14

    // ------- the bar -------
    readonly property int barThickness: vertical ? 44 : 34
    readonly property int barPadding: vertical ? 5 : 4 // bar edge -> item
    readonly property int barItem: barThickness - barPadding * 2
    readonly property int barGap: 4
    readonly property int barIcon: vertical ? 20 : 16
    readonly property real barIconStroke: vertical ? 1.6 : 1.8
    readonly property int workspaceDot: vertical ? 9 : 8

    // ------- spacing -------
    readonly property int edge: vertical ? 6 : 4 // screen edge -> bar, menus, toasts
    readonly property int windowGap: vertical ? -2 : -3 // pulls tiled windows a hair closer to the bar
    readonly property int menuGap: 6 // bar -> menu
    readonly property int menuPadding: 16

    // ------- motion: strong ease-out, exits faster than entrances, nothing over 300ms -------
    readonly property var easeOut: [0.23, 1, 0.32, 1, 1, 1]
    readonly property int fast: 90
    readonly property int press: 110
    readonly property int normal: 160
    readonly property int enter: 220
    readonly property int exit: 130
}
