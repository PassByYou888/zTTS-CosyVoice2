# zTTS-CosyVoice2

**独立单后端文本转语音（TTS）项目：阿里 CosyVoice2-0.5B（PyTorch，Apache-2.0）+ LingoFuse 服务 + Pascal 客户端 Demo + 响应式 WebUI / 手机网页 Demo + 文本文件批量合成 Demo + Linux 运行脚本。**

zTTS 系列把每个 TTS 后端拆成一个可独立下载、独立运行、独立发布的开源项目。本仓库是系列第 3 个：`zTTS-CosyVoice2`，只包含 CosyVoice2 一个后端，默认从独立 ModelScope 仓库 `PassByYou888/tts-lf-cosyvoice2` 下载模型，不依赖多引擎合集。命名规则遵循 zTTS（文字转语音）与 zASR（语音转文字）分开的口径。

## 功能概览

- **单引擎 Python 服务**：`tts_lf_service.py` 通过 LingoFuse 暴露 App `TTS`（端点 `ipc:tts`），只注册 `cosyvoice2` 一个引擎，模型加载与合成都由 `src/ttslf/workers/cosyvoice2.py` 完成。
- **CosyVoice2-0.5B（PyTorch）**：24 kHz WAV；默认内置参考女声 `default_zh_female`，输入文字即可合成；也支持高级零样本克隆（`ref_audio` + `ref_text`）。GPU 推荐，CPU 也可运行。
- **随仓内置上游源码**：`engines/CosyVoice/`（FunAudioLLM/CosyVoice，Apache-2.0，固定提交 `06becc8476ae40d1cb9afe8143e7311e650a301c`，258 个运行文件），无需联网克隆；仅对文本前端与 ONNX Runtime CUDA 检测做了两处本地兼容补丁。
- **独立模型下载器**：`download_models.py`（仅 Python 标准库）按 `config/models.json` 从 `PassByYou888/tts-lf-cosyvoice2` 下载 12 个文件（约 4.07 GB，落盘约 3.8 GiB），支持大小校验、SHA256 校验与 `.part` 断点续传。
- **Pascal 客户端与命令行 Demo（1514）**：`clients/pascal/` 为客户端单元；`demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr` 复制自 `TTSPascal_Demo` 并按单后端改写为 10 项自检。
- **响应式 WebUI / 手机网页 Demo（1515）**：`demos/web/_1515_ZTTS_CosyVoice2_WebUI/`，桌面与手机浏览器输入文字，经 LingoFuse HTTP Bridge 的 `POST /TTS/tts.synthesize` 合成、播放、下载 WAV；带三步傻瓜化引导，首次加载 1–2 分钟提示。
- **文本文件批量合成 Demo（1516）**：`demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`，读取 `.txt` 逐段合成，输出编号 WAV、`manifest.json` 与带播放器的 `report.html`。
- **Linux 支持**：同一套 Python 服务与 Demo 提供 `scripts/setup_linux.sh`、`scripts/run_selftest.sh`、`scripts/start_service.sh`、`demos/web/.../start_web_demo.sh`；`config.py` 自动把 `Scripts/python.exe` 适配为 `bin/python`。
- **实测验证（2026-12-22，GPU 环境（CUDA），Windows x64，GPU 环境（CUDA））**：FPC 3.2.2 编译通过；Pascal Demo `10/10 PASS`；GPU 与 CPU 自检均 `ok=true`；WebUI 与文件批处理 Demo 真实合成成功；模型校验 `1/1`（12/12 文件）；下载器抽样下载校验通过。

## 新手最短路径（Windows x64）

前提：已按 `docs/DEPENDENCIES.md` 建好 worker 的 Python 3.11 环境，或机器上已有 `<tts-workspace>\envs\cosyvoice` 与 `<tts-workspace>\models\cosyvoice2`。

```powershell
cd <仓库目录>
python -m pip install flask requests
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

电脑打开 `http://127.0.0.1:8092/`；手机与电脑同一 Wi-Fi 时打开脚本打印的 `http://<电脑局域网IP>:8092/`。首次合成会自动加载模型，请等约 1–2 分钟；之后单句约 8–22 秒。

## CPU 与 GPU 可以运行吗？

