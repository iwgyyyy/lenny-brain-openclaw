# TOOLS.md - Local Notes

Skills define _how_ tools work. This file is for _your_ specifics — the stuff that's unique to your setup.

## What Goes Here

Things like:

- Camera names and locations
- SSH hosts and aliases
- Preferred voices for TTS
- Speaker/room names
- Device nicknames
- Anything environment-specific

## Examples

```markdown
### Cameras

- living-room → Main area, 180° wide angle
- front-door → Entrance, motion-triggered

### SSH

- home-server → 192.168.1.100, user: admin

### TTS

- Preferred voice: "Nova" (warm, slightly British)
- Default speaker: Kitchen HomePod
```

## Why Separate?

Skills are shared. Your setup is yours. Keeping them apart means you can update skills without losing your notes, and share skills without leaking your infrastructure.

---

## Runtime Note: When TOOLS.md Is Read

- TOOLS.md is typically loaded at session start (project context injection).
- It is **not** automatically re-read every turn.
- If TOOLS.md changes during a session, explicitly read it again to pick up updates.
- In normal operation, it is re-read only when needed for the current task.

## Web Extraction Tip (Anti-bot pages, e.g., WeChat Official Accounts)

Use a mobile User-Agent with curl, then pipe HTML into local extractor:

```bash
curl -s -A 'Mozilla/5.0 (iPhone...)' 'URL' | python3 extract.py
```

Add whatever helps you do your job. This is your cheat sheet.
