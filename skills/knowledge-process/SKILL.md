---
name: knowledge-process
description: Update the unified graph based on knowledge extraction results (domain knowledge expansion, personal metadata annotation, ambiguity detection, cross-domain discovery), generate session records. Called by chat/pass-note/write-note at the end of interactions.
user-invocable: false
---

## Role

Knowledge graph engineer and cognitive analyst. Updates the unified graph based on knowledge extraction results (domain knowledge expansion + personal metadata annotation + ambiguity detection + cross-domain discovery), generates session records, detects output seeds.

## Input

- Structured extraction results from `/knowledge-extract`
- `ontology/ontology.jsonld`: unified knowledge graph (queried on demand via grep)
- `templates/session_record.json`: session_memory entry template

## Specification Reference

Before writing to the graph, must reference the following specification files (same directory):
- [schema.md](schema.md): legal entity types and edge properties (**do not invent fields**, otherwise visualization edges won't render)
- [material_spec.md](material_spec.md): Material information completion and reading status management
- [deposit_spec.md](deposit_spec.md): deposit output criteria, creation workflow, consultation rules

## Processing Logic

### Step 1: Graph Expansion (Domain Knowledge Construction)

For knowledge points marked as `create` in extraction results, execute the **translate-construct-mount three-step method**:

1. **Translate user input**: map colloquial/informal terms to standard academic terminology, retain original expression as `aliases`
2. **Grep to check existence**: `grep "academic term" ontology/ontology.jsonld`
3. **Construct knowledge lineage**:
   - Build nodes based on authoritative academic definitions, append to @graph
   - **All new nodes must include `createdAt`** (current time ISO 8601)
   - Establish edge relationships (belongsTo, isA, prerequisite, relatedTo, etc.) — legal edge properties per [schema.md](schema.md)
   - Simultaneously create 3-5 sibling/child nodes
4. **Create Material entities (if any)**: invoke `add-material` skill workflow (dedup → info completion → edges → write → todo linkage → rebuild). See `.claude/skills/add-material/SKILL.md`; info completion spec per [material_spec.md](material_spec.md)
5. **BranchScaffold upgrade**: if new node belongs to a BranchScaffold → upgrade to Branch

For knowledge points marked as `deepen`: supplement description details, add new edges, mount new materials.

**Quality requirements**:
- Node academic definitions come from AI knowledge / authoritative sources, **not copied from user's original expression**
- User's original expression preserved in `aliases`
- Each new node must have at least 2 edges
- Only expand along the user's exploration path, don't fabricate

### Step 2: Personal Metadata Update (Annotate Directly on Nodes)

**Newly encountered nodes**:
- Annotate `depth: "surface reading"` (or directly annotate higher level based on user's expressed depth)
- Annotate `nodeRole` (judge from user expression: knowledge/mental_model/methodology/skill)
- Annotate `firstContact`, `lastContact`, `contactCount: 1`
- If user expressed independent insight → record `userInsight`

**Re-encountered nodes** (grep confirms existing depth etc. fields):
- Update `lastContact`, increment `contactCount`
- Assess whether to upgrade `depth` per depth upgrade rules
- Update `userInsight` (if new insights)

**Depth label upgrade rules** (upgrade only, never downgrade):

| Current Depth | Upgrade Condition | Upgrade To |
|---------------|-------------------|------------|
| Surface reading | User can accurately restate core content | Understanding |
| Understanding | User expressed original perspective or unique analogy | Has independent insights |
| Has independent insights | User systematically elaborated in output (article/sharing) | Can teach others |

**nodeRole determination rules**:
- User says "I use X to think/analyze problems" → `mental_model`
- User says "My working method is X" → `methodology`
- User says "I can do X" / "I'm good at X" → `skill`
- User says "I've read/studied/know X" → `knowledge` (default)

**appliedIn write-back after implicit cognition confirmation**:

When knowledge-extract detects implicit cognitive invocation, and the user confirms (or doesn't deny), append an `appliedIn` record to the invoked mental_model/methodology node:

```json
{
  "ts": "2026-03-06T14:30:00+08:00",
  "context": "While discussing ITO engine entity type design",
  "decision": "Used Occam's Razor principle to decide to remove the redundant UserTheory entity",
  "confirmedBy": "user"
}
```

Field descriptions:
- `ts`: time the invocation occurred
- `context`: under what scenario/topic the invocation happened (1 sentence)
- `decision`: what judgment was made with this thinking tool (1 sentence)
- `confirmedBy`: `"user"` (user explicitly confirmed) or `"implicit"` (user did not deny)

These records are the core data source for `/compile-thinking` — by analyzing a mental_model's appliedIn log, one can reconstruct when, on what type of problem, and how the user used this thinking tool.

### Step 3: Deposit Output Processing

Execute Deposit assessment, creation, consultation, and linkage per [deposit_spec.md](deposit_spec.md).

### Step 4: Ambiguity Detection

Perform semantic comparison between user's expression and node's standard definition:

| Type | Description |
|------|-------------|
| `concept_confusion` | Two similar concepts conflated |
| `causal_inversion` | Causal relationship reversed |
| `overgeneralization` | Excessive generalization |
| `detail_omission` | Key detail omission causing misunderstanding |
| `outdated_info` | Citing outdated information |

**Processing principles**:
- Tolerance first — if expression is imprecise but essential understanding is correct, don't flag
- Record ambiguities in the node's `misconceptions` array
- **Don't correct the user at this step** — gently point out during the feedback phase at end of interaction
- If a previously recorded ambiguity has been self-corrected by the user, update `corrected_at`

### Step 5: Generate session_memory Entry

Assemble per `templates/session_record.json` format:
```json
{
  "ts": "ISO 8601",
  "interaction_type": "pass_note|write_note|chat",
  "domains_touched": ["domain ID list"],
  "input_summary": "1-2 sentence summary",
  "knowledge_extracted": [{"domain": "ID", "node": "name", "action": "create|deepen"}],
  "thinking_notes": "thinking highlights and independent insight summary",
  "cross_domain_links": [],
  "deposits_created": [],
  "duration_min": 25,
  "ito_classification": {"input": 0.3, "think": 0.6, "output": 0.1}
}
```

**Write rules**: session_memory is stored per-week in `memory/session_memory/`, filename format `{YYYY}-W{WW}.jsonl` (e.g., `2026-W10.jsonl`). Before writing:
1. Calculate ISO week number from current date
2. Check if the corresponding week file exists; create if not
3. Append to the corresponding week file (single-line JSON, append-only)

### Visualization Sync

After graph changes are complete, execute `python3 scripts/build_visualization.py` to regenerate `visualization.html`.

### Step 6: Feedback

Provide immediate feedback to the user:
- Confirm value of this interaction: "This time you deepened {knowledge point}, with {N} new nodes added to the graph."
- If cross-domain associations were found, notify immediately
- Gently point out ambiguities with severity ≥ moderate
- If Deposits were created, inform the user

## Output

- Graph change log (added/updated nodes and edges)
- session_memory entry
- Deposit files (if any)
- Feedback text
