#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
PID_FILE="$HOME/.mvp_game_booster.pid"
if [ -f "$PID_FILE" ]; then
  PID="$(cat "$PID_FILE" 2>/dev/null || true)"
  if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
    kill "$PID" 2>/dev/null || true
    echo "MVP GAME BOOSTER stopped."
  else
    echo "No running MVP GAME BOOSTER process found."
  fi
  rm -f "$PID_FILE"
else
  echo "MVP GAME BOOSTER is not running (no PID file)."
fi
