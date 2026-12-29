import QtQuick
import qs.CustomTheme

// Material 3 palette exposed with the camelCase names the ported session-menu
// components use, backed by the theme's wallpaper-derived colours.
// (The on* names are avoided because QML reserves onX as a signal handler.)
QtObject {
    property color primary: Theme.primary
    property color primaryText: Theme.on_primary
    property color error: Theme.error
    property color errorText: Theme.on_error
    property color surfaceContainerLowest: Theme.surface_container_lowest
    property color surface: Theme.surface
    property color surfaceContainerHigh: Theme.surface_container_high
    property color outline: Theme.outline
    property color outlineVariant: Theme.outline_variant
    property color text: Theme.on_surface
    property color textVariant: Theme.on_surface_variant
    property string fontFamily: Theme.fontFamily
}
