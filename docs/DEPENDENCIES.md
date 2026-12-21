# zTTS-CosyVoice2 依赖说明

本文说明“Python 控制服务 + CosyVoice2 Python worker + Pascal 接口 + 网页/文件 Demo”各层依赖，确保新手按顺序复制命令即可跑通。

## 1. 三层 Python 环境

- **控制层**：`tts_lf_service.py` 与 `src/ttslf/`，只依赖 Python 标准库与 LingoFuse Python 绑定；实测 Python 3.14.7（也支持 3.10+）。
- **HTTP Bridge / WebUI 层**：`vendor/lingofuse/bridge.py` 需要 Flask 与 requests（实测 Flask 3.1.3、requests 2.34.2）；`demos/web/.../serve_web_demo.py`、`text_file_demo.py` 与 `scripts/download_models.py` 只依赖 Python 标准库。
- **模型 worker 层**：`src/ttslf/workers/cosyvoice2.py` 运行在独立的 Python 3.11 环境中，加载 CosyVoice2-0.5B 与 `torch`、`torchaudio`、`transformers` 等；不要把模型依赖装进控制层 Python 3.14。

## 2. 模型 worker 安装（Python 3.11）

建议目录结构（`TTS_LAB_ROOT` 可以改成任意目录，下文以 `<tts-workspace>` 为例）：

- `${TTS_LAB_ROOT}/pythons/`：Python 3.11 基础解释器或 uv 管理目录
- `${TTS_LAB_ROOT}/envs/cosyvoice/`：CosyVoice2 worker 虚拟环境
- `${TTS_LAB_ROOT}/models/cosyvoice2/`：CosyVoice2-0.5B 模型文件（不入 Git）

Windows 示例（PowerShell）：

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
python -m venv "$env:TTS_LAB_ROOT\envs\cosyvoice"
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install --upgrade pip
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
& "$env:TTS_LAB_ROOT\envs\cosyvoice\Scripts\python.exe" -m pip install -r requirements\engine-cosyvoice2-py311.txt
```

Linux 示例（Bash）：

```bash
export TTS_LAB_ROOT=/opt/TTS_Lab
python3.11 -m venv "$TTS_LAB_ROOT/envs/cosyvoice"
"$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install --upgrade pip
# GPU（CUDA 12.4）：按 NVIDIA 驱动与 CUDA 版本选择 cu124 或更新的 PyTorch wheel 索引
"$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
# 纯 CPU 机器改为：
# "$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cpu
"$TTS_LAB_ROOT/envs/cosyvoice/bin/python" -m pip install -r requirements/engine-cosyvoice2-py311.txt
```

Windows 上 `pyworld` 若没有现成 wheel，需要安装 Visual Studio Build Tools 的 C++ 生成工具；Linux 上需 `build-essential` 与 Python 3.11 头文件（`python3.11-dev`）。实测 Windows 环境已预装好这些包；Linux 命令与依赖来自同一套上游要求，但 Linux 未在本次实测中执行。

## 3. CPU 与 GPU 支持

- `config/service.json` 默认 `"device": "auto"`：检测到 CUDA 就用 GPU，否则用 CPU。
- 强制 GPU：改成 `"device": "cuda"`；没有 CUDA 时 worker 会给出明确错误而不是静默退化。
- 强制 CPU：改成 `"device": "cpu"`；worker 启动前会屏蔽 CUDA 并对模型使用 CPU。
- 本次实测（TestHost-5，独立 NVIDIA GPU，CUDA 12.6 驱动，torch 2.6.0+cu124）：
  - GPU 自检：`device=cuda`，`ok=true`，6.4 秒音频，合成 10.47 秒，RTF 1.636（`source-data/demo/selftest_gpu_20261222.json`）。
  - CPU 自检：`device=cpu`，`ok=true`，5.4 秒音频，合成 14.63 秒，RTF 2.708（`source-data/demo/selftest_cpu_20261222.json`）。
  - Pascal CLI 10/10 PASS：`cosyvoice2=ready`，合成 9.56 秒音频，synth 15.35 秒，RTF 1.61。
- 结论：**GPU 推荐，CPU 也能跑通**；CosyVoice2-0.5B 模型约 3.8 GB，建议至少 16 GB 内存；GPU 建议 8 GB 以上显存。NVIDIA GPU 上短句约为 1.3–1.9× 实时率，长句会更稳定。

## 4. 控制层与 Bridge 依赖

- `tts_lf_service.py` 不需要 PyTorch，只需要 Python 3.10+；Pascal 侧需要 FPC 3.2.2（Windows x64 实测）与 LingoFuse 原生 DLL。
- HTTP Bridge 需要 Flask 与 requests：

```powershell
python -m pip install flask==3.1.3 requests==2.34.2
```

- `vendor/lingofuse/bridge.py` 只作为本地 HTTP 转发器；WebUI 与文件批处理默认连接 `http://127.0.0.1:8081`，转发到 LingoFuse App `TTS` / 端点 `ipc:tts`。

## 5. Linux 说明

- Python 服务、worker、HTTP Bridge、WebUI 与文件批处理都是跨平台 Python 代码；`scripts/setup_linux.sh`、`scripts/start_service.sh`、`scripts/start_web_demo.sh` 与 `demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh` 提供了 Linux 直接运行入口。
- `config/service.json` 默认写的是 Windows 虚拟环境路径 `${TTS_LAB_ROOT}/envs/cosyvoice/Scripts/python.exe`；`src/ttslf/config.py` 在 Linux/macOS 上会自动把它翻译成 `${TTS_LAB_ROOT}/envs/cosyvoice/bin/python`，通常无需手改。若自定义了虚拟环境位置，可直接把该项改成实际的 `bin/python` 路径；模型目录保持 `${TTS_LAB_ROOT}/models/cosyvoice2`。
- Linux 上 LingoFuse 需要对应平台的 `libLingoFuse.so` 等原生库；如没有该原生库，可跳过 `ipc:tts` 服务，单独使用 `tts_lf_service.py --selftest` 或在 Windows 上运行 Pascal CLI Demo。WebUI 与文件批处理的 HTTP Bridge 也依赖 LingoFuse 的 Python 绑定，未安装时请先用 `--selftest` 验证 worker。
- Pascal Demo 的编译脚本 `scripts/build_pascal_demo.ps1` 与 `TTS.Service.Manager.pas` 的启动逻辑以 Windows 为实测目标；Linux 上可用 Lazarus/FPC 编译同一套 `clients/pascal/TTS.*.pas` 客户端核心，但需要替换为本机 LingoFuse 库。当前公开记录只声明 Windows FPC 3.2.2 10/10 PASS，Linux Pascal 未实测。

## 6. 可选文本前端

- `config/service.json` 的 `"text_frontend": "none"` 默认关闭 `ttsfrd` / `wetext` 外置文本前端，避免离线环境自动联网下载；CosyVoice2 自带的基础标点清理与分句仍然生效。
- 如果需要数字/特殊符号更完整的规范化，可在已安装 `ttsfrd` 或 `wetext` 的 Linux 环境把该项改为 `"auto"`，由 worker 自动尝试加载。
- 本次实测仅使用 `none`，所有样本文本均为中文自然语句。