pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Shared swaync notification count. Both the Kasumi bar's NotificationBell and
// the statusbar SwayncModule read from here, so only one detector runs.
// Polling the one-shot `swaync-client -c` avoids the long-lived `-swb`
// subscription process that used to be orphaned on every Quickshell restart.
Singleton {
    id: root

    property int count: 0
    readonly property bool hasNotifications: count > 0

    function refresh(): void {
        if (!poll.running)
            poll.running = true;
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: poll
        command: ["swaync-client", "-c"]
        stdout: StdioCollector {
            onStreamFinished: {
                const n = parseInt(this.text.trim(), 10);
                if (!isNaN(n) && n >= 0)
                    root.count = n;
            }
        }
    }
}
