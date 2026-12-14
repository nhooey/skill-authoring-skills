---
name: skill-authoring
description: Load when authoring, editing, or restructuring agent skills, subagent briefs, or skill collections.
---

# Skill authoring

Conventions for structuring, sizing, and writing agent skills and subagent briefs.

## Core invariants

- State each rule once as current state, with one sentence per line in Markdown and no history notes.
- Write `SKILL.md` for a frontier-capability model: keep non-obvious local invariants, commands, schemas, and gotchas, and omit boilerplate a frontier model derives.
- Keep `SKILL.md` harness-neutral and its frontmatter `description` single-line, trigger-focused with negative scope boundaries, and within 10–15 words (hard cap 20 words and 150 characters).
- Group multi-topic skill families under one umbrella `SKILL.md` that includes a concise inline `## Core invariants` section (`~10–15` bullets, `<600` tokens) and routes to topic files in `references/`.
- Retire standalone startup `SKILL.md` prose once a deterministic check enforces the rule.

## Routing

| When you are… | Read |
| --- | --- |
| Structuring an umbrella skill, routing table, cross-references, preferences, or `enforcement.json` | [references/router-convention.md](references/router-convention.md) |
| Writing or trimming a `SKILL.md` frontmatter `description` or Nix and README descriptions | [references/description-budget.md](references/description-budget.md) |
| Separating harness-specific tool names, hooks, `!cat` expansions, or conditional branches | [references/harness-split-convention.md](references/harness-split-convention.md) |
| Writing for frontier models or adding optional `model-tiers/` scaffolding for smaller or earlier-era models | [references/capability-tier-convention.md](references/capability-tier-convention.md) |
