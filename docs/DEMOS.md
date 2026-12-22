# Demo Overview (1514 / 1515 / 1516)

zTTS-CosyVoice2 provides three beginner-friendly entry points based on real CosyVoice2-0.5B inference and the LingoFuse chain, covering command line, web/mobile, and batch text usage.

## 1514 - Pascal CLI demo

- Directory: `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`
- Executable: `demos/pascal/Binary/_1514_ZTTS_CosyVoice2_CLI.exe` (build artifact, not committed)
- Purpose: verifies LingoFuse service start/attach, `tts.info`, `tts.list_engines`, `tts.list_voices`, `tts.synthesize`, error codes, and worker readiness; one `--auto` run completes 10 checks.
- Flow: Pascal client -> LingoFuse `ipc:tts` (App `TTS`) -> `tts_lf_service.py` -> `workers/cosyvoice2.py` -> CosyVoice2-0.5B -> 24 kHz WAV.
- Verified: 10/10 PASS on Windows x64 with real 24 kHz WAV synthesis.
- Evidence: `source-data/demo/_1514_ZTTS_CosyVoice2_CLI_result.json`, `_run.log`, and the synthesized WAV metadata.
- Source and run instructions: `demos/pascal/README.md`.

## 1515 - Responsive WebUI / mobile web demo

- Directory: `demos/web/_1515_ZTTS_CosyVoice2_WebUI/`
- Files: `index.html`, `serve_web_demo.py`, `start_web_demo.ps1` (Windows), `start_web_demo.sh` (Linux)
- Purpose: type text in a desktop or mobile browser, choose the default voice and speed, click generate, then play and download the WAV; no recording and no command line required.
- Flow: browser -> `serve_web_demo.py` (8092) -> LingoFuse HTTP Bridge (8081) -> `ipc:tts` -> CosyVoice2 worker.
- Verified: `/api/health` returns `ok=true` with Bridge HTTP 200; a real synthesis produces a 24 kHz WAV; details are in `source-data/demo/webui_final_test.json`.
- Details: `demos/web/_1515_ZTTS_CosyVoice2_WebUI/README.md`.

## 1516 - Text-file batch synthesis demo

- Directory: `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`
- Files: `text_file_demo.py`, `sample_en.txt`, `README.md`
- Purpose: read a `.txt` file (split by blank lines), synthesize each paragraph through the HTTP Bridge, and write numbered WAV files, `manifest.json`, and `report.html` with audio players.
- Verified: `sample_en.txt` 3/3 segments succeeded; per-segment timing is in `source-data/demo/file_batch_1516_run.log` and `manifest.json`.
- Details: `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md`.

## Real screenshots

The four JPGs are captured from real running services and demo pages with headless browser screenshots, converted to JPG at quality 50, and checked for dimensions. They are stored in `demos/screenshots/` and displayed at the bottom of `README.md` and `README_en.md`:

- `1514_pascal_cli.jpg`
- `1515_webui_desktop.jpg`
- `1515_webui_mobile.jpg`
- `1516_file_batch.jpg`