# Package installation for phDotfiles. Sourced by install.sh.

AUR_FAILED=()

read_list() {
    grep -vE '^[[:space:]]*(#|$)' "$1"
}

mapfile -t official < <(read_list "$REPO_DIR/setup/packages-official.txt")
mapfile -t aur < <(read_list "$REPO_DIR/setup/packages-aur.txt")

info "Installing ${#official[@]} official packages..."
if [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] sudo pacman -Syu --needed --noconfirm %s\n' "${official[*]}"
else
    sudo pacman -Syu --needed --noconfirm "${official[@]}" || {
        error "Official package installation failed."
        return 1
    }
fi

if [ "${#aur[@]}" -eq 0 ]; then
    return 0
fi

helper=""
if have paru; then
    helper="paru"
elif have yay; then
    helper="yay"
fi

if [ -z "$helper" ]; then
    info "No AUR helper found; building paru-bin..."
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] git clone https://aur.archlinux.org/paru-bin.git && makepkg -si\n'
        helper="paru"
    else
        tmp="$(mktemp -d)"
        if git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin" &&
           (cd "$tmp/paru-bin" && makepkg -si --noconfirm); then
            helper="paru"
        else
            rm -rf "$tmp"
            warn "Could not install an AUR helper; skipping AUR packages."
            AUR_FAILED+=("${aur[@]}")
            return 0
        fi
        rm -rf "$tmp"
    fi
fi

info "Installing optional AUR packages with $helper..."
for pkg in "${aur[@]}"; do
    if [ "$DRY_RUN" != 1 ] && pacman -Q "$pkg" >/dev/null 2>&1; then
        ok "$pkg already installed"
        continue
    fi
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] %s -S --needed --noconfirm %s\n' "$helper" "$pkg"
        continue
    fi
    if "$helper" -S --needed --noconfirm --sudoloop "$pkg"; then
        ok "installed $pkg"
    else
        warn "AUR package failed: $pkg"
        AUR_FAILED+=("$pkg")
    fi
done

return 0
