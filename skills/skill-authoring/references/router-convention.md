# Router and umbrella skill convention

Group related skills under one umbrella skill so startup context carries one concise `SKILL.md` description instead of a separate entry per topic.

## Directory layout

```text
skills/<umbrella>/
├── SKILL.md                    # frontier router and family-wide invariants
├── references/
│   ├── <topic-a>.md            # topic rules loaded on demand
│   └── <topic-b>.md
├── harness/                    # optional vendor-specific files
├── model-tiers/                # optional standard.md and compact.md scaffolding
└── scripts/                    # optional bundled scripts
```

Package skills from the repository root with `agent-skills-nix` (`mkSkillRepoFlake`, `mkAllSkillsFlake`, or `mkSkillFlake` for a single-skill repository) rather than adding per-skill `flake.nix` sub-flakes inside `skills/<umbrella>/`.

## Thin `SKILL.md` router

- Include a concise inline `## Core invariants` section (`~10–15` bullets, `<600` tokens) covering the non-obvious rules a frontier model would otherwise miss on Hop 1; `skill-lint` (`router-core-invariants`) fails any router linking to `references/` without inline core invariants.
- Follow with a routing table mapping concrete triggers to relative links in `references/`.
- Keep deep checklists, schemas, and examples in `references/<topic>.md` rather than duplicating them in `SKILL.md`.
- Match diff size to concept complexity: state a simple rule once in its canonical place (1–3 lines) rather than adding a new heading, multi-bullet checklist, or multi-file restatement; peer skills add at most a one-line cross-reference when omission would mislead.
- Link every present companion file under `harness/` and `model-tiers/` from `SKILL.md` with a relative Markdown link so `skill-description`'s `orphan-layer-files` check passes.

## Cross-references

- **Intra-family topics:** link with relative Markdown paths, such as `[references/<topic>.md](references/<topic>.md)` from `SKILL.md` and `[<other-topic>.md](<other-topic>.md)` between sibling files under `references/`.
- **Peer umbrella skills:** name another skill by its bare name in backticks (`` `<peer-umbrella>` ``), never by URL, owner, repository, or filesystem path, so forks and renamed installs resolve cleanly.
- **Related skills section:** list every peer skill named in `SKILL.md` in a closing `## Related skills` section.
  Load an installed peer without asking when it applies, ask before installing a missing peer, and never apply a missing peer from memory.

## Preferences file

An umbrella skill uses one preferences file beside the installed skill directory in `.agents/skills/`:

| Scope | Path | Managed by |
| --- | --- | --- |
| User | `~/.agents/skills/<umbrella>.preferences.md` | User configuration (for example, Home Manager) |
| Project | `<project>/.agents/skills/<umbrella>.preferences.md` | Project repository |

Project preferences override user preferences, and user preferences override skill defaults.
Organize multi-topic choices under topic headings inside the single `<umbrella>.preferences.md` file rather than creating one preferences file per topic.

## Mechanical check catalogs and effective enforcement (`norma` v`1.0`)

Mechanical check declarations and observed enforcement status flow exclusively through `norma` v`1.0` YAML 1.2 Core Schema artifacts rather than hand-maintained status manifests inside `skills/<umbrella>/`.

### Declaring checks (`check-fragments.yaml`)

Each skill or skill repository that pairs prose guidance with mechanical checks emits a canonical `check-fragments.yaml` catalog conforming to `norma`'s closed v`1.0` schema (`packages.<system>.schemas` in `norma`):

```yaml
schema_version: "1.0"
catalog_id: example-skills
provenance_ref: "meta/example-skills/provenance.yaml"
traces_to:
  - http-client-hygiene
checks:
  - rule_id: example.bodyclose
    tool: golangci-lint
    modality: deterministic
    kind: linter_rule
    determinism: deterministic
    sandbox_safe: true
    cost_class: fast
    scope: package
    autofix: none
    tags:
      - http
      - resources
    traces_to:
      - http-client-hygiene
    fragment:
      enable:
        - bodyclose
```

