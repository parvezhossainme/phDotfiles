# Home and ~/.config symlinks. Sourced by install.sh.

shopt -s nullglob dotglob

info "Linking home dotfiles..."
for name in .bashrc .zshrc .gtkrc-2.0 .Xresources; do
    [ -e "$REPO_DIR/dotfiles/$name" ] || continue
    link_managed "$REPO_DIR/dotfiles/$name" "$HOME/$name"
done

info "Linking ~/.config entries..."
run mkdir -p "$HOME/.config"
for entry in "$REPO_DIR/dotfiles/.config"/*; do
    name="$(basename "$entry")"
    link_managed "$entry" "$HOME/.config/$name"
done

info "Linking wallpapers and personal CLIs..."
if [ -d "$REPO_DIR/dotfiles/wallpapers" ]; then
    link_managed "$REPO_DIR/dotfiles/wallpapers" "$HOME/wallpapers"
fi

run mkdir -p "$HOME/.local/bin"
for app in phme-apps phme-docker phme-gpu; do
    [ -e "$REPO_DIR/apps/$app" ] || continue
    link_managed "$REPO_DIR/apps/$app" "$HOME/.local/bin/$app"
done
if [ -x "$REPO_DIR/dotfiles/.config/phdotfiles/bin/ph-settings" ]; then
    link_managed "$REPO_DIR/dotfiles/.config/phdotfiles/bin/ph-settings" "$HOME/.local/bin/ph-settings"
fi

# The lock-screen image is personal. Keep an existing picture, and seed the
# bundled generic avatar only on a fresh install.
if [ ! -e "$HOME/Pictures/phme.dev.jpg" ] && [ -f "$REPO_DIR/dotfiles/.config/phdotfiles/assets/avatar.jpg" ]; then
    info "Seeding default lock-screen avatar..."
    run mkdir -p "$HOME/Pictures"
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] copy avatar to %s\n' "$HOME/Pictures/phme.dev.jpg"
    else
        install -m644 "$REPO_DIR/dotfiles/.config/phdotfiles/assets/avatar.jpg" "$HOME/Pictures/phme.dev.jpg"
    fi
fi

run mkdir -p "$HOME/.local/state/phdotfiles"

ok "config links ready"
return 0
