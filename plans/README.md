# Plans

Active multi-step plans for `skill-authoring-skills` live under `plans/` as domain-first Markdown graphs.
When the `plans` CLI is available on `PATH`, run `plans status` for rollups and `plans ready` for unblocked work waves.

## Active plans

| Plan | Kind | Essence |
| --- | --- | --- |
| [Bundled scripts fail loudly](bundled-scripts-fail-loudly/_0-overview.md) | Reliability hardening | Author a skill requiring every bundled script under `scripts/` to check required tools up front and exit on its first error, then sweep all skill repositories against those rules. |

## Boundaries & cross-plan order

- **Bundled scripts fail loudly:** Owns the fail-fast scripting standard for bundled skill `scripts/` directories and the follow-up repository audit; skill citation tooling and trigger evaluation checks remain outside its scope.
