# Harness-specific and conditional separation

Keep `SKILL.md` and `references/` harness-neutral so every agent reads only the rules that apply to its own environment and task.

## Harness-specific files (`harness/<harness>.md`)

Move harness-specific details out of `SKILL.md` into `harness/<harness>.md`:

- Harness-specific tool names (for example, `AskUserQuestion` vs. `ask_question`, or `Read`/`Edit` vs. `read_file`/`edit_file`).
- Hook mechanics, harness environment variables (`${CLAUDE_SKILL_DIR}`, `${CLAUDE_PROJECT_DIR}`, `CLAUDE_ENV_FILE`), and `!cat` command expansions.
- Vendor-specific workarounds, sandbox behavior, and UI affordances.

Leave `harness/<harness>.md` untouched for general, harness-agnostic workflow policies; edit a harness file only when a change introduces a vendor-specific tool name, flag, hook, env var, or bug workaround.

Use canonical vendor names for filenames under `harness/`:

| Vendor | File |
| --- | --- |
| Claude Code | `harness/claude-code.md` |
| Antigravity | `harness/antigravity.md` |
| Codex | `harness/codex.md` |
| OpenCode | `harness/opencode.md` |

Avoid ad-hoc aliases such as `claude.md`, `agy.md`, or `openai.md`.
In `SKILL.md`, state once that the agent loads `harness/<vendor>.md` for its active harness when present, and link each present `harness/<vendor>.md` file with a relative Markdown link so `skill-description`'s `orphan-layer-files` check passes.

## Conditional branches (`references/<condition>.md`)

Put branching that depends on the task, operating system, language, or repository layout—not the agent harness—into `references/<condition>.md` (for example, `references/macos.md`, `references/python.md`, or `references/monorepo.md`).
Route to a conditional file from `SKILL.md`'s routing table only when that condition holds.

## Nix packaging

`agent-skills-nix` (`mkSkillFlake`, `mkAllSkillsFlake`, and `mkSkillRepoFlake`) ships `SKILL.md`, `preferences.defaults.md`, `references/`, `scripts/`, `harness/`, and `model-tiers/` by default.
Pass `extraDirs = [ "harness" ]` (or `[ "harness" "model-tiers" ]`) only when pinning an older `agent-skills-nix` revision, and use `extraDirs` for additional custom top-level directories.
