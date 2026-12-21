// A row that does one thing: its name, what the button does on hovering the name, and
// a tonal button (red when it deletes something). Only the button runs it
import QtQuick

ListRow {
    property string note: ""
    property string action
    property bool destructive: false
    icon: destructive ? "delete" : "play_arrow"
    info: note
    button: action
    buttonIcon: destructive ? "delete" : ""
    buttonKind: destructive ? "danger" : "plain"
    rowTaps: false
}
