# Third-Party Notices

Project-owned code and documentation in zTTS-CosyVoice2 (`tts_lf_service.py`, `src/ttslf/`, the `TTS.*.pas` client units and demos under `clients/pascal/`, `scripts/`, `docs/`) are released under Apache-2.0; see `LICENSE` in the repository root. The project inherits the single-backend runtime skeleton of TTS-LF 0.1.0 and adapts `TTSPascal_Demo` into a single-backend CosyVoice2 edition.

## 1. Third-party source included in the repository

- **CosyVoice upstream source `engines/CosyVoice/` (258 runtime files):** source https://github.com/FunAudioLLM/CosyVoice, pinned commit `06becc8476ae40d1cb9afe8143e7311e650a301c` (2026-12-11); Copyright 2024 Alibaba Group, Apache-2.0; license text in `LICENSES/CosyVoice-Apache-2.0.txt`. The vendored copy excludes `.git`, `.github`, and all upstream Markdown files, while keeping the upstream `cosyvoice/`, `third_party/Matcha-TTS/`, `conf/`, and other runtime code.
- **Matcha-TTS `engines/CosyVoice/third_party/Matcha-TTS/`:** source https://github.com/shivammehta25/Matcha-TTS, MIT; license text in `LICENSES/Matcha-TTS-MIT.txt`.
- **LingoFuse Python binding `vendor/lingofuse/`:** from the LingoFuse project, MIT (Copyright 2026 the LingoFuse authors), Python source only, unmodified; license text in `LICENSES/lingofuse-MIT.txt`.
- **Pascal-side LingoFuse bindings `clients/pascal/lingofuse_import.pas` and `lingofuse_helper.pas`:** same MIT license.
- **Pascal client and demo units `clients/pascal/TTS.*.pas` and `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`:** adapted from this project's TTS-LF / TTSPascal_Demo (Apache-2.0) into a single-backend CosyVoice2 demo (10 single-engine checks, demo ID 1514), with the service startup timeout raised to 300 seconds for the first model load.

### Local patches to upstream source

1. `engines/CosyVoice/cosyvoice/cli/frontend.py`: supports the environment variable `COSYVOICE_TEXT_FRONTEND=none` to skip the `ttsfrd` / `wetext` text frontend and avoid downloading dependencies in offline environments; by default it still follows the `text_frontend` field in `config/service.json`.
2. Same file: checks whether ONNX Runtime's `CUDAExecutionProvider` is actually usable and requests CUDA only when available, otherwise falling back to CPU to avoid crashing when GPU ONNX Runtime is unavailable.

## 2. Binaries and models not distributed in the repository

- **LingoFuse native runtime:** `LingoFuse64.dll`, `z_ipc_64.dll`, `mimalloc64.dll`, `mimalloc-redirect.dll`; copied from a local LingoFuse release directory into `deploy/` by `scripts/fetch_runtime.ps1` and not committed to Git. LingoFuse is MIT; mimalloc is MIT (https://github.com/microsoft/mimalloc).
- **CosyVoice2-0.5B model:** upstream `FunAudioLLM/CosyVoice2-0.5B` (HuggingFace: https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B ; ModelScope: https://www.modelscope.cn/models/iic/CosyVoice2-0.5B), Apache-2.0. `config/models.json` records the 12 runtime files and SHA256 values (about 3.8 GiB); weights are not committed to Git.
- **Default download source:** dedicated ModelScope repository `PassByYou888/tts-lf-cosyvoice2` (https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2), provided only as a mirror; it claims no additional copyright over the third-party weights, and redistribution must preserve the upstream Apache-2.0 license and attribution.
- **Bundled default reference audio `assets/voices/default_zh_female.wav`:** copied from the CosyVoice upstream `asset/zero_shot_prompt.wav` under the upstream Apache-2.0 license; the matching reference transcript is stored in `config/service.json` as runtime data so the model receives the exact transcript of the reference audio.
- **Model downloader:** `download_models.py` and `scripts/download_models.py` use only the Python standard library, prefer the dedicated ModelScope source in `config/models.json`, and also support switching to upstream `iic/CosyVoice2-0.5B` or HuggingFace sources.

## 3. Third-party runtime dependencies (not distributed in the repository)

- PyTorch 2.6.0 / torchaudio 2.6.0 (BSD-3-Clause, https://github.com/pytorch/pytorch); the complete Python dependency list is in `requirements/engine-cosyvoice2-py311.txt`, including transformers 4.51.3 (Apache-2.0), diffusers 0.29.0 (Apache-2.0), conformer 0.3.2 (MIT), HyperPyYAML 1.2.3 (MIT), librosa 0.10.2 (ISC), soundfile 0.12.1 (BSD-3-Clause), onnxruntime 1.18.0 (MIT), modelscope (Apache-2.0), and others.
- Python, Lazarus/FPC, and Z core libraries follow their respective upstream licenses; the complete Z core source copy is bundled in demos\pascal\zcore; the FPC compiler and the LingoFuse native runtime are not distributed in Git.
- PowerShell scripts are used on Windows for runtime staging, builds, and demo startup; Linux scripts are under `scripts/*.sh`.

## 4. Usage and redistribution notes

- If this repository, model, or mirror is used in a commercial product, verify the license obligations of CosyVoice upstream Apache-2.0, Matcha-TTS MIT, PyTorch BSD-3-Clause, and the other dependencies.
- This repository does not include any real-person voice-cloning material; the `ref_audio` advanced API only accepts a reference audio path and reference text, and users must ensure they have the rights to the audio and comply with applicable laws and regulations on synthetic media and voice cloning.