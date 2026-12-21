# Demo 总览（1514 / 1515 / 1516）

zTTS-CosyVoice2 提供三个傻瓜化入口，都基于真实的 CosyVoice2-0.5B 推理与 LingoFuse 链路，覆盖命令行、网页/手机、批量文本三种使用方式。

## 1514 · Pascal CLI Demo

- 目录：`demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`
- 可执行文件：`demos/pascal/Binary/_1514_ZTTS_CosyVoice2_CLI.exe`（构建产物，不入 Git）
- 用途：验证 LingoFuse 服务启动/附着、`tts.info`、`tts.list_engines`、`tts.list_voices`、`tts.synthesize`、错误码与 worker 就绪状态；一条 `--auto` 完成 10 项检查。
- 链路：Pascal 客户端 → LingoFuse `ipc:tts`（App `TTS`）→ `tts_lf_service.py` → `workers/cosyvoice2.py` → CosyVoice2-0.5B → 24 kHz WAV。
- 实测：10/10 PASS，合成 9.56 秒 WAV，synth 15.35 秒，RTF 1.61（2026-12-22，GPU 环境（CUDA），NVIDIA GPU）。
- 证据：`source-data/demo/_1514_ZTTS_CosyVoice2_CLI_result.json`、`_run.log`、`pascal_cosyvoice2_demo.wav`。
- 源码和运行说明：`demos/pascal/README.md`。

## 1515 · 响应式 WebUI / 手机网页 Demo

- 目录：`demos/web/_1515_ZTTS_CosyVoice2_WebUI/`
- 文件：`index.html`、`serve_web_demo.py`、`start_web_demo.ps1`（Windows）、`start_web_demo.sh`（Linux）
- 用途：电脑或手机浏览器输入中文文字，选择默认女声与语速，点击生成即可在线试听与下载 WAV；无需录音，无需命令行。
- 链路：浏览器 → `serve_web_demo.py`（8092）→ LingoFuse HTTP Bridge（8081）→ `ipc:tts` → CosyVoice2 worker。
- 实测：`/api/health` 返回 `ok=true`、`bridge_http=200`；首请求含加载耗时 99.6 秒，生成 14.52 秒 WAV（synth 22.787 秒，RTF 1.569，1.39 MB）；暖机后 14.72 秒 WAV，synth 19.81 秒，RTF 1.346，1.41 MB。最终代码（含 voice 字段保留修复）复测：7.4 秒 WAV，synth 12.822 秒，RTF 1.733，端到端 92.7 秒（含 worker 加载），证据 `source-data/demo/webui_final_test.json`。
- 详细说明：`demos/web/_1515_ZTTS_CosyVoice2_WebUI/README.md`。

## 1516 · 文本文件批量合成 Demo

- 目录：`demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`
- 文件：`text_file_demo.py`、`sample_zh.txt`、`README.md`
- 用途：读取 `.txt`（按空行分段），逐段经 HTTP Bridge 合成，输出编号 WAV、`manifest.json` 与带播放器的 `report.html`。
- 实测：`sample_zh.txt` 3/3 成功，总耗时 53.5 秒；01 12.36 秒音频 / synth 18.20 秒 / RTF 1.47；02 10.60 秒 / 14.19 秒 / 1.34；03 14.64 秒 / 20.42 秒 / 1.40。
- 证据：`source-data/demo/file_batch_1516_run.log`、`manifest.json`、`report.html`。
- 详细说明：`demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md`。

## 真实截图

四张 JPG 均由真实运行的服务与 Demo 页面用 Edge headless 截取（随后用 `png2jpg` 转 JPG q50 并校验），保存在 `demos/screenshots/`，展示在根目录 `README.md` 与 `README_en.md` 最底部：

- `1514_pascal_cli.jpg`
- `1515_webui_desktop.jpg`
- `1515_webui_mobile.jpg`
- `1516_file_batch.jpg`