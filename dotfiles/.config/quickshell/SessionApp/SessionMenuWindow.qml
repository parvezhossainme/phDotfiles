pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import qs.state
import qs.config
import "Dial.js" as Dial

// Ported from novae-dots/shell modules/session/Menu.qml (GPL-3.0).
// The session power menu: a dial in the top-right corner of the Kasumi bar, over a panel that
// covers the screen. From caelestia-powermenu by DevMagician543.
PanelWindow {
    id: root

    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: WlrLayershell.Ignore
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    screen: SessionMenuState.screen || Quickshell.screens[0]
    visible: motion.active || wanted
    onVisibleChanged: SessionMenuState.menuVisible = visible

    property bool wanted: SessionMenuState.opened
    property bool presenting: false
    property bool prepared: false
    property bool cursorReady: false
    property point openingPointer: Qt.point(0, 0)
    property int openGeneration: 0
    property int queryGeneration: -1
    property string pendingAction: ""

    readonly property point powerOrigin: Qt.point(SessionMenuState.buttonX, SessionMenuState.buttonY)
    readonly property bool flipDialX: powerOrigin.x > (SessionMenuState.screenWidth || width) / 2
    readonly property bool flipDialY: powerOrigin.y < (SessionMenuState.screenHeight || height) / 2

    readonly property var actionDefs: [
        {
            id: "lock",
            icon: "lock.svg",
            title: "Lock",
            description: "Locks the screen and leaves everything\nrunning behind it.",
            arg: "-l"
        },
        {
            id: "suspend",
            icon: "suspend.svg",
            title: "Sleep",
            description: "Keeps your session in memory and powers down\neverything else until you wake it.",
            arg: "-s"
        },
        {
            id: "logout",
            icon: "logout.svg",
            title: "Log out",
            description: "Ends your current session and closes all\nopen applications.",
            arg: "-e"
        },
        {
            id: "reboot",
            icon: "reboot.svg",
            title: "Reboot",
            description: "Terminates all running services and cleanly\nrestarts the system kernel and display manager.",
            arg: "-r"
        },
        {
            id: "shutdown",
            icon: "power.svg",
            title: "Shut down",
            description: "Closes all open applications and safely\npowers off the machine.",
            arg: "-p"
        }
    ]

    readonly property var actions: {
        const angles = Dial.anglesFor(root.actionDefs.length, root.flipDialY);
        return root.actionDefs.map((action, i) => Object.assign({
            angle: angles[i]
        }, action));
    }

    SessionPalette {
        id: palette
    }

    function requestCursor(): void {
        if (!root.wanted || cursorQuery.running)
            return;
        root.queryGeneration = root.openGeneration;
        cursorQuery.running = true;
    }

    function refreshGeometry(): void {
        if (root.wanted && root.cursorReady && !root.prepared)
            Qt.callLater(root.preparePointer);
    }

    function preparePointer(): void {
        if (!root.wanted || root.prepared || !root.cursorReady)
            return;
        const content = view.item;
        if (!content || content.width <= 0 || content.height <= 0) {
            Qt.callLater(root.preparePointer);
            return;
        }
        content.initializePointer(root.openingPointer.x, root.openingPointer.y);
        root.prepared = true;
        root.presenting = true;
        Qt.callLater(() => {
            if (view.item)
                view.item.forceActiveFocus();
        });
    }

    function activate(action: string): void {
        if (!root.wanted || !root.prepared || motion.animating || root.pendingAction !== "")
            return;
        root.pendingAction = action;
        SessionMenuState.close();
    }

    function execute(id: string): void {
        const action = root.actionDefs.find(a => a.id === id);
        if (!action)
            return;
        const script = Quickshell.env("HOME") + "/.config/phdotfiles/scripts/ph-power";
        Quickshell.execDetached(["bash", "-c", script + " " + action.arg]);
    }

    onWantedChanged: {
        openGeneration++;
        prepared = false;
        cursorReady = false;
        if (!wanted) {
            presenting = false;
            return;
        }
        pendingAction = "";
        palette.reload();
        requestCursor();
    }

    onWidthChanged: Qt.callLater(refreshGeometry)
    onHeightChanged: Qt.callLater(refreshGeometry)

    onPresentingChanged: if (presenting) {
        if (view.item)
            view.item.forceActiveFocus();
    }

    // A click outside the menu (or focus moving to another window) closes it.
    HyprlandFocusGrab {
        windows: [root]
        active: motion.active
        onCleared: if (SessionMenuState.opened)
            SessionMenuState.close()
    }

    MenuMotion {
        id: motion

        opened: root.presenting
        onClosed: {
            if (root.pendingAction !== "")
                executeAfterClose.restart();
        }
    }

    // Read where the pointer is, so the dial comes up already pointing at it.
    Process {
        id: cursorQuery

        command: ["hyprctl", "cursorpos", "-j"]
        stdout: StdioCollector {
            id: cursorOutput
        }
        onExited: exitCode => {
            if (!root.wanted)
                return;
            if (root.queryGeneration !== root.openGeneration) {
                Qt.callLater(root.requestCursor);
                return;
            }
            try {
                const position = JSON.parse(cursorOutput.text);
                if (exitCode !== 0 || !Number.isFinite(position.x) || !Number.isFinite(position.y))
                    throw new Error("Invalid cursor position");
                const monitor = Hyprland.monitorFor(root.screen);
                const ox = monitor ? monitor.x : 0;
                const oy = monitor ? monitor.y : 0;
                const lx = position.x - ox;
                const ly = position.y - oy;
                if (lx < 0 || ly < 0 || lx > root.width || ly > root.height)
                    throw new Error("Cursor is on another screen");
                root.openingPointer = Qt.point(lx, ly);
            } catch (e) {
                root.openingPointer = root.powerOrigin;
            }
            root.cursorReady = true;
            root.preparePointer();
        }
    }

    Loader {
        id: view

        anchors.fill: parent
        active: true
        onLoaded: Qt.callLater(root.refreshGeometry)

        sourceComponent: PowerView {
            actions: root.actions
            colours: palette
            baseColour: palette.surfaceContainerLowest
            panelColour: palette.surface
            panelEdgeColour: palette.surfaceContainerHigh
            panelOpacity: 1
            optionColour: palette.surfaceContainerHigh
            twelveHour: !Config.clock24h
            clockRunning: SessionMenuState.menuVisible
            fontFamily: palette.fontFamily
            railWidth: SessionMenuState.barHeight || 30
            borderThickness: 0
            borderRounding: 0
            horizontalBar: true
            handleScale: (SessionMenuState.buttonHeight || 30) / 54
            flipDialX: root.flipDialX
            flipDialY: root.flipDialY
            dialOrigin: root.powerOrigin
            dialExpansion: motion.expansion
            handleMorph: motion.expansion
            normalPowerFont: Qt.font({
                family: "JetBrainsMono Nerd Font Mono",
                pixelSize: 19,
                weight: Font.Bold
            })
            normalPowerColour: palette.error
            reveal: motion.panelReveal
            contentReveal: motion.contentReveal
            dialReveal: motion.dialReveal
            cornerReveal: motion.cornerReveal
            acceptingInput: SessionMenuState.opened && root.prepared && motion.expansion === 1 && !motion.animating
            trackingPointer: SessionMenuState.opened
            onDismissed: SessionMenuState.close()
            onActionRequested: action => root.activate(action)
        }
    }

    // Run the chosen action a frame after the menu has closed, so it isn't still
    // on screen behind the lock or in a snapshot.
    Timer {
        id: executeAfterClose

        interval: 16
        onTriggered: {
            const action = root.pendingAction;
            root.pendingAction = "";
            root.execute(action);
        }
    }

    IpcHandler {
        target: "session"

        function toggle(): void {
            if (SessionMenuState.opened) {
                SessionMenuState.close();
                return;
            }
            const screen = SessionMenuState.screen || Quickshell.screens[0];
            const w = screen ? screen.width : root.width;
            const h = screen ? screen.height : root.height;
            const x = SessionMenuState.buttonX > 0 ? SessionMenuState.buttonX : w - 24;
            const y = SessionMenuState.buttonY > 0 ? SessionMenuState.buttonY : 17;
            SessionMenuState.open(screen, x, y, SessionMenuState.buttonWidth || 30, SessionMenuState.buttonHeight || 30, SessionMenuState.barHeight || 30);
        }
        function open(): void {
            if (!SessionMenuState.opened)
                toggle();
        }
        function close(): void {
            SessionMenuState.close();
        }
    }
}
