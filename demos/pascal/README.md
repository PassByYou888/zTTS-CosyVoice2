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