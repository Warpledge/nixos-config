// A small dot marking something waiting; it breathes slowly unless Motion is off
import QtQuick

Rectangle {
    id: dot
    width: 8
    height: 8
    radius: 4
    color: Theme.caution
    // A fixed pace: Theme.ms() would make Reduced breathe faster, not calmer
    SequentialAnimation on scale {
        running: dot.visible && Theme.motion > 0
        loops: Animation.Infinite
        NumberAnimation { to: 1.35; duration: 1100; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 1100; easing.type: Easing.InOutSine }
        onRunningChanged: if (!running) dot.scale = 1
    }
}
