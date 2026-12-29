import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components
import qs.state

// Rightmost power button, matching Waybar's custom/exit action.
// Ported from novae-dots/shell modules/bar/components/Power.qml: opens the
// animated session power dial on the Kasumi bar.
BarPill {
    id: root

    property var barScreen: null
    property var barWindow: null

    interactive: true
    spacing: 0
    hPadding: 10
    tooltip: I18n.tr("binds.action.power")
    onClicked: {
        const p = root.mapToItem(null, root.width / 2, root.height / 2);
        // The bar is a layer surface inset from the screen edges by the side
        // frames' exclusive zones, while the session overlay covers the whole
        // screen. Convert the button centre to screen-relative coordinates.
        const screenW = root.barScreen ? root.barScreen.width : (root.barWindow ? root.barWindow.width : 0);
        const insetX = root.barWindow ? Math.max(0, (screenW - root.barWindow.width) / 2) : 0;
        SessionMenuState.toggle(root.barScreen, p.x + insetX, p.y + Theme.barTopGap, root.width, root.height, Theme.barHeight);
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰐥"
        color: Theme.error
        font.pixelSize: Theme.fontSizeNormal + 3
        font.bold: true
        // Snap instead of fading so the overlay's handle glyph takes over on
        // the same frame without two glyphs being drawn together.
        opacity: SessionMenuState.menuVisible ? 0 : 1
    }
}
