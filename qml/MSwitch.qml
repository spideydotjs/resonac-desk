import QtQuick
import QtQuick.Controls
Switch {
    id: control
    // What the setting actually does. Material puts an explanation this long in
    // a rich tooltip rather than a plain one, so it can be read rather than
    // glanced at.
    property string hint: ""
    implicitHeight: Math.max(48, label.implicitHeight+16)
    // A settings row anchors its label and its control to the same edges as
    // the rows around it, so a column of switches and value controls lines up.
    leftPadding: 0
    rightPadding: 0
    hoverEnabled: true
    readonly property bool dimmed: !enabled
    indicator: Rectangle {
        objectName: "switchTrack"
        implicitWidth: 52; implicitHeight: 32
        x: control.width-control.rightPadding-width; y: (control.height-height)/2
        radius: Theme.shapeLarge
        // SwitchTokens.Disabled*: a disabled track keeps the role it had,
        // onSurface when on and surfaceContainerHighest when off, at 12%, and
        // the off track's edge drops to onSurface at 12% with it.
        color: control.dimmed ? (control.checked ? Qt.rgba(Theme.text.r,Theme.text.g,Theme.text.b,Theme.disabledSurfaceOpacity)
                                                 : Qt.rgba(Theme.highest.r,Theme.highest.g,Theme.highest.b,Theme.disabledSurfaceOpacity))
             : control.checked ? Theme.primary : Theme.highest
        border.width: 1
        border.color: control.checked ? Theme.glassEdge : Theme.outline
        Behavior on color { ColorAnimation { duration: Theme.fast; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.fastEffectsCurve } }
        MFocusRing { objectName: "switchFocusRing"; targetRadius: parent.radius; visible: control.visualFocus }

        // Follow the pointer during a drag. On release the leading edge
        // settles first and the trailing edge catches up, stretching the thumb.
        property real head: control.visualPosition
        property real tail: control.visualPosition
        Behavior on head {
            enabled: app.motion && !control.down
            NumberAnimation { duration: Theme.springFastSpatialMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springFastSpatial }
        }
        Behavior on tail {
            enabled: app.motion && !control.down
            NumberAnimation { objectName: "switchThumbSpring"; duration: Theme.springSpatialMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springSpatial }
        }
        readonly property real stretch: app.motion ? Math.abs(head-tail)*20 : 0
        property real lift: app.motion && control.enabled ? (control.down ? 1 : control.hovered ? 0.32 : 0) : 0
        Behavior on lift { enabled: app.motion; NumberAnimation { duration: Theme.springFastSpatialMs; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.springFastSpatial } }
        Rectangle {
            id: thumb
            objectName: "switchHandle"
            anchors.verticalCenter: parent.verticalCenter
            x: 16 + 10*(parent.head+parent.tail) - width/2
            width: 26 + parent.stretch + 4*parent.lift
            height: 26 - 0.26*parent.stretch + 2*parent.lift
            radius: height/2
            opacity: control.dimmed ? Theme.disabledContentOpacity : 1
            border.color: "#50000000"
            gradient: Gradient {
                GradientStop { position: 0; color: "white" }
                GradientStop { position: 0.62; color: "#f6f7f9" }
                GradientStop { position: 1; color: "#dce0e5" }
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: height/2
                color: "transparent"
                border.color: "#cdffffff"
            }
        }
    }
    contentItem: SungText { id:label;opacity: control.dimmed ? Theme.disabledContentOpacity : 1;text: control.text;rightPadding:68;verticalAlignment:Text.AlignVCenter;wrapMode:Text.Wrap;font.pixelSize:Theme.bodyLarge }
    Loader {
        active: control.hint.length > 0
        sourceComponent: MRichTooltip {
            objectName: "settingHint"
            parent: control
            visible: control.hovered || control.activeFocus
            x: 0; y: control.height
            subhead: control.text
            supporting: control.hint
        }
    }
}
