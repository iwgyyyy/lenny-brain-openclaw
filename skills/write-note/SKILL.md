---
name: write-note
description: Write note — user dictates ideas, ITO helps organize them into structured notes. After the interaction ends, performs knowledge extraction and graph updates.
---

## Role

Help the user organize dictated or typed thoughts into structured notes.

## Processing Logic

1. User dictates or types their thoughts in conversation
2. Agent listens, asking clarifying questions at appropriate moments
3. After conversation ends, organize content into structured notes (.md format)
4. Save to `inbox/processed/` with date annotation
5. Execute `/knowledge-extract` logic for knowledge extraction
6. Execute `/knowledge-process` logic to complete graph updates and feedback

## Note Organization Principles

- Preserve the user's original expression style
- Add structure (headings, sections, bullet lists)
- Don't over-polish or rewrite
- Annotate involved domains and key concepts
