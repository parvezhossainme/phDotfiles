# Fonts, icons, cursors and oh-my-posh. Sourced by install.sh.

KORA_SHA="c2aee1d5145bccb324660bfd0932425ac8816ed5"
KORA_TAR_SHA256="05e544479c50d9d84f13e8303c5dde85b2e86c8253d2f31507afb11da1e891fd"
KORA_URL="https://github.com/bikass/kora/archive/${KORA_SHA}.tar.gz"

BIBATA_VERSION="v2.0.7"
BIBATA_TAR_SHA256="a68cae60c4dc706350e194ebc91c5fe48bc7bc9d59e119555834a2a7ee5078ef"
BIBATA_URL="https://github.com/ful1e5/Bibata_Cursor/releases/download/${BIBATA_VERSION}/Bibata-Modern-Ice.tar.xz"

OMP_VERSION="30.6.4"
OMP_X86_64_SHA256="5477f9b110e4165676600630bf4e7b903ee5d176c004b29bdd6b5d64d3ef9074"

install_fonts() {
    local src="$REPO_DIR/assets/fonts" dst="$HOME/.local/share/fonts/phdotfiles"
    [ -d "$src" ] || { warn "Bundled font directory missing: $src"; return 1; }
    info "Installing bundled fonts..."
    run mkdir -p "$dst"
    for dir in Fira_Sans FiraCode Material-Icons; do
        [ -d "$src/$dir" ] || continue
        run mkdir -p "$dst/$dir"
        if [ "$DRY_RUN" = 1 ]; then
            printf '    [dry-run] copy %s -> %s\n' "$src/$dir" "$dst/$dir"
        else
            cp -a "$src/$dir/." "$dst/$dir/"
        fi
    done
    run fc-cache -f
}

install_kora() {
    local icons="$HOME/.local/share/icons"
    if [ -d "$icons/kora" ] && [ -d "$icons/kora-pgrey" ]; then
        ok "kora icon themes already installed"
        return 0
    fi
    info "Installing kora icon themes..."
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] download %s and extract kora, kora-pgrey\n' "$KORA_URL"
        return 0
    fi
    local tmp
    tmp="$(mktemp -d)"
    if ! download_file "$KORA_URL" "$tmp/kora.tar.gz"; then
        warn "Could not download kora icon themes."
        rm -rf "$tmp"
        return 1
    fi
    verify_sha256 "$tmp/kora.tar.gz" "$KORA_TAR_SHA256" || { rm -rf "$tmp"; return 1; }
    tar -xzf "$tmp/kora.tar.gz" -C "$tmp"
    mkdir -p "$icons"
    rm -rf "$icons/kora" "$icons/kora-pgrey"
    cp -a "$tmp/kora-${KORA_SHA}/kora" "$icons/"
    cp -a "$tmp/kora-${KORA_SHA}/kora-pgrey" "$icons/"
    rm -rf "$tmp"
    ok "kora icon themes installed"
}

install_bibata() {
    local icons="$HOME/.local/share/icons"
    if [ -d "$icons/Bibata-Modern-Ice" ]; then
        ok "Bibata-Modern-Ice cursor already installed"
        return 0
    fi
    info "Installing Bibata-Modern-Ice cursor..."
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] download %s and extract into %s\n' "$BIBATA_URL" "$icons"
        return 0
    fi
    local tmp
    tmp="$(mktemp -d)"
    if ! download_file "$BIBATA_URL" "$tmp/Bibata-Modern-Ice.tar.xz"; then
        warn "Could not download Bibata cursor."
        rm -rf "$tmp"
        return 1
    fi
    verify_sha256 "$tmp/Bibata-Modern-Ice.tar.xz" "$BIBATA_TAR_SHA256" || { rm -rf "$tmp"; return 1; }
    mkdir -p "$icons"
    tar -xJf "$tmp/Bibata-Modern-Ice.tar.xz" -C "$icons"
    rm -rf "$tmp"
    ok "Bibata-Modern-Ice installed"
}

install_oh_my_posh() {
    local bin="$HOME/.local/bin/oh-my-posh"
    if [ -x "$bin" ] && [ "$("$bin" version 2>/dev/null | head -n 1)" = "$OMP_VERSION" ]; then
        ok "oh-my-posh $OMP_VERSION already installed"
        return 0
    fi
    local arch sha url
    arch="$(uname -m)"
    case "$arch" in
        x86_64) sha="$OMP_X86_64_SHA256"; url="https://github.com/JanDeDobbeleer/oh-my-posh/releases/download/v${OMP_VERSION}/posh-linux-amd64" ;;
        *) warn "No pinned oh-my-posh build for $arch; skipping."; return 0 ;;
    esac
    info "Installing oh-my-posh $OMP_VERSION..."
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] download %s -> %s\n' "$url" "$bin"
        return 0
    fi
    local tmp
    tmp="$(mktemp -d)"
    if ! download_file "$url" "$tmp/oh-my-posh"; then
        warn "Could not download oh-my-posh."
        rm -rf "$tmp"
        return 1
    fi
    verify_sha256 "$tmp/oh-my-posh" "$sha" || { rm -rf "$tmp"; return 1; }
    mkdir -p "$HOME/.local/bin"
    install -m755 "$tmp/oh-my-posh" "$bin"
    rm -rf "$tmp"
    ok "oh-my-posh installed"
}

install_fonts || true
install_kora || true
install_bibata || true
install_oh_my_posh || true

return 0
