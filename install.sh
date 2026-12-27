#!/usr/bin/env bash

# phDotfiles installer for a booted Arch Linux base system.
# Run as your normal user; the script asks for sudo when needed.

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR

DRY_RUN=0
ASSUME_YES=0
WITH_GREETER=1
SKIP_PACKAGES=0
SKIP_ASSETS=0
SKIP_CONFIGS=0
SKIP_SYSTEM=0
STAMP="$(date +%Y%m%d-%H%M%S)"
export DRY_RUN ASSUME_YES STAMP

usage() {
    cat <<EOF
Usage: ./install.sh [OPTIONS]

Installs phDotfiles on a booted Arch Linux base system.

Options:
  --dry-run         Show what would be done without changing anything
  --yes             Do not ask for confirmation
  --no-greeter      Do not install or enable the kasumi/greetd login screen
  --skip-packages   Do not install packages
  --skip-assets     Do not install fonts, icons, cursors or oh-my-posh
  --skip-configs    Do not create config symlinks
  --skip-system     Do not change services, shell or system files
  -h, --help        Show this help
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run) DRY_RUN=1 ;;
        --yes) ASSUME_YES=1 ;;
        --no-greeter) WITH_GREETER=0 ;;
        --skip-packages) SKIP_PACKAGES=1 ;;
        --skip-assets) SKIP_ASSETS=1 ;;
        --skip-configs) SKIP_CONFIGS=1 ;;
        --skip-system) SKIP_SYSTEM=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
    esac
    shift
done

if [ "$WITH_GREETER" = 0 ]; then
    SKIP_GREETER=1
else
    SKIP_GREETER=0
fi
export SKIP_GREETER

source "$REPO_DIR/setup/lib.sh"

[ "$(id -u)" -ne 0 ] || die "Run install.sh as your normal user, not root."

if ! have pacman; then
    die "This installer targets Arch Linux and needs pacman."
fi

if [ "$DRY_RUN" != 1 ]; then
    init_log
fi

info "phDotfiles installer"
info "Repository: $REPO_DIR"
info "Home:       $HOME"

# --- Preflight -------------------------------------------------------------

need_network=0
[ "$SKIP_PACKAGES" = 0 ] && need_network=1
[ "$SKIP_ASSETS" = 0 ] && need_network=1

if [ "$SKIP_PACKAGES" = 0 ] || [ "$SKIP_GREETER" = 0 ] || [ "$SKIP_SYSTEM" = 0 ]; then
    have sudo || die "sudo is required."
    if [ "$DRY_RUN" != 1 ]; then
        info "Checking sudo access..."
        sudo -v || die "sudo authentication failed."
    fi
fi

if [ "$need_network" = 1 ] && [ "$DRY_RUN" != 1 ]; then
    info "Checking network access..."
    if ! curl -fsSI --connect-timeout 10 https://archlinux.org >/dev/null 2>&1; then
        warn "archlinux.org is not reachable. Package or asset downloads may fail."
    fi
fi

if [ "$DRY_RUN" != 1 ]; then
    avail_kb="$(df -Pk "$HOME" | awk 'NR==2 {print $4}')"
    if [ "${avail_kb:-0}" -lt 4194304 ]; then
        warn "Less than 4 GiB free in $HOME; package and asset installs may need more."
    fi
fi

if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${ID:-}${ID_LIKE:-}" in
        *arch*) ;;
        *) warn "This system is not Arch-based ($(printf '%s' "${PRETTY_NAME:-unknown}")). Continuing because pacman is present." ;;
    esac
fi

if [ "$DRY_RUN" != 1 ] && [ "$ASSUME_YES" != 1 ]; then
    if ! confirm "Install phDotfiles on this system now?"; then
        info "Cancelled."
        exit 0
    fi
fi

failed_steps=()
AUR_FAILED=()

# --- Steps -----------------------------------------------------------------

if [ "$SKIP_PACKAGES" = 0 ]; then
    info "Step 1/5: packages"
    if ! source "$REPO_DIR/setup/packages.sh"; then
        failed_steps+=("packages")
    fi
else
    info "Step 1/5: packages (skipped)"
fi

if [ "$SKIP_ASSETS" = 0 ]; then
    info "Step 2/5: assets"
    if ! source "$REPO_DIR/setup/assets.sh"; then
        failed_steps+=("assets")
    fi
else
    info "Step 2/5: assets (skipped)"
fi

if [ "$SKIP_CONFIGS" = 0 ]; then
    info "Step 3/5: config links"
    if ! source "$REPO_DIR/setup/configs.sh"; then
        failed_steps+=("configs")
    fi
else
    info "Step 3/5: config links (skipped)"
fi

if [ "$SKIP_SYSTEM" = 0 ]; then
    info "Step 4/5: system services and hardware profile"
    if ! source "$REPO_DIR/setup/system.sh"; then
        failed_steps+=("system")
    fi
else
    info "Step 4/5: system (skipped)"
fi

if [ "$SKIP_GREETER" = 0 ]; then
    info "Step 5/5: login screen (kasumi on greetd)"
    if ! source "$REPO_DIR/setup/greeter.sh"; then
        failed_steps+=("greeter")
    fi
else
    info "Step 5/5: login screen (skipped)"
fi

# --- Summary ---------------------------------------------------------------

echo
info "Summary"
if [ "${#failed_steps[@]}" -eq 0 ] && [ "${#AUR_FAILED[@]}" -eq 0 ]; then
    ok "Install completed without errors."
else
    [ "${#failed_steps[@]}" -gt 0 ] && warn "Steps with errors: ${failed_steps[*]}"
    if [ "${#AUR_FAILED[@]}" -gt 0 ]; then
        warn "Optional AUR packages that failed: ${AUR_FAILED[*]}"
    fi
fi

if [ "$DRY_RUN" = 1 ]; then
    info "Dry run only; nothing was changed."
else
    info "Backups from this run: $PH_BACKUP_DIR"
    info "Log: $PH_STATE_DIR/install.log"
    if [ "$SKIP_CONFIGS" = 0 ]; then
        info "Log out and back in to start the new Hyprland session."
    fi
fi
