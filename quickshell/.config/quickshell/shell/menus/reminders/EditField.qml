import QtQuick
import qs.templates

// Native editing supports selection, paste, cursor movement and undo.
Item {
    id: field

    property string value: ""
    property string placeholder: ""
    property font face: Theme.body
    property bool active: false
    property bool multiline: false
    signal tapped
    signal edited(string value)
    signal keyPressed(var event)

    implicitHeight: Math.min(multiline ? 220 : 60, Math.max(multiline ? 96 : 32, editor.contentHeight + 16))

    onActiveChanged: {
        if (active)
            Qt.callLater(editor.forceActiveFocus);
    }
    Component.onCompleted: {
        if (active)
            editor.forceActiveFocus();
    }

    Field {
        anchors.fill: parent
        focused: field.active
    }

    Flickable {
        id: scroll
        anchors.fill: parent
        anchors.margins: 8
        clip: true
        contentWidth: width
        contentHeight: editor.height
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick

        TextEdit {
            id: editor
            width: scroll.width
            height: Math.max(scroll.height, contentHeight)
            text: field.value
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.WrapAtWordBoundaryOrAnywhere
            color: Theme.foreground
            selectionColor: Qt.alpha(Theme.accent, 0.35)
            selectedTextColor: Theme.foreground
            font: field.face
            selectByMouse: true
            activeFocusOnPress: true
            onActiveFocusChanged: {
                if (activeFocus)
                    field.tapped();
            }
            onTextChanged: {
                if (activeFocus && text !== field.value)
                    field.edited(text);
            }
            onCursorRectangleChanged: {
                if (cursorRectangle.y < scroll.contentY)
                    scroll.contentY = cursorRectangle.y;
                else if (cursorRectangle.y + cursorRectangle.height > scroll.contentY + scroll.height)
                    scroll.contentY = cursorRectangle.y + cursorRectangle.height - scroll.height;
            }
            Keys.onPressed: event => {
                event.accepted = false;
                field.keyPressed(event);
            }
        }

        Text {
            visible: editor.text.length === 0
            text: field.placeholder
            color: Theme.subtleForeground
            font: field.face
        }
    }
}
