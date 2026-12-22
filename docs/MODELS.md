# Model Guide and Download (CosyVoice2-0.5B)

zTTS-CosyVoice2 needs **one model only: CosyVoice2-0.5B** (FunAudioLLM, Apache-2.0). Model weights are not committed to the Git repository; `scripts/download_models.py` downloads them according to `config/models.json` into `${TTS_LAB_ROOT}/models/cosyvoice2/`.

## 1. Where is the model repository?

- Default download source (dedicated ModelScope mirror): https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2
- ModelScope upstream repository: https://www.modelscope.cn/models/iic/CosyVoice2-0.5B
- HuggingFace upstream repository (hf-mirror.com by default): https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B
- Upstream source repository: https://github.com/FunAudioLLM/CosyVoice (vendored locally under `engines/CosyVoice/`, pinned commit `06becc8476ae40d1cb9afe8143e7311e650a301c`)

## 2. Model contents (12 files, about 3.8 GiB)

Root-level files:

- `llm.pt`: 2,023,316,821 bytes
- `flow.pt`: 450,575,567 bytes
- `hift.pt`: 83,390,254 bytes
- `speech_tokenizer_v2.onnx`: 496,082,973 bytes
- `campplus.onnx`: 28,303,423 bytes
- `cosyvoice2.yaml`: 7,330 bytes

`CosyVoice-BlankEN/` subdirectory (text/language-model weights and tokenizer):

- `model.safetensors`: 988,097,824 bytes
- `config.json`, `generation_config.json`, `tokenizer_config.json`, `vocab.json`, `merges.txt`

Exact byte sizes and SHA256 values for every file are recorded in `config/models.json`.

## 3. Download commands

Run from the repository root. `TTS_LAB_ROOT` defaults to `<repository>/data`; set it to any writable data root.

```powershell
# Windows
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

```bash
# Linux
export TTS_LAB_ROOT="$HOME/TTS_Lab"
python3 scripts/download_models.py --hash --model cosyvoice2
python3 scripts/download_models.py --check --hash --model cosyvoice2
```

- `--hash`: verify SHA256 during download (slightly slower, more reliable).
- `--check --hash`: check local file sizes and SHA256 only, without downloading; when complete it prints `1 / 1 models complete, 0 missing files, 0 abnormal files`.
- `--dest <dir>`: temporarily override the data root for the downloader; remember that the service still needs `TTS_LAB_ROOT` (or `data_root` in `config/service.json`) to point to the same directory.
- The downloader uses only the Python standard library, needs no third-party packages, and supports `.part` resume and size checks.
- You can also download the same files manually from the ModelScope upstream repository into `${TTS_LAB_ROOT}/models/cosyvoice2/`, then run `--check --hash`.

Verified in this delivery:

- `--check --hash`: `1 / 1 models complete, 0 missing files, 0 abnormal files` (log `source-data/demo/model_check.log`).
- Downloader end-to-end sample: using a temporary two-file manifest, downloaded two small files from `PassByYou888/tts-lf-cosyvoice2` and verified them successfully; log `source-data/demo/download_test.log`; the full 12-file local model check also passed.

## 4. Directory layout

- `${TTS_LAB_ROOT}/models/cosyvoice2/llm.pt`
- `${TTS_LAB_ROOT}/models/cosyvoice2/flow.pt`
- `${TTS_LAB_ROOT}/models/cosyvoice2/hift.pt`
- `${TTS_LAB_ROOT}/models/cosyvoice2/speech_tokenizer_v2.onnx`
- `${TTS_LAB_ROOT}/models/cosyvoice2/campplus.onnx`
- `${TTS_LAB_ROOT}/models/cosyvoice2/cosyvoice2.yaml`
- `${TTS_LAB_ROOT}/models/cosyvoice2/CosyVoice-BlankEN/config.json`
- `${TTS_LAB_ROOT}/models/cosyvoice2/CosyVoice-BlankEN/generation_config.json`
- `${TTS_LAB_ROOT}/models/cosyvoice2/CosyVoice-BlankEN/model.safetensors`
- `${TTS_LAB_ROOT}/models/cosyvoice2/CosyVoice-BlankEN/tokenizer_config.json`
- `${TTS_LAB_ROOT}/models/cosyvoice2/CosyVoice-BlankEN/vocab.json`
- `${TTS_LAB_ROOT}/models/cosyvoice2/CosyVoice-BlankEN/merges.txt`

`config/service.json` defaults `model_dir` to `${TTS_LAB_ROOT}/models/cosyvoice2`; change that field if the model is stored elsewhere.

## 5. Built-in reference voice and custom cloning

- Default voice `default_zh_female`: uses the bundled `assets/voices/default_zh_female.wav` (copied from the CosyVoice upstream `asset/zero_shot_prompt.wav`, about 3.48 seconds). The matching reference transcript is stored in `config/service.json` as runtime data. When the worker starts, this reference is cached as `default_zh_female`, and later synthesis calls reuse the same zero-shot speaker ID.
- Advanced API: pass optional `ref_audio` (local reference WAV absolute path, at most 30 seconds) and `ref_text` (transcript matching the reference audio). If neither is passed, the default voice is used; if provided, zero-shot cloning is performed with the reference audio, and the worker caches up to 4 temporary voices by content hash.
- Licensing: CosyVoice2-0.5B and upstream code are Apache-2.0; see `THIRD_PARTY_NOTICES.md` for attribution and redistribution notes.