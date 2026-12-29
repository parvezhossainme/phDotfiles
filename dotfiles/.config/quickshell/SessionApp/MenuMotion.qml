import QtQuick
import qs.theme

// Ported from novae-dots/shell modules/session/MenuMotion.qml (GPL-3.0).
// How far open the session menu is. From caelestia-powermenu by DevMagician543.
Item {
    id: root

    property bool opened: false
    property real panelReveal: 0
    property real contentReveal: 0
    property real dialReveal: 0
    property real spatialReveal: 0
    readonly property real expansion: Math.max(0, Math.min(1, spatialReveal))
    readonly property real cornerReveal: Math.max(0, spatialReveal)
    property bool initialized: false
    readonly property bool animating: enter.running || leave.running
    readonly property bool active: opened || animating || panelReveal > 0 || cornerReveal > 0 || dialReveal > 0

    signal closed

    function transition(): void {
        if (opened) {
            leave.stop();
            enter.restart();
        } else {
            enter.stop();
            leave.restart();
        }
    }

    visible: false
    onOpenedChanged: if (initialized)
        transition()
    Component.onCompleted: {
        initialized = true;
        if (opened)
            transition();
    }

    ParallelAnimation {
        id: enter

        NumberAnimation {
            property: "panelReveal"
            target: root
            to: 1
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            property: "contentReveal"
            target: root
            to: 1
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            property: "dialReveal"
            target: root
            to: 1
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            property: "spatialReveal"
            target: root
            to: 1
            duration: Theme.animPanel
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveEmphasized
        }
    }

    ParallelAnimation {
        id: leave

        // Like the tray popout's surface, the corner must remain visible while
        // its spatial viewport retracts. Only unload it once that is finished.
        onFinished: {
            if (!root.opened) {
                root.dialReveal = 0;
                root.closed();
            }
        }

        NumberAnimation {
            property: "panelReveal"
            target: root
            to: 0
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            property: "contentReveal"
            target: root
            to: 0
            duration: Theme.animNormal
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            property: "spatialReveal"
            target: root
            to: 0
            duration: Theme.animPanel
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveEmphasized
        }
    }
}