- **CPU：可以。** `config/service.json` 中 `device` 默认 `auto`，没有 CUDA 时自动使用 CPU；`device=cpu` 会强制 CPU 并在导入 torch 前屏蔽 CUDA。实测 CPU 自检 `ok=true`：5.4 秒音频，synth 14.625 秒，RTF 2.708。
- **GPU：推荐，已验证。** GPU 环境（CUDA，`torch 2.6.0+cu124`）实测 GPU 自检 `ok=true`：6.4 秒音频，synth 10.471 秒，RTF 1.636；Pascal CLI 合成 9.56 秒音频，synth 15.35 秒，RTF 1.61；WebUI 暖机后 14.72 秒音频，synth 19.81 秒，RTF 1.346。
- 仅当 `device=cuda/gpu` 而 CUDA 不可用时，worker 会明确报错；默认 `auto` 不会卡住。
- 详细安装步骤、依赖与排错见 [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md)。

## Python 依赖包说明

仓库分三层 Python 环境，互不混装：

1. **控制进程与工具脚本**（`tts_lf_service.py`、`src/ttslf/`、`scripts/download_models.py`、`serve_web_demo.py`、`text_file_demo.py`）：Python 3.10+（实测 3.14.7），仅标准库 + 随仓 `vendor/lingofuse`，无第三方包。
2. **CosyVoice2 worker 推理环境**（`src/ttslf/workers/cosyvoice2.py`）：Python 3.11（实测 3.11.18），先装 `torch==2.6.0` 与 `torchaudio==2.6.0`（CPU 或 CUDA 12.4 wheel），再装 `requirements/engine-cosyvoice2-py311.txt` 锁定的核心版本：
   - 模型与推理：`transformers==4.51.3`、`tokenizers==0.21.4`、`diffusers==0.29.0`、`conformer==0.3.2`、`x-transformers==2.11.24`、`lightning==2.2.4`、`einops==0.8.2`、`wetext==0.0.4`；
   - 音频与数值：`librosa==0.10.2`、`soundfile==0.12.1`、`numpy==1.26.4`、`scipy==1.17.1`、`pyworld==0.3.5`、`matplotlib==3.11.2`；
   - 配置与运行时：`HyperPyYAML==1.2.3`、`hydra-core==1.3.2`、`omegaconf==2.3.0`、`onnx==1.16.0`、`onnxruntime==1.18.0`（Linux GPU 用 `onnxruntime-gpu==1.18.0`）、`openai-whisper==20231117`、`modelscope==1.40.3`、`fastapi==0.115.6`、`uvicorn==0.30.0`。
   - `engines/CosyVoice` 已随仓，**不需要 `pip install cosyvoice`**，也不需要联网下载 wetext/ttsfrd 文本前端（默认 `text_frontend=none`）。
3. **LingoFuse HTTP Bridge**：控制进程 Python 安装 `flask` 与 `requests`（实测 Flask 3.1.3、requests 2.34.2）。Pascal Demo 不需要 Flask/requests。

CPU / GPU 两种 worker 安装命令：

```powershell
# CPU
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cpu
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt

# GPU（CUDA 12.4 wheel；随后可把 config\service.json 中 device 改为 cuda，或保留 auto）
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "%TTS_LAB_ROOT%\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
```

## 模型仓库在哪下载？

- 独立 ModelScope 仓库（默认下载源）：https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2
- 上游 ModelScope：https://www.modelscope.cn/models/iic/CosyVoice2-0.5B ；HuggingFace：https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B
- 共 12 个运行文件、约 3.8 GiB：`llm.pt`、`flow.pt`、`hift.pt`、`speech_tokenizer_v2.onnx`、`campplus.onnx`、`cosyvoice2.yaml` 以及 `CosyVoice-BlankEN/` 下的 `model.safetensors`、`config.json`、`generation_config.json`、`tokenizer_config.json`、`vocab.json`、`merges.txt`。全部文件的大小与 SHA256 见 `config/models.json`。
- 下载与校验：

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

预期：`模型完整 1 / 1，缺失文件 0，异常文件 0`。模型权重不入 Git；模型详情与许可见 [`docs/MODELS.md`](docs/MODELS.md) 与 `THIRD_PARTY_NOTICES.md`。

## 快速开始（Windows x64）

### 1. 准备数据根目录

服务端用 `TTS_LAB_ROOT` 指定数据根目录（worker venv、模型、输出都在其下），不设置时默认 `<仓库>\data`。下面以 `<tts-workspace>` 为例：

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
```

### 2. 准备 worker 环境并下载模型

```powershell
python -m venv "$env:TTS_LAB_ROOT\envs\cosyvoice"
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

`config\service.json` 中 `python` 默认指向 `${TTS_LAB_ROOT}\envs\cosyvoice\Scripts\python.exe`，Linux 上会自动翻译成 `bin/python`。

