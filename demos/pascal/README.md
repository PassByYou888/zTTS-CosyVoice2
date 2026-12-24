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

## Lazarus GUI demos (5)
Besides the CLI self-test, this repository ships five standalone Lazarus / FPC (LCL) desktop GUI demos following the standard Z Windows UI process:
- Every form is a real `.lfm` design file paired with a `.pas` unit that contains only event handlers and business logic; standard LCL controls are never batch-created in code.
- Body text is >= 12pt and each window states its purpose and click path at the top.
- All five programs share `demos\pascal\common\TTSGui.Core.pas` (service manager / synthesis wrapper) and talk to the single `cosyvoice2` engine through the same LingoFuse `ipc:tts` protocol.
- Sources and Lazarus projects live under `demos\pascal\_<id>_...\`; executables are built into `demos\pascal\Binary\` and need the four LingoFuse native DLLs beside them.
- Each program supports `--auto` (run automatically and write `_result.json` / `_run.log`) and `--shot` (capture the window to `_screen.png` in the project folder).

- **1610 `_1610_ZTTS_CosyVoice2_Studio`** — Purpose: Single-sentence voice workbench: type text, choose a voice, drag the speed slider, then synthesize, play the WAV, or open the output folder. Click path: type/keep sample text -> pick voice and speed -> [Synthesize & Play] -> [Play] / [Open Folder] Auto mode: synthesizes the sample text through the same flow and writes result, log and screenshot
- **1611 `_1611_ZTTS_CosyVoice2_Presets`** — Purpose: Six built-in dubbing scenes (Product Launch, Tech News, Bedtime Story, Short Video Hook, Customer Greeting, Teaching Snippet); switching a scene fills editable copy and generates in one click. Click path: pick a scene on the left -> pick voice and speed -> edit copy on the right -> [Generate Local Dub] -> [Play Last Result] / [Open Output Folder] Auto mode: selects the first preset and generates it
- **1612 `_1612_ZTTS_CosyVoice2_Batch`** — Purpose: Multi-line batch synthesis: each line becomes its own WAV; queue and log update live on the right. Click path: one line per item on the left -> pick voice and speed -> [Start Batch Synthesis] -> watch queue/log -> [Play Last] / [Open Output Folder] Auto mode: runs the built-in sample queue
- **1613 `_1613_ZTTS_CosyVoice2_Voices`** — Purpose: Lists all voices exposed by the engine (default marked) and previews each voice with details. Click path: pick a voice on the left -> edit sample text on the right -> [Preview Selected Voice] -> [Play Last Preview] / [Open Output Folder] Auto mode: previews the default voice once
- **1614 `_1614_ZTTS_CosyVoice2_Diag`** — Purpose: Eight end-to-end checks against the repository LingoFuse service (service_ready, client_connect, ping, tts_info, engine_present, list_voices, synth_roundtrip, engine_ready). Click path: [Run All Checks] -> review PASS/FAIL on the left -> service info on the right -> optional [Ping Service] Auto mode: runs all 8 checks and writes result, log and screenshot

### Run examples

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1610_ZTTS_CosyVoice2_Studio.exe --auto --shot
.\demos\pascal\Binary\_1611_ZTTS_CosyVoice2_Presets.exe --auto --shot
.\demos\pascal\Binary\_1612_ZTTS_CosyVoice2_Batch.exe --auto --shot
.\demos\pascal\Binary\_1613_ZTTS_CosyVoice2_Voices.exe --auto --shot
.\demos\pascal\Binary\_1614_ZTTS_CosyVoice2_Diag.exe --auto --shot
```

### Build

```powershell
pmmake demos\pascal\pmmake.pms --mode=Release
# or one project:
lazbuild.exe demos\pascal\_1610_ZTTS_CosyVoice2_Studio\_1610_ZTTS_CosyVoice2_Studio.lpi
```

Requires Lazarus 4.8 / FPC 3.2.2, the Z core Pascal units and the LingoFuse Pascal bindings (see `clients\pascal`).

