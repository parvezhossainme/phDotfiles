import Quickshell
import QtQuick
import qs.services

// Toggles the SwayNotificationCenter panel. Shows a filled bell while there
// are pending notifications.
BarButton {
    id: swaync

    readonly property bool hasNotifications: Notifications.hasNotifications

    iconSrc: hasNotifications
        ? "../shared/icons/bell-filled.svg"
        : "../shared/icons/bell.svg"

    onClicked: {
        Quickshell.execDetached(["swaync-client", "-t", "-sw"])
    }
}
