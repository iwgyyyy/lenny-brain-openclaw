#!/bin/bash
# DuckDuckGo Search Script for OpenClaw
# Usage: search.sh "query" [count]

query="$1"
count="${2:-5}"

if [ -z "$query" ]; then
    echo "Usage: search.sh \"query\" [count]"
    exit 1
fi

encoded=$(python3 -c "import urllib.parse; print(urllib.parse.quote('$query'))")

curl -s "https://html.duckduckgo.com/html/?q=$encoded" \
    -A 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36' 2>/dev/null | \
python3 -c "
import sys, re, urllib.parse
from html import unescape

html = sys.stdin.read()
count = $count
seen = set()
n = 0

for m in re.finditer(r'<a class=\"result__snippet\" href=\"//duckduckgo\.com/l/\?uddg=([^&]+)[^\"]*\">(.+?)</a>', html, re.DOTALL):
    url = urllib.parse.unquote(m.group(1))
    if url in seen:
        continue
    seen.add(url)
    snippet = unescape(re.sub(r'<[^>]+>', '', m.group(2))).strip()[:150]
    n += 1
    print(f'{n}. {url}')
    print(f'   {snippet}')
    print()
    if n >= count:
        break
"
