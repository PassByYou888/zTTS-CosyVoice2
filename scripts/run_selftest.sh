#!/usr/bin/env bash
# Run an in-process CosyVoice2 self-test (spawns worker, synthesizes one sentence, prints JSON).
# Usage:
#   bash scripts/run_selftest.sh ["custom text"]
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
TEXT="${1:-Hello, this is the zTTS-CosyVoice2 self-test on Linux.}"

exec "$PY" -X utf8 "$ROOT/tts_lf_service.py" --selftest --engine cosyvoice2 --text "$TEXT"
