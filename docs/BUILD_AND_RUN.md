# 构建与运行指南（Windows 与 Linux）

本文按“新手照着复制即可跑通”的顺序写。两种平台共用同一套 Python 服务与 Demo；Pascal CLI 在 Windows x64 上实测通过。

## 0. 最短路径（Windows x64）

```powershell
cd <仓库目录>
python -m pip install flask requests
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
python -X utf8 tts_lf_service.py --engines
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

浏览器打开 `http://127.0.0.1:8092/`，输入文字点击“生成语音”；首次请求会加载模型，请等约 1–2 分钟。停止 Demo：

```powershell
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1 -Stop
```

前提：已按 `docs/DEPENDENCIES.md` 建好 worker 虚拟环境，并按 `docs/MODELS.md` 下好模型。

## 1. Python 服务（控制层）

控制层只需要 Python 3.10+（实测 3.14.7），不需要 PyTorch：

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
python -X utf8 tts_lf_service.py --info
python -X utf8 tts_lf_service.py --engines
python -X utf8 tts_lf_service.py --selftest --engine cosyvoice2 --text "你好，这是 zTTS-CosyVoice2 的自检。"
```

- `--info`：打印服务信息 JSON。
- `--engines`：打印唯一引擎 `cosyvoice2` 的状态；`python_ok=true` 表示 worker 的 Python 存在，`model_ok=true` 表示模型关键文件齐全。
- `--selftest`：直接拉起 worker 合成一句并输出 JSON，不占用 `ipc:tts`，适合排查环境。
- 常驻服务：

```powershell
python -X utf8 tts_lf_service.py --endpoint ipc:tts
# 或者后台启动
powershell -ExecutionPolicy Bypass -File scripts\start_service.ps1
```

`start_service.ps1` 会依次寻找 `<tts-workspace>\models\cosyvoice2` 与 `<仓库>\data\models\cosyvoice2` 作为默认 `TTS_LAB_ROOT`，并设置 `PYTHONPATH`。

## 2. LingoFuse HTTP Bridge（WebUI / 文件批处理需要）

```powershell
python -m pip install flask requests
python -X utf8 vendor\lingofuse\bridge.py --endpoint ipc:tts --app TTS --port 8081 --timeout 300000 --no-precheck
```

Bridge 把 `POST /TTS/tts.synthesize` 转发到 App `TTS`（`ipc:tts`）。`--timeout 300000` 是毫秒，确保 CosyVoice2 首次加载 80–100 秒不会超时。

## 3. WebUI / 手机网页 Demo（1515）

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

脚本一次拉起三个后台进程：

1. `tts_lf_service.py --endpoint ipc:tts`（LingoFuse 服务）
2. `vendor/lingofuse/bridge.py`（HTTP Bridge，8081）
3. `serve_web_demo.py`（WebUI，8092）

- 本机访问：`http://127.0.0.1:8092/`
- 手机访问：手机与电脑连接同一 Wi-Fi，打开脚本打印的 `http://<电脑局域网IP>:8092/`
- 修改端口：`scripts` 支持 `-WebPort` / `-BridgePort` 参数；Linux 脚本用环境变量 `WEB_PORT` / `BRIDGE_PORT`
- 停止：同一脚本加 `-Stop`（Linux 用 `--stop`）

也可以手动分三个终端启动，命令见 `demos/web/_1515_ZTTS_CosyVoice2_WebUI/README.md`。

## 4. 文本文件批量合成 Demo（1516）

先让服务与 Bridge 处于运行状态（最简单的做法：执行上面的 `start_web_demo.ps1`），然后：

```powershell
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_zh.txt `
  --out-dir <tts-workspace>\out\file_demo_1516 `
  --title "zTTS-CosyVoice2 文件合成演示"
```

输出目录会生成 `01_sample_zh.wav`、`02_sample_zh.wav`、`03_sample_zh.wav`、`manifest.json` 与可离线打开的 `report.html`。参数详见该 Demo 的 `README.md`。

## 5. Pascal CLI Demo（1514，Windows x64）

### 5.1 复制 LingoFuse 原生 DLL

