pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import qs.config
import "Dial.js" as Dial

// Ported from novae-dots/shell modules/session/PowerView.qml (GPL-3.0).
// The session menu itself: the panel, clock, the selected action and the dial, and the pointer and
// keys that work it. From caelestia-powermenu by DevMagician543.
// Adapted for phDotfiles: colours come from a supplied palette, icons use the bundled SVGs, and the
// fonts are the repo's Fira Sans / Nerd Font instead of Google Sans Flex / Material Symbols.
Item {
    id: root

    // [{ id, icon, title, description, angle }], angles from Dial.anglesFor
    required property var actions
    required property var colours
    property real reveal: 1
    property real contentReveal: 1
    property real dialReveal: contentReveal
    property real cornerReveal: 1
    property real dialExpansion: 1
    property real handleMorph: Math.max(0, Math.min(1, cornerReveal))
    property font normalPowerFont: Qt.font({
        family: "JetBrainsMono Nerd Font Mono",
        pixelSize: 19,
        weight: Font.Bold
    })
    property color normalPowerColour: colours.error
    property bool acceptingInput: true
    property bool trackingPointer: acceptingInput
    property bool pointerInitialized: false
    property bool initializingPointer: false
    property int selected: -1
    property real angle: 0
    property bool dragging: false
    property bool clockRunning: true
    property date now: new Date()
    readonly property real unit: Math.min(width / 1920, height / 1200)
    property bool horizontalBar: false
    property bool flipDialX: false
    property bool flipDialY: false
    readonly property real logicalCenterX: flipDialX ? width - centerX : centerX
    readonly property real logicalCenterY: flipDialY ? height - centerY : centerY
    property real railWidth: 30
    property real borderThickness: 0
    property real borderRounding: 0
    property point dialOrigin: Qt.point(28 * unit, height - 32 * unit)
    readonly property real centerX: dialOrigin.x
    readonly property real centerY: dialOrigin.y
    property real handleScale: Math.min(unit, Math.max(1, railWidth - 4) / 54)
    readonly property bool danger: action?.id === "shutdown"
    readonly property color accent: danger ? colours.error : colours.primary
    readonly property color accentForeground: danger ? colours.errorText : colours.primaryText
    property color baseColour: colours.surfaceContainerLowest
    property color panelColour: colours.surface
    property color panelEdgeColour: colours.surfaceContainerHigh
    // Below 1 what is behind it shows through, for the compositor to blur
    property real panelOpacity: 1
    property color optionColour: colours.surfaceContainerHigh
    property real appearanceProgress: 0
    readonly property color outlineColour: colours.outlineVariant
    property color glowColor: accent
    property color displayAccent: accent
    property color displayForeground: accentForeground
    readonly property color foreground: colours.text
    readonly property var action: selected >= 0 ? actions[selected] ?? null : null
    property string fontFamily: "Fira Sans Semibold"
    property bool twelveHour: !Config.clock24h

    signal dismissed
    signal actionRequested(string action)

    function reset(): void {
        selected = -1;
        angle = 0;
        dragging = false;
        pointerInitialized = false;
        now = new Date();
        if (visible && root.clockRunning)
            forceActiveFocus();
    }

    function initializePointer(x: real, y: real): void {
        initializingPointer = true;
        reset();
        updatePointer(x, y);
        pointerInitialized = true;
        details.show(selected, false);
        initializingPointer = false;
    }

    function updatePointer(x: real, y: real): void {
        const dx = (x - centerX) * (flipDialX ? -1 : 1), dy = (y - centerY) * (flipDialY ? -1 : 1);
        const distance = Math.sqrt(dx * dx + dy * dy) / unit;
        selected = Dial.selectionAt(actions, dx, dy, unit);
        angle = distance < 64 ? 0 : Math.max(0, Math.min(90, Dial.angleAt(dx, dy)));
    }

    function step(direction: int): void {
        const count = actions.length;
        if (count === 0)
            return;
        selected = selected < 0 ? (direction > 0 ? 0 : count - 1) : (selected + direction + count) % count;
        angle = actions[selected].angle;
    }

    function activate(): void {
        if (action)
            actionRequested(action.id);
    }

    focus: visible
    onVisibleChanged: if (visible && root.clockRunning)
        forceActiveFocus()
    Component.onCompleted: reset()

    Keys.onEscapePressed: {
        root.dragging = false;
        root.dismissed();
    }
    Keys.onReturnPressed: if (root.acceptingInput)
        root.activate()
    Keys.onEnterPressed: if (root.acceptingInput)
        root.activate()
    Keys.onPressed: event => {
        const next = [Qt.Key_Right, Qt.Key_Down, Qt.Key_Tab, Qt.Key_J, Qt.Key_L].includes(event.key);
        const previous = [Qt.Key_Left, Qt.Key_Up, Qt.Key_Backtab, Qt.Key_K, Qt.Key_H].includes(event.key);
        if (next || previous) {
            root.step(next ? 1 : -1);
            event.accepted = true;
        }
    }

    Behavior on glowColor {
        enabled: !root.initializingPointer

        ColorAnimation {
            duration: 180
        }
    }

    Behavior on displayAccent {
        enabled: !root.initializingPointer

        ColorAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Behavior on displayForeground {
        enabled: !root.initializingPointer

        ColorAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Timer {
        interval: 1000
        running: root.visible && root.clockRunning
        repeat: true
        onTriggered: root.now = new Date()
    }

    // This disc outlives the panel crossfade. The desktop returns around the
    // shrinking cutout, as in the reference, instead of the whole window fading.
    Rectangle {
        width: 526 * root.unit
        height: width
        x: root.centerX - width / 2
        y: root.centerY - height / 2
        radius: width / 2
        color: root.baseColour
        antialiasing: true
        scale: root.cornerReveal
        transformOrigin: Item.Center
    }

    Item {
        id: surface

        objectName: "powerMenuSurface"
        anchors.fill: parent
        opacity: root.reveal
        // Only allocate the fullscreen compositing layer while fading. Once
        // open, action animations can render directly without this extra pass.
        layer.enabled: root.reveal > 0 && root.reveal < 1

        Rectangle {
            anchors.fill: parent
            color: root.baseColour
            opacity: 1 - root.appearanceProgress
            visible: root.panelOpacity === 1
        }

        PowerBackdrop {
            anchors.fill: parent
            transform: Scale {
                origin.x: root.width / 2
                origin.y: root.height / 2
                xScale: root.flipDialX ? -1 : 1
                yScale: root.flipDialY ? -1 : 1
            }
            unit: root.unit
            centerX: root.logicalCenterX
            centerY: root.logicalCenterY
            railWidth: root.railWidth
            borderThickness: root.borderThickness
            borderRounding: root.borderRounding
            horizontalBar: root.horizontalBar
            cornerReveal: root.cornerReveal
            panelColour: Qt.alpha(root.panelColour, root.panelOpacity)
            panelEdgeColour: Qt.alpha(root.panelEdgeColour, root.panelOpacity)
            frameColour: root.panelOpacity < 1 ? root.baseColour : "transparent"
            outlineColour: root.outlineColour
            glowColour: root.glowColor
        }

        // A fixed reference-sized canvas keeps the proportions on other monitors.
        Item {
            width: root.width / root.unit
            height: root.height / root.unit
            scale: root.unit
            transformOrigin: Item.TopLeft

            Item {
                id: clock

                objectName: "powerMenuClock"
                x: parent.width / 2 - width / 2
                y: parent.height * 0.1083
                width: timeRow.implicitWidth
                height: 220
                opacity: root.contentReveal

                Row {
                    id: timeRow

                    spacing: 8

                    Text {
                        text: root.twelveHour ? Qt.formatDateTime(root.now, "hh") : Qt.formatDateTime(root.now, "HH")
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: 190
                        font.weight: Font.DemiBold
                    }

                    Text {
                        y: -20
                        text: ":"
                        color: root.colours.primary
                        font.family: root.fontFamily
                        font.pixelSize: 190
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: Qt.formatDateTime(root.now, "mm")
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: 190
                        font.weight: Font.DemiBold
                    }

                    Text {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 32
                        visible: root.twelveHour
                        text: Qt.formatDateTime(root.now, "ap")
                        color: root.colours.primary
                        font.family: root.fontFamily
                        font.pixelSize: 48
                        font.weight: Font.DemiBold
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.32
                opacity: root.contentReveal

                Text {
                    text: Qt.formatDateTime(root.now, "dddd")
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: 34
                    font.weight: Font.DemiBold
                }

                Text {
                    text: " · " + Qt.formatDateTime(root.now, "MMMM d")
                    color: root.colours.textVariant
                    font.family: root.fontFamily
                    font.pixelSize: 34
                }
            }

            ActionDetails {
                id: details

                objectName: "powerMenuDetails"
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.401
                width: 620
                height: implicitHeight
                opacity: root.contentReveal
                actions: root.actions
                colours: root.colours
                fontFamily: root.fontFamily
                selected: root.selected
                immediate: root.initializingPointer || !root.visible
                dragging: root.dragging
            }
        }
    }

    // Only this local viewport uses the tray-popout slide and deformation.
    // The clock and fullscreen surface above have no spatial transform.
    Item {
        id: dialViewport

        readonly property real fullWidth: root.logicalCenterX + 450 * root.unit
        // Expanded labels extend past the old 390px top edge, especially the
        // almost-vertical Logout pill. Match the horizontal radial allowance.
        readonly property real fullY: Math.max(0, root.logicalCenterY - 450 * root.unit)
        readonly property real fullHeight: root.height - fullY

        objectName: "powerMenuDialPopout"
        x: root.flipDialX ? root.width : 0
        y: root.flipDialY ? height : root.height - height
        transform: Scale {
            xScale: root.flipDialX ? -1 : 1
            yScale: root.flipDialY ? -1 : 1
        }
        width: fullWidth * root.dialExpansion
        height: fullHeight * root.dialExpansion
        clip: true
        opacity: root.dialReveal

        Item {
            objectName: "powerMenuDialSlide"
            x: -(dialViewport.fullWidth + 5 * root.unit) * (1 - root.dialExpansion)
            y: 5 * root.unit * (1 - root.dialExpansion)
            width: dialViewport.fullWidth
            height: dialViewport.fullHeight

            PowerDial {
                actions: root.actions
                colours: root.colours
                renderScale: root.unit
                width: parent.width / root.unit
                height: parent.height / root.unit
                scale: root.unit
                transformOrigin: Item.TopLeft
                centerX: root.logicalCenterX / root.unit
                centerY: (root.logicalCenterY - dialViewport.fullY) / root.unit
                flipTextX: root.flipDialX
                flipTextY: root.flipDialY
                selected: root.selected
                angle: root.angle
                accent: root.displayAccent
                accentForeground: root.displayForeground
                optionColour: root.optionColour
                immediate: root.initializingPointer
                fontFamily: root.fontFamily
                reveal: root.dialReveal
            }
        }
    }

    // The handle is anchored to the real taskbar button, outside the dial's
    // sliding, clipping and deformation hierarchy.
    Item {
        objectName: "powerMenuPowerAnchor"
        x: root.centerX - 27 * root.handleScale
        y: root.centerY - 27 * root.handleScale
        width: 54
        height: 54
        scale: root.handleScale
        transformOrigin: Item.TopLeft
        opacity: 1

        PowerFlower {
            objectName: "powerMenuPowerFlower"
            anchors.fill: parent
            scale: 0.5 + root.handleMorph * 0.5
            opacity: root.handleMorph
            transformOrigin: Item.Center
            colour: root.displayAccent
        }

        Text {
            id: normalGlyph

            objectName: "powerMenuNormalPowerGlyph"
            anchors.centerIn: parent
            text: "󰐥"
            font: root.normalPowerFont
            color: root.normalPowerColour
            scale: 1 / root.handleScale
            transformOrigin: Item.Center
            opacity: 1 - root.handleMorph
        }

        Image {
            id: actionGlyph

            objectName: "powerMenuMaterialPowerGlyph"
            anchors.centerIn: parent
            source: "../shared/icons/" + (root.action ? root.action.icon : "power.svg")
            sourceSize.width: 29
            sourceSize.height: 29
            width: 29
            height: 29
            fillMode: Image.PreserveAspectFit
            scale: 0.7 + root.handleMorph * 0.3
            transformOrigin: Item.Center
            opacity: root.handleMorph
            layer.enabled: true
            layer.effect: MultiEffect {
                colorization: 1.0
                colorizationColor: root.displayForeground
            }
        }
    }

    MouseArea {
        id: pointer

        property bool entering: false
        // Pressed on the power button and not moved off it yet. Letting go closes the menu,
        // so the button that opened it closes it too; dragging out and back still only cancels
        property bool tapping: false

        function onButton(x: real, y: real): bool {
            return Math.hypot(x - root.centerX, y - root.centerY) < 64 * root.unit;
        }

        anchors.fill: parent
        enabled: root.trackingPointer
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true
        preventStealing: true
        cursorShape: root.dragging || root.selected >= 0 || onButton(mouseX, mouseY) ? Qt.PointingHandCursor : Qt.ArrowCursor

        onEntered: {
            entering = true;
            Qt.callLater(() => entering = false);
            if (root.acceptingInput || !root.pointerInitialized)
                root.updatePointer(mouseX, mouseY);
        }
        onExited: {
            if (root.acceptingInput && !root.dragging) {
                root.selected = -1;
                root.angle = 0;
            }
        }

        onPressed: mouse => {
            if (!root.acceptingInput)
                return;
            if (mouse.button === Qt.RightButton) {
                root.dragging = false;
                root.dismissed();
                return;
            }
            root.updatePointer(mouse.x, mouse.y);
            tapping = onButton(mouse.x, mouse.y);
            root.dragging = root.selected >= 0 || tapping;
            if (!root.dragging)
                root.dismissed();
        }
        onPositionChanged: mouse => {
            if (!onButton(mouse.x, mouse.y))
                tapping = false;
            if (!entering)
                root.updatePointer(mouse.x, mouse.y);
        }
        onReleased: mouse => {
            if (!root.acceptingInput) {
                root.dragging = false;
                return;
            }
            if (!root.dragging)
                return;
            root.updatePointer(mouse.x, mouse.y);
            root.dragging = false;
            if (tapping && onButton(mouse.x, mouse.y))
                root.dismissed();
            else
                root.activate();
        }
        onCanceled: {
            tapping = false;
            root.dragging = false;
            if (root.acceptingInput)
                root.selected = -1;
        }
        onWheel: wheel => wheel.accepted = true
    }
}
