# zTTS-CosyVoice2 Demos

This directory contains three beginner-friendly, real runnable demos and their real screenshots. All call the same `tts_lf_service.py` + CosyVoice2-0.5B worker and output 24 kHz mono WAV.

## 1514 - Pascal command-line demo

- Path: `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`
- Run: `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto`
- Purpose: automatically starts the LingoFuse service and runs 10 checks (service ready, connect, info, engines, voices, synthesis, error codes, worker, stop).
- Verified: 10/10 PASS with 24 kHz WAV output on Windows x64.
- Details: `demos/pascal/README.md`.

## 1515 - WebUI / mobile web demo

- Path: `demos/web/_1515_ZTTS_CosyVoice2_WebUI/`
- Windows start: `powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1`
- Linux start: `bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh`
- URL: `http://127.0.0.1:8092/`; phone on the same Wi-Fi: `http://<PC-LAN-IP>:8092/`
- Purpose: type text to synthesize, play, and download; built-in default voice, no recording required; first request waits 1-2 minutes while the model loads.
- Verified: `/api/health` `ok=true`; real synthesis and screenshots captured; evidence `source-data/demo/webui_final_test.json`.
- Details: `demos/web/_1515_ZTTS_CosyVoice2_WebUI/README.md`.

## 1516 - Text-file batch synthesis demo

- Path: `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`
- Run: start the service and HTTP Bridge first (the 1515 launcher does both), then run `text_file_demo.py`.
- Purpose: read a `.txt` file, synthesize paragraph by paragraph, and output WAV files, `manifest.json`, and an offline `report.html`.
- Verified: 3/3 segments succeed with `sample_en.txt`; evidence in `source-data/demo/file_batch_1516_run.log` and `manifest.json`.
- Details: `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md`.

## Screenshots

- `demos/screenshots/1514_pascal_cli.jpg`: Pascal CLI `--auto` 10/10 PASS terminal-style real output.
- `demos/screenshots/1515_webui_desktop.jpg`: WebUI desktop with real synthesis result.
- `demos/screenshots/1515_webui_mobile.jpg`: WebUI mobile/narrow layout.
- `demos/screenshots/1516_file_batch.jpg`: file batch `report.html` with three audio players.

All four images are real screenshots converted to JPG (quality 50) and size-checked; metadata is in `source-data/demo/screenshots_manifest.json`.