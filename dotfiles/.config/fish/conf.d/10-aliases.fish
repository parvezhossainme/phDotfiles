# -----------------------------------------------------
# ALIASES
# -----------------------------------------------------

# -----------------------------------------------------
# General
# -----------------------------------------------------
alias ..='cd ..'
alias c='clear'
alias nf='fastfetch'
alias pf='fastfetch'
alias ff='fastfetch'
alias ls='eza -a --icons=always'
alias ll='eza -al --icons=always'
alias lt='eza -a --tree --level=1 --icons=always'
alias shutdown='~/.config/phdotfiles/scripts/ph-power -p'
alias v='$EDITOR'
alias vim='$EDITOR'
alias wifi='nmtui'
alias arch-cleanup='~/.config/phdotfiles/scripts/ph-arch-cleanup'
alias apps='~/.config/phdotfiles/bin/ph-apps'
alias screenshot='~/.config/phdotfiles/bin/ph-screenshot'
alias updates='~/.config/phdotfiles/scripts/ph-install-system-updates'
alias filemanager='~/.config/phdotfiles/settings/filemanager'
alias autostart='~/.config/phdotfiles/scripts/ph-autostart'
alias lock='hyprlock'
alias clock='tty-clock'
alias system='~/.config/phdotfiles/settings/system-monitor.sh'
alias quick='~/.config/phdotfiles/bin/ph-quicklinks'
alias wallpaper='~/.config/phdotfiles/bin/ph-wallpaper'
alias settings='~/.config/phdotfiles/bin/ph-settings'

# -----------------------------------------------------
# phDotfiles Apps
# -----------------------------------------------------
alias ph='qs ipc call welcome toggle'
alias ph-calendar='qs ipc call calendar toggle'
alias ph-hyprland='hyprmod'
alias ph-sidebar='qs ipc call sidebar toggle'

# -----------------------------------------------------
# Git
# -----------------------------------------------------
alias gs="git status"
alias ga="git add"
alias gc="git commit -m"
alias gp="git push"
alias gpl="git pull"
alias gst="git stash"
alias gsp="git stash; git pull"
alias gfo="git fetch origin"
alias gcheck="git checkout"
alias gcredential="git config credential.helper store"

# -----------------------------------------------------
# Scripts
# -----------------------------------------------------
alias ascii='~/.config/phdotfiles/scripts/ph-ascii-header'

# -----------------------------------------------------
# System
# -----------------------------------------------------
alias update-grub='sudo grub-mkconfig -o /boot/grub/grub.cfg'
