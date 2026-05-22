#!/usr/bin/env python3
"""Validate instruction and prompt governance contracts.

This script enforces repository conventions for:
- `.github/instructions/*.instructions.md` files
- `.github/prompts/*.prompt.md` files

It is intended to run in both pre-commit and CI.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
INSTRUCTIONS_DIR = REPO_ROOT / ".github" / "instructions"
PROMPTS_DIR = REPO_ROOT / ".github" / "prompts"

REQUIRED_INSTRUCTION_HEADERS = (
    "## Purpose",
    "## Guidelines",
    "## Examples",
)


def _extract_frontmatter(content: str) -> tuple[str | None, str]:
    """Return frontmatter and body if a frontmatter block exists."""
    if not content.startswith("---\n"):
        return None, content

    end = content.find("\n---\n", 4)
    if end == -1:
        return None, content

    frontmatter = content[4:end]
    body = content[end + 5 :]
    return frontmatter, body


def _validate_instruction_file(path: Path) -> list[str]:
    """Validate a single `.instructions.md` file."""
    issues: list[str] = []
    rel_path = path.relative_to(REPO_ROOT)
    content = path.read_text(encoding="utf-8")
    frontmatter, body = _extract_frontmatter(content)

    if frontmatter is None:
        issues.append(f"{rel_path}: missing valid YAML frontmatter block")
        return issues

    # Match applyTo with single/double quotes or unquoted scalar (flexible YAML).
    # Pattern: `applyTo: <value>` where <value> is non-empty and not whitespace-only.
    if re.search(r"^applyTo:\s*(['\"]?)(.+)\1\s*$", frontmatter, flags=re.MULTILINE) is None:
        issues.append(f"{rel_path}: frontmatter must define non-empty applyTo glob pattern")

    for header in REQUIRED_INSTRUCTION_HEADERS:
        if header not in body:
            issues.append(f"{rel_path}: missing required section '{header}'")

    return issues


def _validate_prompt_file(path: Path) -> list[str]:
    """Validate a single `.prompt.md` file."""
    issues: list[str] = []
    rel_path = path.relative_to(REPO_ROOT)
    content = path.read_text(encoding="utf-8")

    required_reference = "#file:.github/copilot-instructions.md"
    if required_reference not in content:
        issues.append(f"{rel_path}: missing required reference '{required_reference}'")

    return issues


def main() -> int:
    """Run all instruction and prompt contract checks."""
    issues: list[str] = []

    # Collect all instruction files; check TEMPLATE with relaxed rules.
    all_instruction_files = sorted(INSTRUCTIONS_DIR.glob("*.instructions.md"))
    instruction_files = [f for f in all_instruction_files if f.name != "TEMPLATE.instructions.md"]
    template_file = INSTRUCTIONS_DIR / "TEMPLATE.instructions.md"

    prompt_files = sorted(PROMPTS_DIR.glob("*.prompt.md"))

    if not instruction_files:
        issues.append(f"{INSTRUCTIONS_DIR}: no .instructions.md files found")
    if not prompt_files:
        issues.append(f"{PROMPTS_DIR}: no .prompt.md files found")

    # Check non-template instruction files with strict rules.
    for file_path in instruction_files:
        issues.extend(_validate_instruction_file(file_path))

    # Check TEMPLATE with relaxed rules (allow YOUR_MODULE placeholders in applyTo).
    if template_file.exists():
        rel_path = template_file.relative_to(REPO_ROOT)
        content = template_file.read_text(encoding="utf-8")
        frontmatter, body = _extract_frontmatter(content)
        if frontmatter is None:
            issues.append(f"{rel_path}: missing valid YAML frontmatter block")
        # For TEMPLATE, applyTo can contain YOUR_MODULE and glob patterns; just check it exists.
        elif not re.search(r"^applyTo:", frontmatter, flags=re.MULTILINE):
            issues.append(f"{rel_path}: frontmatter must define applyTo (may include YOUR_MODULE placeholder)")
        for header in REQUIRED_INSTRUCTION_HEADERS:
            if header not in body:
                issues.append(f"{rel_path}: missing required section '{header}'")

    for file_path in prompt_files:
        issues.extend(_validate_prompt_file(file_path))

    if issues:
        print("Instruction contract validation failed:\n")
        for issue in issues:
            print(f"- {issue}")
        return 1

    print(
        "Instruction contract validation passed "
        f"({len(instruction_files)} instruction files, {len(prompt_files)} prompt files)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
