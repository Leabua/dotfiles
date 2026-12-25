pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs.templates
import QtQuick
import QtQuick.Layouts

// tony banters yt

Scope {
    id: root

    property bool centerOpen: false

    // the live persistent low-battery toast, so we can pull it down once the laptop is charging again
    property var batteryCriticalNotif: null

    ListModel {
        id: history
    }

    NotificationServer {
        id: server
        actionsSupported: false
        bodySupported: true
        imageSupported: true
        onNotification: n => {
            // transient confirmations (e.g. power profile switches) toast but stay out of the centre
            if (!n.transient)
                history.insert(0, {
                    summary: n.summary,
                    body: n.body,
                    appName: n.appName,
                    urgency: n.urgency,
                    time: Qt.formatDateTime(new Date(), "HH:mm")
                });
            // remember the persistent battery warning so charging can dismiss it
            if (n.appName === "Battery" && n.urgency === NotificationUrgency.Critical)
                root.batteryCriticalNotif = n;
            // do not disturb: straight to the centre, except for what can't wait
            n.tracked = !Globals.doNotDisturb || n.urgency === NotificationUrgency.Critical;
        }
    }

    // charging resumed -> retire the persistent 10% warning
    Connections {
        target: Globals
        function onBatteryChargingChanged(): void {
            if (Globals.batteryCharging && root.batteryCriticalNotif) {
                root.batteryCriticalNotif.dismiss();
                root.batteryCriticalNotif = null;
            }
        }
    }

    IpcHandler {
        target: "notifications"
        function toggle(): void {
            root.centerOpen = !root.centerOpen;
        }
        function show(): void {
            root.centerOpen = true;
        }
        function hide(): void {
            root.centerOpen = false;
        }
    }

    // incoming toast notification
    PanelWindow { // qmllint disable uncreatable-type
        id: toast

        screen: Compositor.focusedScreen
        visible: !root.centerOpen // the centre opens in the same corner
        WlrLayershell.namespace: "shell-toast"
        WlrLayershell.layer: WlrLayer.Overlay // above fullscreen windows
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        // clear a top bar, and drop below an open menu that reaches into this column
        readonly property real clearBar: Globals.barShown && !Theme.vertical ? Theme.edge + Theme.barThickness + Theme.menuGap : Theme.edge
        readonly property rect menu: Globals.menuCardRect
        readonly property bool menuInWay: menu.width > 0 && menu.x + menu.width > (screen ? screen.width : 0) - Theme.edge - implicitWidth && menu.y < clearBar + implicitHeight

        anchors {
            top: true
            right: true
        }
        margins {
            top: menuInWay ? Math.max(clearBar, menu.y + menu.height + Theme.menuGap) : clearBar
            right: Theme.edge
        }
        implicitWidth: 360
        implicitHeight: Math.max(1, column.implicitHeight)

        Binding {
            target: Globals
            property: "toastsBottom"
            value: toast.visible && toasts.count > 0 ? toast.margins.top + toast.implicitHeight : 0
        }

        ColumnLayout {
            id: column
            width: parent.width
            spacing: 8

            Repeater {
                id: toasts
                model: server.trackedNotifications
                delegate: Item {
                    id: card
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: cardRect.implicitHeight

                    Behavior on Layout.preferredHeight {
                        Ease {
                            duration: Theme.fast
                        }
                    }

                    // the persistent low-battery warning never auto-dismisses -> only a click or charging clears it
                    readonly property bool persistent: card.modelData.expireTimeout === 0 || (card.modelData.appName === "Battery" && card.modelData.urgency === NotificationUrgency.Critical)

                    // battery alerts: amber at 20%, red at 10%. The heading carries the status; the card stays quiet
                    readonly property bool isBattery: card.modelData.appName === "Battery"
                    readonly property color headingColor: card.modelData.urgency === NotificationUrgency.Critical ? Theme.destructive : card.isBattery ? Theme.warning : Theme.foreground

                    // name the sender only when nothing else does: no icon, and the title doesn't already say it
                    readonly property bool showAppName: {
                        const name = card.modelData.appName;
                        if (name === "" || name === "notify-send" || card.isBattery || avatarIcon.status === Image.Ready || avatarIcon.status === Image.Loading)
                            return false;
                        return !card.modelData.summary.toLowerCase().includes(name.toLowerCase());
                    }

                    Timer {
                        running: !card.persistent
                        interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout * 1000 : (card.modelData.urgency === NotificationUrgency.Critical ? 15000 : 5000)
                        onTriggered: card.modelData.expire()
                    }

                    Rectangle {
                        id: cardRect
                        anchors {
                            left: parent.left
                            right: parent.right
                            top: parent.top
                        }
                        height: parent.Layout.preferredHeight
                        implicitHeight: cardLayout.implicitHeight + 28
                        radius: Theme.radiusSheet
                        color: Theme.sheet
                        layer.enabled: true // should stop screen smeer on resize

                        // arrive from the edge the column is pinned to; a toast is occasional, so it earns a little motion
                        property bool shown: false
                        Component.onCompleted: shown = true
                        opacity: shown ? 1 : 0
                        transform: Translate {
                            x: cardRect.shown ? 0 : 24
                            Behavior on x {
                                Ease {
                                    duration: Theme.enter
                                }
                            }
                        }
                        Behavior on opacity {
                            Ease {
                                duration: Theme.normal
                            }
                        }

                        // the sender's own icon when it has one, else its initial
                        RowLayout {
                            id: cardLayout
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                margins: 14
                            }
                            spacing: 12

                            Rectangle {
                                id: avatar
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredWidth: 36
                                Layout.preferredHeight: 36
                                radius: Theme.radiusControl
                                color: Theme.muted

                                readonly property string iconSource: {
                                    const image = card.modelData.image;
                                    const themed = "image://icon/";
                                    // themed names go through iconPath, so one the theme lacks falls back to the initial
                                    if (image !== "" && !image.startsWith(themed))
                                        return image;
                                    const name = image !== "" ? image.slice(themed.length) : card.modelData.appIcon;
                                    return name !== "" ? Quickshell.iconPath(name, true) : "";
                                }

                                Image {
                                    id: avatarIcon
                                    anchors.centerIn: parent
                                    width: 22
                                    height: 22
                                    source: avatar.iconSource
                                    sourceSize.width: 44
                                    sourceSize.height: 44
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                    visible: status === Image.Ready && !card.isBattery
                                }
                                MenuIcon {
                                    anchors.centerIn: parent
                                    width: 20
                                    height: 20
                                    visible: card.isBattery
                                    name: "battery"
                                    color: card.headingColor
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: avatarIcon.status !== Image.Ready && !card.isBattery
                                    text: (card.modelData.appName || card.modelData.summary || "?").charAt(0).toUpperCase()
                                    color: Theme.mutedForeground
                                    font: Theme.body
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: false // keep the lines together, centred against the icon
                                Layout.alignment: Qt.AlignVCenter
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    visible: card.showAppName
                                    text: card.modelData.appName
                                    textFormat: Text.PlainText
                                    color: Theme.subtleForeground
                                    font: Theme.label
                                    elide: Text.ElideRight
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: card.modelData.summary
                                    textFormat: Text.PlainText
                                    color: card.headingColor
                                    font: Theme.body
                                    elide: Text.ElideRight
                                }
                                Text {
                                    Layout.fillWidth: true
                                    Layout.topMargin: 2
                                    text: card.modelData.body
                                    textFormat: Text.PlainText
                                    color: Theme.mutedForeground
                                    font: Theme.small
                                    lineHeight: 1.15
                                    wrapMode: Text.WordWrap
                                    maximumLineCount: 6
                                    elide: Text.ElideRight
                                    visible: card.modelData.body !== ""
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            z: -1
                            onClicked: card.modelData.dismiss()
                            cursorShape: Qt.PointingHandCursor
                        }
                    }
                }
            }
        }
    }

    // notification center
    PopupWindow {
        open: root.centerOpen
        onDismissed: root.centerOpen = false
        placement: "end"

        ColumnLayout {
            id: centerCol
            width: 348
            spacing: 16

            MenuHeader {
                title: "Notifications"
                icon: "bell"
                actionText: "Clear all"
                actionDestructive: true
                actionEnabled: history.count > 0
                onActionClicked: history.clear()
            }

            Text {
                visible: history.count === 0
                Layout.fillWidth: true
                Layout.leftMargin: 10
                text: "You're all caught up"
                color: Theme.subtleForeground
                font: Theme.small
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: history.count > 0
                spacing: 4

                Repeater {
                    model: history
                    delegate: Item {
                        // the wrapper drives the layout; the row inside is clipped while removing so it collapses smoothly on dismiss
                        id: delegateWrapper
                        required property int index
                        required property string summary
                        required property string body
                        required property string appName
                        required property int urgency
                        required property string time
                        property bool removing: false
                        Layout.fillWidth: true
                        Layout.preferredHeight: removing ? 0 : inner.implicitHeight

                        clip: removing
                        opacity: removing ? 0 : 1

                        Behavior on Layout.preferredHeight {
                            Ease {
                                duration: Theme.normal
                            }
                        }
                        Behavior on opacity {
                            NumberAnimation {
                                duration: Theme.fast
                            }
                        }

                        HoverHandler {
                            id: rowHover
                        }

                        Rectangle {
                            id: inner
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                            }
                            height: parent.Layout.preferredHeight
                            implicitHeight: historyLayout.implicitHeight + 20
                            radius: Theme.radiusControl
                            color: rowHover.hovered ? Theme.card : "transparent"

                            RowLayout {
                                id: historyLayout
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    top: parent.top
                                    leftMargin: 10
                                    rightMargin: 6
                                    topMargin: 10
                                }
                                spacing: 8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignTop
                                    spacing: 4

                                    Text {
                                        Layout.fillWidth: true
                                        text: delegateWrapper.appName !== "" ? delegateWrapper.appName : "Notification"
                                        textFormat: Text.PlainText
                                        color: Theme.subtleForeground
                                        font: Theme.label
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: delegateWrapper.summary
                                        textFormat: Text.PlainText
                                        // keep battery headings coloured in the history list too
                                        color: delegateWrapper.appName === "Battery" ? (delegateWrapper.urgency === NotificationUrgency.Critical ? Theme.destructive : Theme.warning) : Theme.foreground
                                        font: Theme.body
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        visible: delegateWrapper.body !== ""
                                        text: delegateWrapper.body
                                        textFormat: Text.PlainText
                                        color: Theme.mutedForeground
                                        font: Theme.small
                                        lineHeight: 1.15
                                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                                        maximumLineCount: 6
                                        elide: Text.ElideRight
                                    }
                                }

                                // ~~~ dismiss up top, arrival time pinned to the bottom right beneath it ~~~
                                ColumnLayout {
                                    Layout.fillHeight: true
                                    spacing: 0

                                    // dismiss surfaces on hover so a quiet list stays quiet
                                    MenuButton {
                                        icon: "close"
                                        opacity: rowHover.hovered ? 1 : 0
                                        Layout.alignment: Qt.AlignRight
                                        Layout.preferredHeight: 22
                                        Layout.preferredWidth: 22
                                        onClicked: {
                                            // animate out first, then remove
                                            delegateWrapper.removing = true;
                                            removeTimer.start();
                                        }
                                    }

                                    Timer {
                                        id: removeTimer
                                        interval: Theme.normal + 30
                                        onTriggered: history.remove(delegateWrapper.index)
                                    }

                                    Item {
                                        Layout.fillHeight: true
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignRight
                                        Layout.rightMargin: 4
                                        text: delegateWrapper.time
                                        color: Theme.subtleForeground
                                        font: Theme.label
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
