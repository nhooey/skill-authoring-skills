---
state: proposed
needs: [bundled-scripts-fail-loudly-skill]
---

# Bundled scripts fail loudly

Ensure every script shipped in a skill's `scripts/` folder, in every skill repository, stops on its first problem with one clear line on stderr and a non-zero exit instead of carrying on and burying the root cause in pages of repeated errors.
An agent reading the output, through Bash, Monitor, or anything else, sees the problem on the first event.

| Before | After |
| --- | --- |
| Bundled scripts do not consistently check for required external tools up front | With one required tool removed from `PATH`, the script prints one line naming the missing tools and exits `127` before doing any work |
| Failing commands, failing pipe stages, and unset variables can carry on and bury the root cause | A failing command, a failing stage inside a pipe, and an unset variable each stop the script with a non-zero exit |
| `\|\| true` or `2>/dev/null` can hide an error the agent needs | No `\|\| true` or `2>/dev/null` hides an error the agent needs; any that stays hides a named, expected message |

**Scope:** Reliability hardening · Targets `skill-authoring-skills` and bundled `scripts/` folders across every skill repository · Constraint: fail fast with exit `127` on missing `PATH` tools and zero hidden actionable failures.

## Desired state

Every script shipped in a skill's `scripts/` folder, in every skill repository, stops on its first problem with one clear line on stderr and a non-zero exit, instead of carrying on and burying the cause in pages of repeated errors.
An agent reading the output, through Bash, Monitor, or anything else, sees the problem on the first event.

- **Missing tool:** with one required tool removed from `PATH`, the script prints one line naming the missing tools and exits `127`, before doing any work.
- **Failing step:** a failing command, a failing stage inside a pipe, and an unset variable each stop the script with a non-zero exit.
- **No hidden failures:** no `|| true` or `2>/dev/null` hides an error the agent needs; any that stays hides a named, expected message.
- **Every repository:** the rules hold for the bundled scripts of every skill repository, checked by a sweep once the skill exists.

### Check

- Smoke-testing example scripts with a required tool hidden from `PATH` exits `127` with one line on stderr naming the missing tools.
- Example scripts fail immediately with a non-zero exit on a failing command, a failing pipeline stage, or an unset variable during `nix flake check`.
- A follow-up sweep confirms the rules hold for every skill repository's `scripts/` directory.

## Scope boundaries

### Non-Goals

- **General script refactoring unrelated to fail-fast error handling:** owned by each skill repository's normal maintenance.
- **Installing missing external tools automatically:** out of scope; bundled scripts report missing tools on stderr and exit `127` without mutating the environment.

### Rabbit Holes

> [!WARNING]
>
> Do not use blanket `|| true` or `2>/dev/null` to ignore probe failures; isolate only a single deliberate probe (such as `probe || status=$?`) so unexpected errors still abort immediately.
> Do not list shell builtins in `require_tools`, and avoid `if ! cmd; then exit $?; fi`, which exits `0` because `$?` captures the negation's status.

## Architecture and domains

| Failure mode | Required behavior |
| --- | --- |
| Missing external command on `PATH` | Print one stderr line naming every missing tool and exit `127` before doing any work |
| Failing command, pipe stage, or unset variable | Stop immediately with a non-zero exit (`set -euo pipefail` in Bash or the language equivalent) |
| Deliberate expected probe | Guard only the single probe explicitly and keep stderr visible for unexpected failures |

| Deliverable | Owns | Node |
| --- | --- | --- |
| Fail-fast skill and checks | Authoring the skill rules, anti-patterns checklist, example smoke tests, and follow-up repository sweep | [Skill for bundled scripts failing fast](bundled-scripts-fail-loudly-skill.md) |
