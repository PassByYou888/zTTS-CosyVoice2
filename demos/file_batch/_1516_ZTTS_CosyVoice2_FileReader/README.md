# 1516 — zTTS-CosyVoice2 文本文件批量合成 Demo

## 用途

读取一个文本文件，逐段调用 LingoFuse HTTP Bridge 合成 CosyVoice2 中文语音，输出编号 WAV、`manifest.json` 与一个自包含的 `report.html`（内含每段文字、音频播放器、时长、耗时、RTF、文件大小、下载按钮）。适合旁白稿、字幕稿、提示音批量生成。

报告页截图见 `../../screenshots/1516_file_batch.jpg`。

## 文件

- `text_file_demo.py`：仅用 Python 标准库；通过 `urllib` 向 `http://127.0.0.1:8081/TTS/tts.synthesize` 发 POST。
- `sample_zh.txt`：3 段中文示例文本（空行分隔）。

## 用法

先启动服务和 HTTP Bridge（最简单：运行一次 WebUI 的 `start_web_demo.ps1` 或 `start_web_demo.sh`，它会同时启动服务、Bridge 和网页；或者按 `docs/BUILD_AND_RUN.md` 手动启动前两个）。

```powershell
cd <仓库目录>
$env:TTS_LAB_ROOT = '<tts-workspace>'
python -X utf8 demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\text_file_demo.py `
  --file demos\file_batch\_1516_ZTTS_CosyVoice2_FileReader\sample_zh.txt `
  --out-dir <tts-workspace>\out\file_demo_1516 `
  --title "zTTS-CosyVoice2 文件合成演示"
```

Linux 把续行符改成 `\`，Python 命令改为 `python3`。打开输出目录的 `report.html` 即可试听与下载。

## 参数

- `--file`：必填，输入文本文件；支持 UTF-8（带/不带 BOM）与 GB18030 回退。
- `--mode paragraph|line`：默认 `paragraph`，按空行分段并把段内换行合并为空格；`line` 表示每个非空行一段。
- `--bridge`：默认 `http://127.0.0.1:8081`。
- `--voice`：默认 `default_zh_female`。
- `--speed`：默认 `1.0`，范围 0.5–2.0。
- `--title`：报告标题；默认是输入文件名（不含扩展名）。
- `--out-dir`：输出目录；默认在服务 `out_dir` 下创建 `file_demo_<时间戳>`。
- `--limit`：最多合成前 N 段，默认 0 表示全部。

## 输出

- `01_<stem>.wav`、`02_<stem>.wav` …：每段一个 24 kHz 单声道 WAV。
- `report.html`：带播放器与元数据的报告页（无外部依赖，可离线打开）。
- `manifest.json`：源文件、模式、语音、每段音频路径/时长/耗时/RTF/大小与总耗时。

## 实测（2026-12-22，GPU 环境（CUDA），NVIDIA GPU）

- `sample_zh.txt` 共 3 段：
  - 01：12.36 秒音频 / synth 18.204 秒 / RTF 1.473 / 1,186,640 B
  - 02：10.60 秒音频 / synth 14.194 秒 / RTF 1.339 / 1,017,680 B
  - 03：14.64 秒音频 / synth 20.419 秒 / RTF 1.395 / 1,405,520 B
- 汇总：3/3 成功，总时长 37.6 秒，总合成 52.817 秒，总耗时 53.5 秒，exit 0。
- 证据：`source-data/demo/file_batch_1516_run.log`、`manifest.json`、`report.html`；报告页截图 `demos/screenshots/1516_file_batch.jpg`。

## 排错

- `LingoFuse HTTP Bridge 不可达`：先运行 WebUI 启动脚本，或手动启动 `tts_lf_service.py` 与 `vendor\lingofuse\bridge.py`。
- 某段失败会返回非零退出码并在 stderr 打印段号与错误详情；`manifest.json` 只在全部段成功后写入。
- 长文本耗时会按段累加；首次调用包含约 80–100 秒模型加载时间，后续段会明显更快（加载后每段 synth 约 14–21 秒）。