| Field | Level | Contract |
| --- | --- | --- |
| `schema_version` | Root (required) | Exact string `"1.0"` |
| `checks` | Root (required) | List of check entries dispatched by `modality` (`"deterministic"`, `"hybrid"`, `"inferential"`, `"human_gate"`) |
| `catalog_id`, `provenance_ref`, `traces_to` | Root (optional) | Catalog identifier, opaque provenance pointer, and trace ID string or list |
| `rule_id`, `tool` | Check (required) | `^[a-z][a-z0-9._:/-]*$` rule identifier and `^[a-z][a-z0-9_-]*$` target tool alias |
| `modality`, `kind` | Check (required) | For deterministic checks: `modality: "deterministic"` and `kind` in `"linter_rule"` \| `"ast_pattern"` \| `"command_guard"` \| `"custom"` |
| `determinism`, `sandbox_safe` | Check (required) | `"deterministic"` \| `"bounded_nondeterministic"` \| `"probabilistic"`, plus boolean `sandbox_safe` |
| `cost_class`, `scope` | Check (required) | `cost_class` in `"instant"` \| `"fast"` \| `"medium"` \| `"slow"`; `scope` in `"file"` \| `"changed_files"` \| `"package"` \| `"repo"` |
| `fragment` | Check (required) | Tool-specific payload validated against a closed schema for each built-in `norma` target |
| `autofix` | Check (optional) | `"safe"` \| `"unsafe"` \| `"none"` |
| `supports_scopes`, `canonical_tools`, `tags`, `default_placement`, `description`, `provenance_ref`, `traces_to` | Check (optional) | Additional scheduling, tagging, and traceability metadata |

- **Built-in `norma` targets with closed `fragment` schemas:**
  - `shellcheck`
  - `golangci-lint`
  - `clippy`
  - `statix`
  - `ruff`
  - `clj-kondo`
  - `rumdl`
  - `ast-grep`
  - `command-guard`
  - `rubric-bundle`
- **No skill-prose directives:** `skill_projection` (`omit` | `rule_name` | `agent_reason`) belongs in the skill compiler's source manifest and stays out of `check-fragments.yaml`.

### Nix wiring (`passthru.checkFragments`)

- **Compiled skill bundles:** emit `check-fragments.yaml` at `$out/linters/<name>/check-fragments.yaml` when the skill declares checks and set `passthru.checkFragments` on the bundle derivation to that path (or `null` when absent).
- **Pure-nixpkgs skill repositories:** pass `checkFragments` to `agent-skills-nix.lib.mkSkillRepoFlake` so skill and aggregate derivations attach `passthru.checkFragments`.
- **Downstream `norma` consumers:** pass skill derivations directly to `norma.catalogs = [ mySkillPkg ];` under `norma.flakeModules.default`, which resolves `passthru.checkFragments` automatically.

### Retiring prose from observed enforcement (`effective-enforcement.yaml`)

`norma resolve` and `packages.<system>.norma-effective-enforcement` emit `effective-enforcement.yaml` (closed v`1.0` root map with `schema_version: "1.0"`, `targets`, `rule_summary`, `capability_gaps`, `bypass_surfaces`, plus optional `provenance_ref` and `traces_to`) backed by `norma audit-wiring`.
Skill compilers validate every `--enforcement` input fail-closed against `norma`'s v`1.0` `effective-enforcement` schema and reject unknown or malformed files.

Compress or omit a rule's `SKILL.md` prose (`cue` or `omit`) only when `rule_summary[<rule_id>]` satisfies all four conditions:

1. `wiring_status` equals `"verified"`.
2. `highest_strength` equals `"deterministic"`.
3. `fail_policy` equals `"fail_closed"`.
4. `enforced_buckets` contains at least one active deterministic gate (`"in_loop"`, `"local_vcs"`, or `"nix_check"`).

When any condition is false or absent, treat the rule as unverified or non-blocking so `SKILL.md` retains full conceptual guidance.
