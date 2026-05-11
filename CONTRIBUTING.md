# Contributing

This repository manages GitHub Copilot customization files.

## Contribution Principles

- Keep changes small and focused
- Keep all instruction content in English
- Prefer clear and testable guidance
- Start with flexible guidance before strict enforcement
- Avoid contradictions across files

## Change Scope

Use one PR for one intent:

- Add or improve one instruction domain
- Refine one prompt family
- Update governance and validation rules

## Required Checks

Before merge, ensure:

1. Markdown quality checks pass
2. Spelling checks pass
3. Link checks pass
4. Instruction frontmatter and section checks pass

### Running checks locally

Install pre-commit hooks to validate files **before commit**:

```bash
uv sync --group dev
uv run pre-commit install
uv run pre-commit install-hooks
```

Then, hooks will automatically run on `git commit`. To run manually:

```bash
uv run pre-commit run --all-files
```

Instruction contracts are also validated automatically by
`scripts/validate-instruction-files.py`.

## Authoring Rules

For files under [.github/instructions/](.github/instructions):

- Include YAML frontmatter with applyTo
- Use recommended sections from the template
- Prefer practical examples over abstract rules

For files under [.github/prompts/](.github/prompts):

- State objective clearly
- Add constraints and expected format
- Keep prompts reusable and concise

## Pull Request Checklist

- Explain why this change is needed
- Describe expected impact on Copilot behavior
- Mention any potential conflict risk with existing instructions
- Confirm CI checks are green

## Pre-Commit Checklist

Before opening a PR, verify:

- [ ] All public functions and classes have docstrings (Google style)
- [ ] Type hints on all function signatures
- [ ] No magic numbers — use named constants
- [ ] No bare `except: pass` — handle or re-raise with context
- [ ] No hardcoded secrets — use environment variables
- [ ] Tests written and passing (`uv run pytest`)
- [ ] Pre-commit hooks pass (`uv run pre-commit run --all-files`)

## Branch Strategy

| Branch | Purpose |
| --- | --- |
| `main` | Production-stable. Protected. Merge via PR only. |
| `develop` | Integration branch. All feature branches merge here first. |
| `feature/<ticket>-<description>` | One branch per feature or fix. |

- All PRs must have CI green before merge.
- Squash merge into `develop`; merge commit into `main`.

## Commit Message Convention

Use concise messages:

- feat: add new instruction guidance
- fix: resolve instruction conflict
- chore: improve repo governance docs
