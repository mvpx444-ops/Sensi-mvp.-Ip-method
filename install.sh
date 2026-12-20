
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO_ZIP="https://github.com/mvpx444-ops/Sensi-mvp.-Ip-method/archive/refs/heads/main.zip"
APP_DIR="$HOME/mvp-sensi"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX" ]; then
  echo "ERROR: Run this inside Termux."
  exit 1
fi

echo "MVP SENSI INSTALLER"
pkg install -y python curl unzip coreutils

echo "Downloading project..."
curl -fL --retry 3 "$REPO_ZIP" -o "$TMP_DIR/project.zip"

mkdir -p "$TMP_DIR/unpacked"
unzip -q "$TMP_DIR/project.zip" -d "$TMP_DIR/unpacked"

SERVER_FILE="$(find "$TMP_DIR/unpacked" -type f -name server.py -print -quit)"
if [ -z "$SERVER_FILE" ]; then
  echo "ERROR: server.py not found."
  exit 1
fi

PROJECT_DIR="$(dirname "$SERVER_FILE")"

echo "Extracting project modules..."
for item in assets data web; do
  if [ -f "$PROJECT_DIR/$item.zip" ]; then
    mkdir -p "$PROJECT_DIR/$item"
    unzip -oq "$PROJECT_DIR/$item.zip" -d "$PROJECT_DIR/$item"
  fi
done

if [ ! -f "$PROJECT_DIR/start.sh" ]; then
  echo "ERROR: start.sh not found."
  exit 1
fi

if [ ! -f "$PROJECT_DIR/web/index.html" ]; then
  echo "ERROR: web/index.html not found."
  exit 1
fi

echo "Installing MVP Sensi..."
mkdir -p "$APP_DIR"
cp -a "$PROJECT_DIR/." "$APP_DIR/"

rm -f "$APP_DIR/access.sha256"

cat > "$PREFIX/bin/mvp-sensi" <<LAUNCHER
#!/data/data/com.termux/files/usr/bin/bash
exec bash "$APP_DIR/start.sh" "\$@"
LAUNCHER

chmod +x "$PREFIX/bin/mvp-sensi"
chmod +x "$APP_DIR/start.sh"

echo
echo "MVP SENSI INSTALLED!"
echo "Starting now..."
mvp-sensi
