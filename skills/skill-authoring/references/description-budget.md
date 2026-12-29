# Description budget convention

Harnesses enforce a fixed startup token budget across skill descriptions, workspace rules, and eager MCP tool schemas (for example, Antigravity CLI's 20,000-token `customization_token_budget`), evicting the largest entries first.
Keeping every `SKILL.md` description terse preserves startup capacity for the whole skill set.

## `SKILL.md` frontmatter `description`

- **Single line:** write `description` as a single-line YAML string, with no block scalar (`>`, `|`) and no embedded newline.
- **Target length:** 10–15 words.
- **Hard cap:** 20 words and 150 characters.
- **Trigger-focused with negative scope boundaries:** state concrete user intent cues opening on a trigger clause such as `Load when ...`, and exclude adjacent sibling domains (`; not for ...`) instead of listing catch-all nouns that match every turn.
- **No content inventories:** omit `"Covers ..."`, flat topic enumerations, `"whenever"`, `"every"`, and implementation details.
- **Trigger regression fixtures:** maintain `should-trigger` and `should-not-trigger` prompt fixtures in `tests/fixtures/trigger-evals/` verified by `nix flake check`.

## Examples

- **Avoid (inventory, over budget):** `Load when writing or editing a SKILL.md. Covers router layout, description budgets, harness splits, capability tiers, preferences, and check catalogs.`
- **Prefer (13 words, 97 characters):** `Load when authoring, editing, or restructuring agent skills, subagent briefs, or skill collections.`

## Rich human descriptions

Put full human-readable descriptions outside startup context:

- **Nix package metadata:** set the root flake `description` and pass per-skill `descriptions` and `longDescriptions` to `agent-skills-nix.lib.mkAllSkillsFlake` or `mkSkillRepoFlake` (or `description` and `longDescription` to `mkSkillFlake` in a single-skill repository) to populate `meta.description` and `meta.longDescription` on each derivation.
- **Repository `README.md`:** summarize each skill's scope, topics, and bundled tools in prose or a skills table.
