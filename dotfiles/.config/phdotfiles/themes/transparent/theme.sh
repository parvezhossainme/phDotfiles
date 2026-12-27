#!/usr/bin/env bash
# phDotfiles Theme Glass

# Set waybar
echo "/ph-transparent-centered;/ph-transparent-centered/default" > $HOME/.config/phdotfiles/settings/waybar-theme.sh
$HOME/.config/waybar/launch.sh &

# Set swaync
echo '@import "themes/glass/style.css";' > $HOME/.config/swaync/style.css
swaync-client -rs

# Set launcher
echo 'rofi' > $HOME/.config/phdotfiles/settings/launcher


# Set Window Border
echo -e 'local name = "transparent.lua"\nload_variant(name,"windows")' > $HOME/.config/hypr/conf/window.lua

# Set rofi
echo '* { border-width: 1px; }' > $HOME/.config/phdotfiles/settings/rofi-border.rasi

echo ":: Theme set to Transparent"