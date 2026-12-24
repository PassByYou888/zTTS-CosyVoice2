# _1514_ZTTS_CosyVoice2_CLI - Pascal CLI Demo for zTTS-CosyVoice2

This demo is adapted from `TTSPascal_Demo`'s `_1500_TTS_CLI` (`tts_demo_cli.lpr`) into a single-backend zTTS-CosyVoice2 project:

- Program name and output file names use `_1514_ZTTS_CosyVoice2_CLI`.
- The `info` and `list_engines` assertions check for at least 1 engine instead of at least 8; `list_voices_cosyvoice2`, `synth_cosyvoice2`, and `workers_ready` check only the `cosyvoice2` backend.
- The default engine is `cosyvoice2`, the output WAV is `pascal_cosyvoice2_demo.wav`, and the default input text is an English test sentence for the single-backend service.
- The service startup wait timeout (`StartupTimeoutMs`) is 300000 ms to cover the 80-100 second first load of CosyVoice2.

## Usage

```powershell
$env:TTS_LAB_ROOT = '<data-root>'       # data root containing the model and worker virtual environment
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\_1514_ZTTS_CosyVoice2_CLI.exe --auto
.\_1514_ZTTS_CosyVoice2_CLI.exe --synth --engine=cosyvoice2 --text="Hello, world."
```

- `--auto` runs 10 self-checks: `service_ready`, `client_connect`, `info`, `list_engines`, `list_voices_cosyvoice2`, `synth_cosyvoice2`, `error_unknown_engine`, `error_empty_text`, `workers_ready`, and `service_stopped`.
- Results are written to `_1514_ZTTS_CosyVoice2_CLI_result.json` and `_1514_ZTTS_CosyVoice2_CLI_run.log`; the WAV output goes to the service `out_dir`.
- Verified on Windows x64: `RESULT: 10/10 PASS`, exit 0, with a real 24 kHz WAV and timing metrics recorded in `source-data/demo/`.
- The README screenshot `demos/screenshots/1514_pascal_cli.jpg` is a terminal-style rendering of this real run log.

## Build

See `scripts/build_pascal_demo.ps1` and `docs/BUILD_AND_RUN.md`. Requires FPC 3.2.2, Z core Pascal units, and the LingoFuse Pascal bindings; the four LingoFuse native DLLs must sit next to the exe (`scripts/fetch_runtime.ps1` copies them).

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
```

## Notes

- Before running, make sure `ipc:tts` is not occupied by another TTS service (including an older multi-engine TTS-LF service); otherwise `--auto` may attach to the old service or receive an old engine list.
- Verified on Windows x64 only; Linux Delphi/FPC builds are untested.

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

### Run examples

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1610_ZTTS_CosyVoice2_Studio.exe --auto --shot
.\demos\pascal\Binary\_1611_ZTTS_CosyVoice2_Presets.exe --auto --shot
.\demos\pascal\Binary\_1612_ZTTS_CosyVoice2_Batch.exe --auto --shot
.\demos\pascal\Binary\_1613_ZTTS_CosyVoice2_Voices.exe --auto --shot
.\demos\pascal\Binary\_1614_ZTTS_CosyVoice2_Diag.exe --auto --shot
.\demos\pascal\Binary\_1646_ZTTS_CosyVoice2_Story.exe --auto --shot
.\demos\pascal\Binary\_1647_ZTTS_CosyVoice2_Duel.exe --auto --shot
.\demos\pascal\Binary\_1648_ZTTS_CosyVoice2_PhrasePad.exe --auto --shot
```

### Build

```powershell
pmmake demos\pascal\pmmake.pms --mode=Release
# or one project:
lazbuild.exe demos\pascal\_1610_ZTTS_CosyVoice2_Studio\_1610_ZTTS_CosyVoice2_Studio.lpi
```

Requires Lazarus 4.8 / FPC 3.2.2, the Z core Pascal units and the LingoFuse Pascal bindings (see `clients\pascal`).
