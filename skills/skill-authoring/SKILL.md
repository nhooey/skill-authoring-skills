---
name: skill-authoring
description: Load when authoring, editing, or restructuring agent skills, subagent briefs, or skill collections.
---

# Skill authoring

Conventions for structuring, sizing, and writing agent skills and subagent briefs.

## Core invariants

- State each rule once as current state, proportional to its complexity (1–3 lines in one canonical file for a simple rule; never mirror general rules into `harness/<vendor>.md`), with one sentence per line in Markdown and no history notes.
- Write `SKILL.md` as the `frontier` projection for frontier-capability models: keep non-obvious local invariants, commands, schemas, and gotchas, and isolate optional smaller-model scaffolding under `model-tiers/{standard,compact}.md`.
- Keep `SKILL.md` harness-neutral and its frontmatter `description` single-line, trigger-focused with negative scope boundaries, and within 10–15 words (hard cap 20 words and 150 characters).
- Group multi-topic skill families under one umbrella `SKILL.md` that includes a concise inline `## Core invariants` section (`~10–15` bullets, `<600` tokens) and routes to topic files in `references/`.
- Declare mechanical checks in `norma` v`1.0` `check-fragments.yaml` exposed through Nix `passthru.checkFragments`, and compress or retire `SKILL.md` prose only when `norma`'s `effective-enforcement.yaml` proves a rule is `verified`, `deterministic`, `fail_closed`, and active in `in_loop`, `local_vcs`, or `nix_check`.

## Routing

| When you are… | Read |
| --- | --- |
| Structuring an umbrella skill, routing table, cross-references, preferences, or `norma` check catalogs and effective enforcement | [references/router-convention.md](references/router-convention.md) |
| Writing or trimming a `SKILL.md` frontmatter `description` or Nix and README descriptions | [references/description-budget.md](references/description-budget.md) |
| Separating harness-specific tool names, hooks, `!cat` expansions, or conditional branches | [references/harness-split-convention.md](references/harness-split-convention.md) |
| Writing `frontier` `SKILL.md` prose, adding `model-tiers/{standard,compact}.md` scaffolding, or packaging compiled skill bundles | [references/capability-tier-convention.md](references/capability-tier-convention.md) |
