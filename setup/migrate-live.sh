#!/usr/bin/env bash

# Migrate this machine's live symlinks and runtime state from the old
# phme.dev-dotfiles checkout to phDotfiles. The old repo is never deleted.

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export REPO_DIR
OLD_REPO="${OLD_REPO:-$HOME/.mydotfiles/phme.dev-dotfiles}"
DRY_RUN=0
ASSUME_YES=0
STAMP="$(date +%Y%m%d-%H%M%S)"
export DRY_RUN ASSUME_YES STAMP

usage() {
    cat <<EOF
Usage: ./setup/migrate-live.sh [OPTIONS]

Options:
  --dry-run     Show what would be moved or relinked
  --yes         Do not ask for confirmation
  --old PATH    Old repo checkout (default: $OLD_REPO)
  -h, --help    Show this help
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --yes) ASSUME_YES=1 ;;
        --old) shift; OLD_REPO="${1:-}" ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
    esac
    shift
done

source "$REPO_DIR/setup/lib.sh"

[ "$(id -u)" -ne 0 ] || die "Run migrate-live.sh as your normal user, not root."
[ -d "$OLD_REPO" ] || die "Old repo not found: $OLD_REPO"
[ -d "$REPO_DIR/dotfiles" ] || die "New repo not found: $REPO_DIR"

info "phDotfiles live migration"
info "Old repo: $OLD_REPO"
info "New repo: $REPO_DIR"
info "Backup:   $PH_BACKUP_DIR"

if ! confirm "Migrate the live config symlinks now?"; then
    info "Cancelled."
    exit 0
fi

if [ "$DRY_RUN" != 1 ]; then
    init_log
    mkdir -p "$PH_BACKUP_DIR"
    {
        echo "Old repo: $OLD_REPO"
        echo "New repo: $REPO_DIR"
        echo
        echo "Symlinks in ~/.config before migration:"
        find "$HOME/.config" -maxdepth 1 -type l -printf '%p -> %l\n' 2>/dev/null | sort
        echo
        echo "Files in old runtime state:"
        for p in "$HOME/.config/ml4w-statusbar" "$HOME/.config/ml4w-dock" "$HOME/.cache/ml4w" "$HOME/.local/share/ml4w-dotfiles-settings" "$HOME/.local/share/ml4w-dotfiles-installer"; do
            [ -e "$p" ] || [ -L "$p" ] || continue
            find "$p" -maxdepth 3 -printf '%y %p -> %l\n' 2>/dev/null | head -n 200
        done
    } > "$PH_BACKUP_DIR/migration-map.txt"
    ok "saved migration map to $PH_BACKUP_DIR/migration-map.txt"
fi

# Move a directory/file to a new location, backing up an existing target.
move_state() {
    local src="$1" dest="$2"
    [ -e "$src" ] || [ -L "$src" ] || return 0
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] move %s -> %s\n' "$src" "$dest"
        return 0
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        backup_path "$dest"
    fi
    mkdir -p "$(dirname "$dest")"
    mv -- "$src" "$dest"
    ok "moved $src -> $dest"
}

info "Migrating runtime state..."
move_state "$HOME/.config/ml4w-statusbar" "$HOME/.config/ph-statusbar"
move_state "$HOME/.config/ml4w-dock" "$HOME/.config/ph-dock"
move_state "$HOME/.cache/ml4w/hyprland-dotfiles" "$HOME/.cache/phdotfiles/hyprland"
move_state "$HOME/.cache/ml4w-welcome-autostart" "$HOME/.cache/phdotfiles/welcome-autostart"
move_state "$HOME/.cache/ml4w-touchpad-disabled" "$HOME/.cache/phdotfiles/touchpad-disabled"
move_state "$HOME/.cache/ml4w" "$HOME/.cache/phdotfiles/legacy-cache"

# Retire external ML4W app installs and their configs, keeping them in the backup.
shopt -s nullglob
for path in "$HOME/.local/share"/ml4w-* "$HOME/.local/share/ml4w" "$HOME/.config"/ml4w-* "$HOME/.config/ml4w" "$HOME/.local/bin"/ml4w-*; do
    [ -e "$path" ] || [ -L "$path" ] || continue
    backup_path "$path"
done
shopt -u nullglob

info "Relinking configs to $REPO_DIR..."
# configs.sh backs up old symlinks and creates the new ones.
DRY_RUN="$DRY_RUN" source "$REPO_DIR/setup/configs.sh"

# Drop stale symlinks that point into the old repo and no longer resolve.
for link in "$HOME/.config"/*; do
    [ -L "$link" ] || continue
    [ -e "$link" ] && continue
    target="$(readlink "$link" 2>/dev/null || true)"
    case "$target" in
        "$OLD_REPO"/*)
            info "Removing stale link $link -> $target"
            backup_path "$link"
            ;;
    esac
done

ok "Migration finished."
info "Next: log out and back in (or restart Hyprland) to load the new paths."
info "Old repo kept at: $OLD_REPO"
info "Backup from this run: $PH_BACKUP_DIR"
