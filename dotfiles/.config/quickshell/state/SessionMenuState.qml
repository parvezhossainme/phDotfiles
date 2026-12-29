pragma Singleton
import QtQuick
import Quickshell

// Shared state between the Kasumi bar's power button and the session menu overlay.
Singleton {
    id: root

    property bool opened: false
    property bool menuVisible: false
    property var screen: null
    property real buttonX: 0
    property real buttonY: 0
    property real buttonWidth: 30
    property real buttonHeight: 30
    property real barHeight: 30
    property real screenWidth: 0
    property real screenHeight: 0

    function open(screen, x, y, w, h, barHeight) {
        root.screen = screen;
        root.screenWidth = screen ? screen.width : 0;
        root.screenHeight = screen ? screen.height : 0;
        root.buttonX = x;
        root.buttonY = y;
        root.buttonWidth = w;
        root.buttonHeight = h;
        root.barHeight = barHeight;
        root.opened = true;
    }

    function close() {
        root.opened = false;
    }

    function toggle(screen, x, y, w, h, barHeight) {
        if (root.opened)
            root.close();
        else
            root.open(screen, x, y, w, h, barHeight);
    }
}
