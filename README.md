# skill-authoring-skills

[Agent Skills](https://www.anthropic.com/engineering/agent-skills) for writing agent skills and subagent briefs, packaged as a Nix flake with `agent-skills-nix`.
Skills live under `skills/`, led by the `skill-authoring` umbrella skill (with any standalone skills prefixed `skill-authoring-`).

## Skills

| Skill | What it does |
| --- | --- |
| [`skill-authoring`](skills/skill-authoring/SKILL.md) | Umbrella skill for authoring agent skills and subagent briefs: router/umbrella layouts with `references/`, `norma` v`1.0` check catalogs (`check-fragments.yaml`) and effective enforcement (`effective-enforcement.yaml`), startup description budgets, harness-specific (`harness/`) and conditional splits, and `frontier`-first writing with `model-tiers/{standard,compact}.md` scaffolding. |

## Installing from another flake

```nix
inputs.skill-authoring-skills = {
  url = "github:nhooey/skill-authoring-skills";
  inputs = {
    nixpkgs.follows = "nixpkgs";
    flake-parts.follows = "flake-parts";
    systems.follows = "systems";
    agent-skills-nix.follows = "agent-skills-nix";
  };
};
```

- `packages.<system>.default` and `packages.<system>.agent-skills-nhooey-skill-authoring-all` expose the aggregate skill bundle.
- `packages.<system>.agent-skill-nhooey-skill-authoring` exposes the `skill-authoring` skill package individually.

## Development

- `nix develop` enters the dev shell (`menu` lists `check`, `fmt`, `trigger-evals-tests`, and `update-flake`).
- `nix run github:nhooey/agent-skills-nix#reconcile` reconciles the project AI skills declared in `.agents/skills.yaml` into `.agents/skills/`.
- `nix flake check` builds every skill package and runs all checks (trigger evaluations, plan graph validation, `agent-skills-nix` mechanical checks, and `treefmt`).
- `nix fmt` formats Nix, Python, YAML, and Markdown files with treefmt.

## License

Apache 2.0; see [LICENSE](LICENSE).
