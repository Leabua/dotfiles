pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.templates
import qs.menus.preview

// what's playing, with its transport. Hidden when no player has a track
Card {
    id: root

    // the player that changed last wins, so pausing one and starting another follows along
    property var lastPlayer: null
    readonly property var player: {
        const live = p => p && p.trackTitle && p.playbackState !== MprisPlaybackState.Stopped;
        if (live(lastPlayer))
            return lastPlayer;
        const players = Mpris.players.values.filter(live);
        return players.find(p => p.isPlaying) ?? players[0] ?? null;
    }

    Layout.fillWidth: true
    visible: player !== null
    pad: 10

    Instantiator {
        model: Mpris.players
        delegate: QtObject {
            required property var modelData
            readonly property string key: modelData ? modelData.trackTitle + modelData.playbackState : ""
            onKeyChanged: if (key !== "")
                root.lastPlayer = modelData
            // a player that quits never reports a final state
            Component.onDestruction: if (root.lastPlayer === modelData)
                root.lastPlayer = null
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        ClippingRectangle {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 44
            radius: 7
            color: Theme.muted

            MenuIcon {
                anchors.centerIn: parent
                visible: art.status !== Image.Ready
                name: "music"
                color: Theme.subtleForeground
            }
            Image {
                id: art
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                sourceSize.width: 88
                sourceSize.height: 88
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.player?.trackTitle ?? ""
                textFormat: Text.PlainText
                color: Theme.foreground
                font: Theme.body
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.player?.trackArtist ?? ""
                textFormat: Text.PlainText
                color: Theme.subtleForeground
                font: Theme.label
                elide: Text.ElideRight
            }
        }

        RowLayout {
            spacing: 2

            TransportButton {
                icon: "skipBack"
                iconSize: 16
                enabled: root.player?.canGoPrevious ?? false
                onClicked: root.player.previous()
            }
            TransportButton {
                icon: root.player?.isPlaying ? "pause" : "play"
                iconSize: 16
                primary: true
                enabled: root.player?.canTogglePlaying ?? false
                onClicked: root.player.togglePlaying()
            }
            TransportButton {
                icon: "skipForward"
                iconSize: 16
                enabled: root.player?.canGoNext ?? false
                onClicked: root.player.next()
            }
        }
    }
}
