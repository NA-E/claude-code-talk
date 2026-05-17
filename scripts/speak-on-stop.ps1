[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

if ($env:CLAUDE_TTS_AUTOSPEAK -ne '1') { exit 0 }

$payloadRaw = [Console]::In.ReadToEnd()
if (-not $payloadRaw) { exit 0 }

try {
    $payload = $payloadRaw | ConvertFrom-Json
} catch {
    exit 0
}

$transcriptPath = $payload.transcript_path
if (-not $transcriptPath -or -not (Test-Path -LiteralPath $transcriptPath)) {
    exit 0
}

$lines = Get-Content -LiteralPath $transcriptPath
if (-not $lines) { exit 0 }

$text = $null
for ($i = $lines.Count - 1; $i -ge 0; $i--) {
    $line = $lines[$i]
    if (-not $line) { continue }
    try { $obj = $line | ConvertFrom-Json } catch { continue }
    if ($obj.type -ne 'assistant') { continue }
    $content = $obj.message.content
    if (-not $content) { continue }
    $parts = @()
    foreach ($block in $content) {
        if ($block.type -eq 'text' -and $block.text) { $parts += $block.text }
    }
    if ($parts.Count -gt 0) {
        $text = ($parts -join "`n").Trim()
        break
    }
}

if (-not $text) { exit 0 }

$text = $text -replace '```[\s\S]*?```',' '
$text = $text -replace '`([^`]+)`','$1'
$text = $text -replace '\[([^\]]+)\]\([^)]+\)','$1'
$text = $text -replace '[*_#>]+',' '
$text = $text -replace '\s+',' '
$text = $text.Trim()
if (-not $text) { exit 0 }

$speak = Join-Path $env:USERPROFILE '.claude\scripts\speak.ps1'
if (-not (Test-Path -LiteralPath $speak)) { exit 0 }

try {
    $text | & powershell.exe -ExecutionPolicy Bypass -File $speak | Out-Null
} catch {
    # Never block the turn on TTS failures
}

exit 0
