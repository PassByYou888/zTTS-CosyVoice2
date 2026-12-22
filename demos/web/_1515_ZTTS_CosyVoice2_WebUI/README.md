# 1515 - zTTS-CosyVoice2 Responsive WebUI / Mobile Web Demo

## Purpose

Desktop and mobile browsers open the same page, type text, and synthesize CosyVoice2 speech through the **LingoFuse HTTP Bridge** (`POST /TTS/tts.synthesize`) calling the local `TTS` app (`ipc:tts`). The page includes the built-in default voice `default_zh_female`, so no recording or reference-voice configuration is needed. After synthesis it shows an audio player, duration, synthesis time, RTF, file size, and a download button.

Desktop rendering: `../../screenshots/1515_webui_desktop.jpg`; narrow/mobile rendering: `../../screenshots/1515_webui_mobile.jpg`.

## Files

- `index.html`: single-page UI (inline CSS/JS, no external CDN dependencies), including sample text, built-in default voice, speed 0.5-2.0, a three-step guide, and a note that the first load takes 1-2 minutes; query parameters `?autosynth=1&autotext=...` can trigger automatic synthesis for screenshots/tests.
- `serve_web_demo.py`: Python standard-library HTTP server (default `0.0.0.0:8092`) providing `/`, `/api/health`, `POST /api/synthesize`, and `GET /audio/<wav>` (Range supported).
- `start_web_demo.ps1`: Windows one-click launcher for `tts_lf_service.py` + `vendor\lingofuse\bridge.py` + `serve_web_demo.py`; prints local and LAN URLs; `-Stop` stops the three processes started from this repository.
- `start_web_demo.sh`: Linux/macOS equivalent launcher; `--stop` stops them.

## Start (Windows)

```powershell
cd <repository>
$env:TTS_LAB_ROOT = '<data-root>'          # data root containing the model and worker venv
$env:TTS_LF_PYTHON = '<Python>\python.exe' # control Python (needs flask and requests)
python -m pip install flask requests        # HTTP Bridge dependencies
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

- PC access: `http://127.0.0.1:8092/`.
- Phone access: connect the phone and PC to the same LAN and open the `http://<PC-LAN-IP>:8092/` address printed by the script.
- Change ports: `start_web_demo.ps1 -WebPort 8093 -BridgePort 8082` (the proxy address follows `-BridgePort` automatically).
- Stop: append `-Stop` to the same command.

## Start (Linux)

```bash
export TTS_LAB_ROOT="$HOME/TTS_Lab"
python3 -m pip install flask requests
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
# Stop
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop
```

Starting the `ipc:tts` service on Linux requires the matching LingoFuse native library; use `BRIDGE_PORT` / `WEB_PORT` environment variables to change ports.

## Manual startup (without scripts, Windows example)

```powershell
# Terminal 1: service
$env:TTS_LAB_ROOT = '<data-root>'
python -X utf8 tts_lf_service.py --endpoint ipc:tts

# Terminal 2: LingoFuse HTTP Bridge (300-second timeout)
python -X utf8 vendor\lingofuse\bridge.py --endpoint ipc:tts --app TTS --port 8081 --timeout 300000 --no-precheck

# Terminal 3: web server
python -X utf8 demos\web\_1515_ZTTS_CosyVoice2_WebUI\serve_web_demo.py --port 8092 --bridge http://127.0.0.1:8081
```

## HTTP request flow

1. Browser sends `POST /api/synthesize` with body `{"text":"...","voice":"default_zh_female","speed":1.0}`.
2. `serve_web_demo.py` forwards it to LingoFuse HTTP Bridge `POST http://127.0.0.1:8081/TTS/tts.synthesize` with body `{"text":"...","engine":"cosyvoice2","voice":"default_zh_female","speed":1.0}`.
3. The Bridge converts it into a LingoFuse Call to App `TTS` (`ipc:tts`); the worker synthesizes a 24 kHz WAV and returns `audio_path`.
4. The proxy maps the WAV filename to same-origin `/audio/<name>`, so the browser can play and download directly without exposing local paths or causing cross-origin issues.

## Dependencies and troubleshooting

- Service dependencies: see root `docs/DEPENDENCIES.md` (control process Python 3.10+, worker Python 3.11 + torch 2.6.0 + `requirements/engine-cosyvoice2-py311.txt`).
- HTTP Bridge: control-process Python needs `flask` and `requests` (tested with Flask 3.1.3 and requests 2.34.2).
- Page reports Bridge not connected: confirm `bridge.py` is running and port 8081 is reachable; `/api/health` should return `ok: true`.
- Synthesis fails with `BRIDGE_UNREACHABLE` or times out: confirm `tts_lf_service.py` is running and `TTS_LAB_ROOT` and the worker Python/model paths in `config/service.json` are correct; the first model load takes about 80-100 seconds, and the Bridge timeout is set to 300 seconds.
- Phone cannot open the page: confirm the LAN IP printed by the script is correct, Windows Firewall allows inbound Python connections, and the phone and PC are on the same network segment.
- The default port 8092 avoids conflicts with services on port 8090; you can change it as needed.

## Verification (Windows x64)

- `/api/health`: `ok=true`, `bridge_http=200`, `tts.ping` returns `pong=true`.
- Real synthesis: 24 kHz WAV output, with metrics and final verification recorded in `source-data/demo/webui_final_test.json`.
- The desktop and mobile screenshots correspond to real synthesis results; screenshot files `demos/screenshots/1515_webui_desktop.jpg` and `1515_webui_mobile.jpg`; metadata in `source-data/demo/screenshots_manifest.json`.