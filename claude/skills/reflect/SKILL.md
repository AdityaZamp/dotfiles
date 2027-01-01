---
name: reflect
description: >-
  Reflect on the conversation and update the brain. Use when wrapping up, after mistakes
  or corrections, or when significant codebase knowledge was gained. Triggers: "reflect".
---

# Reflect

Review the conversation and persist learnings — to `~/brain/` or the project's auto-memory. Save new notes and additions without asking, then show the summary.

## Process

1. **Read `~/brain/index.md`** to understand what notes already exist
2. **Scan the conversation** for:
   - Mistakes made and corrections received
   - User preferences and workflow patterns
   - Codebase knowledge gained (architecture, gotchas, patterns)
   - Tool/library quirks discovered
   - Decisions made and their rationale
   - Friction in skill execution, orchestration, or delegation
   - Repeated manual steps that could be automated or encoded
3. **Skip** anything trivial or already captured in existing brain files
4. **Route each learning** to the right destination (see Routing below)
5. **Update `~/brain/index.md`** if any brain files were added or removed

## Routing

Not everything belongs in the brain. Route each learning to where it will have the most impact.

### Structural enforcement check

Before routing a learning to `~/brain/`, ask: can this be a lint rule, script, metadata flag, or runtime check? If yes, save the note now and file the mechanism as a todo (see Backlog items), so it gets built. The note can go once it exists. See `~/brain/principles/encode-lessons-in-structure.md`.

### Brain files (`~/brain/`)

Principles, preferences and gotchas that hold across repos. A fact about one repo goes to that project's auto-memory instead, and never to both. Use the `brain` skill for writing conventions.

- One topic per file. File name = topic slug.
- Group in directories with index files using `[[wikilinks]]`.
- No inlined content in index files.

### Lessons about a skill

Save a learning about how a skill works as a note too, `~/brain/workflow/skill-<name>.md`, or in the project's auto-memory when the skill belongs to one repo. Edit a rule or skill only when its current text is wrong, because rules win over notes. Those files live in my **public** dotfiles repo, so show me the wording first and keep company, customer and project details out of it.

### Backlog items

Follow-up work that can't be done during reflection — bugs, non-trivial rewrites, tooling gaps. File as a todo or backlog item.

## Summary

```
## Reflect Summary
- Saved: [notes and memories created/updated, one-line each]
- Needs your yes: [deletions, merges, corrections, wrong rules or skills, one-line each]
- Structural: [rules/scripts/checks suggested]
- Todos: [follow-up items filed]
```
