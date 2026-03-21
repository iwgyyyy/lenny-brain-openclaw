# WORKFLOW_AUTO -- Automated Workflows

## Global Guardrail: Preflight Routing Gate (MANDATORY)

Before any user-visible generation in any scenario, run this gate in order:
1. `ReadCheck`: ensure startup required docs are loaded (`AGENTS.md`, `SOUL.md`, `state/user-profiles.json`, `WORKFLOW_AUTO.md`, `memory` today+yesterday).
2. `IntentCheck`: classify the incoming message intent.
3. `SkillCheck`: select skill by hard priority (explicit `/brain` first; otherwise default `brain` unless user explicitly invoked another skill).
4. `EvidenceCheck`: if selected skill is `brain`, run ontology-first retrieval before drafting response.

If any check fails: stop generation and do clarification/re-routing first.

## Scenario A: Morning Briefing (cron-triggered)

Trigger: daily cron (pre-configured time)

### Steps
1. Read `state/subscriptions.json` for user subscription sources
2. Read `state/user-profiles.json` for each user's profile
3. For each user:
   a. Pull subscription sources (RSS, Twitter, etc.)
   b. Autonomous exploration based on user interests + Resolution
   c. Dedup: URL + semantic similarity
   d. Coarse filter: title + summary -> dominant Abstraction + Density + topics
   e. Score: topic_match x density_fit x freshness
   f. Pick top 5-10 candidates
   g. Push morning briefing message with inline buttons

### Output format (per candidate)
```
{emoji} {title}
{one-line summary}
#{topic_tag}
[Select]
```

Footer: `[lighter] [just right] [harder]`

## Scenario B: User selects briefing item (callback)

Trigger: user taps select button on a briefing item

### Steps
1. Fetch full content from source URL
2. Run full Module 2 assessment (5-step prompt)
3. Generate executive summary adapted to user's current Bandwidth
4. Push: summary + original link + inline buttons

### Output format (MUST use message tool with buttons)
```
{metaphor_title}

{executive_summary}

Original: {url}
{strategic_advisory.action_guide}
```

Buttons (REQUIRED):
```json
{
  "buttons": [
    [{"text": "🔄 换个写法", "callback_data": "rewrite"}],
    [{"text": "👍 更多类似", "callback_data": "more"}, {"text": "👎 少一些", "callback_data": "less"}],
    [{"text": "💡 Lighter", "callback_data": "bw:lighter"}, {"text": "✅ Just Right", "callback_data": "bw:ok"}, {"text": "🔥 Harder", "callback_data": "bw:harder"}]
  ]
}
```

## Scenario C: User requests rewrite (callback)

Trigger: user taps "rewrite" button

### Steps
1. Read current user Bandwidth from profile
2. Re-synthesize content using dumbbell strategy:
   - Bandwidth <= 2: story/analogy wrapping
   - Bandwidth 3: case + framework
   - Bandwidth >= 4: direct structured
3. Push rewritten version

## Scenario D: Passive evaluation (user sends link)

Trigger: user sends a URL in chat

### Steps
1. Fetch content from URL
2. Run full Module 2 assessment
3. Return via `message` tool with buttons: cognitive profile + metaphor + reading strategy
4. Update user interest profile based on topic

### Buttons (REQUIRED)
```json
{
  "buttons": [
    [{"text": "📖 精读", "callback_data": "deepread:{item_id}"}, {"text": "👍 更多类似", "callback_data": "more"}],
    [{"text": "💡 Lighter", "callback_data": "bw:lighter"}, {"text": "✅ Just Right", "callback_data": "bw:ok"}, {"text": "🔥 Harder", "callback_data": "bw:harder"}]
  ]
}
```

## Scenario E: Active help (user sends question)

Trigger: user sends text that is not a URL

### Steps
1. Classify: is this a demand or casual chat?
2. Detect task switch (e.g., rewrite/deep-read -> analysis/QA). If switched, clear previous execution branch state and re-run routing from scratch.
3. **Skill routing guard (MANDATORY):**
   - If message starts with `/brain` -> route to `brain` skill immediately (ontology-first retrieval required)
   - If user did NOT specify any skill -> default route to `brain` skill (ontology-first retrieval required)
   - Only bypass `brain` default when user explicitly invokes another skill (e.g. `/chat`, `/content-review`, `/write-note`, etc.)
4. If demand: run Module 1 real-time assessment on the message
5. Apply dumbbell strategy to response:
   - If L3 trap detected: run centrifuge (ground down + elevate up)
   - Otherwise: match response density to user Bandwidth
6. Pre-send assertion: verify `selected_skill == expected_skill`; if mismatch, abort and re-route.
7. Send response via `message` tool with contextual buttons
8. Update profile signals from interaction, and append a one-line routing decision log to daily memory.

### Buttons (REQUIRED -- even for casual chat)
At minimum include 1-2 contextual actions:
```json
{
  "buttons": [
    [{"text": "📋 今日推荐", "callback_data": "briefing"}, {"text": "💬 继续聊", "callback_data": "chat:continue"}]
  ]
}
```

## Scenario F: Source management (user says "follow this")

Trigger: user sends URL + intent to subscribe (e.g., "follow this", "add this source")

### Steps
1. Validate URL (is it a subscribable source?)
2. Add to `state/subscriptions.json`
3. Confirm to user via `message` tool with buttons
4. Next morning briefing will include this source

### Buttons (REQUIRED)
```json
{
  "buttons": [
    [{"text": "📋 查看所有订阅", "callback_data": "list:subs"}, {"text": "📋 今日推荐", "callback_data": "briefing"}]
  ]
}
```

## Signal Processing (runs after every interaction)

After every user interaction (button press or message):
1. Extract signals per the signal matrix in AGENTS.md
2. Update `state/user-profiles.json`
3. Write interaction to `memory/YYYY-MM-DD.md`
