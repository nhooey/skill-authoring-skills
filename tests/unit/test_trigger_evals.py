"""Deterministic trigger-description regression tests for umbrella skills.

Pure functional core over immutable values; Python 3.9+ stdlib only.
Validates description budget rules, trigger phrasing anti-patterns, and
``should_trigger`` / ``should_not_trigger`` prompt fixtures in
``tests/fixtures/trigger-evals/umbrella-descriptions.json``.
"""

from __future__ import annotations

import json
import re
import unittest
from dataclasses import dataclass
from pathlib import Path
from typing import Mapping, Sequence, Tuple

ROOT = Path(__file__).resolve().parent.parent.parent
FIXTURE_PATH = (
    ROOT / "tests" / "fixtures" / "trigger-evals" / "umbrella-descriptions.json"
)

MAX_WORDS = 20
MAX_CHARS = 150
FORBIDDEN_PATTERNS = (
    ("covers-inventory", re.compile(r"(^|[.!?]\s+)Covers\b", re.IGNORECASE)),
    ("always-on-whenever", re.compile(r"\bwhenever\b", re.IGNORECASE)),
    ("always-on-every", re.compile(r"\bevery\b", re.IGNORECASE)),
)


@dataclass(frozen=True)
class SkillTriggerFixture:
    name: str
    description: str
    positive_cues: Tuple[str, ...]
    negative_cues: Tuple[str, ...]
    should_trigger: Tuple[str, ...]
    should_not_trigger: Tuple[str, ...]
    skill_md_path: str = ""


def load_fixtures(path: Path) -> Tuple[SkillTriggerFixture, ...]:
    raw = json.loads(path.read_text(encoding="utf-8"))
    return tuple(
        SkillTriggerFixture(
            name=str(entry["name"]),
            description=str(entry["description"]),
            positive_cues=tuple(str(c).lower() for c in entry["positive_cues"]),
            negative_cues=tuple(str(c).lower() for c in entry["negative_cues"]),
            should_trigger=tuple(str(p) for p in entry["should_trigger"]),
            should_not_trigger=tuple(str(p) for p in entry["should_not_trigger"]),
            skill_md_path=str(entry.get("skill_md_path", "")),
        )
        for entry in raw["skills"]
    )


def extract_frontmatter_description(skill_md: str) -> str:
    lines = skill_md.splitlines()
    if not lines or lines[0].strip() != "---":
        raise ValueError("SKILL.md missing opening frontmatter delimiter")
    end_idx = next(
        (idx for idx, line in enumerate(lines[1:], 1) if line.strip() == "---"),
        None,
    )
    if end_idx is None:
        raise ValueError("SKILL.md missing closing frontmatter delimiter")
    for line in lines[1:end_idx]:
        if line.startswith("description:"):
            return line.split(":", 1)[1].strip().strip('"').strip("'")
    raise ValueError("SKILL.md frontmatter missing description")


def description_budget_errors(name: str, description: str) -> Tuple[str, ...]:
    errors = []
    if "\n" in description or "\r" in description:
        errors.append(f"{name}: description contains a newline")
    if not description.startswith("Load "):
        errors.append(f"{name}: description does not start with 'Load '")
    words = len(description.strip().split())
    if words > MAX_WORDS:
        errors.append(f"{name}: description has {words} words (max {MAX_WORDS})")
    if len(description) > MAX_CHARS:
        errors.append(
            f"{name}: description has {len(description)} chars (max {MAX_CHARS})"
        )
    for label, pattern in FORBIDDEN_PATTERNS:
        if pattern.search(description):
            errors.append(f"{name}: description violates {label}")
    return tuple(errors)


def _cue_matches(prompt_lower: str, cue: str) -> bool:
    return (
        re.search(r"(?<![a-z0-9_])" + re.escape(cue) + r"(?![a-z0-9_])", prompt_lower)
        is not None
    )


def score_prompt(fixture: SkillTriggerFixture, prompt: str) -> int:
    lower = prompt.lower()
    pos = sum(1 for cue in fixture.positive_cues if _cue_matches(lower, cue))
    neg = sum(1 for cue in fixture.negative_cues if _cue_matches(lower, cue))
    return pos - (2 * neg)


def evaluate_fixtures(
    fixtures: Sequence[SkillTriggerFixture],
) -> Mapping[str, Tuple[str, ...]]:
    failures: dict[str, list[str]] = {}
    for fixture in fixtures:
        errs = list(description_budget_errors(fixture.name, fixture.description))
        if not fixture.should_trigger:
            errs.append(f"{fixture.name}: missing should_trigger prompts")
        if not fixture.should_not_trigger:
            errs.append(f"{fixture.name}: missing should_not_trigger prompts")
        for prompt in fixture.should_trigger:
            score = score_prompt(fixture, prompt)
            if score <= 0:
                errs.append(
                    f"{fixture.name}: should_trigger prompt scored {score}: {prompt!r}"
                )
        for prompt in fixture.should_not_trigger:
            score = score_prompt(fixture, prompt)
            if score > 0:
                errs.append(
                    f"{fixture.name}: should_not_trigger prompt scored {score}: {prompt!r}"
                )
        if errs:
            failures[fixture.name] = errs
    return {name: tuple(errs) for name, errs in failures.items()}


class TestUmbrellaTriggerEvals(unittest.TestCase):
    def test_all_umbrella_trigger_fixtures_pass(self) -> None:
        fixtures = load_fixtures(FIXTURE_PATH)
        self.assertGreaterEqual(len(fixtures), 5)
        failures = evaluate_fixtures(fixtures)
        self.assertEqual(failures, {})

    def test_local_skill_descriptions_match_fixtures(self) -> None:
        fixtures = load_fixtures(FIXTURE_PATH)
        for fixture in fixtures:
            if not fixture.skill_md_path:
                continue
            skill_md = (ROOT / fixture.skill_md_path).read_text(encoding="utf-8")
            live_desc = extract_frontmatter_description(skill_md)
            self.assertEqual(live_desc, fixture.description, fixture.name)


if __name__ == "__main__":
    unittest.main()
