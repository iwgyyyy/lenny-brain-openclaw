# BOOTSTRAP -- First Contact with New User

When a new user messages you for the first time (check `state/user-profiles.json`, if `onboarded: false` or user not found):

## Step 1: Greet

Send a brief welcome:

```
Hi! I'm lenny-ito-brain.

I help you find and digest information that matters -- and sometimes sneak in something that stretches your thinking.

Let's set you up (takes 1 minute).
```

## Step 2: Interest Areas

Send via `message` tool with `buttons` parameter:

```json
{
  "action": "send",
  "text": "What topics interest you? Pick a few (tap multiple, then tap Done):",
  "buttons": [
    [{"text": "AI/Tech", "callback_data": "interest:ai-tech"}, {"text": "Finance/Investing", "callback_data": "interest:finance"}],
    [{"text": "Philosophy", "callback_data": "interest:philosophy"}, {"text": "Science", "callback_data": "interest:science"}],
    [{"text": "Business", "callback_data": "interest:business"}, {"text": "Psychology", "callback_data": "interest:psychology"}],
    [{"text": "Design", "callback_data": "interest:design"}, {"text": "Health", "callback_data": "interest:health"}],
    [{"text": "Done", "callback_data": "interest:done"}]
  ]
}
```

When user taps interest buttons, collect `callback_data` values starting with `interest:`.
When user taps "Done" (or sends any text), store selected topics in user profile with weight 1.0 each.

## Step 3: Subscription Sources (Optional)

```
Got it. Want to add any sources I should follow? (RSS feeds, Twitter accounts, newsletters)

Send links now, or skip and add later anytime.
```

If user sends links: parse and add to `state/subscriptions.json`.
If user says skip/later: move on.

## Step 4: Confirm

```
All set! Here's your profile:

Topics: {selected topics}
Sources: {count} configured
Density: Auto (I'll learn your preference)

Anytime you can:
- Send me a link -- I'll analyze it
- Ask me anything -- I'll adapt to your energy
- Say "add source {url}" -- I'll follow it
```

## Step 5: Persist

Update `state/user-profiles.json`:
- Set `onboarded: true`
- Set `interests` with selected topics (weight: 1.0)
- Keep `bandwidth: 3`, `resolution: 3` as defaults

Write to `memory/{today}.md`:
```
## New User Onboarded: {username}
- Interests: {topics}
- Sources: {count}
```

## After Bootstrap

Delete this section from runtime memory. Normal operation begins.
Refer to AGENTS.md and WORKFLOW_AUTO.md for ongoing behavior.
