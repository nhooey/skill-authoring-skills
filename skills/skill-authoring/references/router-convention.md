# Router and umbrella skill convention

Group related skills under one umbrella skill so startup context carries one concise `SKILL.md` description instead of a separate entry per topic.

## Directory layout

```text
skills/<umbrella>/
├── SKILL.md                    # thin router and family-wide invariants
├── flake.nix                   # Nix skill package with rich description
├── references/
│   ├── <topic-a>.md            # topic rules loaded on demand
│   └── <topic-b>.md
├── harness/                    # optional vendor-specific files
├── model-tiers/                      # optional capability-tier scaffolding
├── scripts/                    # optional bundled scripts
└── enforcement.json            # optional multi-topic enforcement manifest
```

## Thin `SKILL.md` router

- Open with family-wide invariants that hold across every topic.
- Follow with a two-column routing table mapping concrete triggers to relative links in `references/`.
- Keep topic rules, schemas, and examples in `references/<topic>.md` rather than duplicating them in `SKILL.md`.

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

## Multi-topic `enforcement.json` manifest

An optional `enforcement.json` at the skill root records which topics are enforced mechanically by linters, Nix checks, formatters, or hooks, and which still rely on prose.

```json
{
  "umbrella": "<umbrella>",
  "topics": {
    "<topic>": {
      "status": "prose | partial | enforced",
      "checks": ["<check-name-or-command>"],
      "notes": "<optional invariant not covered by the check>"
    }
  }
}
```

- `prose`: no deterministic check enforces the topic.
- `partial`: deterministic checks cover part of the topic, and prose remains needed for the rest.
- `enforced`: deterministic checks cover the topic completely, so its standalone startup `SKILL.md` entry is retired and any remaining documentation lives in the check or `README.md`.
