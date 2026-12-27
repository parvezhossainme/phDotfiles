#!/usr/bin/env bash

# Theme menu for the phDotfiles helper scripts.

SCRIPT_DIR="$(dirname "$(realpath "$0")")"
THEME_OPTIONS=$(find "$SCRIPT_DIR" -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | sort)

selected_theme=$(rofi -dmenu -replace -config ~/.config/rofi/config-themes.rasi -i -no-show-icons -l 5 -width 30 <<<"$THEME_OPTIONS")
[ -n "$selected_theme" ] || exit 0

source "$SCRIPT_DIR/$selected_theme/theme.sh"
