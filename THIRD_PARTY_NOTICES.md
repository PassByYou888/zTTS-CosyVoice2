# Third-Party Notices / 第三方许可与归属

zTTS-CosyVoice2 自有代码与文档（`tts_lf_service.py`、`src/ttslf/`、`clients/pascal/` 的 `TTS.*.pas` 与 Demo、`scripts/`、`docs/`）以 Apache-2.0 发布，见根目录 `LICENSE`。本项目沿用 TTS-LF 0.1.0 单后端运行骨架，并把 `TTSPascal_Demo` 改编为 CosyVoice2 单后端版本。

## 1. 随仓库包含的第三方源码

- **CosyVoice 上游源码 `engines/CosyVoice/`（258 个运行文件）**：来源 https://github.com/FunAudioLLM/CosyVoice ，本地固定提交 `06becc8476ae40d1cb9afe8143e7311e650a301c`（2026-12-11）；Copyright 2024 Alibaba Group，Apache-2.0，许可证原文见 `LICENSES/CosyVoice-Apache-2.0.txt`。随仓副本去掉了 `.git`、`.github` 与全部 `*.md`，保留上游 `cosyvoice/`、`third_party/Matcha-TTS/`、`conf/` 等运行所需代码。
- **Matcha-TTS `engines/CosyVoice/third_party/Matcha-TTS/`**：来源 https://github.com/shivammehta25/Matcha-TTS ，MIT，许可证原文见 `LICENSES/Matcha-TTS-MIT.txt`。
- **LingoFuse Python 绑定 `vendor/lingofuse/`**：来源 LingoFuse 项目（作者 `<lingofuse-root>\py\lingofuse`），MIT（Copyright (c) 2026 老张），仅 Python 源码，未修改。许可证原文见 `LICENSES/lingofuse-MIT.txt`。
- **Pascal 侧 LingoFuse 绑定 `clients/pascal/lingofuse_import.pas`、`lingofuse_helper.pas`**：同上，MIT。
- **Pascal 客户端与 Demo 单元 `clients/pascal/TTS.*.pas` 与 `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`**：来自本项目的 TTS-LF / TTSPascal_Demo（Apache-2.0，作者），已改编为单后端 CosyVoice2（10 项单引擎检查，Demo 编号 1514），并把服务启动超时调整为 300 秒以适配首次模型加载。

### 对上游源码的本地补丁

1. `engines/CosyVoice/cosyvoice/cli/frontend.py`：支持环境变量 `COSYVOICE_TEXT_FRONTEND=none` 跳过 `ttsfrd` / `wetext` 文本前端，避免离线环境联网下载依赖；默认仍遵循 `config/service.json` 的 `text_frontend` 字段。
2. 同文件：检测 ONNX Runtime 的 `CUDAExecutionProvider` 是否真正可用，只有可用时才请求 CUDA，否则自动回退 CPU，避免没有 GPU ONNX 运行时直接崩溃。

## 2. 不随仓库分发的二进制与模型

- **LingoFuse 原生运行时**：`LingoFuse64.dll`、`z_ipc_64.dll`、`mimalloc64.dll`、`mimalloc-redirect.dll`；由 `scripts/fetch_runtime.ps1` 从本机 LingoFuse 发行目录复制到 `deploy/`，不进入 Git。LingoFuse 为 MIT；mimalloc 为 MIT（https://github.com/microsoft/mimalloc ）。
- **CosyVoice2-0.5B 模型**：上游 `FunAudioLLM/CosyVoice2-0.5B`（HuggingFace：https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B ；ModelScope：https://www.modelscope.cn/models/iic/CosyVoice2-0.5B ），Apache-2.0。本仓库 `config/models.json` 记录 12 个运行文件与 SHA256（约 3.8 GB），权重不入 Git。
- **默认下载源**：独立 ModelScope 仓库 `PassByYou888/tts-lf-cosyvoice2`（https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2 ），仅作国内镜像收集，不主张对第三方模型权重的新增版权；再次分发须保留上游 Apache-2.0 许可与归属。
- **默认内置参考音频 `assets/voices/default_zh_female.wav`**：复制自 CosyVoice 上游 `asset/zero_shot_prompt.wav`，随上游 Apache-2.0 许可使用；提示文本为“希望你以后能够做的比我还好呦。”。
- **模型下载器**：`download_models.py` 与 `scripts/download_models.py` 仅用 Python 标准库，优先使用 `config/models.json` 中的自有 ModelScope 来源，也支持切换到上游 `iic/CosyVoice2-0.5B` 或 HuggingFace 来源。

## 3. 第三方运行依赖（未随仓库分发）

- PyTorch 2.6.0 / torchaudio 2.6.0（BSD-3-Clause，https://github.com/pytorch/pytorch ）；其余 Python 依赖完整列表见 `requirements/engine-cosyvoice2-py311.txt`，包括 transformers 4.51.3（Apache-2.0）、diffusers 0.29.0（Apache-2.0）、conformer 0.3.2（MIT）、HyperPyYAML 1.2.3（MIT）、librosa 0.10.2（ISC）、soundfile 0.12.1（BSD-3-Clause）、onnxruntime 1.18.0（MIT）、modelscope（Apache-2.0）等。
- Python、Lazarus/FPC、Z 系核心库各自遵循其上游许可；本仓库不随 Git 分发 Z 系源码、FPC 编译器与 LingoFuse 原生运行库。
- PowerShell 脚本用于 Windows 下复制运行时、编译与启动 Demo；Linux 脚本见 `scripts/*.sh`。

## 4. 使用与再分发注意

- 若把本仓库、模型或镜像用于商业产品，请自行核对 CosyVoice 上游 Apache-2.0、Matcha-TTS MIT、PyTorch BSD-3-Clause 以及其他依赖的许可义务。
- 本仓库不内置任何真实人物声音克隆素材；`ref_audio` 高级接口仅提供参考音频路径与参考文本，使用者应确保拥有音频授权并遵守所在地关于深度合成与声音克隆的法规。