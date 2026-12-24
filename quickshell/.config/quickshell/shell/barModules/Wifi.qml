import Quickshell.Networking
import QtQuick
import qs.templates

// live from NetworkManager over D-Bus -> nothing to poll
BarButton {
    menu: "wifi"
    active: Globals.wifiMenuOpen

    readonly property var network: {
        for (const device of Networking.devices.values)
            if (device.type === DeviceType.Wifi)
                for (const network of device.networks.values)
                    if (network.connected)
                        return network;
        return null;
    }

    BarValue {
        id: value

        // both states draw inside the glyph slot so the item keeps one size. Open arcs carry less ink than the
        // closed icons beside them, so the bar draws them a touch heavier and lifts them off the bottom-heavy dot
        WifiSignal {
            visible: network !== null
            anchors.fill: parent
            anchors.topMargin: -1
            anchors.bottomMargin: 1
            strength: network ? Math.round(network.signalStrength * 100) : 0
            color: value.iconColor
            strokeWidth: Theme.barIconStroke + 0.2
            unlitOpacity: 0.35 // keeps the full fan visible at any signal, so the icon doesn't shrink with the level
        }
        MenuIcon {
            visible: network === null
            anchors.fill: parent
            name: "wifiOff"
            color: value.iconColor
            strokeWidth: Theme.barIconStroke
        }
    }
}
