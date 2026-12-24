import Quickshell
import QtQuick
import qs.templates

// hours over minutes on the rail, one line along the top. Click for the date, click again for the time
BarButton {
    id: root

    property bool showDate: false
    onClicked: showDate = !showDate

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        text: Qt.formatDateTime(clock.date, Theme.vertical ? (root.showDate ? "dd\nMM" : "HH\nmm") : (root.showDate ? "ddd d MMM" : "HH:mm"))
        font: Theme.clock
        color: Theme.foreground
        horizontalAlignment: Text.AlignHCenter
        lineHeight: Theme.vertical ? 0.92 : 1 // the two rows read as one block
    }
}
