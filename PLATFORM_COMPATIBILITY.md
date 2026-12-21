# zTTS-CosyVoice2 平台与编译器兼容性

## 规范摘要

- 项目定位：CosyVoice2-0.5B（阿里 FunAudioLLM，PyTorch，Apache-2.0）单后端 TTS 服务 + LingoFuse（App `TTS`，端点 `ipc:tts`）+ Pascal 客户端 Demo + 响应式 WebUI（LingoFuse HTTP Bridge）+ 文本文件批量合成 Demo + 独立模型下载器。
- 实现语言：Python 3（服务 `tts_lf_service.py` 与 `src/ttslf/`、标准库下载器与 Demo、vendor LingoFuse 绑定；控制进程实测 Python 3.14.7，worker Python 3.11.18），Object Pascal（`clients/pascal/` + FPC 3.2.2 Demo），PowerShell 脚本（Windows），Bash 脚本（Linux）。
- 兼容性分级：L1 运行级验证；L2 编译级验证；L3 源码可用未实测；L4 不支持。

## 已验证环境（L1）

- **Windows x64 — 服务端**：Python 3.14.7 运行 `tts_lf_service.py --engines`、`--info`、`--selftest --engine cosyvoice2`；`--engines` 仅 1 个引擎 `cosyvoice2`（`python_ok=true`、`model_ok=true`）。
- **Windows x64 — CosyVoice2 worker（GPU）**：Python 3.11.18 + torch 2.6.0+cu124 / torchaudio 2.6.0+cu124；独立 NVIDIA GPU（CUDA 12.6 驱动）；`device=cuda` 自检 `ok=true`，6.4 秒音频，synth 10.471 秒，RTF 1.636；`wall_ms` 82,133.7（含首次加载）。证据 `source-data/demo/selftest_gpu_20261222.json`。
- **Windows x64 — CosyVoice2 worker（CPU）**：`device=cpu` 自检 `ok=true`，5.4 秒音频，synth 14.625 秒，RTF 2.708；证据 `source-data/demo/selftest_cpu_20261222.json`。
- **Windows x64 — 自定义参考音频**：`ref_audio=assets/voices/default_zh_female.wav` + `ref_text=希望你以后能够做的比我还好呦。`，`ok=true`，4.56 秒音频，synth 8.468 秒，RTF 1.857，参考音频 3.48 秒，`wall_ms` 84.1 秒。
- **Windows x64 — Pascal Demo（FPC 3.2.2）**：编译 exit 0；`_1514_ZTTS_CosyVoice2_CLI.exe --auto` 10/10 PASS，exit 0，覆盖服务拉起/附着、连接、`tts.info`、`tts.list_engines`、`tts.list_voices`、CosyVoice2 合成（RIFF/WAVE 校验）、未知引擎错误码、空文本错误码、worker ready、停止服务；合成 9.56 秒 WAV @ 24 kHz，synth 15.35 秒，RTF 1.61。证据 `source-data/demo/_1514_ZTTS_CosyVoice2_CLI_result.json` 与 `_run.log`。
- **Windows x64 — LingoFuse HTTP Bridge**：`vendor/lingofuse/bridge.py` 监听 8081，`POST /TTS/tts.synthesize` 实测成功；`--timeout 300000` 覆盖首次加载。
- **Windows x64 — WebUI 1515**：`serve_web_demo.py`（标准库，8092）提供响应式桌面页与窄屏页；`/api/health` 返回 `ok=true`、Bridge HTTP 200；真实合成首请求 99.6 秒（含加载），14.52 秒 WAV（synth 22.787 秒，RTF 1.569，1,394,000 B）；暖机后 14.72 秒 WAV（synth 19.81 秒，RTF 1.346，1,413,200 B，HTTP 20.19 秒）；最终代码复测 7.4 秒 WAV（synth 12.822 秒，RTF 1.733，wall 92,657.7 ms，`source-data/demo/webui_final_test.json`）；桌面与手机截图已存 `demos/screenshots/`。
- **Windows x64 — 文件批处理 1516**：`text_file_demo.py` 读取 `sample_zh.txt` 3 段，经 HTTP Bridge 合成 3/3 成功，总耗时 53.5 秒；01 12.36 秒音频 / synth 18.20 秒 / RTF 1.47；02 10.60 秒 / 14.19 秒 / 1.34；03 14.64 秒 / 20.42 秒 / 1.40；生成 3 个 WAV、`manifest.json`、`report.html`。
- **模型下载器**：`scripts/download_models.py --check --hash --model cosyvoice2` 返回 `模型完整 1 / 1，缺失文件 0，异常文件 0`（12/12 文件，4,073,955,322 B）；用只含 2 个小文件的临时清单从 `PassByYou888/tts-lf-cosyvoice2` 实际下载 242 B 与 659 B 并校验通过（日志 `source-data/demo/download_test.log`）。

