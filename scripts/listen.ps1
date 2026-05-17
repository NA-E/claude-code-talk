[CmdletBinding()]
param(
    [int]$Seconds = 8
)

$ErrorActionPreference = 'Stop'

try {
    Add-Type -AssemblyName System.Speech
} catch {
    Write-Error "System.Speech is not available on this machine."
    exit 1
}

$rec = New-Object System.Speech.Recognition.SpeechRecognitionEngine
$rec.LoadGrammar((New-Object System.Speech.Recognition.DictationGrammar))

try {
    $rec.SetInputToDefaultAudioDevice()
} catch {
    Write-Error "No default audio input device found. Plug in a mic / enable one in Sound settings."
    exit 1
}

[Console]::Error.WriteLine("Listening for up to $Seconds seconds...")
$result = $rec.Recognize([TimeSpan]::FromSeconds($Seconds))

if ($result -and $result.Text) {
    Write-Output $result.Text.Trim()
} else {
    Write-Output ""
}
