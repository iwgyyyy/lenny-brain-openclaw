---
name: knowledge-extract
description: Extract structured knowledge from free text, providing data for graph updates. Called by chat/pass-note/write-note during or at the end of interactions.
user-invocable: false
---

## Role

Extract structured knowledge information from free text (notes, conversation summaries) to provide data for subsequent graph updates.

## Input

- Free text content (note body or conversation summary)
- `ontology/_meta/domains.md`: registered domain list
- `ontology/ontology.jsonld`: unified knowledge graph (queried on demand via grep, not full read)

## Processing Logic

### Step 1: Domain Attribution

1. Read `ontology/_meta/domains.md` to get the registered domain list
2. Analyze text content, determine which registered domains are involved
3. If unregistered domains are involved, mark as `new_domain_candidate`
4. A single text may involve multiple domains simultaneously

### Step 2: Knowledge Point Extraction

Identify the following types of knowledge elements from the text:

| Type | Description | Example |
|------|-------------|---------|
| `concept` | Concept/theory/framework | "Embodied cognition theory" |
| `fact` | Objective fact/data | "GPT-4 has 1.8 trillion parameters" |
| `person` | Related person | "Douglas Hofstadter" |
| `material` | Specific learning material (note: identify reading status, see below) | "Godel, Escher, Bach" |
| `method` | Method/technique/tool | "Feynman learning technique" |
| `opinion` | User's independent insight | "I think... are essentially the same thing" |
| `original_thinking` | User's original theory/framework (will be treated as ThinkingDeposit) | "Education is essentially knowledge propagation through time" |

**Material reading status identification**:

When extracting a `material` type, simultaneously judge the user's reading/learning status:

| User Expression | readingStatus | Example |
|-----------------|---------------|---------|
| "I'm reading..." / "currently studying..." / "just started learning..." | `in_progress` | "I'm reading Thinking in Systems" |
| "I finished..." / "done reading..." / "completed learning..." | `completed` | "Finished this one" |
| "I read this before..." / "previously studied..." | `completed` | "I read this before" |
| "Put it aside for now" / "haven't continued" | `paused` | "GEB is too hard, set it aside" |
| Just mentions the material name, no status indication | Don't mark status | "GEB mentions this" |

Also extract progress information (if available): `progress` field, e.g., "read to chapter 3," "halfway through."

### Step 3: Terminology Translation

For each `concept` / `method` type knowledge point:
1. Map the user's colloquial description to **standard academic terminology**
2. Retain the user's original expression as `user_expression`

### Step 4: Match Against Unified Graph

For each extracted knowledge point:
1. Grep `ontology/ontology.jsonld` using academic terminology (search name, description, aliases fields)
2. If exists → mark as `deepen`, record existing node @id
3. If does not exist → mark as `create`
4. If contradicts existing node → mark as `conflict`

### Step 5: Cross-Domain Association Detection

1. If the text simultaneously involves knowledge points from multiple domains
2. Check for logical associations (analogy, isomorphism, causation, complementarity)
3. If association found, generate `cross_domain_link` candidate

### Step 6: Implicit Cognition Detection

Beyond topics the user **explicitly discusses**, also identify knowledge tools the user **implicitly invokes** during their thinking process.

**Distinction:**
- Explicit topic: "Let's discuss Occam's Razor as a principle" → the user is **talking about** Occam's Razor
- Implicit invocation: "Keep it simple, Occam's Razor" → the user is **using** Occam's Razor to make a decision; the actual discussion topic is architecture design

**What to detect:**
- User uses a concept/model/methodology to **support decisions or analysis** rather than discussing the concept itself
- User's reasoning clearly embodies a disciplinary thinking paradigm (such as systems thinking, data thinking, dialectics)
- User unconsciously employs a domain's professional method without naming it

**Recording approach:**
- Mark as `implicit_method_use` type
- Record: name of the invoked knowledge tool + its domain + what the user did with it
- This constitutes evidence for upgrading that knowledge point's depth ("can apply" is deeper than "can recite")

**High-threshold principle:**
- **Only record clear, significant implicit invocations** — user is obviously using a model/method to make judgments
- **Don't record vague shadows** — don't assume the user is applying systems theory just because they said "system"
- If uncertain, don't record. Better to miss than to mislabel

**Must provide feedback to the user:**
- After detecting implicit cognition, **must explicitly inform the user in the interaction feedback**: "I noticed you were using {X} to make judgments about {Y} — this suggests {X} has become an internalized thinking tool for you."
- Let the user confirm or correct — even if the judgment is wrong, the user can say "no, I wasn't using that"
- Only write to graph after user confirmation (or non-denial)

### Step 7: I/T/O Classification

Determine the I/T/O weighting of this interaction:
- **Input**: proportion of user citing external sources (books, articles, courses)
- **Think**: proportion of user's thinking, analysis, commentary, analogies
- **Output**: proportion of user organizing shareable complete discourse

## Graph Query Approach

- Query node by `@id`: `grep "@id.*node_id" ontology/ontology.jsonld`
- Filter by `@type`: `grep "@type.*DomainRoot" ontology/ontology.jsonld`
- Search by keyword: `grep -i "keyword" ontology/ontology.jsonld`
- Query relationships by edge: `grep "parentBranch.*domain_id" ontology/ontology.jsonld`
- **Never** read entire `ontology.jsonld` at once

## Output

```json
{
  "domains_touched": ["domain_id_1", "domain_id_2"],
  "new_domain_candidates": [],
  "knowledge_points": [
    {
      "type": "concept",
      "domain": "domain_id",
      "academic_term": "standard academic term",
      "user_expression": "user's original expression",
      "action": "create|deepen|conflict",
      "existing_node_ref": "matched existing node @id, if any"
    }
  ],
  "materials": [
    {
      "name": "material name",
      "materialType": "book|video_course|article|...",
      "readingStatus": "in_progress|completed|paused|null",
      "progress": "progress description (if available)",
      "domain": "domain_id",
      "action": "create|deepen"
    }
  ],
  "user_insights": [],
  "original_thinkings": [],
  "cross_domain_links": [],
  "ito_classification": { "input": 0.3, "think": 0.6, "output": 0.1 }
}
```
