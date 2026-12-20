import QtQuick
import QtQuick.Controls
Slider {
    id: s
    readonly property bool handlesArrowKeys: true
    objectName: "seekBar"
    stepSize: volumeMode ? app.volumeStep/100 : 5000
    // Keep the full slider interactive independently of its painted rail.
    implicitHeight: 44
    property bool volumeMode: false
    property color inactiveColor: Theme.sliderQuiet(Theme.dark ? 0.47 : 0.55)
    readonly property real thumbWidth: volumeMode ? 14 : 18
    readonly property real thumbCenter: visualPosition * (availableWidth - thumbWidth) + thumbWidth/2
    readonly property real trackHeight: volumeMode ? 5 : 6
    wheelEnabled: volumeMode
    from: 0; to: volumeMode ? 1 : Math.max(1,app.duration)
    value: volumeMode ? app.volume : fineSeeking ? fineValue : app.position
    enabled: volumeMode || app.duration>0
    onMoved: { if(volumeMode) app.volume=value; else app.seek(value); }
    Accessible.name: volumeMode ? "Volume" : "Playback position"
    property bool fineSeeking:false
    property real fineValue:0
    readonly property bool interacting:pressed || fineSeeking
    Accessible.description: volumeMode?"Volume":"Hold Shift and drag for precise seeking. Shift and arrow keys seek by 100 milliseconds."
    Keys.onLeftPressed:event=>{if(!volumeMode && (event.modifiers&Qt.ShiftModifier)){app.seek(app.position-100);event.accepted=true;}else event.accepted=false;}
    Keys.onRightPressed:event=>{if(!volumeMode && (event.modifiers&Qt.ShiftModifier)){app.seek(app.position+100);event.accepted=true;}else event.accepted=false;}
    Keys.onEscapePressed:event=>{if(fineSeeking){fineSeeking=false;event.accepted=true;}else event.accepted=false;}
    MouseArea {anchors.fill:parent;enabled:!s.volumeMode && s.enabled;acceptedButtons:Qt.LeftButton
        property real anchorX:0;property real anchorValue:0
        onPressed:mouse=>{if(!(mouse.modifiers&Qt.ShiftModifier)){mouse.accepted=false;return;}anchorX=mouse.x;anchorValue=app.position;s.fineValue=anchorValue;s.fineSeeking=true;s.forceActiveFocus();}
        onPositionChanged:mouse=>{if(s.fineSeeking)s.fineValue=Math.max(s.from,Math.min(s.to,anchorValue+(mouse.x-anchorX)*(s.to-s.from)/Math.max(1,s.availableWidth)*0.1));}
        onReleased:{if(s.fineSeeking){app.seek(Math.round(s.fineValue));s.fineSeeking=false;}}
        onCanceled:s.fineSeeking=false
    }
    MTooltip {visible:s.volumeMode&&s.hovered;text:Math.round(app.volume*100)+"%";delay:180}
    hoverEnabled: true
    HoverHandler { id: seekHover }
    // Seeking by wheel goes straight to playback: assigning the slider's value
    // here would replace the binding that keeps it following the track.
    WheelHandler {
        enabled: !s.volumeMode && s.enabled && app.duration>0
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property real carried: 0
        onWheel: event=>{
            const ticks=(event.angleDelta.y||event.angleDelta.x)/120;
            carried+=ticks;
            const whole=carried>0?Math.floor(carried):Math.ceil(carried);
            if(!whole)return;
            carried-=whole;
            app.seek(Math.max(0,Math.min(app.duration,app.position+whole*5000)));
        }
    }
    readonly property real previewValue: (interacting || (visualFocus && !seekHover.hovered)) ? value : from+(to-from)*Math.max(0,Math.min(1,(seekHover.point.position.x-leftPadding-thumbWidth/2)/Math.max(1,availableWidth-thumbWidth)))
    property real previewClearance: 12
    property bool showLyricPreview: true
    readonly property string previewLine: {app.lyricLines;app.lyricOffset;return !volumeMode && showLyricPreview && (seekHover.hovered || interacting || visualFocus)?app.previewLyric(previewValue):"";}
    ToolTip {
        objectName: "seekPreview"; visible: !s.volumeMode && s.enabled && s.visible && (seekHover.hovered || s.interacting || s.visualFocus)
        delay: s.interacting || s.visualFocus ? 0 : 180; timeout: -1
        x: Math.max(0,Math.min(s.width-width, ((s.interacting || (s.visualFocus && !seekHover.hovered))?s.thumbCenter:seekHover.point.position.x)-width/2))
        y: -height-s.previewClearance
        width: s.previewLine ? Math.min(336, Math.max(144, s.width)) : 88
        horizontalPadding: s.previewLine ? 20 : 12
        verticalPadding: s.previewLine ? 14 : 10
        contentItem: Column {
            spacing: 6
            SungText { width: parent.width; text: app.formatTime(s.previewValue); color: Theme.inverseSurfaceText; font.pixelSize: Theme.labelLarge; labelRole: true; horizontalAlignment: Text.AlignHCenter }
            SungText { width: parent.width; visible: !!s.previewLine; text: s.previewLine; color: Theme.inverseSurfaceText; font.pixelSize: Theme.bodyMedium; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter }
        }
        background: Rectangle { objectName: "seekPreviewContainer"; color: Theme.inverseSurface; radius: s.previewLine ? Theme.shapeLarge : Theme.shapeFull(height) }
    }
    background: Item {
        id: track
        x: s.leftPadding; y: s.topPadding+(s.availableHeight-height)/2
        width: s.availableWidth; height: s.trackHeight
        Rectangle {
            objectName: "seekInactiveTrack"
            anchors.fill: parent
            radius: height/2
            color: s.enabled ? s.inactiveColor : Theme.sliderQuiet(Theme.disabledTrackOpacity)
        }
        Rectangle {
            objectName: "seekActiveTrack"
            width: s.mirrored ? parent.width-s.thumbCenter : s.thumbCenter
            x: s.mirrored ? s.thumbCenter : 0
            height: parent.height
            radius: height/2
            color: s.enabled ? Theme.primary : Theme.sliderQuiet(Theme.disabledContentOpacity)
        }
    }
    handle: Item {
        width: s.thumbWidth; height: width
        x: s.leftPadding + s.thumbCenter - width/2
        y: s.topPadding + (s.availableHeight-height)/2
        Rectangle {
            objectName: "seekHandle"
            anchors.fill: parent
            radius: width/2
            color: s.enabled ? Theme.primary : Theme.muted
            border.width: 2
            border.color: Theme.surface
            scale: s.interacting ? 1.25 : s.hovered ? 1.12 : 1
            Behavior on scale { enabled: app.motion; NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic } }
        }
        MFocusRing {
            objectName: "sliderFocusRing"
            targetRadius: parent.width/2
            visible: s.visualFocus
        }
    }
}
