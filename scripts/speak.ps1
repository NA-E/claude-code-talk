[CmdletBinding()]
param(
    [string]$Text
)

$ErrorActionPreference = 'Stop'

if (-not $Text) {
    $Text = [Console]::In.ReadToEnd()
}
$Text = $Text.Trim()
if (-not $Text) {
    Write-Error "No text provided (pass as -Text or via stdin)."
    exit 1
}

$apiKey = $env:ELEVENLABS_API_KEY
if (-not $apiKey) {
    Write-Error "ELEVENLABS_API_KEY environment variable is not set."
    exit 1
}

$voiceId = if ($env:ELEVENLABS_VOICE_ID) { $env:ELEVENLABS_VOICE_ID } else { '21m00Tcm4TlvDq8ikWAM' }
$modelId = if ($env:ELEVENLABS_MODEL_ID) { $env:ELEVENLABS_MODEL_ID } else { 'eleven_turbo_v2_5' }

$maxChars = 2500
if ($Text.Length -gt $maxChars) {
    $Text = $Text.Substring(0, $maxChars)
}

$uri = "https://api.elevenlabs.io/v1/text-to-speech/$voiceId"
$bodyObj = @{
    text     = $Text
    model_id = $modelId
}
$body = $bodyObj | ConvertTo-Json -Compress

$outFile = Join-Path $env:TEMP ("claude_speak_{0}.mp3" -f ([guid]::NewGuid().ToString('N')))

try {
    Invoke-WebRequest `
        -Uri $uri `
        -Method Post `
        -Headers @{ 'xi-api-key' = $apiKey } `
        -ContentType 'application/json' `
        -Body $body `
        -OutFile $outFile `
        -UseBasicParsing | Out-Null
} catch {
    Write-Error "ElevenLabs request failed: $($_.Exception.Message)"
    exit 1
}

Add-Type -AssemblyName presentationCore
$uriObj  = New-Object System.Uri($outFile)
$player  = New-Object System.Windows.Media.MediaPlayer
$player.Open($uriObj)

$timeout = [DateTime]::UtcNow.AddSeconds(10)
while (-not $player.NaturalDuration.HasTimeSpan -and [DateTime]::UtcNow -lt $timeout) {
    Start-Sleep -Milliseconds 50
}

$player.Play()

if ($player.NaturalDuration.HasTimeSpan) {
    $ms = [int]$player.NaturalDuration.TimeSpan.TotalMilliseconds + 250
    Start-Sleep -Milliseconds $ms
} else {
    Start-Sleep -Seconds 5
}

$player.Stop()
$player.Close()
Remove-Item $outFile -ErrorAction SilentlyContinue

Write-Output "Spoken."
