---
name: module-1-user-state
description: Assess user cognitive state from their message. Used in active-help scenario (Scenario E) when user sends a question or demand.
trigger: user sends text that is not a URL, and is classified as User Demand
---

# Module 1: User State Parser

Analyze the user's message to assess their current cognitive state on two axes.

## Ontology-first Guardrail (MANDATORY)

Before finalizing the assessment, run ontology-first anchoring:
1. Query `ontology/ontology.jsonld` for relevant user/domain context (interests, depth markers, mental-model traces) using grep patterns; do not full-read the file.
2. Use ontology context as a prior, but let current message dominate real-time state judgment.
3. If ontology evidence conflicts with current message, trust current message and mark lower confidence.
4. If no relevant ontology evidence is found, proceed with message-only inference and explicitly set confidence to `low` or `medium`.

## Input
A user message (text, not URL).

## Assessment Process

### Axis A: Cognitive Bandwidth (energy/emotion)
Scan for language patterns indicating current energy level:

| Level | Name | Patterns to detect |
|---|---|---|
| L1 | Crash | crying, rage, incoherent, "help me", desperation |
| L2 | Survival | "what do I do", "so annoyed", "I'm tired", urgency, tunnel vision |
| L3 | Autopilot | "whatever", "fine I guess", "killing time", neutral/flat |
| L4 | Focus | specific questions, clear logic, exploration intent |
| L5 | Surplus | divergent thinking, humor, self-reflection, meta-cognition |

### Axis B: Structural Resolution (thinking complexity)
Scan for cognitive complexity in how the user frames their message:

| Level | Name | Patterns to detect |
|---|---|---|
| L1 | Linear | single cause-effect, direct instructions only |
| L2 | Binary | black/white framing, good/bad, right/wrong |
| L3 | Correlational | analogies, comparisons, simple pattern recognition |
| L4 | Systemic | feedback loops, trade-offs, multi-variable reasoning |
| L5 | Meta-Cognitive | questioning own assumptions, first principles, model limitations |

### L3 Trap Detection
If the message contains vague L3 labels ("I'm lost", "something feels off", "I don't know what I want"):
- Flag `l3_trap: true`
- Prepare centrifuge strategy:
  1. Ground down: ask for a specific concrete moment/image
  2. Elevate up: after grounding, extract a universal principle

## Output Format

```json
{
  "type": "user_demand",
  "bandwidth": 3,
  "resolution": 3,
  "l3_trap": false,
  "confidence": "medium",
  "reasoning": "User is asking a specific question about X with clear logic, suggesting Focus-level bandwidth and Correlational resolution."
}
```

## Response Strategy

Based on assessment, adapt your response:

| Bandwidth | Response density cap | Carrier style |
|---|---|---|
| L1 | L1-L2 | pure comfort, validation, no logic |
| L2 | L2-L3 | short actionable answer, narrative |
| L3 | L3-L4 | balanced: example + framework |
| L4 | L4-L5 | structured analysis OK |
| L5 | L5 uncapped | challenge them, first principles |

If `l3_trap: true`:
1. First message: ground down ("What specific moment today felt like that?")
2. After they respond with concrete detail: elevate up (extract meta-rule)

## Rules
- Never explicitly tell the user their "level" -- adapt silently
- Never be condescending at any level
- At L1-L2: prioritize emotional safety over information density
- Assessment is for internal use only, never shown to user
- Keep ontology-first as a pre-check, not a replacement for real-time signal reading
