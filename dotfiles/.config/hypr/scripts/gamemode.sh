#!/usr/bin/env bash
#                                      __   
#   ___ ____ ___ _  ___ __ _  ___  ___/ /__ 
#  / _ `/ _ `/  ' \/ -_)  ' \/ _ \/ _  / -_)
#  \_, /\_,_/_/_/_/\__/_/_/_/\___/\_,_/\__/ 
# /___/                                     
# 


ph_cache_folder="$HOME/.cache/phdotfiles/hyprland"

# Notifications
source "$HOME/.config/phdotfiles/scripts/ph-notification-handler"
APP_NAME="System"
NOTIFICATION_ICON="joystick"

if [ -f $HOME/.config/phdotfiles/settings/gamemode-enabled ]; then
  if [ -f $ph_cache_folder/restart-wpauto ]; then
    rm $ph_cache_folder/restart-wpauto
    $HOME/.config/phdotfiles/scripts/ph-wallpaper-automation &
  fi
  hyprctl reload
  rm $HOME/.config/phdotfiles/settings/gamemode-enabled
  notify_user --a "${APP_NAME}" \
            --i "${NOTIFICATION_ICON}" \
            --s "Gamemode deactivated" \
            --m "Animations and blur are now enabled."
else
  if [ -f $ph_cache_folder/wallpaper-automation ]; then
    touch $ph_cache_folder/restart-wpauto
    $HOME/.config/phdotfiles/scripts/ph-wallpaper-automation
  fi
  hyprctl eval "activate_gamemode()"
  touch $HOME/.config/phdotfiles/settings/gamemode-enabled
  notify_user --a "${APP_NAME}" \
          --i "${NOTIFICATION_ICON}" \
          --s "Gamemode activated" \
          --m "Animations and blur are now disabled."
fi