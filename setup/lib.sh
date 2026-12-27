# Shared helpers for the phDotfiles installer. Sourced, not executed.

if [ -z "${STAMP:-}" ]; then
    STAMP="$(date +%Y%m%d-%H%M%S)"
fi

PH_STATE_DIR="${PH_STATE_DIR:-$HOME/.local/state/phdotfiles}"
PH_BACKUP_DIR="${PH_BACKUP_DIR:-$PH_STATE_DIR/backups/$STAMP}"

if [ -t 1 ]; then
    C_RESET=$'\033[0m'
    C_BLUE=$'\033[1;34m'
    C_GREEN=$'\033[1;32m'
    C_YELLOW=$'\033[1;33m'
    C_RED=$'\033[1;31m'
else
    C_RESET= C_BLUE= C_GREEN= C_YELLOW= C_RED=
fi

info()  { printf '%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
ok()    { printf '%s  ok%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn()  { printf '%swarn%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
error() { printf '%serr %s %s\n' "$C_RED" "$C_RESET" "$*" >&2; }
die()   { error "$*"; exit 1; }

have() { command -v "$1" >/dev/null 2>&1; }

run() {
    if [ "${DRY_RUN:-0}" = 1 ]; then
        printf '    [dry-run] %s\n' "$*"
        return 0
    fi
    "$@"
}

run_shell() {
    if [ "${DRY_RUN:-0}" = 1 ]; then
        printf '    [dry-run] %s\n' "$1"
        return 0
    fi
    bash -c "$1"
}

confirm() {
    [ "${ASSUME_YES:-0}" = 1 ] && return 0
    local prompt="${1:-Continue?}" answer
    read -r -p "$prompt [y/N] " answer
    case "$answer" in
        y|Y|yes|YES) return 0 ;;
        *) return 1 ;;
    esac
}

# Move a conflicting path into the per-run backup directory, preserving its
# path relative to $HOME.
backup_path() {
    local path="$1" rel dest
    [ -e "$path" ] || [ -L "$path" ] || return 0
    rel="${path#"$HOME"/}"
    dest="$PH_BACKUP_DIR/$rel"
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] backup %s -> %s\n' "$path" "$dest"
        return 0
    fi
    mkdir -p "$(dirname "$dest")"
    mv -- "$path" "$dest"
    warn "backed up $path -> $dest"
}

# Symlink a managed file/directory, backing up a conflicting local path.
link_managed() {
    local src="$1" dest="$2" current
    if [ -L "$dest" ]; then
        current="$(readlink -f -- "$dest" 2>/dev/null || true)"
        if [ "$current" = "$(readlink -f -- "$src")" ]; then
            return 0
        fi
    fi
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        backup_path "$dest"
    fi
    if [ "$DRY_RUN" = 1 ]; then
        printf '    [dry-run] link %s -> %s\n' "$dest" "$src"
        return 0
    fi
    mkdir -p "$(dirname "$dest")"
    ln -s -- "$src" "$dest"
}

# Keep the log next to the state directory.
init_log() {
    mkdir -p "$PH_STATE_DIR"
    if [ "${DRY_RUN:-0}" = 1 ]; then
        return 0
    fi
    exec > >(tee -a "$PH_STATE_DIR/install.log") 2>&1
    info "Log: $PH_STATE_DIR/install.log"
}

download_file() {
    local url="$1" out="$2"
    if [ "${DRY_RUN:-0}" = 1 ]; then
        printf '    [dry-run] download %s\n' "$url"
        return 0
    fi
    curl -fsSL --retry 3 --connect-timeout 20 -o "$out" "$url"
}

verify_sha256() {
    local file="$1" expected="$2" actual
    actual="$(sha256sum "$file" | awk '{print $1}')"
    if [ "$actual" != "$expected" ]; then
        error "Checksum mismatch for $file"
        error "  expected: $expected"
        error "  actual:   $actual"
        return 1
    fi
    ok "checksum verified: $(basename "$file")"
}

# Read one line from a settings file, trimming whitespace.
setting() {
    local file="$1"
    [ -f "$file" ] || return 0
    tr -d '\r' < "$file" | head -n 1 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//'
}
