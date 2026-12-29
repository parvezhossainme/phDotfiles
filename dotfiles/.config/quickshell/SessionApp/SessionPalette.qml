import QtQuick
import Quickshell
import Quickshell.Io

// Material 3 palette for the session menu, read straight from the active
// wallpaper-derived colours so it always matches the Kasumi bar (which watches
// the same file through WallustColors).
// (The on* names are avoided because QML reserves onX as a signal handler.)
QtObject {
    id: root

    property color primary: "#ffb4a5"
    property color primaryText: "#561f13"
    property color error: "#ffb4ab"
    property color errorText: "#690005"
    property color surfaceContainerLowest: "#140c0a"
    property color surface: "#1a1110"
    property color surfaceContainerHigh: "#322826"
    property color outline: "#a08c88"
    property color outlineVariant: "#534340"
    property color text: "#f1dfdb"
    property color textVariant: "#d8c2bd"
    property string fontFamily: "Fira Sans Semibold"

    function apply(raw) {
        if (!raw)
            return;
        try {
            const c = JSON.parse(raw);
            const set = (key, prop) => {
                if (typeof c[key] === "string" && c[key] !== "")
                    root[prop] = c[key];
            };
            set("primary", "primary");
            set("on_primary", "primaryText");
            set("error", "error");
            set("on_error", "errorText");
            set("surface_container_lowest", "surfaceContainerLowest");
            set("surface", "surface");
            set("surface_container_high", "surfaceContainerHigh");
            set("outline", "outline");
            set("outline_variant", "outlineVariant");
            set("on_surface", "text");
            set("on_surface_variant", "textVariant");
        } catch (e) {
            console.warn("SessionPalette: failed to parse colors.json:", e);
        }
    }

    function reload() {
        file.reload();
    }

    property FileView file: FileView {
        path: Quickshell.env("HOME") + "/.config/phdotfiles/colors/colors.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onLoaded: root.apply(text())
        onFileChanged: reload()
    }
}
