# zTTS-CosyVoice2

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capabilities.html?cat=voice](https://zpascal.net/capabilities.html?cat=voice) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/zTTS-CosyVoice2/issues)


> **Development philosophy: human-centered, AI-assisted.** All of Lao Zhang's projects follow this principle: without AI, people can still competently take over and continue the existing development. For example, you can take a repository's code and carry on development completely independently of AI, relying on the source code, documentation and standard engineering workflows; AI is a force that accelerates development, not a barrier to taking over a project.

**Standalone single-backend text-to-speech (TTS) project: CosyVoice2-0.5B (PyTorch, Apache-2.0) + LingoFuse service + Pascal client and CLI demo + responsive WebUI / mobile web demo + text-file batch synthesis demo + Linux helper scripts.**

The zTTS series splits every TTS backend into its own downloadable, runnable, independently published open-source repository. This is project 3 of the series: `zTTS-CosyVoice2`. It contains only the CosyVoice2 backend and downloads model weights by default from the dedicated ModelScope repository `PassByYou888/tts-lf-cosyvoice2`. The naming rule keeps `zTTS-*` for text-to-speech and `zASR-*` for speech-to-text; the two families are never mixed.

---

## Highlights

- **Single-engine Python service:** `tts_lf_service.py` exposes LingoFuse App `TTS` (endpoint `ipc:tts`) and registers only the `cosyvoice2` engine. Model loading and synthesis are implemented in `src/ttslf/workers/cosyvoice2.py`.
- **CosyVoice2-0.5B (PyTorch):** produces 24 kHz WAV. A built-in reference voice `default_zh_female` allows synthesis by typing text alone; an advanced zero-shot path accepts `ref_audio` + `ref_text`. GPU is recommended, and CPU also works.
- **Vendored upstream source:** `engines/CosyVoice/` (FunAudioLLM/CosyVoice, Apache-2.0, pinned commit `06becc8476ae40d1cb9afe8143e7311e650a301c`, 258 runtime files) ships with the repository; no network clone is needed. Two small local compatibility patches are applied for the offline text frontend and ONNX Runtime CUDA detection.
- **Standalone model downloader:** `download_models.py` uses only the Python standard library and fetches 12 files (4,073,955,322 bytes, about 3.8 GiB) from `PassByYou888/tts-lf-cosyvoice2` according to `config/models.json`, with size checks, SHA256 checks, and `.part` resume.
- **Pascal client and CLI demo (1514):** `clients/pascal/` contains the client units; `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr` is adapted from `TTSPascal_Demo` into a 10-check single-backend self-test.
- **Responsive WebUI / mobile web demo (1515):** `demos/web/_1515_ZTTS_CosyVoice2_WebUI/` lets desktop or mobile browsers synthesize, play, and download WAV through LingoFuse HTTP Bridge `POST /TTS/tts.synthesize`. It includes a three-step beginner guide and a note that the first load takes 1-2 minutes.
- **Text-file batch synthesis demo (1516):** `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/` reads a `.txt` file, synthesizes each paragraph, and writes numbered WAV files, `manifest.json`, and an offline `report.html` with audio players.
- **Linux support:** the same Python service and demos include `scripts/setup_linux.sh`, `scripts/run_selftest.sh`, `scripts/start_service.sh`, and `demos/web/.../start_web_demo.sh`; `config.py` automatically adapts `Scripts/python.exe` to `bin/python`.
- **Verified on Windows x64:** FPC 3.2.2 build succeeds; the Pascal demo reports `10/10 PASS`; both CPU and CUDA self-tests report `ok=true`; WebUI and file-batch demos synthesize real audio; model verification reports `1/1` model (12/12 files); downloader sample download passes verification.

---

## Can it run on CPU and GPU?

- **CPU: yes.** `device` in `config/service.json` defaults to `auto`, which falls back to CPU when CUDA is unavailable. Setting `device` to `cpu` forces CPU and hides CUDA before `torch` is imported. CPU self-tests pass with `ok=true`.
- **GPU: recommended and verified.** Set `device` to `cuda` or `gpu` to require CUDA; the worker reports a clear error if CUDA is unavailable. With CUDA available and `torch 2.6.0+cu124`, GPU self-tests pass with `ok=true`, and the Pascal and WebUI demos synthesize real audio.
- Detailed installation steps, dependencies, and troubleshooting are in [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md).

---

## Where are the models downloaded from?

- Dedicated ModelScope repository (default download source): https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2
- Upstream ModelScope: https://www.modelscope.cn/models/iic/CosyVoice2-0.5B ; HuggingFace: https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B
- 12 runtime files, about 3.8 GiB: `llm.pt`, `flow.pt`, `hift.pt`, `speech_tokenizer_v2.onnx`, `campplus.onnx`, `cosyvoice2.yaml`, and `CosyVoice-BlankEN/` files `model.safetensors`, `config.json`, `generation_config.json`, `tokenizer_config.json`, `vocab.json`, `merges.txt`. Exact sizes and SHA256 values are recorded in `config/models.json`.
- Download and verify:

```powershell
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

Expected result: `1 / 1 models complete, 0 missing files, 0 abnormal files`. Model weights are not committed to Git; see [`docs/MODELS.md`](docs/MODELS.md) and `THIRD_PARTY_NOTICES.md` for details and licenses.

---

## Quick start (Windows x64)

### 1. Prepare the data root

The service uses `TTS_LAB_ROOT` as the data root for the worker virtual environment, models, and output files. If it is not set, the default is `<repository>\data`. The examples below use a `data` folder inside the repository:

```powershell
cd <repository>
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
$env:TTS_LF_PYTHON = '<Python>\python.exe'
```

### 2. Prepare the worker environment and download the model

```powershell
<Python>\python.exe -m venv "$env:TTS_LAB_ROOT\envs\cosyvoice"
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

In `config\service.json`, the engine `python` defaults to `${TTS_LAB_ROOT}\envs\cosyvoice\Scripts\python.exe`; on Linux it is automatically translated to `bin/python`. Change it if your virtual environment is elsewhere.

### 3. Check and start the service

```powershell
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine cosyvoice2 --text "Hello, this is the zTTS-CosyVoice2 self-test."
python -X utf8 tts_lf_service.py --endpoint ipc:tts
```

`--engines` should show exactly one engine, `cosyvoice2`, with `python_ok=true` and `model_ok=true`. `--selftest` prints JSON directly and does not occupy `ipc:tts`; the resident service occupies `ipc:tts`, so only one service instance can run at a time.

### 4. Start the WebUI / mobile demo in one command

```powershell
python -m pip install flask requests
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

Default ports: Bridge `8081`, WebUI `8092`. To stop, append `-Stop` to the same command. See `docs/BUILD_AND_RUN.md` for manual startup steps.

### 5. Run the text-file batch demo

```powershell
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_en.txt `
  --out-dir <data-root>\out\file_demo_1516 --title "zTTS-CosyVoice2 File Batch Demo"
```

Open `report.html` in the output directory to listen to and download the generated WAV files. See `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md`.

### 6. Prepare LingoFuse native DLLs and build the Pascal demo

The Pascal side needs four LingoFuse native DLLs (`LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, and `mimalloc-redirect.dll`). They are not distributed in the Git repository:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
```

> Pascal Make: the .lpi project is generated/corrected by `demos\pascal\pmmake.pms`; build with `pmmake demos\pascal\pmmake.pms --build --mode=Release` (Z core units must be on the global FPC path).

Building requires Lazarus 4.8 / FPC 3.2.2 (`<Lazarus>\fpc\3.2.2\bin\x86_64-win64\fpc.exe`), the Z core Pascal units (`<core-lib>` or `<workspace>\rootlink`), and the LingoFuse Pascal bindings (`<lingofuse-root>\pascal` or `<workspace>\rootlink\LingoFuse\pascal`). Full instructions are in [`docs/BUILD_AND_RUN.md`](docs/BUILD_AND_RUN.md).

### 7. Run the Pascal demo

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --synth --engine=cosyvoice2 --text="Hello, world."
```

`--auto` starts the single-engine service, runs 10 checks, and stops the service. Results are written to `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI_result.json` and `_run.log`. Expected result: `RESULT: 10/10 PASS` (exit 0). The first model load takes about 80-100 seconds; the Pascal startup wait timeout is set to 300 seconds.

---

## Linux quick start

```bash
cd <repository>
export TTS_LAB_ROOT="$HOME/TTS_Lab"
bash scripts/setup_linux.sh            # CPU PyTorch by default; use --cuda for NVIDIA GPUs
python3 -m pip install flask requests  # control process for the HTTP Bridge
bash scripts/run_selftest.sh           # self-test
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
```

- Stop WebUI: `bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop`.
- Note: the full GPU/CPU/Pascal/WebUI/file-batch verification was performed on Windows x64. Linux scripts, path adaptation, and dependency commands are provided but have not yet been re-run on a physical Linux machine. Starting the `ipc:tts` service on Linux requires the corresponding LingoFuse native library; without it, use `bash scripts/run_selftest.sh` to verify model inference.

---

## Architecture

```mermaid
flowchart LR
  P["Pascal CLI 1514"] -->|"LingoFuse ipc:tts (App TTS)"| S["tts_lf_service.py (Python control process)"]
  W["WebUI 1515 (desktop / mobile browser)"] --> H["serve_web_demo.py :8092"]
  F["File Batch 1516 (text_file_demo.py)"] -->|"POST /TTS/tts.synthesize"| B["LingoFuse HTTP Bridge :8081 (vendor/lingofuse/bridge.py)"]
  H -->|"POST /TTS/tts.synthesize"| B
  B --> S
  S --> C["worker: cosyvoice2.py (Python 3.11 + PyTorch, GPU recommended / CPU supported)"]
  C --> D["engines/CosyVoice (vendored upstream source)"]
  C --> E["models/cosyvoice2 (CosyVoice2-0.5B, 12 files, about 3.8 GiB)"]
  C --> O["WAV output (24 kHz)"]
```

---

## Repository layout

- `tts_lf_service.py`: service entry point (`--info`, `--engines`, `--selftest --engine cosyvoice2`, resident service).
- `src/ttslf/`: service configuration, engine management, LingoFuse transport, protocol, and the single worker `workers/cosyvoice2.py`.
- `engines/CosyVoice/`: vendored FunAudioLLM/CosyVoice upstream source (Apache-2.0, 258 files, with two local patches in `cosyvoice/cli/frontend.py`).
- `assets/voices/default_zh_female.wav`: bundled default reference audio (about 3.48 seconds).
- `config/models.json`: CosyVoice2-0.5B model manifest (12 files, sizes and SHA256 values, source `PassByYou888/tts-lf-cosyvoice2`).
- `config/service.json`: service configuration for the single engine `cosyvoice2` (`device` defaults to `auto`; can be set to `cuda` or `cpu`).
- `download_models.py`, `scripts/download_models.py`: model downloader and verifier.
- `vendor/lingofuse/`: LingoFuse Python binding and HTTP Bridge (MIT; used by the service process and WebUI to call the native library).
- `clients/pascal/`: Pascal client units (`TTS.Client.pas`, `TTS.Service.Manager.pas`, and other units plus the LingoFuse binding).
- `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/`: Pascal CLI demo source; build output goes to `demos/pascal/Binary/` (exe/dll ignored by `.gitignore`).
- `demos/web/_1515_ZTTS_CosyVoice2_WebUI/`: responsive WebUI / mobile web demo (`index.html`, `serve_web_demo.py`, `start_web_demo.ps1`, `start_web_demo.sh`).
- `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`: text-file batch synthesis demo (`text_file_demo.py`, `sample_en.txt`).
- `demos/screenshots/`: real running screenshots (JPG, embedded at the bottom of this README).
- `scripts/`: Windows PowerShell and Linux Bash scripts for setup, startup, self-test, and download.
- `requirements/engine-cosyvoice2-py311.txt`: pinned worker dependencies.
- `source-data/demo/`: sanitized run evidence (Pascal result/log, CPU/GPU self-test JSON, file-batch report and manifest, model check, screenshot manifest).
- `docs/`: dependency, model, demo, build/run, and API documentation.
- `LICENSES/`, `THIRD_PARTY_NOTICES.md`, `LICENSE`: licenses and third-party notices.

---

## Verification notes (Windows x64)

- **Pascal demo:** `10/10 PASS`, exit 0, covering service start/attach, connect, `tts.info`, `tts.list_engines`, `tts.list_voices`, CosyVoice2 synthesis with RIFF/WAVE validation, unknown-engine error, empty-text error, worker ready, and service stop.
- **Service self-tests:** CPU (`device=cpu`) and CUDA (`device=cuda`) both pass with `ok=true`; the latest sanitized JSON evidence is in `source-data/demo/`.
- **WebUI demo:** `/api/health` returns `ok=true` and Bridge HTTP 200; desktop and mobile screenshots are captured from real synthesis runs, with output around 24 kHz WAV and RTF below 2.0 after warm-up.
- **File batch demo:** the English sample file synthesizes all 3 segments successfully, producing 3 WAV files, `manifest.json`, and `report.html`; see `source-data/demo/`.
- **Model check:** `download_models.py --check --hash --model cosyvoice2` reports `1 / 1 models complete, 0 missing files, 0 abnormal files` (12/12 files). A small two-file sample download from the dedicated ModelScope repository passes verification.
- Evidence files live in `source-data/demo/`; the screenshot manifest is `source-data/demo/screenshots_manifest.json`.

---

## Models and upstream

- Model: CosyVoice2-0.5B (FunAudioLLM, Apache-2.0); upstream code https://github.com/FunAudioLLM/CosyVoice.
- Dedicated ModelScope repository: https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2 (the default download source for this repository; it only mirrors the upstream model and claims no additional copyright over the third-party weights).
- This repository is extracted from the single-backend runtime of TTS-LF (version 0.1.0), keeping only the service, worker, vendored upstream source, model manifest, and configuration required by CosyVoice2. The Pascal demo source is adapted from the author's `TTSPascal_Demo`; the WebUI and file-batch demos were added for this repository.

---

## Lazarus GUI demos (8, distinct showcase themes)

Besides the CLI self-test, this repository ships eight Lazarus + FPC (LCL) native Windows GUI demos under the **CosyVoice CloneLab** theme, all using the same LingoFuse `TTS` / `ipc:tts` endpoint:

- `_1610_ZTTS_CosyVoice2_Studio` (Clone Dubbing Desk / 克隆配音工作台): Single-sentence voice workbench
- `_1611_ZTTS_CosyVoice2_Presets` (Dubbing Cards / 配音风格卡): Scene preset deck
- `_1612_ZTTS_CosyVoice2_Batch` (Episode Queue / 长剧集队列): Batch reading queue
- `_1613_ZTTS_CosyVoice2_Voices` (Voice Closet / 声音衣橱): Voice audition room
- `_1614_ZTTS_CosyVoice2_Diag` (Engine Console / 引擎控制台): Engine health station
- `_1646_ZTTS_CosyVoice2_Story` (Dubbing Timeline / 分镜配音时间线): Storyboard sequencer
- `_1647_ZTTS_CosyVoice2_Duel` (Clone Duel / 双声克隆对决): A/B voice duel
- `_1648_ZTTS_CosyVoice2_PhrasePad` (Dubbing Phraseboard / 配音词库板): Phrase palette

Every form is a real `.lfm` design file paired with `.pas` event/business code (no batch creation of standard controls in code), body text >= 12pt, and purpose plus click path are printed at the top of each window. Each program supports `--auto` and `--shot`. See `demos/pascal/README.md` for click paths, run/build commands and `demos/pascal/LEDGER.md` for the id ledger.

## Known scope

- GPU, CPU, Pascal, WebUI, and file-batch flows are verified on Windows x64; Linux scripts and path adaptation are provided but not re-tested on a Linux machine; macOS/ARM is untested.
- Only the CosyVoice2-0.5B backend is included; other TTS engines are not included.
- Desktop GUIs are provided as eight Lazarus + FPC (LCL) programs (5 core workbenches + 3 showcase roles) in `demos/pascal/`; in addition, the project provides a Pascal CLI demo, a responsive WebUI, and a text-file batch demo.
- Default `device=auto`; `fp16=false` (stability first on older cards). The first model load takes about 80-100 seconds, and random sampling can slightly vary durations and RTF.
- Model weights, LingoFuse native runtimes, FPC, and Z core source are not distributed in Git; `engines/CosyVoice` is vendored upstream source (Apache-2.0).
- Custom reference audio (zero-shot cloning) is provided only as an advanced API capability and is not exposed in the beginner WebUI; users must ensure they have the rights to use reference audio and comply with applicable regulations.

---

## Documentation

- [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md): three-layer Python dependencies, CPU/GPU support, installation, Linux notes, and troubleshooting.
- [`docs/MODELS.md`](docs/MODELS.md): model repository, 12-file manifest, SHA256 values, download verification, and built-in reference voice.
- [`docs/DEMOS.md`](docs/DEMOS.md): flow, startup, and verification of demos 1514, 1515, and 1516.
- [`docs/BUILD_AND_RUN.md`](docs/BUILD_AND_RUN.md): Windows and Linux build from scratch, service startup, Pascal build, and run steps.
- [`docs/API.md`](docs/API.md): LingoFuse APIs, HTTP Bridge routes, request fields, and error codes.
- [`PLATFORM_COMPATIBILITY.md`](PLATFORM_COMPATIBILITY.md): verified platform and compiler scope.
- [`demos/README.md`](demos/README.md): demo overview and entry points.

---

## License

- Project-owned code and documentation: Apache-2.0, see `LICENSE`.
- Third-party source, model weights, and dependency licenses: see `THIRD_PARTY_NOTICES.md` and `LICENSES/`.

---

## Python dependencies

The repository uses three separate Python environments. Do not mix them into one environment.

1. **Control process and tool scripts** (`tts_lf_service.py`, `src/ttslf/`, `scripts/download_models.py`, `serve_web_demo.py`, `text_file_demo.py`): Python 3.10+ (tested with 3.14.7), standard library plus the vendored `vendor/lingofuse` binding. No third-party packages are required.
2. **CosyVoice2 worker inference environment** (`src/ttslf/workers/cosyvoice2.py`): Python 3.11 (tested with 3.11.18). Install `torch==2.6.0` and `torchaudio==2.6.0` first (CPU or CUDA 12.4 wheels), then install the pinned core packages in `requirements/engine-cosyvoice2-py311.txt`:
   - Model and inference: `transformers==4.51.3`, `tokenizers==0.21.4`, `diffusers==0.29.0`, `conformer==0.3.2`, `x-transformers==2.11.24`, `lightning==2.2.4`, `einops==0.8.2`, `wetext==0.0.4`.
   - Audio and numeric: `librosa==0.10.2`, `soundfile==0.12.1`, `numpy==1.26.4`, `scipy==1.17.1`, `pyworld==0.3.5`, `matplotlib==3.11.2`.
   - Configuration and runtime: `HyperPyYAML==1.2.3`, `hydra-core==1.3.2`, `omegaconf==2.3.0`, `onnx==1.16.0`, `onnxruntime==1.18.0` (use `onnxruntime-gpu==1.18.0` on Linux GPU), `openai-whisper==20231117`, `modelscope==1.40.3`, `fastapi==0.115.6`, `uvicorn==0.30.0`.
   - `engines/CosyVoice` is already vendored, so **`pip install cosyvoice` is not needed**, and the wetext/ttsfrd text frontend is not downloaded at runtime (default `text_frontend=none`).
3. **LingoFuse HTTP Bridge:** install `flask` and `requests` in the control-process Python (tested with Flask 3.1.3 and requests 2.34.2). The Pascal demo does not need Flask or requests.

CPU and GPU worker installation commands:

```powershell
# CPU worker
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cpu
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt

# GPU worker (CUDA 12.4 wheel; then set "device": "cuda" in config\service.json, or keep auto)
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
```

---

## Technology Systems

Classified by source files:

- Audio Codec & Speech (S16)
- Cross-Language RPC & Distributed Systems (S07)
- AI (S17)

---

## Code Statistics

- Code lines (non-empty, non-comment): 48,070
- Physical lines: 61,671
- Code files: 232
- Language breakdown: Python 40,793 (84.9%); Pascal 5,182 (10.8%); Shell/Bat/PS 1,615 (3.4%); HTML/CSS 480 (1.0%)
- Counting rules: code lines are non-empty, non-comment lines; binaries and form/project descriptor files are excluded.

---

## Hypothetical AI Regeneration Cost Estimate

> Note: This repository was not necessarily written entirely by AI; much of the code may be human-written. The figures below are only a hypothetical budget for regenerating the entire codebase with AI from scratch, not actual expenses. Based on December 2026 API list prices (1 USD ≈ 7.1 CNY), assuming daytime work (no DeepSeek off-peak discount) and, based on statistical estimates, an average of 3 or more failed attempts per project; here we conservatively assume 3 failures (1 success + 3 failed retries = 4 attempts in total), with 5x source tokens for input and 2x for output per attempt, excluding caching and Batch discounts.
>
> No project is conjured out of thin air: every project is built through repeated failures, setbacks, and retries, which is the normal way an AI agent develops software. Before agents and the AI era became mainstream, the author also frequently overturned his own designs and architectures; each overturn was a step forward, and each overturn meant starting over from scratch. Traces of this evolution can be seen in projects such as ZServer4D and in the path from ZNet to ZNetV2.

- Source size: about 734,836 tokens (estimated at 3.34 characters/token)
- Estimated token consumption: about 14,696,720 input tokens, about 5,878,688 output tokens
- DeepSeek (deepseek-v4-pro daytime): about ¥291 ($40.99)
- Claude (Claude Sonnet 5.5/5.6): about ¥626 ($88.18)
- GPT (GPT-6.2 Sol): about ¥626 ($88.18)

---

## Demo screenshots

### 1514 - Pascal CLI 10/10 PASS output

![Pascal CLI 10/10 PASS](demos/screenshots/1514_pascal_cli.jpg)

### 1515 - WebUI desktop (LingoFuse HTTP Bridge to ipc:tts)

![WebUI desktop](demos/screenshots/1515_webui_desktop.jpg)

### 1515 - WebUI narrow / mobile layout

![WebUI mobile layout](demos/screenshots/1515_webui_mobile.jpg)

### 1516 - Text-file batch synthesis report (report.html)

![File batch report](demos/screenshots/1516_file_batch.jpg)

---

## 授权与法律风险自评清单

> 本清单为工程自评，不构成法律意见，也不构成权利无瑕疵担保；使用或分发前请阅读根 `LICENSE`、`THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

- **根许可**：Apache-2.0（见根目录 `LICENSE`）；第三方组件保留其原许可。
- **源码再分发**：保留根 `LICENSE`、版权声明、源文件头归属与第三方许可提示；修改第三方文件须保留原声明并注明修改。
- **二进制与模型分发**：随包附带本仓库的许可与第三方声明；若 Release 附件包含第三方库/模型，按上游要求附带其许可全文与归属。
- **商业/闭源分发**：核对根许可与全部第三方许可的署名、源代码提供、专利及再分发义务。
- **专利与标准**：如涉及编解码、算法、模型或行业标准，仓库许可不授予专利许可，商业分发前自行做 FTO/专利评估。
- **无担保**：软件按“现状”提供，不附带适销性、特定用途适用性或不侵权担保，使用风险自担。
- **结论**：如不能接受上述任一残余风险，请先替换相关组件、取得授权或停止使用/分发。

## About the author

**Lao Zhang (QQ: 600585)** — independent developer (PassByYou888), maintaining the Z-family open-source projects. Projects and feedback: <https://github.com/PassByYou888>.

<!-- ZMODELS:START -->
## 可用大模型（ModelScope PassByYou888）

本项目的本地大模型由 [PassByYou888](https://www.modelscope.cn/organization/PassByYou888) 托管在 ModelScope，共 3 个适用模型；每个模型在本项目中的作用、原始发源地（上游）、许可与下载命令见 [MODELS.md](MODELS.md)，网站存档见 [zpascal.net/models.html](https://zpascal.net/models.html)。

适用模型：`moss-tts-nano-100m`、`vibevoice-1.5b`、`moss-ttsd-v0.5`
<!-- ZMODELS:END -->
