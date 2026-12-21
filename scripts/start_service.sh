#!/usr/bin/env bash
# Start the zTTS-CosyVoice2 LingoFuse service in the foreground (App "TTS", endpoint ipc:tts).
# Requires LingoFuse native library for Linux available to the Python process.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PY="${TTS_LF_PYTHON:-python3}"
if [ -z "${TTS_LAB_ROOT:-}" ]; then
  if [ -d "$ROOT/data/models/cosyvoice2" ]; then
    export TTS_LAB_ROOT="$ROOT/data"
  elif [ -d "$HOME/TTS_Lab/models/cosyvoice2" ]; then
    export TTS_LAB_ROOT="$HOME/TTS_Lab"
  fi
fi
export PYTHONPATH="$ROOT/src${PYTHONPATH:+:$PYTHONPATH}"
exec "$PY" -X utf8 "$ROOT/tts_lf_service.py" --endpoint ipc:tts "$@"