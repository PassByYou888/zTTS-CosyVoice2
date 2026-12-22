# zTTS-CosyVoice2

**Standalone single-backend text-to-speech (TTS) project: Alibaba CosyVoice2-0.5B (PyTorch, Apache-2.0) + LingoFuse service + Pascal client demo + responsive WebUI / mobile web demo + text-file batch demo + Linux helper scripts.**

zTTS splits each TTS backend into an independently downloadable, runnable, and publishable open-source repository. This is the third project in the family: `zTTS-CosyVoice2`, containing only the CosyVoice2 backend. The model is downloaded by default from the dedicated ModelScope repository `PassByYou888/tts-lf-cosyvoice2`. The naming rule keeps `zTTS-*` for text-to-speech and `zASR-*` for speech-to-text; they are not mixed.

## Highlights

- **Single-engine Python service**: `tts_lf_service.py` exposes LingoFuse App `TTS` (endpoint `ipc:tts`) with exactly one engine, `cosyvoice2`. Model loading and inference live in `src/ttslf/workers/cosyvoice2.py`.
- **CosyVoice2-0.5B (PyTorch)**: 24 kHz WAV; ships with a built-in default reference voice `default_zh_female`, so typing text is enough; an advanced zero-shot path accepts `ref_audio` + `ref_text`. GPU recommended; CPU also works.
- **Vendored upstream source**: `engines/CosyVoice/` (FunAudioLLM/CosyVoice, Apache-2.0, pinned commit `06becc8476ae40d1cb9afe8143e7311e650a301c`, 258 runtime files) is included in Git. Two small compatibility patches are applied: optional offline text frontend and ONNX Runtime CUDA detection with CPU fallback.
- **Standard-library model downloader**: `download_models.py` follows `config/models.json` to fetch 12 files (4,073,955,322 bytes, about 3.8 GiB) from `PassByYou888/tts-lf-cosyvoice2`, with size checks, SHA256 verification, and `.part` resume.
- **Pascal client and CLI demo (1514)**: `clients/pascal/` provides the client units; `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr` is adapted from `TTSPascal_Demo` into a 10-check single-backend self-test.
- **Responsive WebUI / mobile demo (1515)**: `demos/web/_1515_ZTTS_CosyVoice2_WebUI/` lets desktop or phone browsers synthesize, play, and download WAV via LingoFuse HTTP Bridge `POST /TTS/tts.synthesize`.
- **Text-file batch demo (1516)**: `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/` reads a `.txt` file, synthesizes paragraph by paragraph, and writes numbered WAV files, `manifest.json`, and an offline `report.html`.
- **Linux helpers**: `scripts/setup_linux.sh`, `scripts/run_selftest.sh`, `scripts/start_service.sh`, and `demos/web/.../start_web_demo.sh`. `config.py` translates the Windows `Scripts/python.exe` spelling to `bin/python` on POSIX automatically.
- **Verified on 2026-12-22 (GPU 环境（CUDA）, Windows x64, GPU 环境（CUDA）)**: FPC 3.2.2 build OK; Pascal demo `10/10 PASS`; GPU and CPU self-tests `ok=true`; WebUI and file batch demos synthesized real audio; model check `1/1` (12/12 files); downloader sample download verified.

## CPU and GPU

- **CPU: works.** `device` defaults to `auto` and falls back to CPU when CUDA is unavailable; `device=cpu` forces CPU and hides CUDA before `torch` is imported. Measured CPU self-test: `ok=true`, 5.4 s audio, synth 14.625 s, RTF 2.708.
- **GPU: recommended and verified.** On GPU 环境（CUDA） (GPU 环境（CUDA）, CUDA 12.6 driver, `torch 2.6.0+cu124`): GPU self-test `ok=true`, 6.4 s audio, synth 10.471 s, RTF 1.636; Pascal CLI 9.56 s audio, synth 15.35 s, RTF 1.61; warm WebUI 14.72 s audio, synth 19.81 s, RTF 1.346.
- Full installation details and troubleshooting: [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md) (Chinese).

## Python dependencies

Three separate layers:

