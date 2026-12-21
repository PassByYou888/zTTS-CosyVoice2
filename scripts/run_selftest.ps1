<#
.SYNOPSIS
  In-process self-test for one zTTS-CosyVoice2 engine (spawns the worker, synthesizes a short sentence, prints JSON result).
.EXAMPLE
  powershell -File <仓库>\\scripts\run_selftest.ps1 -Engine cosyvoice2
  powershell -File <仓库>\\scripts\run_selftest.ps1 -Engine cosyvoice2 -Text "你好，世界"
#>
param(
    [string]$Python = $(if ($env:TTS_LF_PYTHON) { $env:TTS_LF_PYTHON } else { 'C:\Python314\python.exe' }),
    [string]$Engine = 'cosyvoice2',
    [string]$Text = '你好，这是 zTTS-CosyVoice2 的自检合成。'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $env:TTS_LAB_ROOT) {
    if (Test-Path -LiteralPath 'D:\TTS_Lab\models\cosyvoice2') { $env:TTS_LAB_ROOT = 'D:\TTS_Lab' }
    elseif (Test-Path -LiteralPath (Join-Path $root 'data\models\cosyvoice2')) { $env:TTS_LAB_ROOT = Join-Path $root 'data' }
}
if ($env:TTS_LAB_ROOT) {
    $env:PYTHONPATH = (Join-Path $root 'src') + $(if ($env:PYTHONPATH) { ';' + $env:PYTHONPATH } else { '' })
}
$script = Join-Path $root 'tts_lf_service.py'
& $Python -X utf8 $script --selftest --engine $Engine --text $Text
exit $LASTEXITCODE