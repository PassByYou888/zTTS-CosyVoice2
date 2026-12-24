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
## Lazarus + FPC native GUI demos (8, distinct showcase themes)

Besides the CLI self-test, this repository ships eight standalone Lazarus / FPC (LCL) desktop GUI demos built around the **CosyVoice CloneLab** theme.

- All eight share one LingoFuse `TTS` / `ipc:tts` endpoint, `TTSGui.Core.pas`, and the same `.lfm` + `.pas` development route, while each has its own palette, gradient header artwork, layout and workflow: 5 core workbenches (Studio / Presets / Batch / Voices / Diag) plus 3 showcase roles for this repository (Story, Duel, PhrasePad).
- Every form is a complete `.lfm` design file paired with a `.pas` unit holding only event handlers and business logic; `.lfm` and `.pas` are text-edited, then compiled, run, screenshotted and refined without an IDE designer and without batch-creating standard controls at runtime.
- Body text is >= 12pt; each window states brand, purpose and click path at the top; user-visible paths show file names only.
- Sources and Lazarus projects live under `demos\pascal\_<id>_...\`; executables are built into `demos\pascal\Binary\`. Each supports `--auto` (writes `_result.json` / `_run.log`) and `--shot` (`_screen.png`).

- **`_1610_ZTTS_CosyVoice2_Studio`** — Clone Dubbing Desk / 克隆配音工作台: Single-sentence voice workbench Click path: edit text -> pick voice/speed -> [Synthesize & Play] -> [Play] / [Open Folder]. Auto: --auto synthesizes the first sample and writes result/log/screenshot.
- **`_1611_ZTTS_CosyVoice2_Presets`** — Dubbing Cards / 配音风格卡: Scene preset deck Click path: pick preset -> edit copy -> pick voice/speed -> [Generate Local Dub] -> [Play Last] / [Open Folder]. Auto: --auto loads the first scene and generates it.
- **`_1612_ZTTS_CosyVoice2_Batch`** — Episode Queue / 长剧集队列: Batch reading queue Click path: one line per item -> pick voice/speed -> [Start Batch Synthesis] -> queue/log -> [Play Last] / [Open Folder]. Auto: --auto runs the built-in queue.
- **`_1613_ZTTS_CosyVoice2_Voices`** — Voice Closet / 声音衣橱: Voice audition room Click path: pick voice -> edit audition sample -> [Preview Selected Voice] -> [Play Last] / [Open Folder]. Auto: --auto auditions the default voice.
- **`_1614_ZTTS_CosyVoice2_Diag`** — Engine Console / 引擎控制台: Engine health station Click path: [Run All Checks] -> inspect PASS/FAIL and service info -> optional [Ping]. Auto: --auto runs all 8 checks and screenshots the report.
- **`_1646_ZTTS_CosyVoice2_Story`** — Dubbing Timeline / 分镜配音时间线: Storyboard sequencer Click path: edit script with [Scene] separators -> [Split Scenes] -> [Render All Scenes] -> review timeline/log. Auto: --auto splits and renders three sample scenes.
- **`_1647_ZTTS_CosyVoice2_Duel`** — Clone Duel / 双声克隆对决: A/B voice duel Click path: pick voice A and B -> edit the shared line -> [Start A/B Duel] -> [Play A] / [Play B]. Auto: --auto runs both sides A then B.
- **`_1648_ZTTS_CosyVoice2_PhrasePad`** — Dubbing Phraseboard / 配音词库板: Phrase palette Click path: click phrase tiles -> edit paragraph -> pick voice/speed -> [Synthesize Paragraph] -> play. Auto: --auto joins two phrases and synthesizes them.
