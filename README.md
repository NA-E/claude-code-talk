# claude-code-talk

Make Claude Code talk to you — and listen to you — on Windows.

Three pieces:

1. **`/sp`** — speak the previous assistant response aloud (ElevenLabs).
2. **Stop hook** — auto-speak every assistant turn (opt-in via env var).
3. **`/listen`** — record from your mic, transcribe, and feed the text to Claude
   as your next prompt (Windows built-in dictation).

## What's in this repo

| Path                          | Goes to                                          | Purpose                                    |
| ----------------------------- | ------------------------------------------------ | ------------------------------------------ |
| `commands/sp.md`              | `%USERPROFILE%\.claude\commands\sp.md`           | `/sp` slash command                        |
| `commands/listen.md`          | `%USERPROFILE%\.claude\commands\listen.md`       | `/listen` slash command                    |
| `scripts/speak.ps1`           | `%USERPROFILE%\.claude\scripts\speak.ps1`        | ElevenLabs TTS + audio playback            |
| `scripts/speak-on-stop.ps1`   | `%USERPROFILE%\.claude\scripts\speak-on-stop.ps1`| Stop-hook auto-speak handler               |
| `scripts/listen.ps1`          | `%USERPROFILE%\.claude\scripts\listen.ps1`       | Mic record + Windows dictation transcribe  |
| `settings.example.json`       | merge into `%USERPROFILE%\.claude\settings.json` | Wires the Stop hook                        |

## Windows setup (one-time)

Run in **PowerShell** (not CMD):

```powershell
# 1. Clone the repo
git clone https://github.com/na-e/claude-code-talk.git
cd claude-code-talk

# 2. Copy slash commands and scripts into your global Claude Code dir
$dst = "$env:USERPROFILE\.claude"
New-Item -ItemType Directory -Force -Path "$dst\commands","$dst\scripts" | Out-Null
Copy-Item .\commands\*  "$dst\commands\" -Force
Copy-Item .\scripts\*   "$dst\scripts\"  -Force

# 3. Set your ElevenLabs API key (persists across new shells)
[Environment]::SetEnvironmentVariable("ELEVENLABS_API_KEY", "sk-...your-key...", "User")

# 4. (Optional) Pick a voice — default is Rachel
# [Environment]::SetEnvironmentVariable("ELEVENLABS_VOICE_ID", "<voice-id>", "User")
```

**Close and reopen Claude Code** so it picks up the new env vars and slash commands.

## Usage

### `/sp` — speak the last response

```
/sp                          # speaks Claude's previous reply
/sp Hello, this is a test.   # speaks the given text
```

### `/listen` — talk to Claude

```
/listen        # listens for 8s, transcribes, sends to Claude
/listen 12     # listens for 12s
```

Echoes back `*heard: ...*` on the first line so you can confirm what was picked up,
then answers normally.

### Auto-speak every turn (opt-in)

If you'd rather not type `/sp` after every reply:

```powershell
# 1. Wire the Stop hook into your global Claude Code settings.
#    See settings.example.json — merge that "hooks" block into
#    %USERPROFILE%\.claude\settings.json (create the file if missing).

# 2. Enable auto-speak. Disable any time by clearing the variable.
[Environment]::SetEnvironmentVariable("CLAUDE_TTS_AUTOSPEAK", "1", "User")
```

Restart Claude Code. Every assistant turn will now be read aloud. Unset the env
var (or set it to anything other than `1`) to silence — the hook stays wired but
becomes a no-op.

## Environment variables

| Variable                | Required | Default                         | Notes                                |
| ----------------------- | -------- | ------------------------------- | ------------------------------------ |
| `ELEVENLABS_API_KEY`    | yes      | —                               | Your ElevenLabs key                  |
| `ELEVENLABS_VOICE_ID`   | no       | `21m00Tcm4TlvDq8ikWAM` (Rachel) | Browse at elevenlabs.io/app/voice-library |
| `ELEVENLABS_MODEL_ID`   | no       | `eleven_turbo_v2_5`             |                                      |
| `CLAUDE_TTS_AUTOSPEAK`  | no       | unset (off)                     | Set to `1` to enable Stop-hook speak |

## How it works

- **`/sp`** is a slash command (markdown prompt). It tells Claude to grab the
  previous assistant message, strip markdown, and pipe it via stdin into
  `speak.ps1`, which POSTs to ElevenLabs, plays the returned MP3 with
  `System.Windows.Media.MediaPlayer`, and cleans up the temp file.
- **Stop hook** runs `speak-on-stop.ps1` when each turn ends. The script reads
  the JSON event from stdin, opens the session transcript at `transcript_path`,
  pulls the last assistant message's text content, strips markdown, and hands
  it to `speak.ps1`. Gated by `CLAUDE_TTS_AUTOSPEAK=1` so it's never surprising.
- **`/listen`** runs `listen.ps1`, which uses `System.Speech.Recognition` with
  the default audio input device — no API, no install. The transcription comes
  back on stdout, Claude shows it to you, then proceeds as if you'd typed it.

## Troubleshooting

- **`/sp` does nothing** — confirm `ELEVENLABS_API_KEY` is set in *User*
  environment variables (not just current shell) and restart Claude Code.
  Test the script directly:
  ```powershell
  'hello' | powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\scripts\speak.ps1"
  ```
- **`/listen` returns empty** — Windows mic permission is off, or the default
  input device is wrong. Check Settings → Privacy → Microphone, and Settings →
  System → Sound → Input.
- **Auto-speak not firing** — check `%USERPROFILE%\.claude\settings.json` has
  the `hooks.Stop` block from `settings.example.json`, `CLAUDE_TTS_AUTOSPEAK=1`,
  and you restarted Claude Code after both changes.
- **Slash command not recognized** — confirm `sp.md` / `listen.md` are at
  `%USERPROFILE%\.claude\commands\` and restart Claude Code.

## Next steps (planned)

- ElevenLabs Scribe as an upgrade path for `/listen` (better accuracy than
  Windows dictation).
- Streaming TTS so playback starts before the response finishes.
- Push-to-talk hotkey so you don't have to type `/listen` first.
