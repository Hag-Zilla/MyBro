"""Tests for validate_instruction_files.py"""

import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest.mock import patch

# Add scripts/ to path to import validator
REPO_ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO_ROOT / "scripts"))

from validate_instruction_files import _validate_instruction_file, _validate_prompt_file  # noqa: E402


def _run_test(test_name: str, content: str, validator_func, expected_issues: list[str] = None):
    """Helper to run a single validation test."""
    with TemporaryDirectory() as tmpdir:
        file_path = Path(tmpdir) / "test.instructions.md"
        file_path.write_text(content)

        # Mock REPO_ROOT to be tmpdir for relative_to() to work
        with patch("validate_instruction_files.REPO_ROOT", Path(tmpdir)):
            issues = validator_func(file_path)

        if expected_issues is None:
            assert len(issues) == 0, f"{test_name}: Expected no issues, got: {issues}"
        else:
            for expected in expected_issues:
                assert any(expected in issue for issue in issues), f"{test_name}: Expected '{expected}' in {issues}"

        print(f"✓ {test_name}")


if __name__ == "__main__":
    # Test: valid instruction file
    _run_test(
        "test_valid_instruction_file",
        """---
applyTo: "services/api/**/*.py"
---

## Purpose

Test instruction.

## Guidelines

- Use best practices.

## Examples

```python
# Example code
pass
```
""",
        _validate_instruction_file,
    )

    # Test: missing frontmatter
    _run_test(
        "test_instruction_file_missing_frontmatter",
        """## Purpose

Test instruction.
""",
        _validate_instruction_file,
        ["frontmatter"],
    )

    # Test: missing applyTo
    _run_test(
        "test_instruction_file_missing_applyto",
        """---
# Empty frontmatter
---

## Purpose

Test.

## Guidelines

Test.

## Examples

Test.
""",
        _validate_instruction_file,
        ["applyTo"],
    )

    # Test: single-quoted applyTo
    _run_test(
        "test_instruction_file_single_quoted_applyto",
        """---
applyTo: 'services/api/**/*.py'
---

## Purpose

Test.

## Guidelines

- Test.

## Examples

Test.
""",
        _validate_instruction_file,
    )

    # Test: missing Examples section
    _run_test(
        "test_instruction_file_missing_section",
        """---
applyTo: "services/api/**/*.py"
---

## Purpose

Test.

## Guidelines

- Test.
""",
        _validate_instruction_file,
        ["Examples"],
    )

    # Test: valid prompt file
    _run_test(
        "test_valid_prompt_file",
        """# Test Prompt

#file:.github/copilot-instructions.md

This is a test prompt.
""",
        _validate_prompt_file,
    )

    # Test: missing file reference in prompt
    _run_test(
        "test_prompt_file_missing_reference",
        """# Test Prompt

This is a test prompt without reference.
""",
        _validate_prompt_file,
        ["file:"],
    )

    print("\nAll tests passed!")
