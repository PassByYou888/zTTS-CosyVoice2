# -*- coding: utf-8 -*-
"""CosyVoice2 adapter for zTTS-CosyVoice2.

Upstream: https://github.com/FunAudioLLM/CosyVoice (Apache-2.0)
Model:    FunAudioLLM/CosyVoice2-0.5B (Apache-2.0)

The service ships a default reference voice so a beginner can type text and
press one button.  Zero-shot cloning with a custom reference WAV is supported
as an optional advanced path via ``ref_audio`` + ``ref_text``.
"""

from __future__ import annotations

import hashlib
import os
import sys
import time
from typing import Any, Dict, List, Tuple

_MODEL = None
_SPEC: Dict[str, Any] = {}
_CFG: Dict[str, Any] = {}
_MODEL_INFO: Dict[str, Any] = {}
_SAMPLE_RATE = 24000
_DEVICE = "cpu"
_TEXT_FRONTEND = "none"
_DEFAULT_VOICE = "default_zh_female"
_VOICES: Dict[str, Dict[str, str]] = {}
_CUSTOM_CACHE: List[str] = []
_CUSTOM_LIMIT = 4


def _repo_root() -> str:
    return os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))


def _voice_entries() -> Dict[str, Dict[str, str]]:
    """Return voice_id -> {prompt_wav, prompt_text} with defaults filled in."""
    default_wav = _SPEC.get("default_prompt_wav") or os.path.join(
        _repo_root(), "assets", "voices", "default_zh_female.wav"
    )
    default_text = _SPEC.get("default_prompt_text") or ""
    rows = _SPEC.get("voices") or [{"id": _DEFAULT_VOICE, "name": "Default female voice (built-in reference audio)"}]
    out: Dict[str, Dict[str, str]] = {}
    for row in rows:
        if isinstance(row, str):
            vid = row.strip()
            row = {"id": vid}
        if not isinstance(row, dict):
            continue
        vid = str(row.get("id") or "").strip()
        if not vid:
            continue
        wav = str(row.get("prompt_wav") or default_wav)
        if not os.path.isabs(wav):
            wav = os.path.abspath(os.path.join(_repo_root(), wav))
        text = str(row.get("prompt_text") or default_text)
        out[vid] = {"prompt_wav": wav, "prompt_text": text, "name": str(row.get("name") or vid)}
    if _DEFAULT_VOICE not in out:
        out[_DEFAULT_VOICE] = {
            "prompt_wav": default_wav,
            "prompt_text": default_text,
            "name": "Default female voice (built-in reference audio)",
        }
    return out


def _audio_duration(path: str) -> float:
    try:
        import torchaudio
        info = torchaudio.info(path)
        if info.sample_rate:
            return float(info.num_frames) / float(info.sample_rate)
    except Exception:  # noqa: BLE001
        pass
    return 0.0


