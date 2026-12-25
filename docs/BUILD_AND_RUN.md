# Build and Run Guide (Windows and Linux)

> **Z core units are bundled**: the complete Z core Pascal source copy ships in `demos\pascal\zcore`; `-ZCoreDir` / `Z_CORE_DIR` defaults to that folder, so no external Z core path is required.


This guide is written in the order a beginner can copy and run. Both platforms share the same Python service and demos; the Pascal CLI is verified on Windows x64.

## 0. Shortest path (Windows x64)

```powershell
cd <repository>
python -m pip install flask requests
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
$env:TTS_LF_PYTHON = '<Python>\python.exe'
python -X utf8 tts_lf_service.py --engines
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

Open `http://127.0.0.1:8092/` in a browser, type text, and click "Generate speech"; the first request loads the model and takes about 1-2 minutes. Stop the demo with:

```powershell
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1 -Stop
```

Prerequisite: create the worker virtual environment as described in `docs/DEPENDENCIES.md` and download the model as described in `docs/MODELS.md`.

## 1. Python service (control layer)

The control layer only needs Python 3.10+ (tested with 3.14.7); PyTorch is not required:

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
python -X utf8 tts_lf_service.py --info
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine cosyvoice2 --text "Hello, this is the zTTS-CosyVoice2 self-test."
```

- `--info`: prints service info JSON.
- `--engines`: prints the status of the single engine `cosyvoice2`; `python_ok=true` means the worker Python exists, and `model_ok=true` means the key model files are complete.
- `--selftest`: launches the worker directly, synthesizes one sentence, and prints JSON without occupying `ipc:tts`; useful for environment troubleshooting.
- Resident service:

```powershell
python -X utf8 tts_lf_service.py --endpoint ipc:tts
# Or start in the background
powershell -ExecutionPolicy Bypass -File scripts\start_service.ps1
```

`start_service.ps1` looks for the configured model directory and `TTS_LAB_ROOT` and sets `PYTHONPATH`.

## 2. LingoFuse HTTP Bridge (required by WebUI / file batch demo)

```powershell
python -m pip install flask requests
python -X utf8 vendor\lingofuse\bridge.py --endpoint ipc:tts --app TTS --port 8081 --timeout 300000 --no-precheck
```

The Bridge forwards `POST /TTS/tts.synthesize` to App `TTS` (`ipc:tts`). `--timeout 300000` is in milliseconds, ensuring the first CosyVoice2 model load (80-100 seconds) does not time out.

## 3. WebUI / mobile web demo (1515)

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

The script starts three background processes:

1. `tts_lf_service.py --endpoint ipc:tts` (LingoFuse service)
2. `vendor/lingofuse/bridge.py` (HTTP Bridge, 8081)
3. `serve_web_demo.py` (WebUI, 8092)

- Local access: `http://127.0.0.1:8092/`
- Phone access: connect the phone and PC to the same Wi-Fi and open the `http://<PC-LAN-IP>:8092/` URL printed by the script.
- Change ports: use `-WebPort` / `-BridgePort` on Windows; on Linux use environment variables `WEB_PORT` / `BRIDGE_PORT`.
- Stop: append `-Stop` (Linux: `--stop`).

You can also start the three processes manually in separate terminals; see `demos/web/_1515_ZTTS_CosyVoice2_WebUI/README.md`.

## 4. Text-file batch synthesis demo (1516)

Start the service and Bridge first (the simplest way is to run `start_web_demo.ps1` above), then:

```powershell
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_en.txt `
  --out-dir <data-root>\out\file_demo_1516 `
  --title "zTTS-CosyVoice2 File Batch Demo"
```

The output directory contains three numbered WAV files, `manifest.json`, and an offline `report.html`. See the demo `README.md` for all options.

## 5. Pascal CLI demo (1514, Windows x64)

### 5.1 Copy LingoFuse native DLLs

The four runtime files are not distributed in Git: `LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, and `mimalloc-redirect.dll`.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
```

