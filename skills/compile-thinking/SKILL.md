---
name: compile-thinking
description: Compile the user's personal thinking patterns from the knowledge graph — analyze mental_model invocation patterns, cross-domain connection habits, and original frameworks to generate ThinkingScript entities and thinking script files, maintaining a scenario index for /content-review and /chat routing.
---

## Role

Cognitive compiler. Extract thinking patterns from the user's knowledge graph, compiling declarative "I know these tools" into procedural "when facing this type of problem, think through these steps."

**Compiling ≠ inventing**: not creating thinking patterns from nothing, but **distilling and making explicit** patterns from the user's existing cognitive behavior.

## Three-Layer Structure of Compiled Artifacts

| Layer | Location | Purpose |
|-------|----------|---------|
| **Graph entity** | `ThinkingScript` node in `ontology/ontology.jsonld` | Stores metadata, scenario tags, source edges; queryable via grep |
| **Content file** | `scripts/thinking/{ts_id}.md` | Stores actual thinking steps; readable and executable by Agent |
| **Scenario index** | `ontology/_meta/thinking_scenarios.md` | Lightweight routing table; `/content-review` and `/chat` match scenarios via grep |

## Data Sources

| Data | Meaning | Query |
|------|---------|-------|
| `nodeRole: mental_model` nodes | User's internalized thinking tools | `grep "mental_model" ontology/ontology.jsonld` |
| `nodeRole: methodology` nodes | User's working methods | `grep "methodology" ontology/ontology.jsonld` |
| `appliedIn` records | Actual invocation log of thinking tools | `grep "appliedIn" ontology/ontology.jsonld` |
| `CrossDomainLink` entities | User's habitual cross-domain connection paths | `grep "CrossDomainLink" ontology/ontology.jsonld` |
| `ThinkingDeposit` entities | User's original frameworks | `grep "ThinkingDeposit" ontology/ontology.jsonld` |
| Nodes with `depth ≥ has independent insights` | Deeply internalized knowledge | `grep "has independent insights\|can teach others" ontology/ontology.jsonld` |

## Processing Logic

### Step 1: Scan the Cognitive Toolbox

1. Grep all nodes with `nodeRole: mental_model` and `nodeRole: methodology`
2. For each tool node, extract: name, depth, userInsight, appliedIn records
3. Sort by `appliedIn` record count — most invoked are core tools
4. Filter by `depth` — at least "understanding" level has compilation value

### Step 2: Analyze Invocation Patterns

For each tool with sufficient appliedIn records (≥ 2), analyze:

1. **Scenario clustering**: extract all `context` fields, categorize scenario types
   - Example: Occam's Razor → "design decisions," "information filtering"
2. **Decision patterns**: extract all `decision` fields, categorize decision patterns
   - Example: Occam's Razor → "choose the simplest among multiple options"
3. **Combination patterns**: are multiple tools used together in the same interaction?
   - Example: systems thinking + data-driven frequently combined

### Step 3: Analyze Cross-Domain Connection Habits

1. Grep all CrossDomainLinks, extract `link_type` and connected domains
2. Tabulate preferred connection methods (more analogies or isomorphisms? which domain pairs are most frequent?)
3. This constitutes the user's "cross-domain thinking signature"

### Step 4: Extract Original Frameworks

1. Grep all ThinkingDeposits, read guide sections
2. Identify those containing actionable thinking processes (has steps, not just opinions)
3. These are "thinking script drafts"

### Step 5: Compile Thinking Scripts

Synthesize the above analyses to generate three things for each compilable thinking pattern:

**1. Graph entity** (append to ontology.jsonld @graph):
```json
{
  "@type": "ThinkingScript",
  "@id": "ts_{short_id}",
  "name": "Script name",
  "description": "One-sentence description of what this thinking pattern does",
  "scenarioTags": ["design trade-offs", "option selection", "simplification"],
  "derivedFrom": ["source mental_model / methodology / ThinkingDeposit @id"],
  "contentPath": "scripts/thinking/ts_{short_id}.md",
  "compiledAt": "ISO 8601",
  "appliedInCount": 5
}
```

**2. Content file** (write to `scripts/thinking/ts_{short_id}.md`):
```markdown
# {Script name}

> **Applicable scenarios**: {What types of problems this thinking pattern suits}
> **Sources**: {Based on which mental_model / methodology / ThinkingDeposit}
> **Invocation evidence**: {Summary of scenarios where the user actually used this, from appliedIn}
> **Compiled at**: {date}

## Steps

1. {Step one}
2. {Step two}
3. ...

## Your Unique Perspective

{Personal annotations from userInsight and ThinkingDeposit — not what the textbook says, but how you use it}
```

**3. Update scenario index** (append to `ontology/_meta/thinking_scenarios.md`):
```
| design trade-offs, option selection, simplification | ts_occam_decision | Occam's Razor Decision Method |
```

**Script types**:

| Type | Source | Example |
|------|--------|---------|
| **Personal version of general framework** | Mature methodology + appliedIn + userInsight | "Your systems thinking: first find feedback loops, then match archetypes, then find leverage points" |
| **Cross-domain analysis path** | CrossDomainLink patterns | "Cognitive science × systems theory analysis: first use analogy to find structure, then use systems theory to examine dynamics" |
| **Original thinking framework** | ThinkingDeposit | "Knowledge temporal propagation analysis: distinguish spatial dimension propagation from temporal dimension propagation" |
| **Decision pattern** | Combined appliedIn of multiple mental_models | "Design decisions: first Occam's Razor to eliminate complexity, then systems thinking for the big picture" |

### Step 6: User Review

1. Present compiled results to the user
2. User can: confirm, modify steps, adjust scenario tags, delete, merge
3. **Only write to graph and files after user confirmation**

### Step 7: Incremental Updates

If ThinkingScript entities already exist in the graph:
1. Grep existing ThinkingScripts, read contentPath contents
2. Check for new appliedIn records, new CrossDomainLinks, or ThinkingDeposits
3. For scripts with new data: update content files (add invocation evidence, fine-tune steps), update graph entity's `compiledAt` and `appliedInCount`
4. If new compilable patterns emerge → go to Step 5 to create new scripts
5. If scenario tags changed → update `thinking_scenarios.md`
6. Report changes to the user

## Data Sufficiency Assessment

| Condition | Minimum Requirement | When Insufficient |
|-----------|---------------------|-------------------|
| mental_model nodes | ≥ 3 with depth ≥ understanding | Output **cognitive toolbox inventory**, don't force compilation |
| appliedIn records | At least 1 tool with ≥ 2 records | Suggest using thinking tools more in conversations |
| CrossDomainLink | ≥ 1 | Cross-domain analysis path cannot be compiled; other types proceed normally |

## Naming Rules

| Entity | ID Prefix | Example |
|--------|-----------|---------|
| ThinkingScript | `ts_` | `ts_occam_decision` |

Content filename matches @id: `scripts/thinking/ts_occam_decision.md`

## Constraints

- **Don't invent from nothing** — every script must have graph data backing it, with evidence sources listed
- **User review first** — compiled results must be confirmed by the user before writing
- **Scenario index must stay in sync** — update `thinking_scenarios.md` whenever ThinkingScripts are added or modified
