#!/usr/bin/env bash
# zTTS-CosyVoice2 Linux setup helper
# Usage:
#   bash scripts/setup_linux.sh              # CPU PyTorch wheel (default)
#   bash scripts/setup_linux.sh --cuda       # CUDA 12.4 PyTorch wheel
# Environment:
#   TTS_LAB_ROOT   data root (default: $HOME/TTS_Lab)
#   PYTHON311      Python 3.11 executable (default: python3.11, fallback python3)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TTS_LAB_ROOT="${TTS_LAB_ROOT:-$HOME/TTS_Lab}"
PY="${PYTHON311:-python3.11}"
TORCH_INDEX="https://download.pytorch.org/whl/cpu"

for arg in "$@"; do
  case "$arg" in
    --cuda|--gpu) TORCH_INDEX="https://download.pytorch.org/whl/cu124" ;;
    -h|--help)
      echo "Usage: bash scripts/setup_linux.sh [--cuda]"
      echo "Creates $TTS_LAB_ROOT/envs/cosyvoice and installs torch/torchaudio + requirements."
      exit 0
      ;;
    *) echo "Unknown argument: $arg" >&2; exit 2 ;;
  esac
done

if ! command -v "$PY" >/dev/null 2>&1; then
  echo "Python 3.11 not found ($PY). Install python3.11 and python3.11-venv first." >&2
  exit 1
fi

VENV="$TTS_LAB_ROOT/envs/cosyvoice"
MODEL_DIR="$TTS_LAB_ROOT/models/cosyvoice2"
mkdir -p "$TTS_LAB_ROOT/envs" "$TTS_LAB_ROOT/models" "$TTS_LAB_ROOT/out"

if [ ! -x "$VENV/bin/python" ]; then
  echo "[1/4] Creating venv: $VENV"
  "$PY" -m venv "$VENV"
else
  echo "[1/4] Reusing venv: $VENV"
fi

VPY="$VENV/bin/python"
echo "[2/4] Installing PyTorch from $TORCH_INDEX"
"$VPY" -m pip install --upgrade pip
"$VPY" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url "$TORCH_INDEX"

echo "[3/4] Installing zTTS-CosyVoice2 worker requirements"
"$VPY" -m pip install -r "$ROOT/requirements/engine-cosyvoice2-py311.txt"

echo "[4/4] Checking model files"
export TTS_LAB_ROOT
if [ ! -f "$MODEL_DIR/llm.pt" ]; then
  echo "Model not found in $MODEL_DIR; downloading from ModelScope (about 3.8 GB)..."
  python3 "$ROOT/scripts/download_models.py" --hash --model cosyvoice2
fi
python3 "$ROOT/scripts/download_models.py" --check --hash --model cosyvoice2

cat <<EOF

Linux worker environment is ready.
  TTS_LAB_ROOT=$TTS_LAB_ROOT
  worker python: $VPY
  bridge deps (if using WebUI/HTTP Bridge): python3 -m pip install flask requests
  self-test: bash scripts/run_selftest.sh
EOF