The script supports `-Source`, `$env:LF_RUNTIME_DIR`, a sibling `LingoFuse\Binary` directory, and other sources; you can also copy the files into `deploy\` manually.

### 5.2 Build

Requires FPC 3.2.2 (`<Lazarus>\fpc\3.2.2\bin\x86_64-win64\fpc.exe`), the Z core Pascal units, and the LingoFuse Pascal bindings. Set `FPC`, `Z_CORE_DIR`, and `LINGOFUSE_PASCAL_DIR` if they are not in the default search paths:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
```

> Pascal Make: the .lpi project is generated/corrected by `demos\pascal\pmmake.pms`; build with `pmmake demos\pascal\pmmake.pms --build --mode=Release` (Z core units must be on the global FPC path).

This produces `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe` and copies the four DLLs from `deploy\` next to the exe. If tool directories differ, pass `-Fpc`, `-ZCoreDir`, `-LingoFusePascalDir`, or `-Out`.

### 5.3 Run

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --synth --engine=cosyvoice2 --text="Hello, world."
```

- `--auto`: starts the service, connects to `ipc:tts`, runs 10 self-checks, and stops the service; the startup wait timeout is set to 300 seconds in `TTS.Service.Manager.pas` for the first model load.
- Results are written to `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI_result.json` and `_run.log`; verified result is **10/10 PASS**, with evidence copied to `source-data/demo/`.
- Make sure `ipc:tts` is not occupied by another service; if an instance of this service is already running, `--auto` attaches to it and may stop it when finished.

## 6. Linux run steps

On Linux, the Python service, worker, Bridge, WebUI, and file batch demo use the same code; `config.py` automatically translates `Scripts/python.exe` in the default config to `bin/python`.

```bash
cd <repository>
export TTS_LAB_ROOT="$HOME/TTS_Lab"
bash scripts/setup_linux.sh            # CPU PyTorch by default; use --cuda for CUDA
python3 -m pip install flask requests  # control Python needs Flask + requests
bash scripts/run_selftest.sh           # launch worker self-test
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
```

- Open `http://127.0.0.1:8092/` in a browser; stop with `bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop`.
- `scripts/setup_linux.sh --cuda` uses the `cu124` PyTorch wheel index for NVIDIA GPUs with matching drivers.
- On Linux, LingoFuse needs the matching platform native library (for example `libLingoFuse.so`) to start the `ipc:tts` service and Bridge; without it, use `bash scripts/run_selftest.sh` to verify model inference.
- Linux Pascal builds have not been tested in this delivery; `clients/pascal/` source avoids Delphi-only features, but the launcher and DLL names target Windows. On Linux, verify with the WebUI, file batch demo, and HTTP Bridge first.
- The verified platform in this delivery is Windows x64 for GPU and CPU; Linux commands follow the same dependencies, and actual Linux results should be confirmed on the target machine.

## 7. Troubleshooting

- **First synthesis is slow (80-100 seconds):** CosyVoice2-0.5B needs time to load for the first time; the WebUI and Bridge timeouts are set to 300 seconds, and later sentences take about 8-22 seconds. The Pascal startup timeout is also 300 seconds.
- **`python_ok=false`:** the virtual environment pointed to by `python` in `config/service.json` does not exist; check `TTS_LAB_ROOT` and the `envs/cosyvoice` location.
- **`model_ok=false`:** the model directory is incomplete; run `python scripts/download_models.py --check --hash --model cosyvoice2` to see missing files.
- **`ipc:tts` is occupied or service startup fails:** stop any other TTS service using the same endpoint (including older TTS-LF multi-engine services); only one service instance can occupy `ipc:tts` at a time.
- **Phone cannot open the WebUI:** confirm the phone and PC are on the same network segment, Windows Firewall allows inbound Python connections, and the LAN IP printed by the script is correct.
- **Pascal `--auto` times out or returns old engine data:** usually an old `tts_lf_service.py` process is occupying `ipc:tts`. Stop the old process before running `--auto`.
- **CPU is slower than GPU:** CPU RTF is roughly 2.7 and GPU RTF roughly 1.3-1.9 on the verified setup; if CUDA is available, set `device=cuda` or keep `auto`.