四个运行时文件不随 Git 分发：`LingoFuse64.dll`、`z_ipc_64.dll`、`mimalloc64.dll`、`mimalloc-redirect.dll`。

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
```

脚本支持 `-Source`、`$env:LF_RUNTIME_DIR`、仓库上级 `LingoFuse\Binary` 等来源；也可以手动放入 `deploy\`。

### 5.2 编译

需要 FPC 3.2.2（实测路径 `<Lazarus>\fpc\3.2.2\bin\x86_64-win64\fpc.exe`）、Z 系核心 Pascal 单元与 LingoFuse Pascal 绑定（脚本会自动查找 `<core-lib>` 与 `<workspace>\rootlink`）：

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
```

生成 `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe`，并自动把 `deploy\` 的 4 个 DLL 复制到 exe 同级。若工具目录不同，可传 `-Fpc`、`-ZCoreDir`、`-LingoFusePascalDir`、`-Out`。

### 5.3 运行

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto
.\demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --synth --engine=cosyvoice2 --text="你好，世界"
```

- `--auto`：自动拉起服务、连接 `ipc:tts`，执行 10 项自检并停止服务；首次加载模型时启动等待上限已设为 300 秒（`TTS.Service.Manager.pas` 的 `StartupTimeoutMs`）。
- 结果写入 `demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI_result.json` 与 `_run.log`；本次交付实测为 **10/10 PASS**，证据已复制到 `source-data/demo/`。
- 必须保证 `ipc:tts` 没有被其他服务占用；如果先前已有本服务在跑，`--auto` 会附着到它，结束时也可能将其停止。

## 6. Linux 运行步骤

Linux 上 Python 服务、worker、Bridge、WebUI 与文件批处理都是同一份代码；`config.py` 会自动把默认配置里的 `Scripts/python.exe` 翻译成 `bin/python`，无需手工改 Python 路径。

```bash
cd <仓库目录>
export TTS_LAB_ROOT="$HOME/TTS_Lab"
bash scripts/setup_linux.sh            # 默认装 CPU 版 PyTorch；有 CUDA 用 --cuda
python3 -m pip install flask requests  # 控制层 Python 需要 Flask + requests
bash scripts/run_selftest.sh           # 拉起 worker 自检
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
```

- 浏览器打开 `http://127.0.0.1:8092/`；停止用 `bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop`。
- `scripts/setup_linux.sh --cuda` 使用 `cu124` PyTorch wheel，适合有 NVIDIA 显卡与对应驱动的 Linux 机器。
- Linux 下 LingoFuse 需要对应平台的本地库（例如 `libLingoFuse.so` 等）才能启动 `ipc:tts` 服务与 Bridge；若暂时没有，可仅用 `bash scripts/run_selftest.sh` 验证模型推理链路。
- Linux 上的 Pascal 编译未在本次交付中实测；`clients/pascal/` 源码不依赖 Delphi 专有特性，但启动管理器与 DLL 名面向 Windows。Linux 推荐先用 WebUI、文件批处理与 HTTP Bridge 验证。
- 本次实测平台为 Windows x64（GPU 环境（CUDA），GPU 环境（CUDA））的 GPU 与 CPU；Linux 命令基于同一套依赖，实际 Linux 跑通情况请以本机输出为准。

## 7. 常见问题

- **首次合成很慢（80–100 秒）**：CosyVoice2-0.5B 首次加载模型需要时间；WebUI 与 Bridge 已把超时设为 300 秒，加载后单句约 8–22 秒。Pascal 启动等待上限已是 300 秒。
- **`python_ok=false`**：`config/service.json` 的 `python` 指向的虚拟环境不存在；确认 `TTS_LAB_ROOT` 与 `envs/cosyvoice` 位置。
- **`model_ok=false`**：模型目录不完整；运行 `python scripts/download_models.py --check --hash --model cosyvoice2` 查看缺失文件。
- **`ipc:tts` 被占用或服务启动失败**：关掉先前运行的其他 TTS 服务（包括旧的 TTS-LF 多引擎服务）；`ipc:tts` 同一时间只能被一个服务实例占用。
- **手机打不开 WebUI**：确认手机与电脑同一网段、Windows 防火墙允许 Python 入站、脚本打印的局域网 IP 正确。
- **Pascal `--auto` 超时或返回旧引擎数据**：通常是旧的 `tts_lf_service.py` 占用 `ipc:tts`。先停止旧进程，再运行 `--auto`。
- **CPU 比 GPU 慢**：实测 CPU RTF 约 2.7，NVIDIA GPU GPU RTF 约 1.3–1.9；有 CUDA 时就设 `device=cuda` 或 `auto`。