pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import qs.templates

// every menu's frame: a full-screen overlay layer holding one card. Menus that belong to the bar open against it
// and grow out of it; keyboard-opened ones (launcher, clipboard, notifications) appear instantly because they're
// summoned many times a day
PanelWindow { // qmllint disable uncreatable-type
    id: root

    // bind to the owning open-state; dismissed() fires on an outside click or Escape
    property bool open: false
    signal dismissed

    // "bar" against the bar, on its midpoint | "center" | "start" top left | "end" top right
    property string placement: "bar"
    property real padding: Theme.menuPadding

    // every key press is forwarded here; accept the event to consume it, otherwise Escape dismisses
    signal keyDown(var event)

    function focusMenu(): void {
        keyboardRoot.forceActiveFocus();
    }

    // nested content lands in the card and drives its size
    default property alias content: contentHolder.data

    // ------- placement -------
    readonly property bool _onBar: placement === "bar"
    readonly property real _clear: Globals.barShown ? Theme.edge + Theme.barThickness + Theme.menuGap : Theme.edge
    readonly property real _left: Theme.vertical && placement !== "end" ? _clear : Theme.edge
    readonly property real _top: Theme.vertical ? Theme.edge : _clear
    readonly property real availableWidth: Math.max(1, width - _left - Theme.edge - padding * 2)
    readonly property real availableHeight: Math.max(1, height - _top - Theme.edge - padding * 2)

    // Hyprland's own press observer needs to know what counts as "outside" (see PopupInput)
    function containsGlobalPoint(x: real, y: real): bool {
        if (!screen)
            return false;
        const px = x - screen.x - card.x;
        const py = y - screen.y - card.y;
        if (px < 0 || py < 0 || px >= card.width || py >= card.height)
            return false;
        const r = Math.min(card.radius, card.width / 2, card.height / 2);
        const dx = px - Math.max(r, Math.min(card.width - r, px));
        const dy = py - Math.max(r, Math.min(card.height - r, py));
        return dx * dx + dy * dy <= r * r;
    }

    screen: Compositor.focusedScreen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    visible: open || card.opacity > 0.01 // stay mapped through the exit animation

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    onOpenChanged: {
        if (open) {
            if (Globals.activePopup && Globals.activePopup !== root)
                Globals.activePopup.dismissed();
            Globals.activePopup = root;
            bodyScroll.contentY = 0;
            Qt.callLater(keyboardRoot.forceActiveFocus);
        } else if (Globals.activePopup === root) {
            Globals.activePopup = null;
            Globals.menuCardRect = Qt.rect(0, 0, 0, 0);
        }
    }
    Component.onDestruction: {
        if (Globals.activePopup === root)
            Globals.activePopup = null;
    }

    // ------- input -------
    // niri: the whole layer catches the outside click. Hyprland: only the card takes input, so the press that
    // dismisses a menu still reaches the window under it. Closing: clicks fall straight through on both
    Region {
        id: noInput
    }
    Region {
        id: cardInput
        item: card
        radius: card.radius
    }
    mask: !open ? noInput : Compositor.isHyprland ? cardInput : null

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "shell-popup"
    WlrLayershell.keyboardFocus: !open ? WlrKeyboardFocus.None : Compositor.isHyprland ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.Exclusive

    // Hyprland without the press observer falls back to a focus grab, which swallows the dismissing click
    LazyLoader {
        active: Compositor.isHyprland
        Scope {
            id: grabScope
            readonly property bool wanted: !Globals.popupClickThrough && root.open && root.backingWindowVisible
            property bool ready: false
            onWantedChanged: if (!wanted)
                ready = false

            // let the opening button finish its release before taking focus
            Timer {
                interval: 0
                running: grabScope.wanted
                onTriggered: grabScope.ready = true
            }
            HyprlandFocusGrab {
                active: grabScope.wanted && grabScope.ready
                windows: [root, ...Globals.barWindows]
                onCleared: {
                    if (root.open && Globals.activePopup === root)
                        root.dismissed();
                }
            }
        }
    }

    Binding {
        target: Globals
        property: "menuCardRect"
        value: Qt.rect(card.x, card.y, card.width, card.height)
        when: root.open
    }

    Item {
        id: keyboardRoot
        focus: true
        Keys.onPressed: event => root.handleKeyEvent(event)
    }

    function handleKeyEvent(event): void {
        event.accepted = false;
        root.keyDown(event);
        if (!event.accepted && event.key === Qt.Key_Escape) {
            root.dismissed();
            event.accepted = true;
        }
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.open && !Compositor.isHyprland
        acceptedButtons: Qt.AllButtons
        onClicked: root.dismissed()
    }

    // ------- card -------
    RectangularShadow {
        anchors.fill: card
        radius: card.radius
        offset.y: 8
        blur: 24
        spread: -6
        color: Qt.rgba(0, 0, 0, 0.6)
        opacity: card.opacity
        scale: card.scale
        transformOrigin: card.transformOrigin
    }

    Rectangle {
        id: card

        // one left / top anchor shifted by its margin -> setting left and right together would hand the width to
        // the anchors and break the implicit sizing below
        anchors.left: parent.left
        anchors.leftMargin: {
            if (root._onBar && Theme.vertical || root.placement === "start")
                return root._left;
            if (root.placement === "end")
                return Math.max(0, root.width - width - Theme.edge);
            return Math.max(0, (root.width - width) / 2);
        }
        anchors.top: parent.top
        anchors.topMargin: {
            if (root.placement === "center" || root._onBar && Theme.vertical)
                return Math.max(0, (root.height - height) / 2);
            return root._top;
        }

        implicitWidth: Math.min(root.availableWidth, contentHolder.childrenRect.width) + root.padding * 2
        implicitHeight: Math.min(root.availableHeight, contentHolder.childrenRect.height) + root.padding * 2

        // a menu swapping its body (audio <-> bluetooth) eases to the new size
        Behavior on implicitWidth {
            Ease {}
        }
        Behavior on implicitHeight {
            Ease {}
        }

        transformOrigin: Theme.vertical ? Item.Left : Item.Top
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.96
        Behavior on opacity {
            enabled: root._onBar
            Ease {
                duration: root.open ? Theme.enter : Theme.exit
            }
        }
        Behavior on scale {
            enabled: root._onBar
            Ease {
                duration: root.open ? Theme.enter : Theme.exit
            }
        }

        color: Theme.sheet
        radius: Theme.radiusSheet

        // swallow clicks on the card so they don't reach the dismiss area
        MouseArea {
            anchors.fill: parent
        }

        Flickable {
            id: bodyScroll
            x: root.padding
            y: root.padding
            width: card.width - root.padding * 2
            height: card.height - root.padding * 2
            contentWidth: contentHolder.childrenRect.width
            contentHeight: contentHolder.childrenRect.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            Item {
                id: contentHolder
                width: bodyScroll.width
                height: childrenRect.height
                Keys.onPressed: event => root.handleKeyEvent(event)
            }
        }
    }
}
