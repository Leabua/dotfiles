pragma ComponentBehavior: Bound

import qs.menus.engineRoom
import qs.templates
import QtQuick
import QtQuick.Layouts

// charge over a meter, then the readings. The engine room shows every one; the compact form in the power menu
// keeps only "how long have I got"
Card {
    id: root

    property bool compact: false
    property int columns: compact ? 2 : 4

    Layout.fillWidth: true
    visible: BatteryStats.batReady
    spacing: 12

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        BatteryGlyph {
            level: BatteryStats.batFrac
            charging: BatteryStats.charging
            color: Theme.mutedForeground
            ground: root.color
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
        }
        Text {
            text: "Battery"
            color: Theme.mutedForeground
            font: Theme.small
        }
        Text {
            Layout.fillWidth: true
            text: BatteryStats.stateStr()
            color: BatteryStats.charging ? Theme.accent : Theme.subtleForeground
            font: Theme.label
            elide: Text.ElideRight
        }
        Text {
            text: BatteryStats.batPercent + "%"
            color: Theme.foreground
            font: Theme.figure
        }
    }

    Meter {
        Layout.fillWidth: true
        value: BatteryStats.batFrac
        fill: Globals.batteryTint(BatteryStats.batPercent, BatteryStats.charging)
    }

    GridLayout {
        Layout.fillWidth: true
        columns: root.columns
        columnSpacing: 16
        rowSpacing: 12

        Repeater {
            model: {
                // remaining time leads in the compact form: it's the question a battery click asks
                const time = { label: BatteryStats.charging ? "Until full" : "Remaining", value: BatteryStats.timeStr() };
                const rate = { label: BatteryStats.charging ? "Charge rate" : "Discharge rate", value: BatteryStats.rateStr() };
                if (root.compact)
                    return [time, rate];
                return [time, rate, { label: "Health", value: BatteryStats.healthStr() }, { label: "Stored energy", value: BatteryStats.energyStr() }];
            }

            delegate: ColumnLayout {
                id: stat
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                spacing: 3

                Text {
                    Layout.fillWidth: true
                    text: stat.modelData.label
                    color: Theme.subtleForeground
                    font: Theme.label
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: stat.modelData.value
                    color: Theme.foreground
                    font: Theme.small
                    elide: Text.ElideRight
                }
            }
        }
    }
}
