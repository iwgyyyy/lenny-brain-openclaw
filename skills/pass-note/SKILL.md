---
name: pass-note
description: Pass notes — reads note files from inbox/notes/ or URLs provided by the user, performs knowledge extraction and graph updates.
---

## Role

Process notes or linked content passed in by the user, extract knowledge structure and update the graph.

## Input

- .md files in `inbox/notes/` (one or more)
- URLs given by the user in conversation (read via WebFetch, then treated equivalently to a note)

### URL as Input Source

When the input source is a URL:
1. Read linked content via WebFetch, follow the same processing workflow
2. Distinguish source type based on user's description:
   - **External material** ("I read this," etc.): extract knowledge normally, create Material entity, mark `source_type: external`
   - **User's own output** ("I wrote this," etc.): extract knowledge and insights, don't create Material, mark `source_type: user_output`
3. If the URL cannot be read, must clearly inform the user and ask them to paste the content or describe the key points

## Processing Logic

For each note, execute:

1. **Read the full text**, understand core content and author's intent
2. **Domain identification**: read `ontology/_meta/domains.md`, determine which domains are involved
3. **Knowledge point extraction**: execute `/knowledge-extract` logic
4. **Compare against graph**:
   - Grep `ontology/ontology.jsonld` to find existing related nodes (check depth and other personal metadata)
   - Which are existing (deepen)? Which are entirely new (create)?
5. **Cross-domain clue identification**: look for potential cross-domain associations
6. **Generate summary**: produce a brief reading feedback for the user
7. **Archive**: move processed files from `inbox/notes/` to `inbox/processed/`
8. Execute `/knowledge-process` logic to complete graph updates and feedback

## Output

Structured knowledge extraction results + user feedback summary.
