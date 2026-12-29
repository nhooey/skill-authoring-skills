# Model capability-tier and era convention

Skills default to the `frontier` tier in `SKILL.md` and isolate optional scaffolding for smaller or earlier-era models under `model-tiers/`.

## Canonical capability tiers and profiles

Use four canonical tier names across hand-authored skills and compiled skill bundles:

| Tier | Artifact path | Audience | Contents |
| --- | --- | --- | --- |
| `frontier` | `SKILL.md` (and `references/`) | Frontier-capability models | Non-obvious local invariants, commands, schemas, paths, and gotchas |
| `standard` | `model-tiers/standard.md` | Mid-tier models | Checklists, explicit decision trees, and verification steps |
| `compact` | `model-tiers/compact.md` | Smaller or earlier-era models | Worked examples, step-by-step templates, and explicit guardrails |
| `complete` | `meta/<name>/handbook.md` | Human readers (compiled bundles) | Full rationale, citations, and reference handbook outside agent startup context |

## Frontier-first core (`SKILL.md` and `references/`)

Write `SKILL.md`, `references/`, and subagent briefs for a frontier-capability model:

- State each rule once.
- Keep non-obvious local invariants, repository commands, flags, schemas, paths, and genuine gotchas.
- Omit boilerplate, generic checklists, rationale, and examples a frontier model derives on the fly.
- Avoid pinning rules to specific model version numbers or model codenames so rules stay timeless as models advance.

## Optional capability tiers (`model-tiers/`)

When smaller or earlier-era models also run the skill, place their scaffolding under `model-tiers/standard.md` and `model-tiers/compact.md` instead of expanding `SKILL.md`.
Link every present `model-tiers/*.md` file from `SKILL.md` with a relative Markdown link so `skill-description`'s `orphan-layer-files` check passes.

## Tier and retirement metadata header

Each `model-tiers/*.md` file opens with a metadata header recording `tier:` and an optional `min-era:` retirement marker so maintainers can delete scaffolding once deployed baseline models surpass that era.

HTML comment form (emitted by compiled skill bundles and safe when tools expect frontmatter only in `SKILL.md`):

```markdown
<!-- tier: standard -->
```

```markdown
<!-- tier: compact; min-era: 2025-q2 -->
```

YAML frontmatter form (for hand-authored tier companions):

```yaml
---
tier: standard
min-era: 2025-q4
---
```

- **`tier`:** `standard` or `compact`.
- **`min-era`:** oldest model era (`YYYY-qN` or `YYYY-MM`) that still benefits from the file.

## Compiled skill bundle layout and Nix packaging

Compiled skill bundles emit a single harness-discoverable tree so Claude Code, Antigravity, Codex, OpenCode, and `agent-skills-nix` load `SKILL.md` directly without profile-directory indirection:

```text
$out/
├── skills/<name>/
│   ├── SKILL.md                    # always the `frontier` projection
│   └── model-tiers/                # emitted when building all tiers
│       ├── standard.md             # `<!-- tier: standard -->`
│       └── compact.md              # `<!-- tier: compact -->`
├── meta/<name>/
│   ├── rationale.md
│   ├── provenance.yaml
│   └── handbook.md                 # human-facing `complete` projection
└── linters/<name>/
    └── check-fragments.yaml        # `norma` v`1.0` catalog when checks exist
```

- **Frontier models:** load `SKILL.md` directly and ignore `model-tiers/` unless explicitly instructed.
- **Smaller-model subagents:** opt in by naming `model-tiers/standard.md` or `model-tiers/compact.md` in the subagent brief alongside `SKILL.md`.
- **Nix installation (`agent-skills-nix`):** `mkSkillFlake`, `mkAllSkillsFlake`, and `mkSkillRepoFlake` ship `SKILL.md`, `preferences.defaults.md`, `references/`, `scripts/`, `harness/`, and `model-tiers/` by default; pass `extraDirs = [ "model-tiers" ]` (or `[ "harness" "model-tiers" ]`) only when pinning an older `agent-skills-nix` revision or adding custom directories.
- **Check catalog passthru (`passthru.checkFragments`):** compiled bundles attach `passthru.checkFragments` pointing to `$out/linters/<name>/check-fragments.yaml` (or `null` when absent), and `mkSkillRepoFlake` exposes `checkFragments` through `passthru.checkFragments` so `norma.catalogs = [ mySkillPkg ];` consumes skill checks directly.
