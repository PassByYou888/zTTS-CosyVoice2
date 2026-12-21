# 模型说明与下载（CosyVoice2-0.5B）

zTTS-CosyVoice2 只需要 **一个模型：CosyVoice2-0.5B**（阿里 FunAudioLLM，Apache-2.0）。模型权重不进入 Git 仓库，由 `scripts/download_models.py` 按 `config/models.json` 下载到 `${TTS_LAB_ROOT}/models/cosyvoice2/`。

## 1. 模型仓库在哪

- 默认下载源（国内推荐，项目自有镜像收集）：
  https://www.modelscope.cn/models/PassByYou888/tts-lf-cosyvoice2
- ModelScope 上游原仓：
  https://www.modelscope.cn/models/iic/CosyVoice2-0.5B
- HuggingFace 上游原仓（默认用 hf-mirror.com）：
  https://huggingface.co/FunAudioLLM/CosyVoice2-0.5B
- 上游代码仓：
  https://github.com/FunAudioLLM/CosyVoice （本地固定在 `engines/CosyVoice/`，提交 `06becc8476ae40d1cb9afe8143e7311e650a301c`）

## 2. 模型内容（12 个文件，约 3.8 GB）

根目录文件：

- `llm.pt`：2,023,316,821 B
- `flow.pt`：450,575,567 B
- `hift.pt`：83,390,254 B
- `speech_tokenizer_v2.onnx`：496,082,973 B
- `campplus.onnx`：28,303,423 B
- `cosyvoice2.yaml`：7,330 B

`CosyVoice-BlankEN/` 子目录（文本/语言模型相关权重与分词器）：

- `model.safetensors`：988,097,824 B
- `config.json`、`generation_config.json`、`tokenizer_config.json`、`vocab.json`、`merges.txt`

每个文件的精确字节数与 SHA256 都写在 `config/models.json` 中。

## 3. 下载命令

在仓库根目录执行（`TTS_LAB_ROOT` 默认是 `<仓库>/data`，可改为 `<tts-workspace>` 或 `/opt/TTS_Lab`）：

```powershell
# Windows
$env:TTS_LAB_ROOT = '<tts-workspace>'
python scripts\download_models.py --hash --model cosyvoice2
python scripts\download_models.py --check --hash --model cosyvoice2
```

```bash
# Linux
export TTS_LAB_ROOT=/opt/TTS_Lab
python3 scripts/download_models.py --hash --model cosyvoice2
python3 scripts/download_models.py --check --hash --model cosyvoice2
```

- `--hash`：下载时同时校验 SHA256（会多花一点 CPU 时间，但更可靠）。
- `--check --hash`：只检查本地文件大小与 SHA256，不联网下载；模型完整时输出 `模型完整 1 / 1，缺失文件 0，异常文件 0`。
- `--dest <dir>`：临时指定数据根；注意它只影响下载目录，服务仍需把 `TTS_LAB_ROOT`（或 `config/service.json` 的 `data_root`）指向同一目录。
- 下载器仅用 Python 标准库，不需要安装第三方包；支持 `.part` 断点续传与大小校验。
- 也可以不通过本仓库，直接手动从 ModelScope 上游原仓下载同名文件放到 `${TTS_LAB_ROOT}/models/cosyvoice2/`，再运行 `--check --hash` 校验。

本次交付实测：

- `--check --hash`：`模型完整 1 / 1，缺失文件 0，异常文件 0`（日志 `source-data/demo/model_check.log`）。
- 下载器端到端抽样：先用一个仅含 2 个小文件的临时清单，从 `PassByYou888/tts-lf-cosyvoice2` 成功下载 242 B 与 659 B 并校验，日志 `source-data/demo/download_test.log`；随后对 `<tts-workspace>` 全量校验 12 个文件全部通过。

## 4. 目录结构

```text
${TTS_LAB_ROOT}/
  models/
    cosyvoice2/
      llm.pt
      flow.pt
      hift.pt
      speech_tokenizer_v2.onnx
      campplus.onnx
      cosyvoice2.yaml
      CosyVoice-BlankEN/
        config.json
        generation_config.json
        model.safetensors
        tokenizer_config.json
        vocab.json
        merges.txt
```

`config/service.json` 的 `model_dir` 默认为 `${TTS_LAB_ROOT}/models/cosyvoice2`；如果模型放在别处，改这一项即可。

## 5. 内置参考音色与自定义克隆

- 默认音色 `default_zh_female`：使用随仓库分发的 `assets/voices/default_zh_female.wav`（复制自 CosyVoice 上游 `asset/zero_shot_prompt.wav`，约 3.48 秒），参考文本为“希望你以后能够做的比我还好呦。”；启动 worker 时缓存为 `default_zh_female`，之后每次合成都走同一个零样本说话人 ID。
- 高级接口：可在调用时额外传 `ref_audio`（本地参考 WAV 绝对路径，最长 30 秒）与 `ref_text`（参考音频对应的文字）。这两个参数不传时使用默认音色；传了就会按参考音频做零样本克隆，并在 worker 内按内容哈希缓存最多 4 个临时音色。
- 许可证：CosyVoice2-0.5B 与上游代码均为 Apache-2.0，归属与再分发注意见 `THIRD_PARTY_NOTICES.md`。
