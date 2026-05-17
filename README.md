# claude-code-talk

Make Claude Code talk to you. Type `/sp` in a Claude Code session and the
previous assistant response is read aloud through your speakers using the
ElevenLabs API.

This is the first step toward a fuller voice-chat experience.

## What's here

| Path                  | Goes to                                  | Purpose                                 |
| --------------------- | ---------------------------------------- | --------------------------------------- |
| `commands/sp.md`      | `%USERPROFILE%\.claude\commands\sp.md`   | The `/sp` slash command                 |
| `scripts/speak.ps1`   | `%USERPROFILE%\.claude\scripts\speak.ps1`| PowerShell TTS script (ElevenLabs)      |

Installing into `%USERPROFILE%\.claude\` makes `/sp` available in every
Claude Code session on your machine, not just this repo.

## Windows setup (one-time)

Run these commands in **PowerShell** (not CMD):

```powershell
# 1. Clone the repo somewhere
git clone https://github.com/na-e/claude-code-talk.git
cd claude-code-talk

# 2. Copy the slash command and script into your global Claude Code dir
$dst = "$env:USERPROFILE\.claude"
New-Item -ItemType Directory -Force -Path "$dst\commands","$dst\scripts" | Out-Null
Copy-Item .\commands\sp.md      "$dst\commands\sp.md"      -Force
Copy-Item .\scripts\speak.ps1   "$dst\scripts\speak.ps1"   -Force

# 3. Set your ElevenLabs API key (persists across new shells)
[Environment]::SetEnvironmentVariable("ELEVENLABS_API_KEY", "sk-...your-key...", "User")

# 4. (Optional) Pick a voice — default is Rachel (21m00Tcm4TlvDq8ikWAM)
# Browse voices at https://elevenlabs.io/app/voice-library and copy a voice ID:
# [Environment]::SetEnvironmentVariable("ELEVENLABS_VOICE_ID", "<voice-id>", "User")
```

**Close and reopen Claude Code** so it picks up the new env vars and the new
slash command.

## Usage

In any Claude Code session:

```
/sp
```

→ Claude speaks its previous response aloud.

```
/sp Hello, this is a test.
```

→ Claude speaks the given text instead.

## How it works

1. `/sp` is a slash command (markdown prompt) that tells Claude to grab the
   prior assistant message text and pipe it via stdin into `speak.ps1`.
2. `speak.ps1` POSTs the text to ElevenLabs' text-to-speech endpoint, saves
   the returned MP3 to `%TEMP%`, plays it with `System.Windows.Media.MediaPlayer`,
   then deletes the file.

## Environment variables

| Variable                | Required | Default                       |
| ----------------------- | -------- | ----------------------------- |
| `ELEVENLABS_API_KEY`    | yes      | —                             |
| `ELEVENLABS_VOICE_ID`   | no       | `21m00Tcm4TlvDq8ikWAM` (Rachel) |
| `ELEVENLABS_MODEL_ID`   | no       | `eleven_turbo_v2_5`           |

## Troubleshooting

- **"ELEVENLABS_API_KEY environment variable is not set"** — set it (step 3
  above) and restart your terminal / Claude Code.
- **Nothing plays but no error** — confirm `speak.ps1` runs standalone:
  `'hello world' | powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\scripts\speak.ps1"`
- **`/sp` not recognized** — confirm `sp.md` is at
  `%USERPROFILE%\.claude\commands\sp.md` and restart Claude Code.

## Next steps (planned)

- Voice input (you talk to Claude)
- Auto-speak on every assistant turn via a Stop hook (opt-in)
- Streaming TTS so playback starts before the response finishes
