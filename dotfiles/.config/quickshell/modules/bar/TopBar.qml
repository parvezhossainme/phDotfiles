import QtQuick
import Quickshell
import qs.theme
import qs.components
import "widgets"

PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: Theme.barTopGap
    }

    implicitHeight: Theme.barHeight
    color: Theme.base

    DebugFrame {
        label: "bar"
    }

    // The right section keeps its natural width and is never clipped. The
    // clock stays screen-centred while it fits, then shifts left just enough
    // to keep a gap from the right section (see the x binding below). The
    // left stats yield space first and are hidden pill-by-pill when they no
    // longer fit completely.
    Item {
        id: leftArea
        anchors.left: parent.left
        anchors.right: clock.left
        anchors.rightMargin: Theme.spacing
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        clip: true

        readonly property real wsWidth: workspaces.implicitWidth
        readonly property bool showTemp: width >= wsWidth + Theme.spacing + tempStats.implicitWidth
        readonly property bool showRam: showTemp && width >= wsWidth + Theme.spacing + tempStats.implicitWidth + Theme.spacing + ramStats.implicitWidth
        readonly property bool showCpu: showRam && width >= wsWidth + Theme.spacing + tempStats.implicitWidth + Theme.spacing + ramStats.implicitWidth + Theme.spacing + cpuStats.implicitWidth

        Row {
            id: leftSection
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing

            Workspaces {
                id: workspaces
            }
            TempStats {
                id: tempStats
                visible: leftArea.showTemp
            }
            RamStats {
                id: ramStats
                visible: leftArea.showRam
            }
            CpuStats {
                id: cpuStats
                visible: leftArea.showCpu
            }
        }
    }

    Row {
        id: rightSection
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.spacing

        AgentIndicator {}
        // MediaPill {}
        Tray {}
        StatusIndicators {}
        NotificationBell {}
        Volume {}
        PowerProfilePill {
            barWindow: bar
        }
        MousePill {}
        Battery {}
        PowerButton {
            barWindow: bar
            barScreen: bar.screen
        }
    }

    Clock {
        id: clock
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(Math.round((bar.width - clock.width) / 2), rightSection.x - Theme.spacing - clock.width))
    }

    BarTooltipWindow {
        barWindow: bar
    }
}
