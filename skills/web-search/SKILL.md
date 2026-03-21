---
name: web-search
description: Web search via DuckDuckGo HTML scraping. No API key required. Use when you need quick open-web search results without any token setup.

user-invocable: true
metadata:
  openclaw:
    requires:
      bins:
        - curl
        - python3
    emoji: "🦆"
    os:
      - darwin
      - linux
  version: 1.0.0
---

# DuckDuckGo Search Skill

Zero-config web search using DuckDuckGo's HTML interface. No API key required.

## When to Use

- Quick factual lookups where no API token is available
- General web search without rate limit concerns
- Fallback when other search APIs are unavailable

## Usage

```bash
bash scripts/search.sh "your query" [count]
```

**Examples:**
```bash
bash scripts/search.sh "bitcoin price today" 5
bash scripts/search.sh "LightRAG documentation" 10
```

The `count` parameter controls how many results to return (default: 5).

## Output

Returns up to N results, each with:
- Title
- URL
- Snippet

## Notes

- No authentication required
- Results are scraped from DuckDuckGo HTML — may break if DuckDuckGo changes their layout
- For higher-volume or more reliable search, prefer a dedicated search API skill
