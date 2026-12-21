#!/usr/bin/env bash
# Start (or stop) the zTTS-CosyVoice2 WebUI demo on Linux/macOS:
#   1) tts_lf_service.py (LingoFuse App TTS, endpoint ipc:tts)
#   2) vendor/lingofuse/bridge.py (HTTP bridge, port 8081, 300 s timeout)
#   3) serve_web_demo.py (WebUI + same-origin API, port 8092)
#
# Usage:
#   bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
#   bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop
# Optional env: TTS_LAB_ROOT, TTS_LF_PYTHON, BRIDGE_PORT, WEB_PORT
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../../.." && pwd)"
PY="${TTS_LF_PYTHON:-python3}"
BRIDGE_PORT="${BRIDGE_PORT:-8081}"
WEB_PORT="${WEB_PORT:-8092}"
LOGS="$ROOT/logs"
mkdir -p "$LOGS"

if [ -z "${TTS_LAB_ROOT:-}" ]; then
  if [ -d "$ROOT/data/models/cosyvoice2" ]; then
    export TTS_LAB_ROOT="$ROOT/data"
  elif [ -d "$HOME/TTS_Lab/models/cosyvoice2" ]; then
    export TTS_LAB_ROOT="$HOME/TTS_Lab"
  fi
fi
export PYTHONPATH="$ROOT/src${PYTHONPATH:+:$PYTHONPATH}"

stop_pidfile() {
  local f="$1" name="$2"
  if [ -f "$f" ]; then
    local pid
    pid="$(cat "$f" || true)"
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
      kill "$pid" 2>/dev/null || true
      echo "stopped $name pid=$pid"
    fi
    rm -f "$f"
  fi
}

if [ "${1:-}" = "--stop" ]; then
  stop_pidfile "$LOGS/web_demo_http.pid" "web"
  stop_pidfile "$LOGS/web_demo_bridge.pid" "bridge"
  stop_pidfile "$LOGS/web_demo_service.pid" "service"
  exit 0
fi

if [ "$PY" = "python3" ] && [ -n "${VIRTUAL_ENV:-}" ] && [ -x "$VIRTUAL_ENV/bin/python" ]; then
  PY="$VIRTUAL_ENV/bin/python"
fi

if [ -z "${TTS_LAB_ROOT:-}" ]; then
  echo "TTS_LAB_ROOT is not set and no data/models/cosyvoice2 or ~/TTS_Lab/models/cosyvoice2 found." >&2
  exit 1
fi
echo "TTS_LAB_ROOT = $TTS_LAB_ROOT"

if ! "$PY" -c "import flask, requests" >/dev/null 2>&1; then
  echo "Missing flask/requests for HTTP Bridge. Run: $PY -m pip install flask requests" >&2
  exit 1
fi

start_one() {
  local pidfile="$1" outlog="$2" errlog="$3" name="$4"; shift 4
  if [ -f "$pidfile" ] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
    echo "$name already running pid=$(cat "$pidfile")"
    return 0
  fi
  nohup "$@" >"$outlog" 2>"$errlog" &
  echo $! >"$pidfile"
  echo "$name started pid=$(cat "$pidfile")"
}

start_one "$LOGS/web_demo_service.pid" "$LOGS/web_demo_service_stdout.log" "$LOGS/web_demo_service_stderr.log" "tts service" \
  "$PY" -X utf8 "$ROOT/tts_lf_service.py" --endpoint ipc:tts
sleep 2

start_one "$LOGS/web_demo_bridge.pid" "$LOGS/web_demo_bridge_stdout.log" "$LOGS/web_demo_bridge_stderr.log" "LingoFuse HTTP Bridge" \
  "$PY" -X utf8 "$ROOT/vendor/lingofuse/bridge.py" --endpoint ipc:tts --app TTS --port "$BRIDGE_PORT" --timeout 300000 --no-precheck
sleep 2

start_one "$LOGS/web_demo_http.pid" "$LOGS/web_demo_http_stdout.log" "$LOGS/web_demo_http_stderr.log" "WebUI" \
  "$PY" -X utf8 "$HERE/serve_web_demo.py" --port "$WEB_PORT" --bridge "http://127.0.0.1:$BRIDGE_PORT"
sleep 1

echo ""
echo "Local : http://127.0.0.1:$WEB_PORT/"
if command -v hostname >/dev/null 2>&1; then
  for ip in $(hostname -I 2>/dev/null || true); do
    case "$ip" in
      *:*|127.*) ;;
      *) echo "Phone : http://$ip:$WEB_PORT/  (same Wi-Fi/LAN)" ;;
    esac
  done
fi
echo ""
echo "Stop  : bash \"$HERE/start_web_demo.sh\" --stop"