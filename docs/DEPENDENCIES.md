# zTTS-CosyVoice2 Dependencies

This document explains the dependencies of each layer in the project: Python control service + CosyVoice2 Python worker + Pascal interface + web/file demos. Follow the commands in order to get a working installation.

## 1. Three Python environments

- **Control layer:** `tts_lf_service.py` and `src/ttslf/` depend only on the Python standard library and the LingoFuse Python binding; tested with Python 3.14.7 (Python 3.10+ is supported).
- **HTTP Bridge / WebUI layer:** `vendor/lingofuse/bridge.py` requires Flask and requests (tested with Flask 3.1.3 and requests 2.34.2). `demos/web/.../serve_web_demo.py`, `text_file_demo.py`, and `scripts/download_models.py` use only the Python standard library.
- **Model worker layer:** `src/ttslf/workers/cosyvoice2.py` runs in a separate Python 3.11 environment and loads CosyVoice2-0.5B with `torch`, `torchaudio`, `transformers`, and related packages. Do not install model dependencies into the control-layer Python 3.14 environment.

## 2. Model worker installation (Python 3.11)

Recommended directory layout under `TTS_LAB_ROOT` (any writable directory works; the examples below use `${TTS_LAB_ROOT}`):

- `${TTS_LAB_ROOT}/pythons/`: Python 3.11 base interpreter or uv-managed directory.
- `${TTS_LAB_ROOT}/envs/cosyvoice/`: CosyVoice2 worker virtual environment.
- `${TTS_LAB_ROOT}/models/cosyvoice2/`: CosyVoice2-0.5B model files (not committed to Git).

Windows example (PowerShell):

```powershell
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
<Python>\python.exe -m venv "$env:TTS_LAB_ROOT\envs\cosyvoice"
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install --upgrade pip
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
```

Linux example (Bash):

```bash
export TTS_LAB_ROOT="$HOME/TTS_Lab"
python3.11 -m venv "$TTS_LAB_ROOT/envs/cosyvoice"
"$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install --upgrade pip
# GPU (CUDA 12.4): choose cu124 or a newer PyTorch wheel index matching the installed driver
"$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
# Pure CPU machine:
# "$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cpu
"$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install -r requirements/engine-cosyvoice2-py311.txt
```

On Windows, if `pyworld` has no prebuilt wheel, install the C++ build tools from Visual Studio Build Tools. On Linux, install `build-essential` and Python 3.11 headers (`python3.11-dev`). Linux commands follow the same upstream requirements, but the Linux flow has not been executed on a physical Linux machine in this delivery.

## 3. CPU and GPU support

- `config/service.json` defaults to `"device": "auto"`: CUDA is used when detected, otherwise CPU.
- Force GPU: set `"device": "cuda"`. If CUDA is unavailable, the worker reports a clear error instead of silently falling back.
- Force CPU: set `"device": "cpu"`. The worker hides CUDA before importing torch and runs the model on CPU.
- Verified on Windows x64 with `torch 2.6.0+cu124`: both GPU (`device=cuda`) and CPU (`device=cpu`) self-tests report `ok=true`; exact timing figures are in `source-data/demo/selftest_gpu.json` and `source-data/demo/selftest_cpu.json`.
- Conclusion: **GPU is recommended, and CPU also works.** The CosyVoice2-0.5B model is about 3.8 GiB; at least 16 GB of system memory is recommended, and 8 GB or more of GPU memory is recommended for GPU inference. Short sentences on GPU run around 1.3-1.9x real time, with longer text typically more stable.

## 4. Control layer and Bridge dependencies

- `tts_lf_service.py` does not require PyTorch, only Python 3.10+. The Pascal side needs FPC 3.2.2 (verified on Windows x64) and the LingoFuse native DLLs.
- The HTTP Bridge requires Flask and requests:

```powershell
python -m pip install flask==3.1.3 requests==2.34.2
```

- `vendor/lingofuse/bridge.py` is only a local HTTP forwarder; the WebUI and file batch demo connect to `http://127.0.0.1:8081` by default and forward to LingoFuse App `TTS` / endpoint `ipc:tts`.

## 5. Linux notes

- The Python service, worker, HTTP Bridge, WebUI, and file batch demo are cross-platform Python code; `scripts/setup_linux.sh`, `scripts/start_service.sh`, `scripts/start_web_demo.sh`, and `demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh` provide Linux entry points.
- `config/service.json` defaults to the Windows virtual environment path `${TTS_LAB_ROOT}/envs/cosyvoice/Scripts/python.exe`; `src/ttslf/config.py` automatically translates it to `${TTS_LAB_ROOT}/envs/cosyvoice/bin/python` on Linux/macOS. If a custom virtual environment location is used, update that field to the actual `bin/python` path; keep the model directory at `${TTS_LAB_ROOT}/models/cosyvoice2`.
- On Linux, LingoFuse requires a matching platform native library (such as `libLingoFuse.so`). Without it, skip the `ipc:tts` service and use `tts_lf_service.py --selftest`, or run the Pascal CLI demo on Windows. The WebUI and file batch HTTP Bridge also depend on the LingoFuse Python binding; without it, verify the worker with `--selftest` first.
- The Pascal build script `scripts/build_pascal_demo.ps1` and the launcher logic in `TTS.Service.Manager.pas` target Windows. On Linux, the same `clients/pascal/TTS.*.pas` client core can be compiled with Lazarus/FPC after replacing the LingoFuse library with the local platform build, but Linux Pascal has not been tested in this delivery.

## 6. Optional text frontend

- `config/service.json` sets `"text_frontend": "none"` by default, disabling the external `ttsfrd` / `wetext` text frontend to avoid automatic network downloads in offline environments; CosyVoice2's built-in punctuation cleanup and sentence splitting remain active.
- If fuller normalization of numbers and special symbols is needed, set this field to `"auto"` in an environment where `ttsfrd` or `wetext` is installed, and the worker will try to load it automatically.
- This delivery tests only `none`; all sample texts are ordinary natural-language sentences.