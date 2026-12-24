import QtQuick
import QtQuick.Layouts
import qs.templates

// the bar itself: one floating strip whose items stack down the rail or run along the top
Rectangle {
    id: root

    default property alias content: items.data

    implicitWidth: Theme.vertical ? Theme.barThickness : items.implicitWidth + Theme.barPadding * 2
    implicitHeight: Theme.vertical ? items.implicitHeight + Theme.barPadding * 2 : Theme.barThickness
    radius: Theme.barThickness / 2
    color: Theme.nav

    BarStack {
        id: items
        anchors.centerIn: parent
    }
}
