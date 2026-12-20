#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO_ZIP="https://github.com/mvpx444-ops/Sensi-mvp.-Ip-method/archive/refs/heads/main.zip"
APP_DIR="$HOME/mvp-sensi"
TMP_DIR="$(mktemp -d)"

cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

if [ -z "${PREFIX:-}" ] || [ ! -d "$PREFIX" ]; then
    echo "ERROR: Please run this installer inside Termux."
    exit 1
fi

echo
echo "================================"
echo "       MVP SENSI INSTALLER"
echo "================================"
echo

echo "[1/6] Installing required packages..."
pkg install -y python curl unzip coreutils

echo
echo "[2/6] Downloading project..."
curl -fL --retry 3 --connect-timeout 15 \
    "$REPO_ZIP" -o "$TMP_DIR/project.zip"

echo
echo "[3/6] Extracting project..."
mkdir -p "$TMP_DIR/unpacked"
unzip -oq "$TMP_DIR/project.zip" -d "$TMP_DIR/unpacked"

SERVER_FILE="$(find "$TMP_DIR/unpacked" -type f -name server.py -print -quit)"

if [ -z "$SERVER_FILE" ]; then
    echo "ERROR: server.py not found in repository."
    exit 1
fi

PROJECT_DIR="$(dirname "$SERVER_FILE")"

echo "Project found: $PROJECT_DIR"

extract_bundle() {
    local name="$1"
    local required_file="$2"
    local archive="$PROJECT_DIR/$name.zip"
    local destination="$PROJECT_DIR/$name"
    local extracted_file

    if [ -f "$destination/$required_file" ]; then
        echo "$name already extracted."
        return
    fi

    if [ ! -f "$archive" ]; then
        echo "ERROR: $name.zip not found."
        exit 1
    fi

    mkdir -p "$TMP_DIR/$name"
    unzip -oq "$archive" -d "$TMP_DIR/$name"

    extracted_file="$(find "$TMP_DIR/$name" -type f -name "$(basename "$required_file")" -print -quit)"

    if [ -z "$extracted_file" ]; then
        echo "ERROR: $required_file not found inside $name.zip."
        exit 1
    fi

    mkdir -p "$destination"
    cp -a "$(dirname "$extracted_file")/." "$destination/"

    if [ ! -f "$destination/$required_file" ]; then
        echo "ERROR: Could not extract $required_file correctly."
        exit 1
    fi
}

echo
echo "[4/6] Extracting project bundles..."

extract_bundle "web" "index.html"
extract_bundle "assets" "mvp-banner.webp"
extract_bundle "data" "processing-modules.txt"

if [ ! -f "$PROJECT_DIR/start.sh" ]; then
    echo "ERROR: start.sh not found."
    exit 1
fi

if [ ! -f "$PROJECT_DIR/web/index.html" ]; then
    echo "ERROR: web/index.html not found."
    exit 1
fi

echo
echo "[5/6] Installing MVP Sensi..."

mkdir -p "$APP_DIR"
cp -a "$PROJECT_DIR/." "$APP_DIR/"

# Remove old password files
rm -f "$APP_DIR/access.sha256"

chmod +x "$APP_DIR/start.sh"

if [ -f "$APP_DIR/stop.sh" ]; then
    chmod +x "$APP_DIR/stop.sh"
fi

echo
echo "[6/6] Creating MVP Sensi command..."

cat > "$PREFIX/bin/mvp-sensi" <<LAUNCHER
#!/data/data/com.termux/files/usr/bin/bash
exec bash "$APP_DIR/start.sh" "\$@"
LAUNCHER

chmod +x "$PREFIX/bin/mvp-sensi"

echo
echo "================================"
echo " MVP SENSI INSTALLATION COMPLETE"
echo "================================"
echo
echo "Next time simply type:"
echo "mvp-sensi"
echo

cd "$APP_DIR"
bash "$APP_DIR/start.sh"
