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

    interactive: true
    spacing: 0
    hPadding: 10
    tooltip: I18n.tr("binds.action.power")
    onClicked: {
        const p = root.mapToItem(null, root.width / 2, root.height / 2);
        SessionMenuState.toggle(root.barScreen, p.x, p.y + Theme.barTopGap, root.width, root.height, Theme.barHeight);
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰐥"
        color: Theme.error
        font.pixelSize: Theme.fontSizeNormal + 3
        font.bold: true
        opacity: SessionMenuState.menuVisible ? 0 : 1

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.animFast
            }
        }
    }
}
