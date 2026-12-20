#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO_ZIP="https://github.com/mvpx444-ops/Mvp-Sensi-Tool/archive/refs/heads/main.zip"
APP_DIR="$HOME/mvp-sensi"
TMP_DIR="$(mktemp -d)"
cleanup(){ rm -rf "$TMP_DIR"; }
trap cleanup EXIT

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX" ]; then
  echo 'ERROR: This installer is intended for Termux on Android.'; exit 1
fi
printf '\n  MVP SENSI — ONE COMMAND INSTALLER\n\n'
echo '[1/4] Installing required packages...'
pkg install -y python curl unzip coreutils >/dev/null
echo '[2/4] Downloading MVP Sensi...'
curl -fL --retry 3 --connect-timeout 15 "$REPO_ZIP" -o "$TMP_DIR/project.zip"
echo '[3/4] Installing project files...'
unzip -q "$TMP_DIR/project.zip" -d "$TMP_DIR/unpacked"
PROJECT_DIR="$TMP_DIR/unpacked/Mvp-Sensi-Tool-main"
if [ ! -f "$PROJECT_DIR/server.py" ] || [ ! -f "$PROJECT_DIR/start.sh" ] || [ ! -s "$PROJECT_DIR/access.sha256" ]; then
  echo 'ERROR: Required project files or owner password hash are missing.'
  echo 'Owner: run bash configure-password.sh, then upload ALL project files including access.sha256 to the main branch.'
  exit 1
fi
mkdir -p "$APP_DIR"
cp -a "$PROJECT_DIR"/. "$APP_DIR"/
chmod +x "$APP_DIR/start.sh" "$APP_DIR/stop.sh" "$APP_DIR/configure-password.sh" 2>/dev/null || true
cat > "$PREFIX/bin/mvp-sensi" <<LAUNCHER
#!/data/data/com.termux/files/usr/bin/bash
exec bash "$APP_DIR/start.sh" "\$@"
LAUNCHER
chmod +x "$PREFIX/bin/mvp-sensi"
echo '[4/4] Starting secure launch...'
cd "$APP_DIR"
bash "$APP_DIR/start.sh"
printf '\nInstalled. Next time, run: mvp-sensi\n'
