import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.config

// Per-output lock screen. The background is a reduced-resolution, GPU-blurred
// capture of the screen at lock time (falling back to the cached blurred
// wallpaper), with a dark scrim and a centred clock / date / avatar /
// password field. Ported in spirit from novae-dots/shell modules/lock.
WlSessionLockSurface {
    id: root

    required property var lock
    required property var controller

    color: "transparent"

    readonly property string home: Quickshell.env("HOME")
    readonly property bool captureReady: (captureLoader.item as ScreencopyView)?.hasContent ?? false
    readonly property bool busy: controller.authenticating || controller.errorMessage !== "" || unlockAnim.running || introAnim.running

    property date now: new Date()
    property bool idleHidden: false
    property real lastX: -1
    property real lastY: -1

    function noteActivity(): void {
        if (idleHidden)
            idleHidden = false;
        if (root.visible && !busy)
            idleTimer.restart();
        else
            idleTimer.stop();
    }

    function startIntro(): void {
        if (introAnim.running || unlockAnim.running)
            return;
        idleHidden = false;
        introAnim.restart();
    }

    onBusyChanged: {
        if (busy)
            idleTimer.stop();
        else if (root.visible)
            idleTimer.restart();
    }

    Component.onCompleted: {
        now = new Date();
        keyScope.forceActiveFocus();
        startIntro();
    }

    Connections {
        target: root.lock
        function onLockedChanged(): void {
            if (root.lock.locked)
                root.startIntro();
        }
    }

    Connections {
        target: root.controller
        function onUnlockPulseChanged(): void {
            unlockAnim.restart();
        }
        function onErrorPulseChanged(): void {
            shakeAnim.restart();
            root.noteActivity();
        }
        function onAuthenticatingChanged(): void {
            root.noteActivity();
        }
        function onErrorMessageChanged(): void {
            root.noteActivity();
        }
    }

    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.now = new Date()
    }

    Timer {
        id: idleTimer
        interval: 30000
        repeat: false
        onTriggered: if (!root.busy)
            root.idleHidden = true
    }

    FocusScope {
        id: keyScope
        anchors.fill: parent
        focus: true

        Keys.onPressed: event => {
            root.noteActivity();
            if (root.controller.authenticating)
                return;
            const ctrl = (event.modifiers & Qt.ControlModifier) !== 0;
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                root.controller.submit();
                event.accepted = true;
            } else if (ctrl && (event.key === Qt.Key_U || event.key === Qt.Key_Backspace)) {
                root.controller.clearBuffer();
                event.accepted = true;
            } else if (event.key === Qt.Key_Backspace) {
                root.controller.backspace();
                event.accepted = true;
            } else if (event.text && /^[^\x00-\x1F\x7F-\x9F]+$/.test(event.text)) {
                root.controller.typeText(event.text);
                event.accepted = true;
            }
        }
    }

    Item {
        id: stage
        anchors.fill: parent
        opacity: 0

        HoverHandler {
            id: activityHover
            onPointChanged: {
                const pos = activityHover.point.position;
                if (pos.x === root.lastX && pos.y === root.lastY)
                    return;
                root.lastX = pos.x;
                root.lastY = pos.y;
                root.noteActivity();
            }
        }

        HoverHandler {
            enabled: root.idleHidden
            cursorShape: Qt.BlankCursor
        }

        // Cheap blurred backdrop: the capture and wallpaper are rendered at
        // 0.25x into a half-float layer and blurred there, then scaled up.
        Item {
            id: background
            anchors.fill: parent

            readonly property real layerScale: 0.25
            layer.enabled: true
            layer.smooth: true
            layer.format: ShaderEffectSource.RGBA16F
            layer.textureSize: Qt.size(Math.max(1, Math.round(width * layerScale)), Math.max(1, Math.round(height * layerScale)))
            layer.effect: MultiEffect {
                autoPaddingEnabled: false
                blurEnabled: true
                blurMax: 64
                blurMultiplier: 1
            }

            Loader {
                id: captureLoader
                anchors.fill: parent
                active: !!root.screen
                sourceComponent: captureComponent
            }

            Image {
                anchors.fill: parent
                source: "file://" + root.home + "/.cache/phdotfiles/hyprland/blurred_wallpaper.png"
                fillMode: Image.PreserveAspectCrop
                visible: !root.captureReady
            }
        }

        Component {
            id: captureComponent
            ScreencopyView {
                captureSource: root.screen
                live: false
                paintCursor: false
                anchors.fill: parent
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "black"
            opacity: 0.35
        }

        Item {
            id: unlockRoot
            anchors.fill: parent

            Item {
                id: contentRoot
                anchors.fill: parent
                opacity: root.idleHidden ? 0 : 1
                scale: root.idleHidden ? 0.98 : 1

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.animSlow
                        easing.type: Easing.OutCubic
                    }
                }
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.animSlow
                        easing.type: Easing.OutCubic
                    }
                }

                Item {
                    id: uiLayer
                    anchors.fill: parent
                    opacity: 0
                    scale: 0.94

                    Column {
                        anchors.centerIn: parent
                        width: 360
                        spacing: 12

                        // Avatar
                        Item {
                            width: parent.width
                            height: 108

                            Rectangle {
                                anchors.centerIn: parent
                                width: 104
                                height: 104
                                radius: width / 2
                                color: Theme.surface
                                border.width: 2
                                border.color: Theme.accent
                                visible: avatarImage.status !== Image.Ready
                                Text {
                                    anchors.centerIn: parent
                                    text: "󰀄"
                                    color: Theme.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 46
                                }
                            }

                            Image {
                                id: avatarImage
                                anchors.centerIn: parent
                                width: 104
                                height: 104
                                source: "file://" + root.home + "/Pictures/phme.dev.jpg"
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: false
                            }

                            Rectangle {
                                id: avatarMask
                                anchors.centerIn: parent
                                width: 104
                                height: 104
                                radius: width / 2
                                color: "white"
                                visible: false
                                layer.enabled: true
                            }

                            MultiEffect {
                                anchors.fill: avatarMask
                                source: avatarImage
                                maskEnabled: true
                                maskSource: avatarMask
                                visible: avatarImage.status === Image.Ready
                            }

                            Rectangle {
                                anchors.fill: avatarMask
                                radius: width / 2
                                color: "transparent"
                                border.width: 2
                                border.color: Theme.accent
                                visible: avatarImage.status === Image.Ready
                            }
                        }

                        // Clock and date
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: Config.clock24h ? Qt.formatDateTime(root.now, "HH:mm") : Qt.formatDateTime(root.now, "h:mm AP")
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: 84
                            font.weight: Theme.fontWeightBold
                        }

                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: Qt.formatDateTime(root.now, "dddd, d MMMM")
                            color: Theme.subtext
                            font.family: Theme.fontFamily
                            font.pixelSize: 18
                        }

                        Item {
                            width: parent.width
                            height: 16
                        }

                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: Quickshell.env("USER")
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: 18
                            font.weight: Theme.fontWeightBold
                        }

                        Item {
                            width: parent.width
                            height: 4
                        }

                        // Password field
                        Item {
                            width: parent.width
                            height: 54

                            Rectangle {
                                id: passwordField
                                anchors.centerIn: parent
                                width: 340
                                height: 54
                                radius: height / 2
                                color: Theme.surface
                                border.width: 1
                                border.color: root.controller.authenticating ? Theme.accent : (root.controller.errorMessage !== "" ? Theme.error : Theme.outline)

                                transform: Translate {
                                    id: fieldShift
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: root.controller.passwordBuffer.length > 0
                                    text: "●".repeat(root.controller.passwordBuffer.length)
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 16
                                    font.letterSpacing: 4
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: root.controller.passwordBuffer.length === 0
                                    text: "Enter your password"
                                    color: Theme.subtext
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 16
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            height: 22
                            text: root.controller.authenticating ? "Authenticating…" : root.controller.errorMessage
                            color: root.controller.errorMessage !== "" ? Theme.error : Theme.subtext
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                        }
                    }
                }

                // Intro lock-icon tile
                Rectangle {
                    id: lockTile
                    anchors.centerIn: parent
                    width: 96
                    height: 96
                    radius: 28
                    color: Theme.surface
                    opacity: 0
                    scale: 0.4

                    Text {
                        anchors.centerIn: parent
                        text: "󰌾"
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: 46
                    }
                }
            }
        }

        // Clicking anywhere re-focuses the keyboard and counts as activity.
        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.noteActivity();
                keyScope.forceActiveFocus();
            }
        }
    }

    SequentialAnimation {
        id: introAnim

        onFinished: {
            keyScope.forceActiveFocus();
            root.noteActivity();
        }

        ParallelAnimation {
            NumberAnimation {
                target: stage
                property: "opacity"
                from: 0
                to: 1
                duration: Theme.animSlow
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: lockTile
                property: "opacity"
                from: 0
                to: 1
                duration: 160
            }
            NumberAnimation {
                target: lockTile
                property: "scale"
                from: 0.4
                to: 1
                duration: 320
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
            NumberAnimation {
                target: lockTile
                property: "rotation"
                from: -90
                to: 0
                duration: 420
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }

        ParallelAnimation {
            NumberAnimation {
                target: lockTile
                property: "opacity"
                to: 0
                duration: 200
            }
            NumberAnimation {
                target: lockTile
                property: "scale"
                to: 1.5
                duration: 240
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                target: uiLayer
                property: "opacity"
                from: 0
                to: 1
                duration: 260
            }
            NumberAnimation {
                target: uiLayer
                property: "scale"
                from: 0.94
                to: 1
                duration: 300
                easing.type: Easing.OutCubic
            }
        }
    }

    ParallelAnimation {
        id: unlockAnim

        onFinished: root.controller.finishUnlock()

        NumberAnimation {
            target: uiLayer
            property: "opacity"
            to: 0
            duration: 200
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: uiLayer
            property: "scale"
            to: 1.04
            duration: 240
        }
        NumberAnimation {
            target: stage
            property: "opacity"
            to: 0
            duration: 260
        }
    }

    SequentialAnimation {
        id: shakeAnim

        NumberAnimation {
            target: fieldShift
            property: "x"
            to: -10
            duration: 50
        }
        NumberAnimation {
            target: fieldShift
            property: "x"
            to: 10
            duration: 70
        }
        NumberAnimation {
            target: fieldShift
            property: "x"
            to: -6
            duration: 60
        }
        NumberAnimation {
            target: fieldShift
            property: "x"
            to: 6
            duration: 60
        }
        NumberAnimation {
            target: fieldShift
            property: "x"
            to: 0
            duration: 50
        }
    }
}
