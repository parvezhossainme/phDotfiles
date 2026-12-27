#!/usr/bin/env bash
# phDotfiles Theme Modern

# Set waybar
echo "/ph-modern;/ph-modern/default" > $HOME/.config/phdotfiles/settings/waybar-theme.sh
$HOME/.config/waybar/launch.sh &

# Set swaync
echo '@import "themes/modern/style.css";' > $HOME/.config/swaync/style.css
swaync-client -rs

# Set launcher
echo 'rofi' > $HOME/.config/phdotfiles/settings/launcher


# Set Window Border
echo -e 'local name = "border-2.lua"\nload_variant(name,"windows")' > $HOME/.config/hypr/conf/window.lua

# Set rofi
echo '* { border-width: 2px; }' > $HOME/.config/phdotfiles/settings/rofi-border.rasi

echo ":: Theme set to Modern"