### 3. 检查并启动服务

```powershell
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine cosyvoice2 --text "你好，这是 zTTS-CosyVoice2 的自检合成。"
python -X utf8 tts_lf_service.py --endpoint ipc:tts
```

`--engines` 应只看到 1 个引擎 `cosyvoice2`，且 `python_ok=true`、`model_ok=true`。`--selftest` 直接输出 JSON，不占用 `ipc:tts`；常驻服务会占用 `ipc:tts`，同一时间只能有一个服务实例。

### 4. 一键启动 WebUI / 手机网页 Demo

```powershell
python -m pip install flask requests
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

默认端口：Bridge `8081`，WebUI `8092`。停止：同一条命令末尾加 `-Stop`。详细手动启动方式见 `docs/BUILD_AND_RUN.md`。

### 5. 运行文本文件批量 Demo

```powershell
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_zh.txt `
  --out-dir <tts-workspace>\out\file_demo_1516 --title "zTTS-CosyVoice2 文件合成演示"
```

打开输出目录的 `report.html` 试听并下载；详见 `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md`。

### 6. 准备 LingoFuse 原生 DLL 并编译 Pascal Demo

Pascal 端需要 4 个 LingoFuse 原生 DLL（`LingoFuse64.dll`、`z_ipc_64.dll`、`mimalloc64.dll`、`mimalloc-redirect.dll`），不随 Git 仓库分发：

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
```

编译需要 Lazarus 4.8 / FPC 3.2.2（`<Lazarus>\fpc\3.2.2\bin\x86_64-win64\fpc.exe`）、Z 系核心 Pascal 单元（`<core-lib>` 或 `<workspace>\rootlink`）与 LingoFuse Pascal 绑定（`<lingofuse-root>\pascal` 或 `<workspace>\rootlink\LingoFuse\pascal`）。完整说明见 [`docs/BUILD_AND_RUN.md`](docs/BUILD_AND_RUN.md)。

### 7. 运行 Pascal Demo

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --synth --engine=cosyvoice2 --text="你好，世界"
```

`--auto` 自动拉起单引擎服务、执行 10 项检查并停止服务，结果写入 `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI_result.json` 与 `_run.log`。本次交付实测输出：`RESULT: 10/10 PASS`（exit 0）。首次加载模型约 80–100 秒，Pascal 启动等待上限已调整为 300 秒。

## Linux 快速开始

```bash
cd <仓库目录>
export TTS_LAB_ROOT="$HOME/TTS_Lab"
bash scripts/setup_linux.sh            # 默认 CPU 版 PyTorch；有 NVIDIA 显卡改用 --cuda
python3 -m pip install flask requests  # 控制进程（用于 HTTP Bridge）
bash scripts/run_selftest.sh           # 自检
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
```

- 停止 WebUI：`bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop`
- 说明：本次交付在 Windows x64 上完成 GPU/CPU/Pascal/WebUI/批处理实测；Linux 脚本、路径适配与依赖命令已提供，但未在 Linux 实机上重新跑全套测试。Linux 上启动 `ipc:tts` 服务需要对应平台的 LingoFuse 原生库；没有时可用 `bash scripts/run_selftest.sh` 验证模型推理。

## 架构

```mermaid
flowchart LR
  P["Pascal CLI 1514"] -->|"LingoFuse ipc:tts (App TTS)"| S["tts_lf_service.py (Python 控制进程)"]
  W["WebUI 1515 (桌面 / 手机浏览器)"] --> H["serve_web_demo.py :8092"]
  F["File Batch 1516 (text_file_demo.py)"] -->|"POST /TTS/tts.synthesize"| B["LingoFuse HTTP Bridge :8081 (vendor/lingofuse/bridge.py)"]
  H -->|"POST /TTS/tts.synthesize"| B
  B --> S
  S --> C["worker: cosyvoice2.py (Python 3.11 + PyTorch, GPU 推荐 / CPU 可运行)"]
  C --> D["engines/CosyVoice (随仓上游源码)"]
  C --> E["models/cosyvoice2 (CosyVoice2-0.5B, 12 文件, 约 3.8 GiB)"]
  C --> O["WAV 输出 (24 kHz)"]
```

## 目录结构

