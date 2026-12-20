
#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

cd "$(dirname "$0")"

PORT=444
LOCAL_IP="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')"
[ -n "$LOCAL_IP" ] || LOCAL_IP="127.0.0.1"

URL="http://${LOCAL_IP}:${PORT}"
LOOPBACK_URL="http://127.0.0.1:${PORT}"
PID_FILE="$HOME/.mvp-sensi.pid"
LOG_FILE="$HOME/.mvp-sensi.log"

if [ ! -f "server.py" ] || [ ! -f "web/index.html" ]; then
  echo "ERROR: Project files are missing."
  exit 1
fi

if ! command -v python >/dev/null 2>&1; then
  pkg install -y python
fi

if curl -fsS --max-time 2 "$LOOPBACK_URL/health" >/dev/null 2>&1; then
  echo "MVP Sensi is already running."
  echo "Open: $URL"
  command -v termux-open-url >/dev/null 2>&1 && termux-open-url "$URL"
  exit 0
fi

echo "Starting MVP Sensi..."
nohup python server.py >> "$LOG_FILE" 2>&1 </dev/null &
echo $! > "$PID_FILE"

for i in $(seq 1 30); do
  if curl -fsS --max-time 1 "$LOOPBACK_URL/health" >/dev/null 2>&1; then
    echo
    echo "MVP SENSI IS RUNNING!"
    echo "Open this address: $URL"
    echo "Same phone: http://127.0.0.1:444"
    echo
    if command -v termux-open-url >/dev/null 2>&1; then
      termux-open-url "$URL"
    fi
    exit 0
  fi
  sleep 1
done

echo "ERROR: Server did not start."
tail -40 "$LOG_FILE" 2>/dev/null || true
exit 1