1. **Control process and tools** (`tts_lf_service.py`, `src/ttslf/`, downloader, WebUI server, file batch): Python 3.10+ (tested 3.14.7), standard library + vendored LingoFuse binding only.
2. **CosyVoice2 worker**: Python 3.11 (tested 3.11.18). Install `torch==2.6.0` and `torchaudio==2.6.0` first (CPU or CUDA 12.4 wheels), then `requirements/engine-cosyvoice2-py311.txt` (transformers 4.51.3, diffusers 0.29.0, conformer 0.3.2, librosa 0.10.2, soundfile 0.12.1, HyperPyYAML 1.2.3, onnxruntime 1.18.0, etc.). `engines/CosyVoice` is vendored; do not `pip install cosyvoice`.
3. **LingoFuse HTTP Bridge**: Flask and requests in the control Python (tested Flask 3.1.3, requests 2.34.2). The Pascal demo does not need them.

```powershell
# CPU
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cpu
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt

# GPU (CUDA 12.4 wheels)
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
```

## Model download

- Default ModelScope repository: https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2
- Upstream ModelScope: https://www.modelscope.cn/models/iic/CosyVoice2-0.5B ; HuggingFace: https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B
- 12 files, about 3.8 GiB: `llm.pt`, `flow.pt`, `hift.pt`, `speech_tokenizer_v2.onnx`, `campplus.onnx`, `cosyvoice2.yaml`, plus `CosyVoice-BlankEN/model.safetensors`, `config.json`, `generation_config.json`, `tokenizer_config.json`, `vocab.json`, and `merges.txt`. Exact sizes and SHA256 values are in `config/models.json`.

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

Expected result: `模型完整 1 / 1，缺失文件 0，异常文件 0`. Model weights are not committed to Git. See [`docs/MODELS.md`](docs/MODELS.md) for details.

## Quick start (Windows x64)

```powershell
cd <repo>
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'

# 1) Check config and run an in-process self-test (does not occupy ipc:tts)
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine cosyvoice2 --text "你好，这是 zTTS-CosyVoice2 的自检合成。"

# 2) One-command WebUI demo (starts service + HTTP Bridge + Web server)
python -m pip install flask requests
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

Open `http://127.0.0.1:8092/` on the PC, or `http://<LAN-IP>:8092/` on a phone in the same Wi-Fi. The first request loads the model and can take 1–2 minutes; later requests typically take 8–22 seconds. Stop with the same script plus `-Stop`.

### Text-file batch demo (1516)

```powershell
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_zh.txt `
  --out-dir <tts-workspace>\out\file_demo_1516 --title "zTTS-CosyVoice2 file demo"
```

### Pascal CLI demo (1514, Windows x64)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto
```

Build requires FPC 3.2.2, the Z core Pascal units, and the LingoFuse Pascal binding. `--auto` launches the service, runs 10 checks, and stops it; the first model load is covered by a 300-second startup timeout. Measured result: `10/10 PASS`.

## Linux quick start

```bash
cd <repo>
export TTS_LAB_ROOT="$HOME/TTS_Lab"
bash scripts/setup_linux.sh            # CPU PyTorch by default; use --cuda for CUDA 12.4
python3 -m pip install flask requests  # control Python for HTTP Bridge
bash scripts/run_selftest.sh
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
```

Stop WebUI with `bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop`. The delivered test record was collected on Windows x64; Linux scripts and path adaptation are provided but were not re-run on a Linux machine in this delivery. Starting `ipc:tts` on Linux requires the platform build of LingoFuse; without it, use `scripts/run_selftest.sh` to verify the model inference path.

## Architecture

```mermaid
flowchart LR
  P["Pascal CLI 1514"] -->|"LingoFuse ipc:tts (App TTS)"| S["tts_lf_service.py (Python control process)"]
  W["WebUI 1515 (desktop / mobile)"] --> H["serve_web_demo.py :8092"]
  F["File Batch 1516 (text_file_demo.py)"] -->|"POST /TTS/tts.synthesize"| B["LingoFuse HTTP Bridge :8081"]
  H -->|"POST /TTS/tts.synthesize"| B
  B --> S
  S --> C["worker: cosyvoice2.py (Python 3.11 + PyTorch)"]
  C --> D["engines/CosyVoice (vendored upstream)"]
  C --> E["models/cosyvoice2 (12 files, ~3.8 GiB)"]
  C --> O["WAV output (24 kHz)"]
```

