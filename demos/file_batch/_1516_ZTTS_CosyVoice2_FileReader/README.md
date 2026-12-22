# 1516 - zTTS-CosyVoice2 Text-File Batch Synthesis Demo

## Purpose

Reads a text file, calls the LingoFuse HTTP Bridge paragraph by paragraph to synthesize CosyVoice2 speech, and writes numbered WAV files, `manifest.json`, and a self-contained `report.html` (containing each paragraph, an audio player, duration, synthesis time, RTF, file size, and a download button). Useful for narration scripts, subtitle drafts, and batch prompt audio.

Report page screenshot: `../../screenshots/1516_file_batch.jpg`.

## Files

- `text_file_demo.py`: Python standard library only; sends POST requests to `http://127.0.0.1:8081/TTS/tts.synthesize` via `urllib`.
- `sample_en.txt`: 3 English sample paragraphs separated by blank lines.

## Usage

Start the service and HTTP Bridge first (the simplest way is to run the WebUI `start_web_demo.ps1` or `start_web_demo.sh`, which starts the service, Bridge, and web server together; or start the first two manually as described in `docs/BUILD_AND_RUN.md`).

```powershell
cd <repository>
$env:TTS_LAB_ROOT = '<data-root>'
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_en.txt `
  --out-dir <data-root>\out\file_demo_1516 `
  --title "zTTS-CosyVoice2 File Batch Demo"
```

On Linux, replace the line continuation with `\` and use `python3`. Open `report.html` in the output directory to play and download the audio.

## Options

- `--file`: required input text file; supports UTF-8 (with or without BOM) with GB18030 fallback.
- `--mode paragraph|line`: default `paragraph`, splitting on blank lines and joining line breaks inside a paragraph with spaces; `line` treats each non-empty line as a paragraph.
- `--bridge`: default `http://127.0.0.1:8081`.
- `--voice`: default `default_zh_female`.
- `--speed`: default `1.0`, range 0.5-2.0.
- `--title`: report title; defaults to the input filename without extension.
- `--out-dir`: output directory; defaults to a `file_demo_<timestamp>` folder under the service `out_dir`.
- `--limit`: synthesize at most the first N paragraphs; default 0 means all.

## Output

- `01_<stem>.wav`, `02_<stem>.wav`, ...: one 24 kHz mono WAV per paragraph.
- `report.html`: report page with audio players and metadata (no external dependencies, works offline).
- `manifest.json`: source file, mode, voice, and per-paragraph audio path/duration/synthesis time/RTF/size plus total time.

## Verification (Windows x64)

- `sample_en.txt` has 3 paragraphs; all 3 synthesize successfully.
- Summary: 3/3 success, exit 0; per-segment metrics are recorded in `source-data/demo/file_batch_1516_run.log` and `manifest.json`.
- Evidence: `source-data/demo/file_batch_1516_run.log`, `manifest.json`, `report.html`; report page screenshot `demos/screenshots/1516_file_batch.jpg`.

## Troubleshooting

- `LingoFuse HTTP Bridge unreachable`: run the WebUI launcher first, or manually start `tts_lf_service.py` and `vendor\lingofuse\bridge.py`.
- If any paragraph fails, the script exits non-zero and prints the paragraph number and error details to stderr; `manifest.json` is written only after all paragraphs succeed.
- Long text time accumulates per paragraph; the first call includes about 80-100 seconds of model loading, and later paragraphs are noticeably faster (about 14-21 seconds of synthesis per paragraph after loading).