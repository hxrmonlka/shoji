import QtQuick
import qs.Commons

MouseArea {
    id: root

    property bool scrollable: false
    property real pressedScale: 0.92
    readonly property real press: pressSpring.value

    signal scrolled(real dy)

    cursorShape: Qt.PointingHandCursor
    onWheel: wheel => {
        if (!scrollable) {
            wheel.accepted = false;
            return;
        }
        scrolled(wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x);
        wheel.accepted = true;
    }

    Spring {
        id: pressSpring

        target: root.pressed ? root.pressedScale : 1
        token: Motion.spatialFast
        epsilon: 0.001
    }
}
