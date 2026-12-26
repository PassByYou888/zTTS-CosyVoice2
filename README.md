# zTTS-CosyVoice2

> **Z 系开源项目导航**：本项目属于 Z 系开源生态。项目入口 [zpascal.net/capabilities.html?cat=speech](https://zpascal.net/capabilities.html?cat=speech) · 能力与下载总览 [zpascal.net](https://zpascal.net/) · 桌面工作台 [Z-Studio](https://zpascal.net/zstudio.html) · 开源主页 [GitHub @PassByYou888](https://github.com/PassByYou888) · 问题反馈 [Issues](https://github.com/PassByYou888/zTTS-CosyVoice2/issues)

> 中文版：[README.md](README.md) | English version: [README_en.md](README_en.md)

> **开发理念：以人类为中心，借助 AI 的力量。** 老张的所有项目都坚持这一原则：离开 AI 之后，人类仍然可以胜任并接手现有的开发。例如，你现在使用一个仓库的代码继续开发，可以完全脱离 AI，依靠源码、文档和常规工程流程独立完成；AI 只是加速开发的力量，不是接手项目的门槛。

**单后端独立语音合成（TTS）项目：CosyVoice2-0.5B（PyTorch，Apache-2.0）+ LingoFuse 服务 + Pascal 客户端与 CLI 演示 + 自适应 WebUI / 移动端网页演示 + 文本文件批量合成演示 + Linux 辅助脚本。**

zTTS 系列把每个 TTS 后端拆分为各自可下载、可运行、独立发布的开源仓库。本项目是该系列的第 3 个项目：`zTTS-CosyVoice2`。它只包含 CosyVoice2 后端，默认从专用 ModelScope 仓库 `PassByYou888/tts-lf-cosyvoice2` 下载模型权重。命名规则保持 `zTTS-*` 用于语音合成、`zASR-*` 用于语音识别；两个家族绝不混用。

---

## 亮点

- **单引擎 Python 服务**：`tts_lf_service.py` 暴露 LingoFuse App `TTS`（端点 `ipc:tts`），且只注册 `cosyvoice2` 一个引擎。模型加载与合成实现在 `src/ttslf/workers/cosyvoice2.py`。
- **CosyVoice2-0.5B（PyTorch）**：输出 24 kHz WAV。内置参考音色 `default_zh_female`，只输入文字即可合成；高级零样本路径接受 `ref_audio` + `ref_text`。推荐用 GPU，CPU 也可用。
- **随仓内置上游源码**：`engines/CosyVoice/`（FunAudioLLM/CosyVoice，Apache-2.0，锁定提交 `06becc8476ae40d1cb9afe8143e7311e650a301c`，258 个运行时文件）随仓提供，无需联网克隆。为离线文本前端与 ONNX Runtime 的 CUDA 检测打了两个小的本地兼容补丁。
- **独立模型下载器**：`download_models.py` 只用 Python 标准库，按 `config/models.json` 从 `PassByYou888/tts-lf-cosyvoice2` 下载 12 个文件（4,073,955,322 字节，约 3.8 GiB），支持大小校验、SHA256 校验与 `.part` 断点续传。
- **Pascal 客户端与 CLI 演示（1514）**：`clients/pascal/` 包含客户端单元；`demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr` 由 `TTSPascal_Demo` 改造为 10 项检查的单后端自检。
- **自适应 WebUI / 移动端网页演示（1515）**：`demos/web/_1515_ZTTS_CosyVoice2_WebUI/` 让桌面或手机浏览器通过 LingoFuse HTTP Bridge `POST /TTS/tts.synthesize` 合成、播放并下载 WAV。内含三步新手引导，并提示首次加载需要 1-2 分钟。
- **文本文件批量合成演示（1516）**：`demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/` 读取 `.txt` 文件，逐段合成，输出带编号的 WAV 文件、`manifest.json` 以及带音频播放器的离线 `report.html`。
- **Linux 支持**：同一套 Python 服务与演示附带 `scripts/setup_linux.sh`、`scripts/run_selftest.sh`、`scripts/start_service.sh` 以及 `demos/web/.../start_web_demo.sh`；`config.py` 会自动把 `Scripts/python.exe` 适配为 `bin/python`。
- **已在 Windows x64 验证**：FPC 3.2.2 构建成功；Pascal 演示报告 `10/10 PASS`；CPU 与 CUDA 自检均 `ok=true`；WebUI 与文件批量演示都能合成真实音频；模型校验报告 `1/1` 模型（12/12 文件）；下载器抽样下载通过校验。

---

## CPU 和 GPU 都能跑吗？

- **CPU：可以。** `config/service.json` 中的 `device` 默认为 `auto`，CUDA 不可用时回退到 CPU。把 `device` 设为 `cpu` 会强制使用 CPU，并在导入 `torch` 前隐藏 CUDA。CPU 自检以 `ok=true` 通过。
- **GPU：推荐且已验证。** 把 `device` 设为 `cuda` 或 `gpu` 即要求 CUDA；CUDA 不可用时 worker 会给出明确报错。在 CUDA 可用且安装 `torch 2.6.0+cu124` 时，GPU 自检以 `ok=true` 通过，Pascal 与 WebUI 演示都能合成真实音频。
- 详细安装步骤、依赖与故障排查见 [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md)。

---

## 模型从哪里下载？

- 专用 ModelScope 仓库（默认下载源）：https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2
- 上游 ModelScope：https://www.modelscope.cn/models/iic/CosyVoice2-0.5B ；HuggingFace：https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B
- 12 个运行时文件，约 3.8 GiB：`llm.pt`、`flow.pt`、`hift.pt`、`speech_tokenizer_v2.onnx`、`campplus.onnx`、`cosyvoice2.yaml`，以及 `CosyVoice-BlankEN/` 下的 `model.safetensors`、`config.json`、`generation_config.json`、`tokenizer_config.json`、`vocab.json`、`merges.txt`。确切大小与 SHA256 记录在 `config/models.json`。
- 下载与校验：

```powershell
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

预期结果：`1 / 1 models complete, 0 missing files, 0 abnormal files`。模型权重不入 Git；详情与许可见 [`docs/MODELS.md`](docs/MODELS.md) 与 `THIRD_PARTY_NOTICES.md`。

---

## 快速开始（Windows x64）

### 1. 准备数据根目录

服务用 `TTS_LAB_ROOT` 作为数据根目录，存放 worker 虚拟环境、模型与输出文件。未设置时默认为 `<仓库>\data`。下面的示例使用仓库内的 `data` 文件夹：

```powershell
cd <repository>
$env:TTS_LAB_ROOT = (Join-Path (Get-Location) 'data')
$env:TTS_LF_PYTHON = '<Python>\python.exe'
```

### 2. 准备 worker 环境并下载模型

```powershell
<Python>\python.exe -m venv "$env:TTS_LAB_ROOT\envs\cosyvoice"
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

`config\service.json` 中引擎的 `python` 默认为 `${TTS_LAB_ROOT}\envs\cosyvoice\Scripts\python.exe`；在 Linux 上会自动转换为 `bin/python`。虚拟环境放在别处时请自行修改。

### 3. 检查并启动服务

```powershell
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine cosyvoice2 --text "Hello, this is the zTTS-CosyVoice2 self-test."
python -X utf8 tts_lf_service.py --endpoint ipc:tts
```

`--engines` 应只显示一个引擎 `cosyvoice2`，且 `python_ok=true`、`model_ok=true`。`--selftest` 直接打印 JSON，不占用 `ipc:tts`；常驻服务占用 `ipc:tts`，因此同一时间只能运行一个服务实例。

### 4. 一条命令启动 WebUI / 移动端演示

```powershell
python -m pip install flask requests
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

默认端口：Bridge `8081`，WebUI `8092`。停止时在同一条命令后加 `-Stop`。手动启动步骤见 `docs/BUILD_AND_RUN.md`。

### 5. 运行文本文件批量演示

```powershell
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_en.txt `
  --out-dir <data-root>\out\file_demo_1516 --title "zTTS-CosyVoice2 File Batch Demo"
```

在输出目录打开 `report.html` 即可试听并下载生成的 WAV 文件。详见 `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md`。

### 6. 准备 LingoFuse 原生 DLL 并构建 Pascal 演示

Pascal 一侧需要 4 个 LingoFuse 原生 DLL（`LingoFuse64.dll`、`z_ipc_64.dll`、`mimalloc64.dll`、`mimalloc-redirect.dll`），它们不随 Git 仓库分发：

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
```

> Pascal Make：`.lpi` 工程由 `demos\pascal\pmmake.pms` 生成/校正；用 `pmmake demos\pascal\pmmake.pms --build --mode=Release` 构建（Z 核心单元须位于全局 FPC 路径上）。

构建需要 Lazarus 4.8 / FPC 3.2.2（`<Lazarus>\fpc\3.2.2\bin\x86_64-win64\fpc.exe`）、Z 核心 Pascal 单元（`<core-lib>` 或 `<workspace>\rootlink`）以及 LingoFuse Pascal 绑定（`<lingofuse-root>\pascal` 或 `<workspace>\rootlink\LingoFuse\pascal`）。完整说明见 [`docs/BUILD_AND_RUN.md`](docs/BUILD_AND_RUN.md)。

### 7. 运行 Pascal 演示

```powershell
$env:TTS_LAB_ROOT = '<data-root>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --synth --engine=cosyvoice2 --text="Hello, world."
```

`--auto` 会启动单引擎服务、执行 10 项检查并停止服务。结果写入 `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI_result.json` 与 `_run.log`。预期结果：`RESULT: 10/10 PASS`（退出码 0）。首次加载模型约需 80-100 秒；Pascal 的启动等待超时设为 300 秒。

---

## Linux 快速开始

```bash
cd <repository>
export TTS_LAB_ROOT="$HOME/TTS_Lab"
bash scripts/setup_linux.sh            # 默认安装 CPU 版 PyTorch；NVIDIA GPU 加 --cuda
python3 -m pip install flask requests  # HTTP Bridge 的控制进程
bash scripts/run_selftest.sh           # 自检
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
```

- 停止 WebUI：`bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop`。
- 注意：完整的 GPU/CPU/Pascal/WebUI/文件批量验证是在 Windows x64 上完成的。Linux 脚本、路径适配与依赖命令已经提供，但尚未在物理 Linux 机器上复跑。在 Linux 上启动 `ipc:tts` 服务需要对应的 LingoFuse 原生库；没有它时可用 `bash scripts/run_selftest.sh` 验证模型推理。

---

## 架构

```mermaid
flowchart LR
  P["Pascal CLI 1514"] -->|"LingoFuse ipc:tts (App TTS)"| S["tts_lf_service.py (Python 控制进程)"]
  W["WebUI 1515 (桌面 / 手机浏览器)"] --> H["serve_web_demo.py :8092"]
  F["文件批量 1516 (text_file_demo.py)"] -->|"POST /TTS/tts.synthesize"| B["LingoFuse HTTP Bridge :8081 (vendor/lingofuse/bridge.py)"]
  H -->|"POST /TTS/tts.synthesize"| B
  B --> S
  S --> C["worker: cosyvoice2.py (Python 3.11 + PyTorch，推荐 GPU / 支持 CPU)"]
  C --> D["engines/CosyVoice (随仓上游源码)"]
  C --> E["models/cosyvoice2 (CosyVoice2-0.5B，12 个文件，约 3.8 GiB)"]
  C --> O["WAV 输出 (24 kHz)"]
```

---

## 仓库结构

- `tts_lf_service.py`：服务入口（`--info`、`--engines`、`--selftest --engine cosyvoice2`、常驻服务）。
- `src/ttslf/`：服务配置、引擎管理、LingoFuse 传输、协议，以及唯一的 worker `workers/cosyvoice2.py`。
- `engines/CosyVoice/`：随仓的 FunAudioLLM/CosyVoice 上游源码（Apache-2.0，258 个文件，`cosyvoice/cli/frontend.py` 中有两处本地补丁）。
- `assets/voices/default_zh_female.wav`：随附的默认参考音频（约 3.48 秒）。
- `config/models.json`：CosyVoice2-0.5B 模型清单（12 个文件、大小与 SHA256，来源 `PassByYou888/tts-lf-cosyvoice2`）。
- `config/service.json`：单一引擎 `cosyvoice2` 的服务配置（`device` 默认 `auto`，可设为 `cuda` 或 `cpu`）。
- `download_models.py`、`scripts/download_models.py`：模型下载器与校验器。
- `vendor/lingofuse/`：LingoFuse Python 绑定与 HTTP Bridge（MIT；供服务进程与 WebUI 调用原生库）。
- `clients/pascal/`：Pascal 客户端单元（`TTS.Client.pas`、`TTS.Service.Manager.pas` 等单元及 LingoFuse 绑定）。
- `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/`：Pascal CLI 演示源码；构建产物输出到 `demos/pascal/Binary/`（exe/dll 被 `.gitignore` 忽略）。
- `demos/web/_1515_ZTTS_CosyVoice2_WebUI/`：自适应 WebUI / 移动端网页演示（`index.html`、`serve_web_demo.py`、`start_web_demo.ps1`、`start_web_demo.sh`）。
- `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`：文本文件批量合成演示（`text_file_demo.py`、`sample_en.txt`）。
- `demos/screenshots/`：真实运行截图（JPG，嵌在本 README 末尾）。
- `scripts/`：用于安装、启动、自检与下载的 Windows PowerShell 与 Linux Bash 脚本。
- `requirements/engine-cosyvoice2-py311.txt`：锁定的 worker 依赖。
- `source-data/demo/`：脱敏后的运行证据（Pascal 结果/日志、CPU/GPU 自检 JSON、文件批量报告与清单、模型校验、截图清单）。
- `docs/`：依赖、模型、演示、构建/运行与 API 文档。
- `LICENSES/`、`THIRD_PARTY_NOTICES.md`、`LICENSE`：许可与第三方声明。

---

## 验证记录（Windows x64）

- **Pascal 演示**：`10/10 PASS`，退出码 0，覆盖服务启动/附着、连接、`tts.info`、`tts.list_engines`、`tts.list_voices`、CosyVoice2 合成并校验 RIFF/WAVE、未知引擎错误、空文本错误、worker 就绪与服务停止。
- **服务自检**：CPU（`device=cpu`）与 CUDA（`device=cuda`）均以 `ok=true` 通过；最新的脱敏 JSON 证据在 `source-data/demo/`。
- **WebUI 演示**：`/api/health` 返回 `ok=true` 且 Bridge HTTP 200；桌面与移动端截图来自真实合成运行，输出约 24 kHz WAV，预热后 RTF 低于 2.0。
- **文件批量演示**：英文样例文件的 3 段全部合成成功，生成 3 个 WAV 文件、`manifest.json` 与 `report.html`；见 `source-data/demo/`。
- **模型校验**：`download_models.py --check --hash --model cosyvoice2` 报告 `1 / 1 models complete, 0 missing files, 0 abnormal files`（12/12 文件）。从专用 ModelScope 仓库抽选两个小文件的样本下载通过校验。
- 证据文件位于 `source-data/demo/`；截图清单为 `source-data/demo/screenshots_manifest.json`。

---

## 模型与上游

- 模型：CosyVoice2-0.5B（FunAudioLLM，Apache-2.0）；上游代码 https://github.com/FunAudioLLM/CosyVoice 。
- 专用 ModelScope 仓库：https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2 （本仓库的默认下载源；仅镜像上游模型，不对第三方权重主张额外版权）。
- 本仓库从 TTS-LF（0.1.0 版）的单后端运行时抽取而来，只保留 CosyVoice2 所需的服务、worker、随仓上游源码、模型清单与配置。Pascal 演示源码由作者的 `TTSPascal_Demo` 改造而来；WebUI 与文件批量演示是为本仓库新增的。

---

## Lazarus GUI 演示（8 个，各有独立展示主题）

除 CLI 自检外，本仓库还在 **CosyVoice CloneLab** 主题下提供 8 个 Lazarus + FPC（LCL）原生 Windows GUI 演示，全部使用同一个 LingoFuse `TTS` / `ipc:tts` 端点：

- `_1610_ZTTS_CosyVoice2_Studio`（Clone Dubbing Desk）：单句语音工作台
- `_1611_ZTTS_CosyVoice2_Presets`（Dubbing Cards）：场景预设卡组
- `_1612_ZTTS_CosyVoice2_Batch`（Episode Queue）：批量朗读队列
- `_1613_ZTTS_CosyVoice2_Voices`（Voice Closet）：音色试听室
- `_1614_ZTTS_CosyVoice2_Diag`（Engine Console）：引擎健康站
- `_1646_ZTTS_CosyVoice2_Story`（Dubbing Timeline）：分镜串联器
- `_1647_ZTTS_CosyVoice2_Duel`（Clone Duel）：A/B 音色对决
- `_1648_ZTTS_CosyVoice2_PhrasePad`（Dubbing Phraseboard）：短语面板

每个窗体都是真实的 `.lfm` 设计文件与 `.pas` 事件/业务代码成对实现（不在代码里批量创建标准控件），正文不小于 12pt，窗口顶部写明用途与具体点击路径。每个程序支持 `--auto` 与 `--shot`。点击路径、运行/构建命令见 `demos/pascal/README.md`，编号台账见 `demos/pascal/LEDGER.md`。

## 已知范围

- GPU、CPU、Pascal、WebUI 与文件批量流程已在 Windows x64 验证；Linux 脚本与路径适配已提供但未在 Linux 机器上复测；macOS/ARM 未测试。
- 只包含 CosyVoice2-0.5B 后端；不包含其他 TTS 引擎。
- 桌面 GUI 以 8 个 Lazarus + FPC（LCL）程序提供（5 个核心工作台 + 3 个展示角色），位于 `demos/pascal/`；此外项目还提供 Pascal CLI 演示、自适应 WebUI 与文本文件批量演示。
- 默认 `device=auto`；`fp16=false`（在老显卡上稳定优先）。首次加载模型约需 80-100 秒，随机采样会使时长与 RTF 略有波动。
- 模型权重、LingoFuse 原生运行时、FPC 与 Z 核心源码不随 Git 分发；`engines/CosyVoice` 为随仓上游源码（Apache-2.0）。
- 自定义参考音频（零样本克隆）仅作为高级 API 能力提供，不在新手 WebUI 中暴露；使用者须确保拥有参考音频的使用权并遵守相关法规。

---

## 文档

- [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md)：三层 Python 依赖、CPU/GPU 支持、安装、Linux 说明与故障排查。
- [`docs/MODELS.md`](docs/MODELS.md)：模型仓库、12 文件清单、SHA256、下载校验与内置参考音色。
- [`docs/DEMOS.md`](docs/DEMOS.md)：演示 1514、1515、1516 的流程、启动与验证。
- [`docs/BUILD_AND_RUN.md`](docs/BUILD_AND_RUN.md)：Windows 与 Linux 从零构建、服务启动、Pascal 构建与运行步骤。
- [`docs/API.md`](docs/API.md)：LingoFuse API、HTTP Bridge 路由、请求字段与错误码。
- [`PLATFORM_COMPATIBILITY.md`](PLATFORM_COMPATIBILITY.md)：已验证的平台与编译器范围。
- [`demos/README.md`](demos/README.md)：演示概览与入口。

---

## 许可

- 项目自有代码与文档：Apache-2.0，见 `LICENSE`。
- 第三方源码、模型权重与依赖许可：见 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

---

## Python 依赖

本仓库使用三个相互独立的 Python 环境，请不要合并成一个环境。

1. **控制进程与工具脚本**（`tts_lf_service.py`、`src/ttslf/`、`scripts/download_models.py`、`serve_web_demo.py`、`text_file_demo.py`）：Python 3.10+（已用 3.14.7 测试），标准库加随仓的 `vendor/lingofuse` 绑定，无需第三方包。
2. **CosyVoice2 worker 推理环境**（`src/ttslf/workers/cosyvoice2.py`）：Python 3.11（已用 3.11.18 测试）。先安装 `torch==2.6.0` 与 `torchaudio==2.6.0`（CPU 或 CUDA 12.4 wheel），再安装 `requirements/engine-cosyvoice2-py311.txt` 中锁定的核心包：
   - 模型与推理：`transformers==4.51.3`、`tokenizers==0.21.4`、`diffusers==0.29.0`、`conformer==0.3.2`、`x-transformers==2.11.24`、`lightning==2.2.4`、`einops==0.8.2`、`wetext==0.0.4`。
   - 音频与数值：`librosa==0.10.2`、`soundfile==0.12.1`、`numpy==1.26.4`、`scipy==1.17.1`、`pyworld==0.3.5`、`matplotlib==3.11.2`。
   - 配置与运行时：`HyperPyYAML==1.2.3`、`hydra-core==1.3.2`、`omegaconf==2.3.0`、`onnx==1.16.0`、`onnxruntime==1.18.0`（Linux GPU 用 `onnxruntime-gpu==1.18.0`）、`openai-whisper==20231117`、`modelscope==1.40.3`、`fastapi==0.115.6`、`uvicorn==0.30.0`。
   - `engines/CosyVoice` 已随仓提供，因此**不需要 `pip install cosyvoice`**；运行时也不会下载 wetext/ttsfrd 文本前端（默认 `text_frontend=none`）。
3. **LingoFuse HTTP Bridge**：在控制进程所用的 Python 中安装 `flask` 与 `requests`（已用 Flask 3.1.3 与 requests 2.34.2 测试）。Pascal 演示不需要 Flask 或 requests。

CPU 与 GPU worker 的安装命令：

```powershell
# CPU worker
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cpu
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt

# GPU worker（CUDA 12.4 wheel；随后把 config\service.json 的 "device" 设为 "cuda"，或保持 auto）
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
```

---

## 技术体系构成

按源码文件归类：

- 音频编解码与语音体系（S16）
- 跨语言 RPC 与分布式体系（S07）
- AI 体系（S17）

---

## 代码量统计

- 代码行（非空、非注释）：48,070 行
- 物理行：61,671 行
- 代码文件：232 个
- 语言构成：Python 40,793 行（84.9%）；Pascal 5,182 行（10.8%）；Shell/Bat/PS 1,615 行（3.4%）；HTML/CSS 480 行（1.0%）
- 统计口径：代码行为非空且非注释行，不统计二进制、窗体与工程描述文件。

---

## AI 重生成成本假设估算

> 说明：本仓库代码不一定是全部由 AI 生成，很多可能由人工编写；以下仅为“如果本项目全部代码由 AI 从零重新生成”的假设性估算，不代表实际发生费用。价格按 2026 年 12 月 API 标价（1 美元 ≈ 7.1 元人民币）；假设白天工作（不使用 DeepSeek 夜间空闲折扣），按统计学估算，平均每个项目会失败 3 次以上；这里按 3 次失败保守计算（1 次成功 + 3 次失败重试，共 4 次尝试），每轮尝试按源码 token 的输入 5 倍、输出 2 倍计算，不含缓存与 Batch 折扣。
>
> 所有项目都不是凭空造出来的，而是在反反复复的失败、跌倒与重试中不断尝试做出来的，这也是 AI 智能体开发项目的常态。在智能体与 AI 时代普及之前，作者经常推翻自己的设计与架构；每一次推翻都是一次进步，每一次推翻也都是从头再来。大家可以从 ZServer4D，以及从 ZNet 到 ZNetV2 等项目的演进中看到这种蛛丝马迹。

- 源码规模：约 734,836 tokens（按 3.34 字符/token 抽样换算）
- 假设 token 消耗：输入约 14,696,720 tokens、输出约 5,878,688 tokens
- DeepSeek（deepseek-v4-pro 白天价）：约 ¥291（$40.99）
- Claude（Claude Sonnet 5.5/5.6）：约 ¥626（$88.18）
- GPT（GPT-6.2 Sol）：约 ¥626（$88.18）

---

## 演示截图

### 1514 · Pascal CLI 10/10 全部通过输出

![Pascal CLI 10/10 全部通过](demos/screenshots/1514_pascal_cli.jpg)

### 1515 · WebUI 桌面端（LingoFuse HTTP Bridge 转发至 ipc:tts）

![WebUI 桌面端](demos/screenshots/1515_webui_desktop.jpg)

### 1515 · WebUI 窄屏 / 移动端布局

![WebUI 移动端布局](demos/screenshots/1515_webui_mobile.jpg)

### 1516 · 文本文件批量合成报告（report.html）

![文件批量报告](demos/screenshots/1516_file_batch.jpg)

---

## 关于作者

**老张（QQ: 600585）** — 独立开发者（PassByYou888），长期维护 Z 系开源项目。项目与反馈：<https://github.com/PassByYou888>。

<!-- ZMODELS:START -->
## 可用大模型（ModelScope PassByYou888）

本项目的本地大模型由 [PassByYou888](https://www.modelscope.cn/organization/PassByYou888) 托管在 ModelScope，共 4 个适用模型；每个模型在本项目中的作用、原始发源地（上游）、许可与下载命令见 [MODELS.md](MODELS.md)，网站存档见 [zpascal.net/models.html](https://zpascal.net/models.html)。

适用模型：`moss-tts-nano-100m`、`vibevoice-1.5b`、`moss-ttsd-v0.5`、`step-audio-tts-3b`
<!-- ZMODELS:END -->
