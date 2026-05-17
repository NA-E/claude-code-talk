---
description: Record from microphone, transcribe via Windows dictation, treat as your next prompt
allowed-tools: Bash
argument-hint: "[duration in seconds, default 8]"
---

Listen to the user's microphone, transcribe the speech, and respond to the
transcribed text as if they had typed it.

1. Run this Bash command to record + transcribe:
   ```bash
   powershell.exe -ExecutionPolicy Bypass -File "$USERPROFILE/.claude/scripts/listen.ps1" -Seconds ${ARGUMENTS:-8}
   ```
2. The script prints the transcription on stdout (a single line). Read it.
3. On its own line, echo back what you heard in italics, prefixed: `*heard: <transcription>*`.
4. If the transcription is empty, reply `Didn't catch that — try /listen again.` and stop.
5. Otherwise treat the transcription as the user's request and respond
   normally. Do not ask for confirmation first; just answer.

Arguments: $ARGUMENTS
