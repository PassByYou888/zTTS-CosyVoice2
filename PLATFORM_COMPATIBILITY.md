# zTTS-CosyVoice2 Platform and Compiler Compatibility

## Scope summary

- Project positioning: CosyVoice2-0.5B (FunAudioLLM, PyTorch, Apache-2.0) single-backend TTS service + LingoFuse (App `TTS`, endpoint `ipc:tts`) + Pascal client demo + responsive WebUI (LingoFuse HTTP Bridge) + text-file batch demo + standalone model downloader.
- Languages: Python 3 (service `tts_lf_service.py` and `src/ttslf/`, standard-library downloader and demos, vendored LingoFuse binding; control process tested with Python 3.14.7, worker with Python 3.11.18), Object Pascal (`clients/pascal/` + FPC 3.2.2 demo), PowerShell (Windows), Bash (Linux).
- Compatibility levels: L1 runtime verified; L2 build verified; L3 source available but untested; L4 unsupported.

## Verified environments (L1)

- **Windows x64 - service:** Python 3.14.7 runs `tts_lf_service.py --engines`, `--info`, and `--selftest --engine cosyvoice2`; `--engines` shows exactly one engine `cosyvoice2` with `python_ok=true` and `model_ok=true`.
- **Windows x64 - CosyVoice2 worker (GPU):** Python 3.11.18 with `torch 2.6.0+cu124` / `torchaudio 2.6.0+cu124`; `device=cuda` self-test reports `ok=true`; evidence `source-data/demo/selftest_gpu.json`.
- **Windows x64 - CosyVoice2 worker (CPU):** `device=cpu` self-test reports `ok=true`; evidence `source-data/demo/selftest_cpu.json`.
- **Windows x64 - custom reference audio:** passing `ref_audio=assets/voices/default_zh_female.wav` with the matching `ref_text` returns `ok=true`; reference audio length is about 3.48 seconds.
- **Windows x64 - Pascal demo (FPC 3.2.2):** build exits 0; `_1514_ZTTS_CosyVoice2_CLI.exe --auto` reports `10/10 PASS` and exits 0, covering service start/attach, connect, `tts.info`, `tts.list_engines`, `tts.list_voices`, CosyVoice2 synthesis (RIFF/WAVE validation), unknown-engine error code, empty-text error code, worker ready, and service stop; evidence `source-data/demo/_1514_ZTTS_CosyVoice2_CLI_result.json` and `_run.log`.
- **Windows x64 - LingoFuse HTTP Bridge:** `vendor/lingofuse/bridge.py` listens on port 8081; `POST /TTS/tts.synthesize` succeeds; `--timeout 300000` covers the first model load.
- **Windows x64 - WebUI 1515:** `serve_web_demo.py` (standard library, port 8092) serves the responsive desktop and narrow-screen layouts; `/api/health` returns `ok=true` and Bridge HTTP 200; real desktop and mobile synthesis screenshots are stored in `demos/screenshots/`; evidence `source-data/demo/webui_final_test.json`.
- **Windows x64 - file batch 1516:** `text_file_demo.py` synthesizes all 3 paragraphs of `sample_en.txt` through the HTTP Bridge (3/3 success), writing 3 WAV files, `manifest.json`, and `report.html`; evidence `source-data/demo/`.
- **Model downloader:** `scripts/download_models.py --check --hash --model cosyvoice2` reports `1 / 1 models complete, 0 missing files, 0 abnormal files` (12/12 files, 4,073,955,322 bytes); a two-file sample download from `PassByYou888/tts-lf-cosyvoice2` passes verification (log `source-data/demo/download_test.log`).

## Not verified or explicitly unsupported (L3 / L4)

- **Linux runtime:** the full flow has not been executed on a physical Linux machine in this delivery (L3). `scripts/setup_linux.sh`, `scripts/run_selftest.sh`, `scripts/start_service.sh`, and `demos/web/.../start_web_demo.sh` are provided, and `config.py` automatically translates `Scripts/python.exe` to `bin/python`; the Python service, worker, Bridge, WebUI, and file-batch code are not Windows-specific. Starting the `ipc:tts` service requires the matching LingoFuse native library.
- **Linux Pascal demo:** not built or run (L3/L4). `clients/pascal/` is FPC Object Pascal, and the service launcher and DLL names in `TTS.Service.Manager.pas` target Windows; on Linux, use `scripts/run_selftest.sh`, the WebUI, and the HTTP Bridge first.
- **macOS / ARM:** untested.
- **Delphi runtime:** untested; this repository provides only FPC 3.2.2 verification records.
- **Single backend only:** only CosyVoice2-0.5B is included; other TTS engines are not included. Only one reference voice `default_zh_female` is built in; custom reference audio is provided through API parameters and is not exposed by the WebUI.
- **Native desktop GUI:** not provided; the project provides a Pascal CLI, responsive WebUI, and text-file batch demo.
- **`fp16=true`:** supported by the code but defaults to `false`; fp16 accuracy and speed were not tested.
- **`text_frontend=auto`:** defaults to `none`; ttsfrd and wetext auto frontend download/behavior were not verified.

## Build chain and runtime environment

- Control process: Python 3.10+ (tested with 3.14.7); the service core needs no third-party packages beyond `vendor/lingofuse`; the HTTP Bridge requires Flask and requests (tested with Flask 3.1.3 and requests 2.34.2).
- Worker: Python 3.11.18 virtual environment; dependencies are listed in `requirements/engine-cosyvoice2-py311.txt`; `config/service.json` sets `python` to `${TTS_LAB_ROOT}/envs/cosyvoice/Scripts/python.exe`, `repo_dir` to the vendored `engines/CosyVoice`, and `model_dir` to `${TTS_LAB_ROOT}/models/cosyvoice2`.
- Model files: `config/models.json` pins sizes and SHA256 values for 12 runtime files; the default source is `PassByYou888/tts-lf-cosyvoice2` (ModelScope, revision `master`).
- Pascal demo: Lazarus 4.8 / FPC 3.2.2; `scripts/build_pascal_demo.ps1` invokes `fpc.exe -Mdelphi` and links `clients/pascal/`, Z core units, and the LingoFuse Pascal binding; exe/dll files under `demos/pascal/Binary/` are not tracked by Git.
- Screenshots: real running screenshots are captured as PNG, converted to JPG at quality 50, checked for dimensions, and kept only as JPG; the original PNG files are not committed. Four JPGs are embedded at the end of the root README files.