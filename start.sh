#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
cd "$(dirname "$0")"

HASH_FILE="$PWD/access.sha256"
if [ ! -s "$HASH_FILE" ]; then
  echo 'ERROR: Access password has not been configured by the project owner.'
  echo 'Ask the owner to run configure-password.sh and publish the updated project.'
  exit 1
fi
if ! command -v sha256sum >/dev/null 2>&1; then pkg install -y coreutils >/dev/null; fi
EXPECTED="$(tr -d '[:space:]' < "$HASH_FILE")"
if [[ ! "$EXPECTED" =~ ^[a-fA-F0-9]{64}$ ]]; then echo 'ERROR: Invalid password configuration.'; exit 1; fi

printf '\n  ███╗   ███╗██╗   ██╗██████╗\n  ████╗ ████║██║   ██║██╔══██╗\n  ██╔████╔██║██║   ██║██████╔╝\n  ██║╚██╔╝██║██║   ██║██╔═══╝\n  ██║ ╚═╝ ██║╚██████╔╝██║\n  ╚═╝     ╚═╝ ╚═════╝ ╚═╝\n'
printf '             MVP SENSI SECURITY\n\n'
AUTHORIZED=0
for attempt in 1 2 3; do
  read -r -s -p 'Enter Access Password: ' INPUT; printf '\n'
  ACTUAL="$(printf '%s' "$INPUT" | sha256sum | awk '{print $1}')"
  unset INPUT
  if [ "$ACTUAL" = "$EXPECTED" ]; then AUTHORIZED=1; break; fi
  echo "Access Denied. Attempt $attempt of 3."
done
unset ACTUAL EXPECTED
if [ "$AUTHORIZED" -ne 1 ]; then echo 'Too many incorrect attempts. Exiting.'; exit 1; fi
printf '\nAccess Granted. Launching MVP Sensi...\n\n'

PORT=444
LOCAL_IP="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')"
[ -n "$LOCAL_IP" ] || LOCAL_IP="127.0.0.1"
URL="http://${LOCAL_IP}:${PORT}"
LOOPBACK_URL="http://127.0.0.1:${PORT}" 
PID_FILE="$HOME/.mvp_game_booster.pid"
LOG_FILE="$HOME/.mvp_game_booster-server.log"
if ! command -v python >/dev/null 2>&1; then pkg install -y python; fi
if curl -fsS --max-time 2 "$LOOPBACK_URL/health" >/dev/null 2>&1; then
  echo "MVP Sensi is already running at $URL"
  if command -v termux-open-url >/dev/null 2>&1; then termux-open-url "$URL"; fi
  exit 0
fi
rm -f "$PID_FILE"
nohup python "$PWD/server.py" >>"$LOG_FILE" 2>&1 </dev/null &
echo $! > "$PID_FILE"
for _ in $(seq 1 30); do
  if curl -fsS --max-time 1 "$LOOPBACK_URL/health" >/dev/null 2>&1; then
    echo "MVP Sensi is running at $URL"
    echo "On the same phone, open: $URL"
    echo "On another device on the same Wi-Fi, use the same URL and enter your access password."
    if command -v termux-open-url >/dev/null 2>&1; then termux-open-url "$URL"; else echo "Open in browser: $URL"; fi
    exit 0
  fi
  sleep 0.3
done
echo 'ERROR: Local server did not start. Recent log:'
tail -40 "$LOG_FILE" 2>/dev/null || true
exit 1
