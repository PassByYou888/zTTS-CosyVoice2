# zTTS-CosyVoice2 Demos

Three beginner-friendly, real runnable demos; all call the same `tts_lf_service.py` + CosyVoice2-0.5B worker and write 24 kHz mono WAV files.

## 1514 · Pascal CLI demo

- Source: `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`
- Run: `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto`
- Purpose: starts/attaches to the LingoFuse service and runs 10 checks (service ready, connect, info, engines, voices, synthesis, error codes, worker ready, stop).
- Verified: 10/10 PASS, 9.56 s WAV, synth 15.35 s, RTF 1.61.
- Details: `demos/pascal/README.md`.

## 1515 · WebUI / mobile web demo

- Source: `demos/web/_1515_ZTTS_CosyVoice2_WebUI/`
- Windows: `powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1`
- Linux: `bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh`
- URL: `http://127.0.0.1:8092/`; phone on the same Wi-Fi: `http://<PC-LAN-IP>:8092/`
- Purpose: type text, synthesize, play and download WAV. Built-in default voice; no recording required. First request needs 1–2 minutes for model loading.
- Verified: `/api/health` `ok=true`; first request 99.6 s incl. load (14.52 s WAV, RTF 1.569); warm 14.72 s WAV, RTF 1.346.
- Details: `demos/web/_1515_ZTTS_CosyVoice2_WebUI/README.md` (Chinese).

## 1516 · Text-file batch demo

- Source: `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`
- Run: start the service and HTTP Bridge first (the 1515 launcher does both), then run `text_file_demo.py`.
- Purpose: read a `.txt` file, synthesize paragraph by paragraph, output numbered WAV files, `manifest.json`, and an offline `report.html`.
- Verified: 3/3 segments, 53.5 s total, RTF about 1.40.
- Details: `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md` (Chinese).

## Screenshots

- `demos/screenshots/1514_pascal_cli.jpg`: Pascal CLI 10/10 PASS terminal-style real output.
- `demos/screenshots/1515_webui_desktop.jpg`: WebUI desktop with real synthesis result.
- `demos/screenshots/1515_webui_mobile.jpg`: WebUI mobile layout.
- `demos/screenshots/1516_file_batch.jpg`: file batch `report.html` with three audio players.

All screenshots were captured from real running pages, converted to JPG q50, and size-checked; metadata is in `source-data/demo/screenshots_manifest.json`.