# Demo Ledger（zTTS-CosyVoice2）

- `_1514_ZTTS_CosyVoice2_CLI`：Pascal 命令行自检 Demo，源文件 `_1514_ZTTS_CosyVoice2_CLI\ztTTS_CosyVoice2_demo_cli.lpr`，复制自 `TTSPascal_Demo\_1500_TTS_CLI\tts_demo_cli.lpr`，改编为单后端 10 项自检；输出 `Binary\_1514_ZTTS_CosyVoice2_CLI.exe`（构建产物，不入 Git），结果与日志见 `source-data\demo\`。
- `_1515_ZTTS_CosyVoice2_WebUI`：响应式 WebUI / 手机网页 Demo，桌面与窄屏共用一页，经 LingoFuse HTTP Bridge（8081）调用 `ipc:tts`；默认端口 8092；提供 Windows `start_web_demo.ps1` 与 Linux `start_web_demo.sh`。
- `_1516_ZTTS_CosyVoice2_FileReader`：文本文件批量合成 Demo，逐段调用 HTTP Bridge，输出编号 WAV、`manifest.json` 与 `report.html`。
- 编号说明：1500 为 TTS-LF 多引擎 CLI，1501 预留 GUI；1510 为 zTTS-Kokoro，1511–1513 为 zTTS-MeloTTS（CLI / WebUI / FileReader），1514–1516 为 zTTS-CosyVoice2（CLI / WebUI / FileReader）；后续 zTTS 单后端项目依次递增，zASR 系列另起 zASR-* 命名。