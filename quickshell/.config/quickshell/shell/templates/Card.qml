import QtQuick
import QtQuick.Layouts
import qs.templates

// a raised surface inside a menu
Rectangle {
    id: root

    default property alias content: body.data
    property int pad: 14
    property alias spacing: body.spacing

    implicitWidth: body.implicitWidth + pad * 2
    implicitHeight: body.implicitHeight + pad * 2
    radius: Theme.radiusCard
    color: Theme.card

    // top-aligned -> cards stretched to a shared row height keep their content lined up across the row
    ColumnLayout {
        id: body
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.pad
        spacing: 14
    }
}
