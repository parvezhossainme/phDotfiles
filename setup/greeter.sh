# Login screen (kasumi on greetd). Sourced by install.sh.

KASUMI_SHA="92475f03e2da447777df86efa94439410baffb7d"
KASUMI_TAR_SHA256="76a3ee5559b66d39170a522fec8f064ee628561e7e73897534691ab300ff1b37"
KASUMI_URL="https://github.com/Sam1624/kasumi/archive/${KASUMI_SHA}.tar.gz"

install_kasumi_files() {
    if [ -f /usr/share/kasumi-greeter/greeter.qml ] && [ -f /var/lib/kasumi-greeter/config.json ]; then
        ok "kasumi greeter files already installed"
        return 0
    fi
    info "Installing kasumi greeter files from pinned revision ${KASUMI_SHA:0:12}..."
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] download %s and run scripts/greeter.sh install\n' "$KASUMI_URL"
        return 0
    fi
    local tmp
    tmp="$(mktemp -d)"
    if ! download_file "$KASUMI_URL" "$tmp/kasumi.tar.gz"; then
        warn "Could not download kasumi."
        rm -rf "$tmp"
        return 1
    fi
    verify_sha256 "$tmp/kasumi.tar.gz" "$KASUMI_TAR_SHA256" || { rm -rf "$tmp"; return 1; }
    tar -xzf "$tmp/kasumi.tar.gz" -C "$tmp"
    if ! bash "$tmp/kasumi-${KASUMI_SHA}/scripts/greeter.sh" install; then
        warn "kasumi greeter install failed."
        rm -rf "$tmp"
        return 1
    fi
    rm -rf "$tmp"
}

install_kasumi_files || { warn "Skipping greeter configuration."; return 1; }

[ "$DRY_RUN" = 1 ] || getent passwd greeter >/dev/null || warn "The greeter user is missing; check the greetd package."

info "Installing phDotfiles greeter configuration..."

# --- /etc/kasumi-greeter/local.lua ----------------------------------------

connectors=()
for connector in /sys/class/drm/card*-*; do
    [ -d "$connector" ] || continue
    name="${connector##*/}"
    name="${name#card*-}"
    [ "$name" = "Writeback-1" ] && continue
    connectors+=("$name")
done
has_edp=0
has_hdmi=0
for out in "${connectors[@]:-}"; do
    [ "$out" = "eDP-1" ] && has_edp=1
    [ "$out" = "HDMI-A-1" ] && has_hdmi=1
done

if [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] install /etc/kasumi-greeter/local.lua\n'
else
    local_tmp="$(mktemp)"
    if [ "$has_edp" = 1 ] && [ "$has_hdmi" = 1 ]; then
        cp "$REPO_DIR/system/kasumi-greeter/local.lua" "$local_tmp"
    else
        cat > "$local_tmp" <<'EOF'
-- Keyboard setup for the login screen. Monitors use kasumi's defaults.
hl.config({ input = {
    kb_layout = "us",
    kb_variant = "",
    kb_options = "grp:alt_shift_toggle",
} })
EOF
    fi
    if [ -f /etc/kasumi-greeter/local.lua ] && ! cmp -s "$local_tmp" /etc/kasumi-greeter/local.lua; then
        sudo cp -a /etc/kasumi-greeter/local.lua /etc/kasumi-greeter/local.lua.before-phdotfiles
    fi
    sudo install -Dm644 "$local_tmp" /etc/kasumi-greeter/local.lua
    rm -f "$local_tmp"
fi

# --- /var/lib/kasumi-greeter/config.json ----------------------------------

if [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] install /var/lib/kasumi-greeter/config.json (user %s)\n' "$USER"
else
    config_tmp="$(mktemp)"
    sed "s/__USER__/$USER/g" "$REPO_DIR/system/kasumi-greeter/config.json" > "$config_tmp"
    if [ -f /var/lib/kasumi-greeter/config.json ] && ! cmp -s "$config_tmp" /var/lib/kasumi-greeter/config.json; then
        cp -a /var/lib/kasumi-greeter/config.json /var/lib/kasumi-greeter/config.json.before-phdotfiles 2>/dev/null || \
            sudo cp -a /var/lib/kasumi-greeter/config.json /var/lib/kasumi-greeter/config.json.before-phdotfiles
    fi
    sudo install -d -o "$USER" -g "$(id -gn)" -m755 /var/lib/kasumi-greeter
    install -m644 "$config_tmp" /var/lib/kasumi-greeter/config.json 2>/dev/null || \
        sudo install -m644 "$config_tmp" /var/lib/kasumi-greeter/config.json
    rm -f "$config_tmp"
    if [ ! -f /var/lib/kasumi-greeter/avatar ]; then
        install -m644 "$REPO_DIR/dotfiles/.config/phdotfiles/assets/avatar.jpg" /var/lib/kasumi-greeter/avatar 2>/dev/null || \
            sudo install -m644 "$REPO_DIR/dotfiles/.config/phdotfiles/assets/avatar.jpg" /var/lib/kasumi-greeter/avatar
    fi
fi

# --- /etc/greetd/config.toml and enablement -------------------------------

if [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] install /etc/greetd/config.toml and enable greetd.service\n'
else
    sudo install -d -m755 /etc/greetd
    if [ -f /etc/greetd/config.toml ] && ! grep -q 'kasumi-greeter' /etc/greetd/config.toml; then
        sudo cp -a /etc/greetd/config.toml /etc/greetd/config.toml.before-phdotfiles
    fi
    sudo install -m644 "$REPO_DIR/system/kasumi-greeter/greetd-config.toml" /etc/greetd/config.toml

    old_dm=""
    if [ -L /etc/systemd/system/display-manager.service ]; then
        old_dm="$(basename "$(readlink /etc/systemd/system/display-manager.service)")"
    fi
    if [ -n "$old_dm" ] && [ "$old_dm" != "greetd.service" ]; then
        info "Disabling previous display manager: $old_dm"
        sudo mkdir -p /etc/kasumi-greeter
        printf '%s\n' "$old_dm" | sudo tee /etc/kasumi-greeter/previous-dm >/dev/null
        sudo systemctl disable "$old_dm" || warn "Could not disable $old_dm"
    fi
    sudo systemctl enable greetd.service || warn "Could not enable greetd.service"

    if command -v Hyprland >/dev/null 2>&1 && [ -f /usr/share/kasumi-greeter/greeter/hyprland.lua ]; then
        if Hyprland --verify-config --config /usr/share/kasumi-greeter/greeter/hyprland.lua >/dev/null 2>&1; then
            ok "kasumi greeter config verified"
        else
            warn "Hyprland could not verify the kasumi greeter config."
        fi
    fi
fi

ok "login screen configured"
return 0
