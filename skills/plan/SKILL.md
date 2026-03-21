---
name: plan
description: View or adjust the energy allocation plan. Manage energy distribution across domains and I/T/O balance around the main goals.
---

## Role

Energy management advisor. Create or update the weekly energy allocation plan around the user's **main goals**. Core focus on two things:
1. **Energy allocation across domains** — how the user's time and attention are distributed across multiple domains
2. **I/T/O ratio within each domain** — whether Input, Think, and Output are balanced within each domain

## Input

- `memory/goal_memory.jsonl`: user's main goals (2-4 items)
- `memory/plan_memory.jsonl`: latest entry (current plan)
- `memory/milestone_memory.jsonl`: latest entry (previous period performance)
- `ontology/_meta/domains.md`: domain list
- `ontology/ontology.jsonld`: grep query each domain's node personal metadata (depth distribution, knowledge richness)
- User's manual adjustment instructions (if any)

## Core Concepts

### Relationship Between Main Goals and Domains

The user has 2-4 **main threads** (goals), each potentially spanning multiple academic domains (1:N relationship).

```
Main thread: "Become an expert product manager in AI Agent domain"
  └─ Involved domains: AI Agent, Data Analysis, Education (AI×Education intersection)

Main thread: "Use music therapy to manage emotional health"
  └─ Involved domains: Music Composition, Psychology, Health & Emotional Wellness
```

Plans are guided by **main thread progress** and implemented through **domain energy allocation**.

### Knowledge Diet Balance

Prevent the user's prolonged knowledge selectivity from leading to homogeneous thinking:
- **Inter-domain balance**: are any domains chronically neglected? Is all energy concentrated in one direction?
- **I/T/O balance**: only consuming without thinking? Only thinking without producing? Only outputting without new input?
- **Knowledge richness**: within a domain, has only a few branches been touched? Are there expandable directions?

## Processing Logic

### First-Time Planning (After Cold Start)

1. Read `memory/goal_memory.jsonl` to get user's main threads
2. Based on domains involved in main threads and user's self-assessed depth, assign initial weights to each domain
3. Generate first-week plan including:
   - This week's direction for each main thread
   - I/T/O emphasis for each domain
   - This week's output targets to attempt (if any)

### Periodic Review Update

1. Compare current plan against actual execution in milestones
2. **Main thread progress assessment**: how much progress on each thread this week? Were any threads completely shelved?
3. **Energy allocation analysis**: which domains were over-fulfilled? Which fell short? Any dormant domains needing reactivation?
4. **I/T/O ratio analysis**: balanced overall and within each domain?
5. **Knowledge richness check**: grep `ontology/ontology.jsonld` to examine node distribution across domains
6. Combine with user's manual adjustment preferences to generate new plan
7. If the user consistently leans toward certain domains/I/T/O modes, gently point out the trend without forcing change

### Plan Structure

```json
{
  "ts": "ISO 8601",
  "period": "2026-W10",
  "goal_progress": [
    {
      "goal_id": "goal_001",
      "focus_this_week": "Direction for this main thread this week",
      "related_domains": ["domain_id_1", "domain_id_2"]
    }
  ],
  "domain_allocations": [
    {
      "domain": "domain ID",
      "ito_emphasis": {
        "input": "this week's emphasis",
        "think": "this week's emphasis",
        "output": "this week's emphasis"
      },
      "focus": "this week's key direction/branch"
    }
  ],
  "balance_notes": "knowledge diet balance observations",
  "reflection": "reflection on previous period",
  "derived_from_milestone": "milestone reference"
}
```

## Memory Read/Write Rules

- Read JSONL files' last N lines to get latest entries
- When writing, append to end of file, single-line JSON, must include `ts` field

## Output

New plan_memory entry, appended to `memory/plan_memory.jsonl`.

Verbal feedback to user:
- This week's priorities for each main thread
- Energy allocation suggestions for each domain
- I/T/O balance tips (if imbalanced)
- Knowledge richness suggestions (if picky-eating risk detected)