- `tts_lf_service.py`：服务入口（`--info`、`--engines`、`--selftest --engine cosyvoice2`、常驻服务）。
- `src/ttslf/`：服务配置、引擎管理、LingoFuse 传输、协议与唯一 worker `workers/cosyvoice2.py`。
- `engines/CosyVoice/`：随仓内置的 FunAudioLLM/CosyVoice 上游源码（Apache-2.0，258 文件，含 `cosyvoice/cli/frontend.py` 两处本地补丁）。
- `assets/voices/default_zh_female.wav`：默认内置参考音频（3.48 秒）。
- `config/models.json`：CosyVoice2-0.5B 模型清单（12 个文件，大小与 SHA256，来源 `PassByYou888/tts-lf-cosyvoice2`）。
- `config/service.json`：唯一引擎 `cosyvoice2` 的服务配置（`device` 默认 `auto`，可改 `cuda` / `cpu`）。
- `download_models.py`、`scripts/download_models.py`：模型下载与校验。
- `vendor/lingofuse/`：LingoFuse Python 绑定与 HTTP Bridge（MIT，供服务进程与 WebUI 调用原生库）。
- `clients/pascal/`：Pascal 客户端单元（`TTS.Client.pas`、`TTS.Service.Manager.pas` 等 7 个单元与 LingoFuse 绑定）。
- `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/`：Pascal 命令行 Demo 源码；编译产物在 `demos/pascal/Binary/`（exe/dll 由 `.gitignore` 忽略）。
- `demos/web/_1515_ZTTS_CosyVoice2_WebUI/`：响应式 WebUI / 手机网页 Demo（`index.html`、`serve_web_demo.py`、`start_web_demo.ps1`、`start_web_demo.sh`）。
- `demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`：文本文件批量合成 Demo（`text_file_demo.py`、`sample_zh.txt`）。
- `demos/screenshots/`：真实运行截图（JPG，位于 README 最下方）。
- `scripts/`：Windows PowerShell 与 Linux Bash 的构建、启动、自检、下载脚本。
- `requirements/engine-cosyvoice2-py311.txt`：worker 依赖核心版本。
- `source-data/demo/`：真实运行证据（Pascal 结果/日志/WAV、GPU/CPU 自检、文件批处理报告与清单、下载器日志、模型校验、截图清单）。
- `docs/`：依赖说明、模型说明、Demo 总览、构建运行与 API 文档。
- `LICENSES/`、`THIRD_PARTY_NOTICES.md`、`LICENSE`：许可证与第三方声明。

## 实测记录（2026-12-22，GPU 环境（CUDA），Windows x64 + GPU 环境（CUDA））

- **Pascal Demo 10/10 PASS**：`service_ready`、`client_connect`、`info`、`list_engines`、`list_voices_cosyvoice2`、`synth_cosyvoice2`、`error_unknown_engine`、`error_empty_text`、`workers_ready`、`service_stopped`；合成 9.56 秒 WAV（24 kHz，917,840 B），synth 15.35 秒，RTF 1.61。
- **服务自检（GPU/CUDA）**：`device=cuda`，`ok=true`，6.4 秒音频，synth 10.471 秒，RTF 1.636（`source-data/demo/selftest_gpu_20261222.json`）。
- **服务自检（CPU）**：`device=cpu`，`ok=true`，5.4 秒音频，synth 14.625 秒，RTF 2.708（`source-data/demo/selftest_cpu_20261222.json`）。
- **自定义参考音频高级接口**：传入 `ref_audio=assets/voices/default_zh_female.wav` 与对应 `ref_text`，`ok=true`，4.56 秒音频，synth 8.468 秒，RTF 1.857，参考音频时长 3.48 秒。
- **WebUI Demo**：`/api/health` 返回 `ok=true` 与 Bridge HTTP 200；首次合成 99.6 秒（含模型加载），生成 14.52 秒 WAV，synth 22.787 秒，RTF 1.569，1,394,000 B；暖机后 14.72 秒 WAV，synth 19.81 秒，RTF 1.346，1,413,200 B；最终代码复测 7.4 秒 WAV，synth 12.822 秒，RTF 1.733（`source-data/demo/webui_final_test.json`）。
- **文件批处理 Demo**：3/3 段成功，总耗时 53.5 秒；01 12.36 秒 / synth 18.20 秒 / RTF 1.47；02 10.60 秒 / 14.19 秒 / 1.34；03 14.64 秒 / 20.42 秒 / 1.40；输出 3 个 WAV、`manifest.json`、`report.html`。
- **模型校验**：`download_models.py --check --hash --model cosyvoice2` 返回 `模型完整 1 / 1，缺失文件 0，异常文件 0`；下载器抽样从自有 ModelScope 仓库成功下载 2 个小文件并校验通过。
- 证据文件均在 `source-data/demo/`，截图清单见 `source-data/demo/screenshots_manifest.json`。

