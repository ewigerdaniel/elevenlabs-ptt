#!/usr/bin/env bash
# elevenlabs-ptt installer.
# Idempotent: safe to run multiple times.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$HOME/.local/share/elevenlabs-ptt"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/elevenlabs-stt"
SYSTEMD_DIR="$HOME/.config/systemd/user"
VENV="$APP_DIR/venv"

ENABLE_SERVICE=0
for arg in "$@"; do
    case "$arg" in
        --enable-service) ENABLE_SERVICE=1 ;;
        -h|--help)
            cat <<EOF
Usage: ./install.sh [--enable-service]

Installs elevenlabs-ptt into:
  $APP_DIR        (Python venv + script)
  $BIN_DIR        (launcher 'elevenlabs-ptt')
  $CONFIG_DIR     (config.ini, created from template if missing)
  $SYSTEMD_DIR    (systemd user service)

Options:
  --enable-service   Enable and start the systemd user service after install.
EOF
            exit 0
            ;;
        *) echo "Unknown option: $arg" >&2; exit 1 ;;
    esac
done

bold() { printf "\033[1m%s\033[0m\n" "$*"; }
warn() { printf "\033[33mWARN:\033[0m %s\n" "$*"; }
err()  { printf "\033[31mERROR:\033[0m %s\n" "$*" >&2; }

bold "==> Checking session"
SESSION="${XDG_SESSION_TYPE:-unknown}"
if [[ "$SESSION" == "wayland" ]]; then
    warn "You are in a Wayland session. elevenlabs-ptt requires X11 (xdotool)."
    warn "Install will continue, but the tool will refuse to start until you log into an X11 session."
fi

bold "==> Installing system packages (sudo required)"
SYS_PKGS=(xdotool python3-venv python3-dev portaudio19-dev libnotify-bin)
MISSING=()
for p in "${SYS_PKGS[@]}"; do
    dpkg -s "$p" >/dev/null 2>&1 || MISSING+=("$p")
done
if (( ${#MISSING[@]} > 0 )); then
    sudo apt-get update
    sudo apt-get install -y "${MISSING[@]}"
else
    echo "All system packages already installed."
fi

bold "==> Creating directories"
mkdir -p "$APP_DIR" "$BIN_DIR" "$CONFIG_DIR" "$SYSTEMD_DIR"

bold "==> Setting up Python venv"
if [[ ! -d "$VENV" ]]; then
    python3 -m venv "$VENV"
fi
"$VENV/bin/pip" install --quiet --upgrade pip
"$VENV/bin/pip" install --quiet -r "$REPO_DIR/requirements.txt"

bold "==> Installing files"
install -m 755 "$REPO_DIR/elevenlabs-ptt.py" "$APP_DIR/elevenlabs-ptt.py"
install -m 644 "$REPO_DIR/elevenlabs-ptt.service" "$SYSTEMD_DIR/elevenlabs-ptt.service"

cat > "$BIN_DIR/elevenlabs-ptt" <<EOF
#!/usr/bin/env bash
exec "$VENV/bin/python" "$APP_DIR/elevenlabs-ptt.py" "\$@"
EOF
chmod 755 "$BIN_DIR/elevenlabs-ptt"

if [[ ! -f "$CONFIG_DIR/config.ini" ]]; then
    install -m 600 "$REPO_DIR/config.example.ini" "$CONFIG_DIR/config.ini"
    CONFIG_CREATED=1
else
    CONFIG_CREATED=0
    echo "Config already exists at $CONFIG_DIR/config.ini — leaving it untouched."
fi

systemctl --user daemon-reload

bold "==> Done."
echo
if (( CONFIG_CREATED )); then
    echo "Next step: edit your API key into the config:"
    echo "  \$EDITOR $CONFIG_DIR/config.ini"
    echo
fi
echo "Then enable and start the service:"
echo "  systemctl --user enable --now elevenlabs-ptt.service"
echo
echo "Or run it once in the foreground for testing:"
echo "  $BIN_DIR/elevenlabs-ptt"

if (( ENABLE_SERVICE )); then
    bold "==> Enabling systemd user service"
    if grep -q "YOUR_ELEVENLABS_API_KEY" "$CONFIG_DIR/config.ini" 2>/dev/null; then
        warn "Config still contains placeholder API key — service will fail until you edit it."
    fi
    systemctl --user enable --now elevenlabs-ptt.service
    systemctl --user status --no-pager elevenlabs-ptt.service || true
fi
