# 1515 — zTTS-CosyVoice2 响应式 WebUI / 手机网页 Demo

## 用途

桌面浏览器与手机浏览器打开同一页，输入文字，经 **LingoFuse HTTP Bridge**（`POST /TTS/tts.synthesize`）调用本地 `TTS` 应用（`ipc:tts`）合成 CosyVoice2 中文语音。页面已内置默认女声 `default_zh_female`，不用录音、不用配置参考音色；生成后显示播放器、时长、合成耗时、RTF、文件大小与下载按钮。

桌面效果见 `../../screenshots/1515_webui_desktop.jpg`，窄屏/手机效果见 `../../screenshots/1515_webui_mobile.jpg`。

## 文件

- `index.html`：单页 UI（内联 CSS/JS，无外部 CDN 依赖），含示例文案、内置默认女声、语速 0.5–2.0、三步引导与首次加载 1–2 分钟提示；查询参数 `?autosynth=1&autotext=...` 可自动合成用于截图/测试。
- `serve_web_demo.py`：Python 标准库 HTTP 服务器（默认 `0.0.0.0:8092`），提供 `/`、`/api/health`、`POST /api/synthesize`、`GET /audio/<wav>`（支持 Range）。
- `start_web_demo.ps1`：Windows 一键启动 `tts_lf_service.py` + `vendor\lingofuse\bridge.py` + `serve_web_demo.py`；打印本机与局域网 URL；`-Stop` 停止由本仓库启动的三个进程。
- `start_web_demo.sh`：Linux/macOS 等价启动脚本；`--stop` 停止。

## 启动（Windows）

```powershell
cd <仓库目录>
$env:TTS_LAB_ROOT = '<tts-workspace>'                 # 已有模型与 worker venv 的数据根
$env:TTS_LF_PYTHON = '<Python>\python.exe'    # 控制进程 Python（需 flask、requests）
python -m pip install flask requests               # HTTP Bridge 所需依赖
powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1
```

- 电脑访问：`http://127.0.0.1:8092/`。
- 手机访问：手机和电脑连接同一局域网，在手机浏览器输入脚本输出的 `http://<电脑局域网IP>:8092/`。
- 修改端口：`start_web_demo.ps1 -WebPort 8093 -BridgePort 8082`（脚本内的代理地址自动跟随 `-BridgePort`）。
- 停止：同一条命令末尾加 `-Stop`。

## 启动（Linux）

```bash
export TTS_LAB_ROOT="$HOME/TTS_Lab"
python3 -m pip install flask requests
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh
# 停止
bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh --stop
```

Linux 上启动 `ipc:tts` 服务需要对应平台的 LingoFuse 原生库；端口可用 `BRIDGE_PORT` / `WEB_PORT` 环境变量修改。

## 手动启动（不用脚本，Windows 示例）

```powershell
# 终端 1：服务
$env:TTS_LAB_ROOT = '<tts-workspace>'
python -X utf8 tts_lf_service.py --endpoint ipc:tts

# 终端 2：LingoFuse HTTP Bridge（300 秒超时）
python -X utf8 vendor\lingofuse\bridge.py --endpoint ipc:tts --app TTS --port 8081 --timeout 300000 --no-precheck

# 终端 3：Web 服务器
python -X utf8 demos\web\_1515_ZTTS_CosyVoice2_WebUI\serve_web_demo.py --port 8092 --bridge http://127.0.0.1:8081
```

## HTTP 接口链路

1. 浏览器 `POST /api/synthesize`，请求体 `{"text":"...","voice":"default_zh_female","speed":1.0}`。
2. `serve_web_demo.py` 把请求转发为 LingoFuse HTTP Bridge 的 `POST http://127.0.0.1:8081/TTS/tts.synthesize`，请求体 `{"text":"...","engine":"cosyvoice2","voice":"default_zh_female","speed":1.0}`。
3. Bridge 转成 LingoFuse Call 发给 App `TTS`（`ipc:tts`），worker 合成 24 kHz WAV 并返回 `audio_path`。
4. 代理把 WAV 文件名映射为同源 `/audio/<name>`，浏览器直接播放/下载，避免暴露本地路径与跨域问题。

## 依赖与排错

- 服务本身：见根 `docs/DEPENDENCIES.md`（控制进程 Python 3.10+，worker Python 3.11 + torch 2.6.0 + `requirements/engine-cosyvoice2-py311.txt`）。
- HTTP Bridge：控制进程 Python 需 `flask` 与 `requests`（实测 Flask 3.1.3、requests 2.34.2）。
- 页面显示 Bridge 未连接：确认 `bridge.py` 已启动且 8081 端口可访问，`/api/health` 返回 `ok: true`。
- 合成失败 `BRIDGE_UNREACHABLE` 或超时：确认 `tts_lf_service.py` 已启动、`TTS_LAB_ROOT` 与 `config/service.json` 中 worker Python/模型路径正确；首次加载模型约 80–100 秒，Bridge 超时已设为 300 秒。
- 手机打不开：确认脚本输出的局域网 IP 正确、Windows 防火墙允许 Python 入站、手机与电脑在同一网段。
- 默认端口 8092 是为了避开作者机器上其他服务占用的 8090；可自行改端口。

## 实测（2026-12-22，GPU 环境（CUDA），NVIDIA GPU）

- `/api/health`：`ok=true`，`bridge_http=200`，`tts.ping` 返回 `pong=true`。
- 首请求（含模型加载）：99.6 秒，生成 14.52 秒 WAV @ 24 kHz，synth 22.787 秒，RTF 1.569，file_bytes 1,394,000。
- 暖机后：生成 14.72 秒 WAV，synth 19.81 秒，RTF 1.346，file_bytes 1,413,200，HTTP 20.19 秒。
- 截图对应桌面/手机真实合成结果；截图文件 `demos/screenshots/1515_webui_desktop.jpg` 与 `1515_webui_mobile.jpg`，元数据见 `source-data/demo/screenshots_manifest.json`。