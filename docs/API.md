# API 与接口说明（LingoFuse App `TTS` / 端点 `ipc:tts`）

zTTS-CosyVoice2 只暴露一个后端 `cosyvoice2`。所有调用都可以走 LingoFuse Call（Pascal 客户端、Python `lingofuse` 绑定），也可以经 `vendor/lingofuse/bridge.py` 的 HTTP Bridge 走 JSON。

## 1. LingoFuse API 列表

- `tts.ping`：健康检查，返回 `{"pong": true}`。
- `tts.info`：服务版本、协议版本、App 名、默认引擎、已就绪引擎、运行时间、合成/失败次数与输出目录。
- `tts.health`：逐引擎状态（Python 可执行文件是否存在、模型文件是否齐全、是否正在运行）。
- `tts.list_engines`：引擎列表；本仓库固定返回 1 个引擎 `cosyvoice2`。
- `tts.list_voices`：返回 `cosyvoice2` 的音色列表，默认音色 `default_zh_female`。
- `tts.synthesize`：文字转语音，返回 WAV 的本地路径与耗时统计。
- `tts.bye`：客户端礼貌断开连接。
- `tts.shutdown`：请求服务停止（Pascal `--auto` 最后一项检查会调用）。

## 2. `tts.synthesize` 请求字段

- `engine`：可选，默认 `cosyvoice2`；传入不存在的引擎返回 `UNKNOWN_ENGINE`。
- `text`：必填，非空字符串；服务上限 `max_text_chars = 2000` 个字符，超限返回 `TEXT_TOO_LONG`。
- `voice`：可选，默认 `default_zh_female`；也接受 `"默认"`、`"默认女声"`、`"default"`、`"auto"` 这些别名。
- `speed`：可选，0.5–2.0，默认 1.0；超出范围会被夹到边界。
- `ref_audio`：可选，高级零样本克隆的参考 WAV 路径（本地绝对路径；相对路径按仓库根目录解析）；文件不存在返回错误。
- `ref_text`：当传入 `ref_audio` 时必填，必须与参考音频内容一致。
- 额外参数（没有做专门校验，原样透传到 worker）；当前 worker 使用 `text`、`voice`、`speed`、`out`、`ref_audio`、`ref_text`。

## 3. `tts.synthesize` 返回字段

成功时（LingoFuse 返回外层 `{"ok": true, "data": {...}}`，HTTP Bridge 返回相同 JSON）：

```json
{
  "ok": true,
  "data": {
    "audio_path": "<tts-workspace>\out\tts_cosyvoice2_20261222_033247_001.wav",
    "duration_s": 6.4,
    "synth_s": 10.471,
    "synth_ms": 10471.2,
    "rtf": 1.636,
    "sample_rate": 24000,
    "device": "cuda",
    "voice": "default_zh_female",
    "custom_reference": false,
    "custom_reference_seconds": 0.0,
    "file_bytes": 614480,
    "engine": "cosyvoice2",
    "speed": 1.0,
    "text_chars": 35,
    "wall_ms": 82133.7
  }
}
```

- `duration_s`：生成音频时长；`synth_s`：纯模型合成耗时；`rtf = synth_s / duration_s`（小于 1 表示比实时快）。
- `wall_ms`：包含 worker 首次加载（若尚未启动）在内的端到端耗时；首次调用可能 80–100 秒，后续约 8–22 秒。
- `sample_rate` 固定为 24000 Hz 单声道 WAV。
- `custom_reference=true` 时 `voice` 字段为 `"custom"`，`custom_reference_seconds` 给出参考音频时长。

## 4. HTTP Bridge 路由

`vendor/lingofuse/bridge.py` 默认监听 `127.0.0.1:8081`，路由前缀为 App 名 `TTS`：

- `POST /TTS/tts.ping`
- `POST /TTS/tts.info`
- `POST /TTS/tts.health`
- `POST /TTS/tts.list_engines`
- `POST /TTS/tts.list_voices`
- `POST /TTS/tts.synthesize`

请求体是 JSON 对象；返回标准 JSON。首次加载模型建议把启动参数设为 `--timeout 300000`（毫秒，即 300 秒）。

WebUI 额外提供同源接口（默认端口 `8092`）：

- `GET /api/health`：检查 Bridge 与 `tts.ping`。
- `POST /api/synthesize`：请求 `{"text": "...", "voice": "default_zh_female", "speed": 1.0}`；返回 WAV 信息与 `/audio/<file>` 地址。
- `GET /audio/<name>`：读取生成的 WAV（支持 Range，用于浏览器拖动播放）。

## 5. 错误码

- `UNKNOWN_ENGINE`：请求的引擎不存在（本仓库只有 `cosyvoice2`）。
- `TEXT_EMPTY`：`text` 为空或不是字符串。
- `TEXT_TOO_LONG`：文本超过 2000 字符。
- `BAD_REQUEST`：`speed` 不是数字等参数格式问题。
- `BRIDGE_UNREACHABLE` / `BRIDGE_HTTP_<code>`：HTTP Bridge 不可达或返回非成功状态码。
- Worker 侧错误（模型目录不完整、`device=cuda` 但没有可用 CUDA、自定义参考音频超过 30 秒或缺少 `ref_text`）会以错误消息经过 LingoFuse 返回给调用方。

## 6. Pascal 调用方式

`clients/pascal/TTS.Client.pas` 封装了 `tts.info`、`tts.list_engines`、`tts.list_voices`、`tts.synthesize` 等方法，示例见 `demos/pascal/_1514_ZTTS_CosyVoice2_CLI/ztTTS_CosyVoice2_demo_cli.lpr`；编译方式见 `docs/BUILD_AND_RUN.md`。