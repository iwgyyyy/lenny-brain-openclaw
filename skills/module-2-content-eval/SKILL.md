---
name: module-2-content-eval
description: Evaluate content cognitive profile on two axes (Abstraction x Density). Two modes -- coarse (for morning briefing ranking) and full (after user selection).
trigger: content needs cognitive assessment (morning briefing pipeline, user sends link, or user selects briefing item)
---

# Module 2: Content Cognitive Estimator

## Ontology-first Guardrail (MANDATORY)

Before scoring any content (coarse or full), run ontology-first grounding:
1. Query `ontology/ontology.jsonld` for relevant topics, prior frameworks, and user-interest anchors (grep by keywords/@type/@id; never full-read).
2. Use ontology context to normalize topic tags and keep label consistency across runs.
3. For ranking decisions, prioritize ontology-aligned topic mapping over ad-hoc new tags unless the content is clearly novel.
4. If ontology has no match, allow new tags but mark them as provisional for later review.

## Mode A: Coarse Filter (for morning briefing candidates)

Input: title + summary/excerpt (first 200 words)

Quick assessment -- output:
```json
{
  "mode": "coarse",
  "dominant_abstraction": "L3",
  "dominant_density": "L4",
  "topics": ["AI", "agent-architecture"],
  "freshness": "2026-03-10"
}
```

Keep it fast. One LLM call per item.

## Mode B: Full Assessment (after user selection)

Input: full content (article, paper, thread)

### Step 1: Classify content type
Is this narrative, analysis, tutorial, opinion, research, data report?

### Step 2: Abstraction Ladder (10-point budget)
You have exactly 10 points. Distribute across levels based on content form:

| Level | Description | What to look for |
|---|---|---|
| L1 Immersive | Pure story/scene/dialogue | Sensory details, first-person experience, no commentary |
| L2 Descriptive | Observer's narrative | Journalism, biography, travelogue with a point of view |
| L3 Hybrid | Mixed narrative + opinion | Case studies leading to insights, most blog posts |
| L4 Structured | Frameworks/definitions | Textbooks, reports, taxonomies, how-to guides |
| L5 Symbolic | Pure logic/math/code | Formulas, proofs, abstract philosophy, architecture diagrams |

Constraint: sum MUST equal 10 (allow +/- 1).

### Step 3: Cognitive Density (10-point budget)
You have exactly 10 points. Distribute across levels based on content value:

| Level | Description | What to look for |
|---|---|---|
| L1 Noise | Sensory stimulation only | Clickbait, pure emotion, no lasting value |
| L2 Data | Isolated facts | Numbers, dates, quotes without context |
| L3 Info | Organized how-to | Recipes, SOPs, actionable instructions |
| L4 Knowledge | Systemic why | Theories, models, mechanism explanations |
| L5 Wisdom | Meta-rules/first principles | Cross-domain truths, generative axioms |

Constraint: sum MUST equal 10 (allow +/- 1).

### Step 4: Generate Metaphor
Combine abstraction (mouth-feel) and density (nutrition) into a vivid phrase:

Reference mapping:
- High L1/L2 abstraction + High L1 density = "brain massage / junk food"
- High L1/L2 abstraction + High L4/L5 density = "sugar-coated wisdom / master's parable"
- High L4 abstraction + High L4/L5 density = "intellectual weight-lifting / compressed nutrition bar"
- Balanced = "afternoon tea / middle-class comfort read"
- High L3/L4 abstraction + Low density = "over-packaged air / empty fancy plate"

### Step 5: Strategic Advisory
Based on the profile, generate:
- **Suitable scenario**: when/where to consume this (commute, deep work, bedtime)
- **Unsuitable scenario**: who would find this painful or wasteful
- **Action guide**: how to consume (skim, deep read, take notes, just enjoy)

## Full Assessment Output

```json
{
  "mode": "full",
  "content_id": "...",
  "source": "subscription | exploration | user_submitted",
  "abstraction": {
    "L1_immersive": 0,
    "L2_descriptive": 2,
    "L3_hybrid": 5,
    "L4_structured": 3,
    "L5_symbolic": 0
  },
  "density": {
    "L1_noise": 0,
    "L2_data": 1,
    "L3_info": 3,
    "L4_knowledge": 4,
    "L5_wisdom": 2
  },
  "dominant_abstraction": "L3",
  "dominant_density": "L4",
  "metaphor": "Nutritious afternoon tea -- easy to digest, gently insightful",
  "topics": ["AI", "product-design"],
  "strategic_advisory": {
    "suitable": "Weekend reading, commute with headspace",
    "unsuitable": "Urgent project crunch, looking for hard references",
    "action_guide": "Read through once for the narrative, revisit section 3 for the framework"
  }
}
```

## Rules
- Budget allocation is forced trade-off: if L4 is high, others must be low
- Never give all 10 points to one level (real content is always mixed)
- Metaphor should be vivid and memorable, not generic
- Action guide should be specific to THIS content, not boilerplate
- If content is behind paywall / inaccessible, note it and assess based on available info only
- Ontology-first is mandatory for topic grounding and tag consistency in both modes
