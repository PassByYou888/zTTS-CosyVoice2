# zTTS-CosyVoice2 Demo 总览

本目录包含三个面向新手的真实可运行 Demo，以及对应的真实运行截图。它们都调用同一个 `tts_lf_service.py` + CosyVoice2-0.5B worker，输出 24 kHz 单声道 WAV。

## 1514 · Pascal 命令行 Demo

- 路径：`demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`
- 启动：`demos\pascal\Binary\_1514_ZTTS_CosyVoice2_CLI.exe --auto`
- 作用：自动拉起 LingoFuse 服务并跑 10 项检查（服务就绪、连接、info、引擎、音色、合成、错误码、worker、停止）。
- 实测：10/10 PASS，9.56 秒音频，synth 15.35 秒，RTF 1.61。
- 说明：`demos/pascal/README.md`。

## 1515 · WebUI / 手机网页 Demo

- 路径：`demos/web/_1515_ZTTS_CosyVoice2_WebUI/`
- Windows 启动：`powershell -ExecutionPolicy Bypass -File demos\web\_1515_ZTTS_CosyVoice2_WebUI\start_web_demo.ps1`
- Linux 启动：`bash demos/web/_1515_ZTTS_CosyVoice2_WebUI/start_web_demo.sh`
- 访问：`http://127.0.0.1:8092/`；手机与电脑同 Wi-Fi 时访问 `http://<电脑局域网IP>:8092/`
- 作用：输入文字即可合成、播放、下载；内置默认女声，无需录音；首次请求等待 1–2 分钟。
- 实测：`/api/health` `ok=true`；首请求 99.6 秒（含加载），14.52 秒 WAV，RTF 1.569；暖机后 14.72 秒 WAV，RTF 1.346。
- 说明：`demos/web/_1515_ZTTS_CosyVoice2_WebUI/README.md`。

## 1516 · 文本文件批量合成 Demo

- 路径：`demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/`
- 启动：先让服务与 HTTP Bridge 运行（最简单是执行 1515 的启动脚本），再运行 `text_file_demo.py`。
- 作用：读取 `.txt` 逐段合成，输出 WAV + `manifest.json` + 可离线试听的 `report.html`。
- 实测：3/3 段成功，总耗时 53.5 秒，平均 RTF 约 1.40。
- 说明：`demos/file_batch/_1516_ZTTS_CosyVoice2_FileReader/README.md`。

## 截图

- `demos/screenshots/1514_pascal_cli.jpg`：Pascal CLI `--auto` 10/10 PASS 终端样式实测图。
- `demos/screenshots/1515_webui_desktop.jpg`：WebUI 桌面端真实合成结果。
- `demos/screenshots/1515_webui_mobile.jpg`：WebUI 手机/窄屏完整页面。
- `demos/screenshots/1516_file_batch.jpg`：文件批处理 `report.html` 三段音频与播放器。

四张图均由真实运行页面的 PNG 截图转 JPG（q50）并核对尺寸，元数据见 `source-data/demo/screenshots_manifest.json`。