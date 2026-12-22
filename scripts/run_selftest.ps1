<#
.SYNOPSIS
  In-process self-test for the zTTS-CosyVoice2 engine (spawns the worker, synthesizes a short sentence, prints JSON result).
.EXAMPLE
  powershell -File scripts\run_selftest.ps1 -Engine cosyvoice2
  powershell -File scripts\run_selftest.ps1 -Engine cosyvoice2 -Text "Hello, world."
#>
param(
    [string]$Python = $(if ($env:TTS_LF_PYTHON) { $env:TTS_LF_PYTHON } else { 'python' }),
    [string]$Engine = 'cosyvoice2',
    [string]$Text = 'Hello, this is the zTTS-CosyVoice2 self-test synthesis.'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $env:TTS_LAB_ROOT) {
    if (Test-Path -LiteralPath (Join-Path $root 'data\models\cosyvoice2')) { $env:TTS_LAB_ROOT = Join-Path $root 'data' }
}
if ($env:TTS_LAB_ROOT) {
    $env:PYTHONPATH = (Join-Path $root 'src') + $(if ($env:PYTHONPATH) { ';' + $env:PYTHONPATH } else { '' })
}
if (-not (Test-Path -LiteralPath $Python)) {
    $cmd = Get-Command $Python -ErrorAction SilentlyContinue
    if ($cmd) { $Python = $cmd.Source } else { throw "Python not found: $Python (set TTS_LF_PYTHON or pass -Python)" }
}
$script = Join-Path $root 'tts_lf_service.py'
& $Python -X utf8 $script --selftest --engine $Engine --text $Text
exit $LASTEXITCODE