def _cache_custom_voice(prompt_wav: str, prompt_text: str) -> str:
    """Create (or reuse) a zero-shot speaker cache id for a custom reference."""
    global _CUSTOM_CACHE
    digest = hashlib.sha1()
    with open(prompt_wav, "rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            digest.update(chunk)
    digest.update(b"\0")
    digest.update(prompt_text.encode("utf-8"))
    cache_id = "custom_" + digest.hexdigest()[:12]
    store = _MODEL.frontend.spk2info
    if cache_id not in store:
        _MODEL.add_zero_shot_spk(prompt_text, prompt_wav, cache_id)
    if cache_id not in _CUSTOM_CACHE:
        _CUSTOM_CACHE.append(cache_id)
    while len(_CUSTOM_CACHE) > _CUSTOM_LIMIT:
        old = _CUSTOM_CACHE.pop(0)
        if old != _DEFAULT_VOICE:
            try:
                store.pop(old, None)
            except Exception:  # noqa: BLE001
                pass
    return cache_id


def _prepare_torch(spec: Dict[str, Any]) -> Tuple[Any, str]:
    """Import torch with the requested device mode before CUDA is queried."""
    want = str(spec.get("device") or "auto").strip().lower()
    if want == "cpu":
        os.environ["CUDA_VISIBLE_DEVICES"] = ""
    os.environ["COSYVOICE_TEXT_FRONTEND"] = _TEXT_FRONTEND

    import torch
    if want in ("cuda", "gpu") and not torch.cuda.is_available():
        raise RuntimeError(
            "service.json sets device=cuda/gpu but torch.cuda.is_available() is false; "
            "install a CUDA-enabled PyTorch or set device=cpu/auto"
        )
    if want == "cpu":
        return torch, "cpu"
    return torch, ("cuda" if torch.cuda.is_available() else "cpu")


def init(spec: Dict[str, Any], cfg: Dict[str, Any]) -> Dict[str, Any]:
    global _MODEL, _SPEC, _CFG, _MODEL_INFO, _SAMPLE_RATE, _DEVICE, _TEXT_FRONTEND, _DEFAULT_VOICE, _VOICES

    _SPEC = spec or {}
    _CFG = cfg or {}
    _TEXT_FRONTEND = str(spec.get("text_frontend") or "none").strip().lower()
    repo_dir = os.path.abspath(str(spec.get("repo_dir") or os.path.join(_repo_root(), "engines", "CosyVoice")))
    model_dir = os.path.abspath(str(spec.get("model_dir") or ""))
    if not os.path.isdir(repo_dir):
        raise FileNotFoundError("CosyVoice repo_dir not found: %s" % repo_dir)
    if not os.path.isdir(model_dir):
        raise FileNotFoundError(
            "CosyVoice2 model_dir not found: %s (run: python scripts/download_models.py --model cosyvoice2)" % model_dir
        )
    missing = [name for name in (spec.get("required_files") or []) if not os.path.isfile(os.path.join(model_dir, name))]
    if missing:
        raise FileNotFoundError(
            "CosyVoice2 model is incomplete under %s; missing: %s (run: python scripts/download_models.py --hash --check)"
            % (model_dir, ", ".join(missing))
        )

    torch, device = _prepare_torch(_SPEC)
    for p in (repo_dir, os.path.join(repo_dir, "third_party", "Matcha-TTS")):
        if p not in sys.path:
            sys.path.insert(0, p)

    from cosyvoice.cli.cosyvoice import AutoModel
    t0 = time.time()
    _MODEL = AutoModel(model_dir=model_dir, fp16=bool(_SPEC.get("fp16", False)))
    _SAMPLE_RATE = int(getattr(_MODEL, "sample_rate", 24000) or 24000)
    _DEVICE = device

    _DEFAULT_VOICE = str(_SPEC.get("default_voice") or _DEFAULT_VOICE).strip() or "default_zh_female"
    _VOICES = _voice_entries()
    if _DEFAULT_VOICE not in _VOICES:
        raise ValueError("default_voice %r is not present in service.json voices" % _DEFAULT_VOICE)

    # Cache the bundled voice once so repeated beginner demos start quickly.
    default = _VOICES[_DEFAULT_VOICE]
    if not os.path.isfile(default["prompt_wav"]):
        raise FileNotFoundError("default reference audio not found: %s" % default["prompt_wav"])
    _MODEL.add_zero_shot_spk(default["prompt_text"], default["prompt_wav"], _DEFAULT_VOICE)

    voices_out = []
    for vid, row in _VOICES.items():
        voices_out.append({
            "id": vid,
            "name": row.get("name") or vid,
            "language": str(_SPEC.get("language") or "zh"),
            "default": vid == _DEFAULT_VOICE,
        })

    gpu_name = ""
    if _DEVICE == "cuda":
        try:
            gpu_name = torch.cuda.get_device_name(0)
        except Exception:  # noqa: BLE001
            gpu_name = ""
    _MODEL_INFO = {
        "engine": "cosyvoice2",
        "model": "CosyVoice2-0.5B",
        "model_dir": model_dir,
        "repo_dir": repo_dir,
        "device": _DEVICE,
        "gpu_name": gpu_name,
        "torch": getattr(torch, "__version__", ""),
        "torch_cuda": getattr(getattr(torch, "version", None), "cuda", ""),
        "sample_rate": _SAMPLE_RATE,
        "text_frontend": _TEXT_FRONTEND,
        "default_voice": _DEFAULT_VOICE,
        "voices": voices_out,
        "load_s": round(time.time() - t0, 2),
    }
    return dict(_MODEL_INFO)


def info() -> Dict[str, Any]:
    return dict(_MODEL_INFO)


def _canonical_voice(raw: str) -> str:
    v = (raw or "").strip()
    if not v or v.lower() in ("default", "auto"):
        return _DEFAULT_VOICE
    if v in ("default", "default female", "default_zh_female"):
        return _DEFAULT_VOICE
    return v


def synth(payload: Dict[str, Any]) -> Dict[str, Any]:
    if _MODEL is None:
        raise RuntimeError("CosyVoice2 worker is not initialized")

    text = str(payload.get("text") or "").strip()
    if not text:
        raise ValueError("text must be non-empty")
    speed = float(payload.get("speed", 1.0) or 1.0)
    speed = max(0.5, min(2.0, speed))
    out_path = str(payload.get("out") or "").strip()
    if not out_path:
        raise ValueError("out path is required")

    ref_audio = str(payload.get("ref_audio") or "").strip()
    ref_text = str(payload.get("ref_text") or "").strip()
    voice = _canonical_voice(str(payload.get("voice") or "").strip())

    if ref_audio:
        ref_audio = os.path.abspath(ref_audio)
        if not os.path.isfile(ref_audio):
            raise FileNotFoundError("custom reference audio not found: %s" % ref_audio)
        if not ref_text:
            raise ValueError("custom reference audio requires ref_text (transcript of the reference audio)")
        duration = _audio_duration(ref_audio)
        if duration > 30.5:
            raise ValueError("reference audio is %.1f s; CosyVoice2 accepts at most 30 s" % duration)
        zero_shot_id = _cache_custom_voice(ref_audio, ref_text)
        prompt_wav = ref_audio
        prompt_text = ref_text
    else:
        if voice not in _VOICES:
            raise ValueError(
                "unknown CosyVoice2 voice %r (available: %s); omit voice to use the built-in default"
                % (voice, ", ".join(sorted(_VOICES)))
            )
        row = _VOICES[voice]
        prompt_wav = row["prompt_wav"]
        prompt_text = row["prompt_text"]
        zero_shot_id = voice
        if not os.path.isfile(prompt_wav):
            raise FileNotFoundError("reference audio not found: %s" % prompt_wav)

    import torch
    import torchaudio

    t0 = time.time()
    chunks = []
    with torch.inference_mode():
        for item in _MODEL.inference_zero_shot(
            text,
            prompt_text,
            prompt_wav,
            zero_shot_spk_id=zero_shot_id,
            stream=False,
            speed=speed,
            text_frontend=True,
        ):
            chunks.append(item["tts_speech"].detach().cpu())
    if not chunks:
        raise RuntimeError("CosyVoice2 returned no audio")
    wav = torch.cat(chunks, dim=1)
    wav = torch.clamp(wav, -1.0, 1.0)
    synth_s = time.time() - t0
    duration_s = float(wav.shape[1]) / float(_SAMPLE_RATE)
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    torchaudio.save(out_path, wav, _SAMPLE_RATE)
    return {
        "audio_path": out_path,
        "duration_s": round(duration_s, 3),
        "synth_s": round(synth_s, 3),
        "synth_ms": round(synth_s * 1000.0, 1),
        "rtf": round(synth_s / duration_s, 3) if duration_s > 0 else None,
        "sample_rate": _SAMPLE_RATE,
        "device": _DEVICE,
        "voice": voice if not ref_audio else "custom",
        "custom_reference": bool(ref_audio),
        "custom_reference_seconds": round(_audio_duration(ref_audio), 2) if ref_audio else 0.0,
    }