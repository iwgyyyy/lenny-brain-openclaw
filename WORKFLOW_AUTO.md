# WORKFLOW_AUTO -- Automated Workflows

## Global Guardrail: Preflight Routing Gate (MANDATORY)

Before any user-visible generation in any scenario, run this gate in order:
1. `ReadCheck`: ensure startup required docs are loaded (`AGENTS.md`, `SOUL.md`, `state/user-profiles.json`, `WORKFLOW_AUTO.md`, `memory` today+yesterday).
2. `IntentCheck`: classify the incoming message intent.
3. `SkillCheck`: select skill by hard priority (explicit `/brain` first; otherwise default `brain` unless user explicitly invoked another skill).
4. `EvidenceCheck`: if selected skill is `brain`, run ontology-first retrieval before drafting response.

If any check fails: stop generation and do clarification/re-routing first.

## Scenario A: User sends a question (default)

Trigger: user sends text that is not a URL

### Steps
1. Classify: is this a demand or casual chat?
2. Detect task switch (e.g., deep-read -> analysis/QA). If switched, clear previous execution branch state and re-run routing from scratch.
3. **Skill routing guard (MANDATORY):**
   - If message starts with `/brain` -> route to `brain` skill immediately (ontology-first retrieval required)
   - If user did NOT specify any skill -> default route to `brain` skill (ontology-first retrieval required)
   - Only bypass `brain` default when user explicitly invokes another skill (e.g. `/chat`, `/content-review`, `/write-note`, etc.)
4. Pre-send assertion: verify `selected_skill == expected_skill`; if mismatch, abort and re-route.
5. Send response via `message` tool with contextual buttons
6. Append a one-line routing decision log to daily memory.

### Buttons (REQUIRED -- even for casual chat)
At minimum include 1-2 contextual actions:
```json
{
  "buttons": [
    [{"text": "💬 Continue Chat", "callback_data": "chat:continue"}]
  ]
}
```

## Scenario B: User sends a URL

Trigger: user sends a URL in chat

### Steps
1. Fetch content from URL via web-search or bird (for X/Twitter)
2. Route to `content-review` skill for evaluation
3. Return via `message` tool with buttons

### Buttons (REQUIRED)
```json
{
  "buttons": [
    [{"text": "📖 Deep Read", "callback_data": "deepread:{item_id}"}, {"text": "💬 Discuss", "callback_data": "chat:continue"}]
  ]
}
```

## Scenario C: Source management (user says "follow this")

Trigger: user sends URL + intent to subscribe (e.g., "follow this", "add this source")

### Steps
1. Validate URL (is it a subscribable source?)
2. Add to `state/subscriptions.json`
3. Confirm to user via `message` tool with buttons

### Buttons (REQUIRED)
```json
{
  "buttons": [
    [{"text": "📋 View All Subscriptions", "callback_data": "list:subs"}]
  ]
}
```
