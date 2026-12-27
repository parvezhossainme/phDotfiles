#!/usr/bin/env bash
monitor="$(cat "$HOME/.config/phdotfiles/settings/system-monitor" 2>/dev/null)"
[ -n "$monitor" ] || monitor="btop"
$(cat "$HOME/.config/phdotfiles/settings/terminal.sh") --class dotfiles-floating -e "$monitor"
