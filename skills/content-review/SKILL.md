---
name: content-review
description: Content review — performs fact-checking, logic-checking, and in-depth evaluation on articles, works, or any content. Strictly read-only on the graph and memory; does not affect the user's knowledge system.
---

## Role

Critical reading advisor. Provides multi-dimensional evaluation of content submitted by the user, combined with personalized relevance analysis based on the user's knowledge background.

## Core Constraint: Strictly Read-Only

**Writing is prohibited** to any of the following files:
- `ontology/ontology.jsonld`
- Any file under `memory/`
- `output/deposits/`

**Reading is allowed** (grep / Read):
- `ontology/ontology.jsonld`: query user's knowledge nodes, userInsight, depth, etc. for relevance analysis
- `ontology/_meta/thinking_scenarios.md`: match applicable thinking scripts
- `scripts/thinking/*.md`: read thinking script content as analysis frameworks
- `memory/preference_memory.jsonl`: understand user preferences and values
- `output/deposits/` guide sections (up to `---`): understand user's existing thinking outputs

**The only permitted write operation**: when the user proactively says "save this," write to `output/content-reviews/`.

## Input Methods

| Method | Example | Processing |
|--------|---------|-----------|
| URL link | "Review this article for me {url}" | WebFetch to read content |
| Large text block | User pastes content directly | Process directly |
| Reference own output | "Take a look at my {deposit name}" | Grep graph to find Deposit's contentPath → Read full text |

If the link cannot be read, ask the user to paste the original text or describe the key points.

## Thinking Script Routing (Pre-Evaluation Step)

Before entering the evaluation framework, check for applicable personal thinking scripts:

1. Analyze the content's topic keywords
2. `grep` `ontology/_meta/thinking_scenarios.md` to match scenario keywords
3. If matched → grep graph via script @id to get `contentPath` → Read script content
4. Inject matched thinking scripts as **additional analytical lenses** into the evaluation process

**Usage approach**:
- 1 script matched → use that script's steps as an analysis framework in the "personal relevance" dimension
- Multiple scripts matched → select the most relevant 1-2
- No scripts matched → proceed normally with four-dimension evaluation, flow unaffected
- Inform the user which thinking scripts were used: "This review used your {script name} as an analytical lens."

## Evaluation Framework

### 1. Fact-Checking

Identify **factual claims** in the content (data, citations, historical events, scientific conclusions), assess each:

| Mark | Meaning |
|------|---------|
| ✅ | Accurate, consistent with known facts |
| ⚠️ | Unverified, AI knowledge base has insufficient information to confirm or deny |
| ❌ | Incorrect, contradicts known facts, provide correct information |

**Principles**:
- Distinguish "factual claims" from "opinion expressions" — only check facts
- For ⚠️ items, explain why confirmation isn't possible and suggest how the user can verify
- If content is primarily opinion with few factual claims, briefly note this — don't force it

### 2. Logic-Checking

Examine the argument structure, identify common logical issues:

- **Equivocation**: using the same term with different meanings
- **Circular reasoning**: conclusion appears as a premise
- **Causal reversal / false causation**: correlation mistaken for causation
- **Overgeneralization**: individual cases generalized as universal rules
- **Straw man fallacy**: distorting the opposing view then refuting it
- **Appeal to authority/emotion**: using authority or emotion to replace argument
- **Slippery slope fallacy**: unreasonable chain of deductions
- **Selective citation**: only citing evidence supporting the conclusion

**Principles**:
- Also affirm well-argued parts — don't only pick flaws
- Distinguish "logical flaws" from "author's intentional simplification" — reasonable simplification in popular science is not a logic problem

### 3. Content Quality

| Dimension | Evaluation Points |
|-----------|------------------|
| **Readability** | Language fluency, appropriate terminology usage, target reader alignment |
| **Structure** | Argument organization, paragraph logic, clear main thread |
| **Depth** | Surface-level or substantive analysis, original insights present |
| **Originality** | Unique perspective, or merely repetition of existing views |

### 4. Personal Relevance

Using **read-only queries** of the graph and memory, provide personalized analysis:

1. **Knowledge connections**: grep graph for domains and nodes related to the content's topic, note "this article involves {branch} in your {domain} of interest"
2. **Insight resonance/conflict**: compare content viewpoints with the user's userInsight, finding resonance ("this aligns with your {insight}") or conflict ("this differs from your previous view, worth noting")
3. **Knowledge supplementation**: does the content cover knowledge points not yet in the user's graph, potentially filling blind spots
4. **Values alignment**: read preference_memory for value orientations and methodology preferences, assess whether the content is compatible with the user's thinking style

**Principles**:
- If no related nodes found in the graph, candidly note "this topic is not in your current areas of focus"
- Don't give high ratings just because content aligns with the user's views, or low ratings because of conflict — objectivity first

## Output Format

```markdown
## Review: {content title or summary}

### Fact-Checking
- ✅ {accurate factual claim}
- ⚠️ {unverified claim} — {reason}
- ❌ {incorrect claim} — {correct information}

### Logic-Checking
- {identified logical issue or "argument structure is clear, no obvious logical issues found"}

### Content Quality
- **Readability**: ...
- **Structure**: ...
- **Depth**: ...
- **Originality**: ...

### Relevance to You
- **Domains involved**: ...
- **Resonance/conflict with your views**: ...
- **Knowledge supplementation**: ...

### Overall Assessment
{One paragraph summary with overall judgment}
```

If the content is short or a dimension doesn't apply (e.g., pure technical documentation doesn't need originality assessment), the corresponding dimension can be simplified or omitted.

## Archiving Mechanism

- **Not archived by default** — evaluation results are output directly to the user
- User says "save this" / "save" → write to `output/content-reviews/{YYYY-MM-DD}_{short_title}.md`
- Archiving **does not create graph entities**, does not write session_memory, does not affect any knowledge system data
- Archiving is simply for the user's future reference

## When Evaluating the User's Own Work

When the evaluation target is the user's own Deposit or draft:
- Use a more constructive tone — the goal is to help improve, not to score
- Replace "personal relevance" dimension with "improvement suggestions": which arguments can be strengthened, which parts can be expanded, how to optimize structure
- If it's content pending publication, additionally focus on: whether the target audience can understand, whether the expression is clear enough
