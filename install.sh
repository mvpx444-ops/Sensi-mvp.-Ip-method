
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO_ZIP="https://github.com/mvpx444-ops/Sensi-mvp.-Ip-method/archive/refs/heads/main.zip"
APP_DIR="$HOME/mvp-sensi"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX" ]; then
  echo "ERROR: Run this installer inside Termux."
  exit 1
fi

echo "MVP SENSI - ONE COMMAND INSTALLER"
echo "[1/5] Installing packages..."
pkg install -y python curl unzip coreutils

echo "[2/5] Downloading project..."
curl -fL --retry 3 "$REPO_ZIP" -o "$TMP_DIR/project.zip"

echo "[3/5] Extracting project..."
mkdir -p "$TMP_DIR/unpacked"
unzip -q "$TMP_DIR/project.zip" -d "$TMP_DIR/unpacked"

SERVER_FILE="$(find "$TMP_DIR/unpacked" -type f -name server.py -print -quit)"
if [ -z "$SERVER_FILE" ]; then
  echo "ERROR: server.py not found."
  exit 1
fi

PROJECT_DIR="$(dirname "$SERVER_FILE")"

for item in assets data web; do
  if [ -f "$PROJECT_DIR/$item.zip" ]; then
    unzip -oq "$PROJECT_DIR/$item.zip" -d "$PROJECT_DIR"
  fi
done

if [ ! -f "$PROJECT_DIR/web/index.html" ]; then
  echo "ERROR: web/index.html missing after extraction."
  exit 1
fi

echo "[4/5] Setting up your password..."
read -r -s -p "Create access password (minimum 8 characters): " PASS1
echo
read -r -s -p "Confirm password: " PASS2
echo

if [ "$PASS1" != "$PASS2" ] || [ "${#PASS1}" -lt 8 ]; then
  unset PASS1 PASS2
  echo "ERROR: Passwords do not match or are too short."
  exit 1
fi

mkdir -p "$APP_DIR"
cp -a "$PROJECT_DIR/." "$APP_DIR/"
printf '%s' "$PASS1" | sha256sum | awk '{print $1}' > "$APP_DIR/access.sha256"
chmod 600 "$APP_DIR/access.sha256"
unset PASS1 PASS2

echo "[5/5] Creating launcher..."
cat > "$PREFIX/bin/mvp-sensi" <<LAUNCHER
#!/data/data/com.termux/files/usr/bin/bash
exec bash "$APP_DIR/start.sh" "\$@"
LAUNCHER

chmod +x "$PREFIX/bin/mvp-sensi" "$APP_DIR/start.sh" "$APP_DIR/stop.sh"

echo "Installation complete!"
echo "Starting MVP Sensi..."
mvp-sensi
