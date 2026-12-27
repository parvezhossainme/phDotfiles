#!/usr/bin/env bash

# -----------------------------------------------------
# Load Launcher
# -----------------------------------------------------
launcher=$(cat $HOME/.config/phdotfiles/settings/launcher)

# Rofi is the bundled application launcher.
pkill rofi || rofi -show drun -replace -i
