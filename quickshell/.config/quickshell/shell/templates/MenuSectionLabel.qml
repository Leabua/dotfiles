import QtQuick
import QtQuick.Layouts
import qs.templates

// names a group of rows, lined up with their leading icons
Text {
    property int inset: 10

    Layout.leftMargin: inset
    color: Theme.subtleForeground
    font: Theme.label
}
