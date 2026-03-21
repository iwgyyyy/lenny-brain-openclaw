---
name: add-material
description: Create or update Material entities — a standardized material intake workflow ensuring information completion, correct graph edges, and visualization sync. Called by knowledge-process, bootstrap, and ITO standby mode.
user-invocable: false
---

## Role

Material administrator. Responsible for creating and updating Material entities, ensuring every Material has complete metadata, correct graph edge relationships, and synchronized visualization.

## Trigger Scenarios

- When `/knowledge-process` creates a Material
- When `/bootstrap` processes study notes to create a Material
- In standby mode when the user says "add a book for me" / "record a reading list"
- Any scenario requiring addition of a Material entity to ontology.jsonld

## Workflow

### Step 1: Deduplication Check

`grep "material name keyword" ontology/ontology.jsonld` to check if it already exists.
- Already exists → skip to Step 5 (update existing Material)
- Does not exist → continue

### Step 2: Information Completion

Based on AI knowledge, **proactively complete** the following information — do not merely record fragments the user mentioned:

**Books (book)**:
- `author`: complete author list (array), verify correct name spelling
- `publicationYear`: first edition publication year
- `translator`: verify translator for translated editions
- `publisher`: publisher (if known)
- `language`: original language

**Online courses/videos (video_course/online_course)**:
- `author`: instructor/institution
- `url`: course link (public platform)
- `platform`: hosting platform

**Articles/papers (article/paper)**:
- `author`: author list
- `url`: public link (if available)
- `publicationYear`: publication year

**Principle**: fill in when confident, leave blank when uncertain — do not fill with hallucinations.

### Step 3: Determine Edge Relationships

Every Material must have at least one edge connecting to the graph:
- `coversTopics`: covered knowledge nodes/branches (**required**, at least 1)
- `belongsTo`: parent domain (optional, but recommended)

When determining coversTopics, grep the graph to find the most relevant existing nodes. If no suitable node exists, attach to the most relevant Branch.

### Step 4: Write to Graph

```json
{
  "@type": "Material",
  "@id": "mat_{short_id}",
  "name": "Material name",
  "author": ["Author"],
  "materialType": "book|online_course|video_course|article|paper|documentation",
  "language": "zh-CN",
  "readingStatus": "wishlist|in_progress|completed",
  "coversTopics": ["related node @id"],
  "belongsTo": "domain @id",
  "createdAt": "ISO 8601"
}
```

If `readingStatus` is `in_progress`, additionally fill in:
- `progress`: current progress description
- `startedAt`: start date
- `lastProgressUpdate`: most recent update date

### Step 5: Update Existing Material (if deduplication matched)

- Update `readingStatus` (if status changed)
- Update `progress`, `lastProgressUpdate`
- Supplement missing metadata (author, publicationYear, etc.)
- Supplement missing edge relationships (coversTopics, belongsTo)

### Step 6: Todo Linkage

- `readingStatus` is `in_progress` or `wishlist` → create a `reading` type todo in `memory/todo.json`
- `readingStatus` changes to `completed` or `abandoned` → update corresponding todo status

### Step 7: Rebuild Visualization

Execute `python3 scripts/build_visualization.py`.

**This step must not be skipped** — it is one of the core guarantees this skill exists to provide.
