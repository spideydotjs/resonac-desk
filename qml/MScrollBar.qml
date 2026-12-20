import QtQuick
import QtQuick.Templates as T

T.ScrollBar {
    id: bar
    implicitWidth: orientation === Qt.Vertical ? 12 : 48
    implicitHeight: orientation === Qt.Vertical ? 48 : 12
    // Compose's scroll indicator is a 8dp thumb inset 2dp along its track, in
    // outline at 85%, never shorter than 24dp (Scrollbar.kt,
    // NonInteractiveScrollbarDefaults: Thickness, MainAxisTrackInset,
    // ThumbOpacity, thumbColor, ThumbMinLength). Compose fades it out after
    // 400ms; on a desktop the thumb is also a handle to drag, so here it
    // stays, and answers the pointer at full strength.
    padding: 2
    readonly property real trackLength: orientation === Qt.Vertical ? height : width
    minimumSize: trackLength > 0 ? Math.min(1, 24/trackLength) : 0.08
    active: true
    policy: T.ScrollBar.AsNeeded
    visible: size < 1
    contentItem: Rectangle {
        implicitWidth: 8; implicitHeight: 8; radius: 4
        color: bar.pressed ? Theme.primary : Theme.muted
        opacity: bar.hovered || bar.pressed ? 1 : 0.85
    }
    background: null
}
