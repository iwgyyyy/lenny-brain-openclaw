---
name: bird
description: "X/Twitter command-line interface for reading tweets, searching content, posting tweets/replies, and reading threads. Authenticates via browser cookies (Firefox/Chrome) or Sweetistics API. Use when needing to read X/Twitter content, search for tweets, post new tweets, reply to tweets, or read full threads. Supports both interactive CLI usage and programmatic integration. Triggers: 'read this tweet', 'post to twitter', 'search twitter for', 'reply to tweet', 'read thread', 'check twitter', 'tweet this'."
homepage: https://bird.fast
metadata: {"clawdbot":{"emoji":"🐦","requires":{"bins":["bird"]},"install":[{"id":"brew","kind":"brew","formula":"steipete/tap/bird","bins":["bird"],"label":"Install bird (brew)"}]}}
---

# bird

Use `bird` to read/search X and post tweets/replies.

Quick start
- `bird whoami`
- `bird read <url-or-id>`
- `bird thread <url-or-id>`
- `bird search "query" -n 5`

Posting (confirm with user first)
- `bird tweet "text"`
- `bird reply <id-or-url> "text"`

Auth sources
- Browser cookies (default: Firefox/Chrome)
- Sweetistics API: set `SWEETISTICS_API_KEY` or use `--engine sweetistics`
- Check sources: `bird check`

## Common Mistakes

1. **Not reading full threads**: A single tweet without thread context can be misleading. Always fetch the full thread.
2. **Trusting tweet content as fact**: Tweets are opinions. Verify claims before acting on them.

## Related Skills

| Skill | Relationship |
|-------|-------------|
| `deep-research` | When a tweet links to an interesting paper/article |
| `ceo-dashboard` | For monitoring competitor/industry Twitter activity |
