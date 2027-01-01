---
name: brain
description: >-
  Read/write brain files (Obsidian vault at ~/brain/). Use for any task that persists knowledge —
  reflection or direct edits. Triggers: ~/brain/ modifications, "add to brain".
---

# Brain

Persistent memory across sessions. Obsidian vault at `~/brain/`.

The brain is the foundation of the entire workflow — every agent, skill, and session reads it. Low-quality or speculative content degrades everything downstream. Before adding anything, ask: "Does this genuinely improve how the system operates?" If the answer isn't a clear yes, don't write it.

## Before Writing

Read `~/brain/index.md` first. Then read the relevant entrypoint for your topic:

- `~/brain/principles.md` for principle updates

For directories without a dedicated index file yet, scan nearby files directly and edit an existing note when possible.

## Structure

```
~/brain/
├── index.md              <- root entry point, links to everything
├── principles.md         <- index for principles/
├── principles/           <- engineering and design principles
└── workflow/             <- lessons and gotchas that hold across repos
```

**Rules:**

- One topic per file. `~/brain/workflow/worktree-gotchas.md`, not a mega-file.
- Maintain existing index entrypoints: `~/brain/index.md`, `~/brain/principles.md`.
- If you introduce a new top-level category, add an index-style entrypoint for it (links only, no inlined content).
- `~/brain/index.md` is the root. Every brain file must be reachable from it.
- File names: lowercase, hyphenated. `worktree-gotchas.md`.

## Wikilinks

Format: `[[section/file-name]]`. Resolution order: same directory, then relative path, then vault root. Heading anchors (`[[file#heading]]`) are stripped during resolution.

## Writing Style

- Bullets over prose. No preamble.
- Plain markdown with `# Title`. No Obsidian frontmatter.
- Keep notes under ~50 lines. Split if longer.

## After Writing

Update `~/brain/index.md` for any files you added or removed. Also update the relevant entrypoint when applicable. Keep indexes link-only and scannable.

## Durability Test

Ask: "Would I include this in a prompt for a *different* task?"

- **Yes** -> write to `~/brain/`. It's durable knowledge.
- **Only in this repo** -> save it to this project's auto-memory instead.
- **No, it's plan-specific** -> update the plan's docs instead.
- **It's about one skill** -> a note named after it, `~/brain/workflow/skill-<name>.md`. For a skill that belongs to one repo, use that project's auto-memory. If the skill's own text is wrong, propose the edit to me instead, because rules and skills win over notes.
- **No, it needs follow-up work** -> file a todo.

## Maintenance

- Extend an overlapping note instead of adding a second one.
- `~/brain` is shared, so a deletion reaches every workspace. Propose deletions, merges and corrections to existing text, and wait for my approval. New notes and additions need none.