## Verified results (2026-12-22, GPU 环境（CUDA）, Windows x64 + GPU 环境（CUDA）)

- Pascal demo 10/10 PASS: 9.56 s WAV (24 kHz, 917,840 B), synth 15.35 s, RTF 1.61.
- GPU self-test: 6.4 s audio, synth 10.471 s, RTF 1.636.
- CPU self-test: 5.4 s audio, synth 14.625 s, RTF 2.708.
- Custom reference audio (`ref_audio` + `ref_text`): 4.56 s audio, synth 8.468 s, RTF 1.857, reference 3.48 s.
- WebUI: first request 99.6 s including model load, 14.52 s WAV (synth 22.787 s, RTF 1.569, 1,394,000 B); warm 14.72 s WAV (synth 19.81 s, RTF 1.346, 1,413,200 B).
- File batch: 3/3 segments, 53.5 s total; RTF 1.47 / 1.34 / 1.40.
- Model check: `1/1` complete, 0 missing, 0 corrupted; downloader sample verified against the ModelScope repository.
- Evidence files are under `source-data/demo/`.

## Scope and limitations

- GPU, CPU, Pascal, WebUI, and file batch were measured on Windows x64 (GPU 环境（CUDA）). Linux scripts are provided but not re-tested on Linux here; macOS/ARM are unverified.
- Only the CosyVoice2-0.5B backend is included. No native desktop GUI; use the Pascal CLI, responsive WebUI, or batch demo.
- First model load takes about 80–100 seconds; `fp16=false` by default for stability on older GPUs such as NVIDIA GPU.
- Model weights, LingoFuse native runtime binaries, FPC, and Z core units are not committed to Git.
- Custom reference audio is an advanced API path and is intentionally not exposed in the beginner WebUI; users are responsible for audio authorization and compliance.

## Documentation

- [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md) — dependency layers, CPU/GPU, Linux notes, troubleshooting (Chinese).
- [`docs/MODELS.md`](docs/MODELS.md) — model repository, file list, SHA256, default voice (Chinese).
- [`docs/DEMOS.md`](docs/DEMOS.md) — demos 1514 / 1515 / 1516 overview (Chinese).
- [`docs/BUILD_AND_RUN.md`](docs/BUILD_AND_RUN.md) — Windows and Linux build/run guide (Chinese).
- [`docs/API.md`](docs/API.md) — API fields and error codes (Chinese).
- [`PLATFORM_COMPATIBILITY.md`](PLATFORM_COMPATIBILITY.md) — verified platform matrix.
- [`llms.txt`](llms.txt) — compact machine-friendly index.

## License

- Project code and docs: Apache-2.0 (`LICENSE`).
- Third-party source, model weights, and dependencies: see `THIRD_PARTY_NOTICES.md` and `LICENSES/`.

## Demo screenshots

### 1514 · Pascal CLI 10/10 PASS output

![Pascal CLI 10/10 PASS](demos/screenshots/1514_pascal_cli.jpg)

### 1515 · WebUI desktop (LingoFuse HTTP Bridge → ipc:tts)

![WebUI desktop](demos/screenshots/1515_webui_desktop.jpg)

### 1515 · WebUI narrow / mobile layout

![WebUI mobile](demos/screenshots/1515_webui_mobile.jpg)

### 1516 · Text-file batch report (report.html)

![File batch report](demos/screenshots/1516_file_batch.jpg)

---

## Technology Systems

Classified by source files:

- Audio Codec & Speech (S16)
- Cross-Language RPC & Distributed Systems (S07)
- AI (S17)

## Code Statistics

- Code lines (non-empty, non-comment): 48,070
- Physical lines: 61,671
- Code files: 232
- Language breakdown: Python 40,793 (84.9%); Pascal 5,182 (10.8%); Shell/Bat/PS 1,615 (3.4%); HTML/CSS 480 (1.0%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded.