## 模型与上游

- 模型：CosyVoice2-0.5B（阿里 FunAudioLLM，Apache-2.0）；上游代码 https://github.com/FunAudioLLM/CosyVoice 。
- 独立 ModelScope 仓库：https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2 （本仓库默认下载源；仅作收集与国内镜像，不主张对第三方模型权重的新增版权）。
- 本仓库由 TTS-LF 的单后端运行部件拆分而来（TTS-LF 版本 0.1.0），仅保留 CosyVoice2 所需服务、worker、随仓上游源码、模型清单与配置；Pascal Demo 源码复制自作者的 `TTSPascal_Demo` 并按单后端改写；WebUI 与文件批处理 Demo 为本仓库新增。

## 已知范围

- GPU / CPU / Pascal / WebUI / 文件批处理均在 Windows x64（GPU 环境（CUDA））实测；Linux 脚本与路径适配已提供但未在 Linux 实机复测；macOS/ARM 未验证。
- 仅 CosyVoice2-0.5B 一个后端；不包含其它 TTS 引擎。
- 桌面没有原生 GUI；提供 Pascal 命令行 Demo、响应式 WebUI（手机/电脑浏览器）与文本文件批量 Demo。
- 默认 `device=auto`；`fp16=false`（NVIDIA GPU 等老卡稳定优先）。首次加载约 80–100 秒，输出采样随机性会使个别时长/RTF 略有波动。
- 本项目不随 Git 分发模型权重、LingoFuse 原生运行库与 FPC/Z 系核心源码；`engines/CosyVoice` 为随仓上游源码（Apache-2.0）。
- 自定义参考音频（零样本克隆）仅作为高级 API 能力提供，未放进傻瓜化 WebUI 页面；使用者需自行确保参考音频授权与合规。

## 文档

- [`docs/DEPENDENCIES.md`](docs/DEPENDENCIES.md)：三层 Python 依赖、CPU/GPU 支持、安装、Linux 说明与排错。
- [`docs/MODELS.md`](docs/MODELS.md)：模型仓库、12 个文件清单、SHA256、下载校验、内置参考音色。
- [`docs/DEMOS.md`](docs/DEMOS.md)：1514 / 1515 / 1516 三个 Demo 的链路、启动与实测。
- [`docs/BUILD_AND_RUN.md`](docs/BUILD_AND_RUN.md)：Windows 与 Linux 从零构建、服务启动、Pascal 编译与运行。
- [`docs/API.md`](docs/API.md)：LingoFuse API、HTTP Bridge 路由、请求字段与错误码。
- [`PLATFORM_COMPATIBILITY.md`](PLATFORM_COMPATIBILITY.md)：平台/编译器已验证范围。
- [`demos/README.md`](demos/README.md)：Demo 总览与三个 Demo 的入口。

## 许可证

- 本仓库自有代码与文档：Apache-2.0，见 `LICENSE`。
- 第三方源码、模型权重与依赖许可：见 `THIRD_PARTY_NOTICES.md` 与 `LICENSES/`。

## Demo 截图

### 1514 · Pascal CLI 10/10 PASS 实测输出

![Pascal CLI 10/10 PASS](demos/screenshots/1514_pascal_cli.jpg)

### 1515 · WebUI 桌面端（LingoFuse HTTP Bridge → ipc:tts）

![WebUI 桌面端](demos/screenshots/1515_webui_desktop.jpg)

### 1515 · WebUI 窄屏 / 手机布局

![WebUI 手机布局](demos/screenshots/1515_webui_mobile.jpg)

### 1516 · 文本文件批量合成报告（report.html）

![文件批处理报告](demos/screenshots/1516_file_batch.jpg)

---

## 技术体系构成

按项目源码文件归类：

- 音频编解码与语音体系（S16）
- 跨语言 RPC 与分布式体系（S07）
- AI 体系（S17）

## 代码量统计

- 代码行（非空、非注释）：48,070 行
- 物理行：61,671 行
- 代码文件：232 个
- 语言构成：Python 40,793 行（84.9%）；Pascal 5,182 行（10.8%）；Shell/Bat/PS 1,615 行（3.4%）；HTML/CSS 480 行（1.0%）
- 统计口径：代码行为非空且非注释行，不统计二进制、窗体与工程描述文件。
