import QtQuick
import Quickshell
import qs.theme

PanelWindow {
    anchors {
        top: true
        left: true
        bottom: true
    }
    margins {
        top: Theme.barTopGap
    }
    implicitWidth: Theme.shellWidth
    color: Theme.base
}
