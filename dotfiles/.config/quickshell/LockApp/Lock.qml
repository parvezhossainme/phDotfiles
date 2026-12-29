import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Wayland

// Lightweight Kasumi-styled lock screen, ported from novae-dots/shell
// modules/lock. WlSessionLock owns the per-output lock surfaces; this file
// owns the shared password buffer, PAM authentication and the `lock` IPC.
Scope {
    id: root

    property string passwordBuffer: ""
    property string errorMessage: ""
    property bool authenticating: false
    property bool unlocking: false
    // Bumped after a PAM success / failure so every surface plays the exit
    // animation or the shake.
    property int unlockPulse: 0
    property int errorPulse: 0
    property bool capturePrimed: false

    function submit(): void {
        if (authenticating || unlocking || passwordBuffer.length === 0)
            return;
        if (!sessionLock.secure)
            return;
        authenticating = true;
        errorMessage = "";
        if (!pam.start()) {
            authenticating = false;
            errorMessage = "Could not start authentication";
            errorPulse++;
        }
    }

    function typeText(text: string): void {
        if (authenticating || unlocking)
            return;
        passwordBuffer += text;
        errorMessage = "";
    }

    function backspace(): void {
        if (authenticating || unlocking)
            return;
        passwordBuffer = passwordBuffer.slice(0, -1);
    }

    function clearBuffer(): void {
        if (authenticating || unlocking)
            return;
        passwordBuffer = "";
    }

    function finishUnlock(): void {
        if (!unlocking)
            return;
        unlocking = false;
        sessionLock.locked = false;
    }

    function resetAuth(): void {
        if (pam.active)
            pam.abort();
        passwordBuffer = "";
        errorMessage = "";
        authenticating = false;
        unlocking = false;
    }

    WlSessionLock {
        id: sessionLock

        LockSurface {
            lock: sessionLock
            controller: root
        }
    }

    PamContext {
        id: pam
        config: "login"
        user: Quickshell.env("USER")

        onResponseRequiredChanged: {
            if (!responseRequired)
                return;
            pam.respond(root.passwordBuffer);
            root.passwordBuffer = "";
        }

        onCompleted: result => {
            root.authenticating = false;
            if (result === PamResult.Success) {
                root.errorMessage = "";
                root.unlocking = true;
                root.unlockPulse++;
                unlockFallback.restart();
                return;
            }
            root.passwordBuffer = "";
            if (result === PamResult.MaxTries)
                root.errorMessage = "Too many attempts";
            else if (result === PamResult.Error)
                root.errorMessage = "Authentication error";
            else
                root.errorMessage = "Incorrect password";
            root.errorPulse++;
        }

        onError: error => {
            root.authenticating = false;
            root.passwordBuffer = "";
            root.errorMessage = PamError.toString(error);
            root.errorPulse++;
        }

        onPamMessage: {
            if (root.authenticating && !responseRequired && messageIsError && message)
                root.errorMessage = message;
        }
    }

    // Safety net: even if no surface plays the exit animation, unlock.
    Timer {
        id: unlockFallback
        interval: 900
        onTriggered: root.finishUnlock()
    }

    Connections {
        target: sessionLock
        function onLockedChanged(): void {
            if (sessionLock.locked)
                root.resetAuth();
        }
        function onSecureChanged(): void {
            if (sessionLock.secure)
                root.resetAuth();
        }
    }

    // Warm up screencopy before the lock is engaged: the first capture while
    // locked can fail because the capture backend loads asynchronously.
    Loader {
        active: !root.capturePrimed && !sessionLock.locked && Quickshell.screens.length > 0
        asynchronous: true
        onLoaded: root.capturePrimed = true
        sourceComponent: ScreencopyView {
            captureSource: Quickshell.screens[0]
        }
    }

    IpcHandler {
        target: "lock"
        function lock(): void {
            if (!sessionLock.locked)
                sessionLock.locked = true;
        }
        function isLocked(): bool {
            return sessionLock.locked;
        }
    }
}
