# API and Interface Guide (LingoFuse App `TTS` / Endpoint `ipc:tts`)

zTTS-CosyVoice2 exposes only one backend, `cosyvoice2`. All calls can go through LingoFuse Call (Pascal client, Python `lingofuse` binding) or through the JSON HTTP Bridge in `vendor/lingofuse/bridge.py`.

## 1. LingoFuse API list

- `tts.ping`: health check returning `{"pong": true}`.
- `tts.info`: service version, protocol version, App name, default engine, ready engines, uptime, synthesis/failure counts, and output directory.
- `tts.health`: per-engine status (whether the Python executable exists, whether model files are complete, and whether the worker is running).
- `tts.list_engines`: engine list; this repository always returns one engine, `cosyvoice2`.
- `tts.list_voices`: returns the voice list for `cosyvoice2`, with default voice `default_zh_female`.
- `tts.synthesize`: text-to-speech, returning the local WAV path and timing statistics.
- `tts.bye`: polite client disconnect.
- `tts.shutdown`: requests the service to stop (called by the last check of Pascal `--auto`).

## 2. `tts.synthesize` request fields

- `engine`: optional, default `cosyvoice2`; an unknown engine returns `UNKNOWN_ENGINE`.
- `text`: required non-empty string; the service limit is `max_text_chars = 2000`, and longer input returns `TEXT_TOO_LONG`.
- `voice`: optional, default `default_zh_female`; aliases `"default"` and `"auto"` are also accepted.
- `speed`: optional, 0.5-2.0, default 1.0; out-of-range values are clamped to the boundary.
- `ref_audio`: optional reference WAV path for advanced zero-shot cloning (absolute local path; relative paths resolve against the repository root); a missing file returns an error.
- `ref_text`: required when `ref_audio` is provided and must match the reference audio content.
- Extra parameters (passed through to the worker without dedicated validation); the current worker uses `text`, `voice`, `speed`, `out`, `ref_audio`, and `ref_text`.

## 3. `tts.synthesize` response fields

On success (LingoFuse returns the outer envelope `{"ok": true, "data": {...}}`; the HTTP Bridge returns the same JSON):

```json
{
  "ok": true,
  "data": {
    "audio_path": "<data-root>/out/tts_cosyvoice2_20261222_033247_001.wav",
    "duration_s": 6.4,
    "synth_s": 10.471,
    "synth_ms": 10471.2,
    "rtf": 1.636,
    "sample_rate": 24000,
    "device": "cuda",
    "voice": "default_zh_female",
    "custom_reference": false,
    "custom_reference_seconds": 0.0,
    "file_bytes": 614480,
    "engine": "cosyvoice2",
    "speed": 1.0,
    "text_chars": 35,
    "wall_ms": 82133.7
  }
}
```

- `duration_s`: generated audio duration; `synth_s`: pure model synthesis time; `rtf = synth_s / duration_s` (below 1 means faster than real time).
- `wall_ms`: end-to-end time including worker startup/first model load if the worker is not running yet; the first call may take 80-100 seconds, later calls about 8-22 seconds.
- `sample_rate` is always 24000 Hz mono WAV.
- When `custom_reference=true`, the `voice` field is `"custom"`, and `custom_reference_seconds` gives the reference audio duration.

## 4. HTTP Bridge routes

`vendor/lingofuse/bridge.py` listens on `127.0.0.1:8081` by default, with the App name `TTS` as the route prefix:

- `POST /TTS/tts.ping`
- `POST /TTS/tts.info`
- `POST /TTS/tts.health`
- `POST /TTS/tts.list_engines`
- `POST /TTS/tts.list_voices`
- `POST /TTS/tts.synthesize`

The request body is a JSON object; responses are standard JSON. For the first model load, start the Bridge with `--timeout 300000` (milliseconds, i.e. 300 seconds).

The WebUI provides additional same-origin endpoints (default port `8092`):

- `GET /api/health`: checks the Bridge and `tts.ping`.
- `POST /api/synthesize`: requests `{"text": "...", "voice": "default_zh_female", "speed": 1.0}`; returns WAV metadata and a `/audio/<file>` URL.
- `GET /audio/<name>`: serves the generated WAV (Range supported for browser seeking).

## 5. Error codes

- `UNKNOWN_ENGINE`: requested engine does not exist (this repository only has `cosyvoice2`).
- `TEXT_EMPTY`: `text` is empty or not a string.
- `TEXT_TOO_LONG`: text exceeds 2000 characters.
- `BAD_REQUEST`: parameter format problem such as `speed` not being numeric.
- `BRIDGE_UNREACHABLE` / `BRIDGE_HTTP_<code>`: HTTP Bridge is unreachable or returns a non-success status code.
- Worker-side errors (incomplete model directory, `device=cuda` without available CUDA, custom reference audio over 30 seconds, or missing `ref_text`) are returned to the caller as error messages through LingoFuse.

## 6. Pascal usage

`clients/pascal/TTS.Client.pas` wraps `tts.info`, `tts.list_engines`, `tts.list_voices`, `tts.synthesize`, and related methods. See `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr` for an example and `docs/BUILD_AND_RUN.md` for build steps.