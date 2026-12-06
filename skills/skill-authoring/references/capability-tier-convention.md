# Model capability-tier and era convention

Skills default to frontier-capability models and isolate optional scaffolding for smaller or earlier-era models under `model-tiers/`.

## Frontier-first core (`SKILL.md` and `references/`)

Write `SKILL.md`, `references/`, and subagent briefs for a frontier-capability model (for example, Google's Neon model):

- State each rule once.
- Keep non-obvious local invariants, repository commands, flags, schemas, paths, and genuine gotchas.
- Omit boilerplate, generic checklists, rationale, and examples a frontier model derives on the fly.
- Avoid pinning rules to specific model version numbers so rules stay timeless as models advance.

## Optional capability tiers (`model-tiers/`)

When smaller or earlier-era models also run the skill, place their scaffolding under `model-tiers/` instead of expanding `SKILL.md`:

| File | Audience | Contents |
| --- | --- | --- |
| `model-tiers/standard.md` | Mid-tier models | Checklists, explicit decision trees, and verification steps |
| `model-tiers/compact.md` | Smaller or earlier-era models | Worked examples, step-by-step templates, and explicit guardrails |

## Retirement metadata header

Each `model-tiers/*.md` file may open with an optional metadata header recording `tier:` and `min-era:` so maintainers can retire scaffolding as baseline models advance.

YAML frontmatter form:

```yaml
---
tier: standard
min-era: 2025-q4
---
```

HTML comment form (when a tool expects frontmatter only in `SKILL.md`):

```markdown
<!-- tier: compact; min-era: 2025-q2 -->
```

- `tier:` is `standard` or `compact`.
- `min-era:` names the oldest model era (`YYYY-qN` or `YYYY-MM`) that still benefits from the file; delete the file once deployed baseline models surpass that era.

## Opt-in loading and Nix packaging

- **Frontier models:** ignore `model-tiers/` by default and load `model-tiers/*.md` only when explicitly instructed.
- **Smaller-model subagents:** opt in by naming `model-tiers/standard.md` or `model-tiers/compact.md` in the subagent brief alongside `SKILL.md`.
- **Nix skill sets and harness profiles:** opt in by bundling or injecting the matching tier file for non-frontier profiles, and pass `extraDirs = [ "model-tiers" ]` (or `[ "harness" "model-tiers" ]`) to `mkSkillFlake` and `mkAllSkillsFlake` so `model-tiers/` is shipped.
