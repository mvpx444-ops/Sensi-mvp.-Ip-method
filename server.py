
#!/usr/bin/env python3
import json
import os
import platform
import shutil
import socket
import subprocess
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parent
PORT = 444
HOME = Path.home()
CACHE = HOME / ".mvp_game_booster" / "tmp"
CACHE.mkdir(parents=True, exist_ok=True)


def cmd(args, timeout=3):
    try:
        return subprocess.check_output(
            args, stderr=subprocess.DEVNULL,
            text=True, timeout=timeout
        ).strip()
    except Exception:
        return ""


def getprop(key):
    return cmd(["getprop", key]) if shutil.which("getprop") else ""


def local_ip():
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("1.1.1.1", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "Unavailable"


def memory_info():
    try:
        values = {}
        for line in Path("/proc/meminfo").read_text().splitlines():
            key, val = line.split(":", 1)
            if key in ("MemTotal", "MemAvailable"):
                values[key] = int(val.strip().split()[0])
        total = values.get("MemTotal")
        available = values.get("MemAvailable")
        if total and available is not None:
            return {
                "total_gb": round(total / 1024 / 1024, 2),
                "available_gb": round(available / 1024 / 1024, 2)
            }
    except Exception:
        pass
    return None


def device_info():
    disk = shutil.disk_usage(HOME)
    return {
        "manufacturer": getprop("ro.product.manufacturer") or "Unavailable",
        "model": getprop("ro.product.model") or platform.node() or "Unavailable",
        "android": getprop("ro.build.version.release") or "Unavailable",
        "sdk": getprop("ro.build.version.sdk") or "Unavailable",
        "device": getprop("ro.product.device") or "Unavailable",
        "architecture": platform.machine(),
        "kernel": platform.release(),
        "storage_total": round(disk.total / 1024**3, 2),
        "storage_free": round(disk.free / 1024**3, 2),
        "storage_used": round((disk.total - disk.free) / 1024**3, 2),
        "ram": memory_info(),
        "local_ip": local_ip(),
        "screen_size": cmd(["wm", "size"]) or "Unavailable",
        "screen_density": cmd(["wm", "density"]) or "Unavailable",
        "network": "Wi-Fi/mobile network status depends on Android permissions"
    }


def do_action(action):
    info = device_info()
    results = []

    if action == "optimize":
        removed = 0
        for p in CACHE.glob("*.tmp"):
            try:
                p.unlink()
                removed += 1
            except OSError:
                pass
        results = [
            "Device and storage diagnostics completed.",
            f"Removed {removed} temporary file(s) from this tool's own cache.",
            "No other apps, game files, or Android system settings were modified."
        ]

    elif action == "game":
        results = [
            "Gaming readiness profile prepared.",
            "Review Android Game Mode and the game's official settings.",
            "No game data or anti-cheat files were modified."
        ]

    elif action == "sharp":
        results = [
            "Display size and density information collected where available.",
            "Use the game's official graphics settings for resolution and quality.",
            "No unsupported display settings were forced."
        ]

    elif action == "activate":
        results = [
            "MVP Sensi session activated in this web panel.",
            "This does not change touch sensitivity, CPU/GPU clocks, or game settings automatically."
        ]

    elif action == "network":
        results = [
            f"Local network IP: {info['local_ip']}",
            "Use this panel only on a trusted local network."
        ]

    elif action == "cleanup":
        removed = 0
        for p in CACHE.glob("*.tmp"):
            try:
                p.unlink()
                removed += 1
            except OSError:
                pass
        results = [
            f"Cleaned {removed} temporary file(s) belonging only to MVP Sensi.",
            "Other app data and Android files were left untouched."
        ]

    else:
        raise ValueError("Unknown action")

    return {
        "action": action,
        "device": info,
        "completed": results,
        "timestamp": int(time.time())
    }


class Handler(BaseHTTPRequestHandler):

    def reply(self, code, content_type, data):
        self.send_response(code)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        path = urlparse(self.path).path

        if path == "/health":
            self.reply(200, "text/plain", b"OK")
            return

        if path == "/":
            self.reply(
                200,
                "text/html; charset=utf-8",
                (ROOT / "web" / "index.html").read_bytes()
            )
            return

        if path.startswith("/assets/"):
            f = ROOT / path.lstrip("/")
            if f.is_file():
                content_type = (
                    "image/webp" if f.suffix.lower() == ".webp"
                    else "application/octet-stream"
                )
                self.reply(200, content_type, f.read_bytes())
                return

        if path == "/api/device":
            self.reply(
                200,
                "application/json",
                json.dumps(device_info()).encode()
            )
            return

        self.send_error(404)

    def do_POST(self):
        if urlparse(self.path).path != "/api/run":
            self.send_error(404)
            return

        try:
            n = int(self.headers.get("Content-Length", "0"))
            if n <= 0 or n > 10000:
                raise ValueError("Invalid request size")
            payload = json.loads(self.rfile.read(n))
            action = payload.get("action")
            self.reply(
                200,
                "application/json",
                json.dumps(do_action(action)).encode()
            )
        except Exception as e:
            self.reply(
                400,
                "application/json",
                json.dumps({"error": str(e)}).encode()
            )

    def log_message(self, *args):
        pass


print(f"MVP SENSI running on port {PORT}")
ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