## 未验证或明确不支持（L3 / L4）

- **Linux 运行**：未在本次交付的 Linux 实机执行完整流程（L3）。已提供 `scripts/setup_linux.sh`、`scripts/run_selftest.sh`、`scripts/start_service.sh`、`demos/web/.../start_web_demo.sh`，`config.py` 自动把 `Scripts/python.exe` 翻译为 `bin/python`；Python 服务、worker、Bridge、WebUI 与文件批处理代码本身不依赖 Windows。启动 `ipc:tts` 服务需要对应平台的 LingoFuse 原生库。
- **Linux Pascal Demo**：未编译、未运行（L3/L4）。`clients/pascal/` 为 FPC Object Pascal，`TTS.Service.Manager.pas` 的服务启动逻辑与 DLL 名面向 Windows；Linux 上建议先用 `scripts/run_selftest.sh`、WebUI 与 HTTP Bridge。
- **macOS / ARM**：未验证。
- **Delphi 运行期**：未验证，本仓库只提供 FPC 3.2.2 实测记录。
- **仅 CosyVoice2-0.5B 单后端**：不包含其它 TTS 引擎；默认仅内置一个参考音色 `default_zh_female`；自定义参考音频通过 API 参数提供，WebUI 未暴露。
- **桌面原生 GUI**：没有；提供 Pascal CLI、响应式 WebUI 与文件批处理。
- **`fp16=true`**：代码支持该配置，但默认 `false`；NVIDIA GPU 上未实测 fp16 精度与速度。
- **`text_frontend=auto`**：默认 `none`，未下载/验证 ttsfrd 与 wetext 自动前端。

## 构建链与运行环境

- 控制进程：Python 3.10+（实测 3.14.7），服务核心无第三方包（除 `vendor/lingofuse`）；HTTP Bridge 需要 Flask + requests（实测 Flask 3.1.3、requests 2.34.2）。
- Worker：Python 3.11.18 虚拟环境，依赖见 `requirements/engine-cosyvoice2-py311.txt`；`config/service.json` 的 `python` 默认 `${TTS_LAB_ROOT}/envs/cosyvoice/Scripts/python.exe`，`repo_dir` 指向随仓 `engines/CosyVoice`，`model_dir` 指向 `${TTS_LAB_ROOT}/models/cosyvoice2`。
- 模型文件：`config/models.json` 固定 12 个运行文件的大小与 SHA256，默认来源 `PassByYou888/tts-lf-cosyvoice2`（ModelScope，revision master）。
- Pascal Demo：Lazarus 4.8 / FPC 3.2.2，`scripts/build_pascal_demo.ps1` 调用 `fpc.exe -Mdelphi`，链接 `clients/pascal/`、Z 核心库与 LingoFuse Pascal 绑定；`demos/pascal/Binary/` 下的 exe/dll 不入 Git。
- 截图规范：真实运行截图 PNG 经 `<docs-kb>\_tools\png2jpg\png2jpg.exe` 转 JPG（质量 50），尺寸逐一核对，原 PNG 不入库；README 末尾嵌入 4 张 JPG 并附说明。