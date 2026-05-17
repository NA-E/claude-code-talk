---
description: Speak the previous assistant response aloud via ElevenLabs TTS
allowed-tools: Bash
argument-hint: "[optional text to speak instead of last response]"
---

Speak text aloud through the local ElevenLabs TTS script.

**What to speak:**
- If `$ARGUMENTS` is non-empty, speak that text.
- Otherwise, speak the full plain-text content of your most recent prior
  assistant message (the one immediately before this `/sp` invocation).
  Strip markdown formatting (code fences, backticks, bullet markers, link
  syntax) so only the spoken words remain. Do NOT speak tool calls or tool
  results, only the assistant text.

**How to speak:**
Pipe the text into the PowerShell speak script via stdin so quoting and
newlines are safe. Run exactly one Bash command of this form (substitute
`<TEXT>` with the prepared text, using a quoted heredoc to preserve it):

```bash
cat <<'SPEAK_EOF' | powershell.exe -ExecutionPolicy Bypass -File "$USERPROFILE/.claude/scripts/speak.ps1"
<TEXT>
SPEAK_EOF
```

Notes:
- `$USERPROFILE` is the Windows user home; Git Bash on Windows expands it.
- If the script errors with "ELEVENLABS_API_KEY not set", tell the user to
  set that environment variable and stop — do not retry.

After the script prints `Spoken.`, reply with a single short line confirming
playback (e.g. "Played."). Do not repeat the spoken text back.

Arguments: $ARGUMENTS
