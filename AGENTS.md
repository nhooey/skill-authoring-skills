# skill-authoring-skills

Agent skills for writing agent skills, packaged as a Nix flake.
Skills live under `skills/`, led by the `skill-authoring` umbrella skill (with any standalone skills prefixed `skill-authoring-`).

## Build and test

- `nix develop` enters the dev shell (`menu` lists `check`, `fmt`, `trigger-evals-tests`, and `update-flake`).
- `nix run github:nhooey/agent-skills-nix#reconcile` reconciles the project AI skills declared in `.agents/skills.yaml` into `.agents/skills/`.
- `nix flake check` builds every skill package and runs all checks (trigger evaluations, plan graph validation, `agent-skills-nix` mechanical checks, and `treefmt`).
- `trigger-evals-tests` runs `tests/unit/test_trigger_evals.py` directly.
- `nix fmt` formats with treefmt.
