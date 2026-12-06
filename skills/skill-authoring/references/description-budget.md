# Description budget convention

Harnesses enforce a fixed startup token budget across skill descriptions, workspace rules, and eager MCP tool schemas (for example, Antigravity CLI's 20,000-token `customization_token_budget`), evicting the largest entries first.
Keeping every `SKILL.md` description terse preserves startup capacity for the whole skill set.

## `SKILL.md` frontmatter `description`

- **Single line:** write `description` as a single-line YAML string, with no block scalar (`>`, `|`) and no embedded newline.
- **Target length:** 10–15 words.
- **Hard cap:** 20 words and 150 characters.
- **Trigger-focused:** state when to load the skill, opening on a trigger clause such as `Load when ...`.
- **No content inventories:** omit `"Covers ..."`, topic enumerations, and implementation details.

## Examples

- **Avoid (inventory, over budget):** `Load when writing or editing a SKILL.md. Covers router layout, description budgets, harness splits, capability tiers, preferences, and enforcement manifests.`
- **Prefer (13 words, 97 characters):** `Load when authoring, editing, or restructuring agent skills, subagent briefs, or skill collections.`

## Rich human descriptions

Put full human-readable descriptions outside startup context:

- **Nix package metadata:** set the flake-level `description` and pass a descriptive `description` argument to `agent-skills-nix.lib.mkSkillFlake` (which populates `meta.description` on the derivation).
- **Repository `README.md`:** summarize each skill's scope, topics, and bundled tools in prose or a skills table.
