import QtQuick.Layouts
import qs.templates

// a column on the rail, a row along the top. Hidden children take no space either way
GridLayout {
    columns: Theme.vertical ? 1 : -1
    rows: Theme.vertical ? -1 : 1
    flow: Theme.vertical ? GridLayout.LeftToRight : GridLayout.TopToBottom
    columnSpacing: Theme.barGap
    rowSpacing: Theme.barGap
    Layout.alignment: Qt.AlignCenter
}
