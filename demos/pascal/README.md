# _1514_ZTTS_CosyVoice2_CLI — zTTS-CosyVoice2 的 Pascal 命令行 Demo

本 Demo 复制自 `TTSPascal_Demo` 的 `_1500_TTS_CLI`（`tts_demo_cli.lpr`），按 zTTS-CosyVoice2 单后端项目改写：

- 程序名与输出文件名改为 `_1514_ZTTS_CosyVoice2_CLI`。
- `info` 与 `list_engines` 断言从 `>= 8` 改为 `>= 1`；`list_voices_cosyvoice2`、`synth_cosyvoice2` 与 `workers_ready` 只检查 `cosyvoice2` 后端。
- 默认引擎改为 `cosyvoice2`，输出 WAV 为 `pascal_cosyvoice2_demo.wav`，默认文本改为 zTTS-CosyVoice2 单后端服务测试句。
- 服务启动等待超时 `StartupTimeoutMs` 从 60000 调整为 300000 ms，覆盖 CosyVoice2 首次加载 80–100 秒。

## 用法

```powershell
$env:TTS_LAB_ROOT = '<tts-workspace>'      # 示例：已有模型与 venv 的数据根目录
$env:TTS_LF_PYTHON = '<Python>\python.exe'
.\_1514_ZTTS_CosyVoice2_CLI.exe --auto
.\_1514_ZTTS_CosyVoice2_CLI.exe --synth --engine=cosyvoice2 --text="你好，世界"
```

- `--auto` 执行 10 项自检：`service_ready`、`client_connect`、`info`、`list_engines`、`list_voices_cosyvoice2`、`synth_cosyvoice2`、`error_unknown_engine`、`error_empty_text`、`workers_ready`、`service_stopped`。
- 结果写入 `_1514_ZTTS_CosyVoice2_CLI_result.json` 与 `_1514_ZTTS_CosyVoice2_CLI_run.log`，WAV 输出到服务 `out_dir`。
- 实测（2026-12-22，GPU 环境（CUDA），NVIDIA GPU）：`RESULT: 10/10 PASS`，exit 0；合成 9.56 秒 WAV @ 24 kHz，synth 15.35 秒，RTF 1.61；证据在 `source-data/demo/`。
- README 截图 `demos/screenshots/1514_pascal_cli.jpg` 是这次实测输出的终端样式渲染图（内容来自 `_1514_ZTTS_CosyVoice2_CLI_run.log`）。

## 编译

见仓库 `scripts/build_pascal_demo.ps1` 与 `docs/BUILD_AND_RUN.md`。需要 FPC 3.2.2、Z 核心 Pascal 单元与 LingoFuse Pascal 绑定；exe 同级需放 4 个 LingoFuse 原生 DLL（`scripts/fetch_runtime.ps1` 可复制）。

```powershell
powershell -ExecutionPolicy Bypass -File scripts\fetch_runtime.ps1 -Source <lingofuse-root>\Binary
powershell -ExecutionPolicy Bypass -File scripts\build_pascal_demo.ps1
```

## 注意

- 运行前确保 `ipc:tts` 没有被其他 TTS 服务占用（包括旧的多引擎 TTS-LF 服务）；否则 `--auto` 可能附着到旧服务或拿到旧引擎列表。
- 仅 Windows x64 实测；Linux Delphi/FPC 编译未验证。