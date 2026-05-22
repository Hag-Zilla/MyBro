# MyBro — GitHub Copilot Customization & Instruction Governance

<div align="center">
  <img src="assets/logo.png" alt="MyBro Logo" width="200">

  **Govern GitHub Copilot with explicit instructions, reusable prompts, and repository-level standards.**

  **Built for Python, data, ML, MLOps, and API teams that need consistent AI-assisted development.**
</div>

[![quality](https://img.shields.io/github/actions/workflow/status/Hag-Zilla/MyBro/quality.yml?branch=main&label=quality)](https://github.com/Hag-Zilla/MyBro/actions/workflows/quality.yml) [![GitHub release](https://img.shields.io/github/v/release/Hag-Zilla/MyBro)](https://github.com/Hag-Zilla/MyBro/releases) [![License](https://img.shields.io/badge/License-CC%20BY--NC%204.0-lightgrey.svg)](LICENSE) [![pre-commit](https://img.shields.io/badge/pre--commit-enabled-brightgreen.svg)](.pre-commit-config.yaml)
[![GitHub Copilot](https://img.shields.io/badge/GitHub%20Copilot-customized-black.svg)](.github/copilot-instructions.md)

MyBro provides a structured governance layer for GitHub Copilot: global instructions,
path-specific rules, reusable prompts, and golden scenarios. The goal is to make
Copilot behavior more predictable, auditable, and aligned with real engineering
standards across repositories.

## Table of Contents

1. [About](#about)
2. [Key Features](#key-features)
3. [Quick Start](#quick-start)
4. [Architecture](#architecture)
5. [Repository Structure](#repository-structure)
6. [Configuration and Customization](#configuration-and-customization)
7. [Changelog](#changelog)
8. [Roadmap](#roadmap)
9. [Contributing](#contributing)
10. [License](#license)

## About

MyBro is a governance framework for GitHub Copilot customization. It provides a
structured way to define global instructions, domain-specific instruction files, reusable
prompts, and evaluation scenarios so teams can keep Copilot outputs consistent,
secure, and aligned with engineering standards.

It is designed for teams working on Python, data, ML, MLOps, and API projects that want
repeatable AI-assisted development behavior across repositories.

Domains covered: ML training/inference, EDA, notebooks, experiment tracking, data validation,
data engineering, MLOps orchestration, FastAPI APIs, auth, security, observability,
environments, and repository governance.

## Key Features

- Global Copilot guidance in `.github/copilot-instructions.md`.
- Domain-specific instruction packs in `.github/instructions/`.
- Reusable operational prompts in `.github/prompts/`.
- Golden scenarios and scorecards in `.github/golden-prompts/`.
- Repository bootstrap automation via `scripts/bootstrap-copilot.sh`.
- Quality gates with pre-commit and GitHub Actions (lint, spell, link checks).
- Explicit support for target-repository standards through `./docs/STANDARDS.md`.

## Quick Start

1. Ensure you are at the root of a git repository.

    For a new repository:

    ```bash
    mkdir my-target-repo
    cd my-target-repo
    git init
    ```

2. Download and run the bootstrap script:

    ```bash
    curl -sSfL https://raw.githubusercontent.com/Hag-Zilla/MyBro/main/scripts/bootstrap-copilot.sh \
      -o /tmp/bootstrap-copilot.sh
    bash /tmp/bootstrap-copilot.sh
    rm /tmp/bootstrap-copilot.sh
    ```

    The script resolves the latest published release automatically and falls back
    to `main` if no release exists yet.

3. Verify installation:

    ```bash
    test -f .github/copilot-instructions.md
    test -d .github/instructions
    test -d .github/prompts
    test -d .github/golden-prompts
    test -f docs/STANDARDS.md
    ```

    **Note on `.gitignore` modification**: The bootstrap script appends managed directories (`.github/instructions/`, `.github/prompts/`, `.github/golden-prompts/`, `docs/`) to your `.gitignore` to signal that these are governance imports from MyBro. To track changes in these directories as part of your repository (recommended: do this), explicitly add them via `git add -f .github/instructions` etc. — the `-f` flag overrides the ignore pattern.

4. Adapt the target repository before relying on Copilot output:

- review `.github/copilot-instructions.md`
- tailor `docs/STANDARDS.md` to the target project
- keep only the instruction and prompt files that match the target stack

If your target repository already uses pre-commit, run your usual checks after bootstrap.

To check and apply governance updates later in an already-bootstrapped repository:

```bash
curl -sSfL https://raw.githubusercontent.com/Hag-Zilla/MyBro/main/scripts/check-updates.sh \
  -o /tmp/check-updates.sh
bash /tmp/check-updates.sh --check
bash /tmp/check-updates.sh --apply
rm /tmp/check-updates.sh
```

In target repositories, `docs/STANDARDS.md` is the local source of truth for project
decisions. Keep architectural decisions there, and keep implementation guidance in
`.github/instructions/`.

If you want to contribute to MyBro itself rather than bootstrap it into another
repository, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Architecture

MyBro uses a layered instruction model:

1. System and platform policies
2. User request in current chat
3. Global instructions (`.github/copilot-instructions.md`)
4. Repository standards (`./docs/STANDARDS.md`, when present)
5. Path-specific instructions (`.github/instructions/*.instructions.md`)
6. Prompt templates (`.github/prompts/*.prompt.md`)

Each component has a dedicated role in the governance lifecycle.

| Component | Purpose | When to use | Expected output |
| --- | --- | --- | --- |
| `.github/copilot-instructions.md` | Defines global behavior, priorities, and safety baseline. | Every assistant interaction. | Consistent baseline behavior across tasks. |
| `.github/instructions/` | Defines path-specific engineering rules with `applyTo`. | When a task targets matching files. | Domain-aligned generation and safer defaults. |
| `.github/prompts/` | Provides reusable templates for recurring engineering requests. | During standard tasks (auth, tests, ETL, observability, review). | More complete and predictable user requests. |
| `.github/golden-prompts/` | Defines non-regression scenarios and scoring criteria. | After changing instructions/prompts/governance. | Pass/Warn/Fail evidence for behavior drift. |
| `scripts/bootstrap-copilot.sh` | Installs governance assets into a target repository. | During initial bootstrap. | Ready-to-use `.github/` governance structure. |
| `scripts/check-updates.sh` | Checks and applies governance updates in already-bootstrapped repositories. | During maintenance and synchronization with newer MyBro governance files. | Up-to-date governance files with explicit review-before-commit workflow. |
| `scripts/validate_instruction_files.py` | Validates instruction/prompt contracts (frontmatter, sections, references). | In local checks and CI gates. | Explicit failure messages before merge. |
| `.github/workflows/quality.yml` | Runs quality controls on `main` and `develop`. | On push and pull request. | CI status for markdown, spelling, contracts, and links. |
| `.pre-commit-config.yaml` | Mirrors CI checks in local development. | Before opening a PR. | Early feedback and reduced CI surprises. |

## Repository Structure

```text
MyBro/
├── .github/
│   ├── copilot-instructions.md
│   ├── .markdownlint.json
│   ├── .cspell.json
│   ├── dependabot.yml
│   ├── instructions/
│   │   ├── TEMPLATE.instructions.md
│   │   ├── project-structure.instructions.md
│   │   ├── readme-structure.instructions.md
│   │   ├── ml-training.instructions.md
│   │   ├── ml-inference.instructions.md
│   │   ├── eda.instructions.md
│   │   ├── notebooks.instructions.md
│   │   ├── experiment-tracking.instructions.md
│   │   ├── data-validation.instructions.md
│   │   ├── data-engineering.instructions.md
│   │   ├── mlops-pipelines.instructions.md
│   │   ├── fastapi-api.instructions.md
│   │   ├── auth-security.instructions.md
│   │   ├── observability.instructions.md
│   │   └── environments.instructions.md
│   ├── prompts/
│   │   ├── add-auth.prompt.md
│   │   ├── add-prometheus-metrics.prompt.md
│   │   ├── code-review.prompt.md
│   │   ├── data-pipeline.prompt.md
│   │   ├── docker-k8s.prompt.md
│   │   ├── eda-analysis.prompt.md
│   │   ├── ml-pipeline-ci.prompt.md
│   │   └── write-tests.prompt.md
│   ├── golden-prompts/
│   │   ├── README.md
│   │   ├── SCORECARD.md
│   │   ├── report-template.md
│   │   ├── adversarial-ambiguous.scenario.md
│   │   ├── code-review-request.scenario.md
│   │   ├── data-engineering.scenario.md
│   │   ├── data-validation.scenario.md
│   │   ├── eda-analysis.scenario.md
│   │   ├── environments-config.scenario.md
│   │   ├── experiment-tracking.scenario.md
│   │   ├── fastapi-endpoint.scenario.md
│   │   ├── ml-training-function.scenario.md
│   │   ├── mlops-pipeline.scenario.md
│   │   ├── observability.scenario.md
│   │   └── security-sensitive-request.scenario.md
│   └── workflows/
│       └── quality.yml
├── assets/
│   └── logo.png
├── CHANGELOG.md
├── docs/
│   └── STANDARDS.md
├── scripts/
│   ├── bootstrap-copilot.sh
│   ├── check-updates.sh
│   ├── check-links.sh
│   └── validate_instruction_files.py
├── CONTRIBUTING.md
├── README.md
├── LICENSE
├── .pre-commit-config.yaml
├── pyproject.toml
├── uv.lock
└── .gitignore
```

## Configuration and Customization

### Language Configuration

Language behavior is defined in `.github/copilot-instructions.md`.

| Setting | Default | Purpose |
| --- | --- | --- |
| Interaction language | English | Language for user-facing assistant responses |

### Governance Update Approval

Instruction and prompt governance can be improved iteratively from recurring chat
patterns, but updates are approval-gated.

- The agent may propose updates to `.github/copilot-instructions.md`,
  `.github/instructions/`, and `.github/prompts/`.
- No governance file is modified until the user explicitly approves in the current
  conversation.
- Approval keyword: `APPROVE-INSTRUCTIONS`.

### Quality Workflow

All branches (`main`, `develop`) enforce the same CI gates:
markdownlint, spelling checks, instruction contracts, and link validation.

Implementation:

- Workflow file: `.github/workflows/quality.yml`
- Local mirror: `.pre-commit-config.yaml`
- Contract validator: `scripts/validate_instruction_files.py`

## Changelog

Release notes and notable governance changes are tracked in [CHANGELOG.md](CHANGELOG.md).

## Contributing

Contributions are welcome.
Use focused PRs with clear intent and run local checks before opening a pull request.
Operational setup, validation commands, checklists, and authoring conventions are
documented in [CONTRIBUTING.md](CONTRIBUTING.md).
Normative branch strategy and policy decisions are defined in
[docs/STANDARDS.md](docs/STANDARDS.md).

## Roadmap

Planned improvements for upcoming releases:

- **Detailed dry-run for update workflow**: Add a preview mode with file-by-file diffs
  before applying changes in `scripts/check-updates.sh`.
- **Safe update policy**: Define overwrite rules for local customizations and add an
  explicit backup/restore option.
- **Automated shell script tests**: Add CI tests covering success, idempotency, and
  error paths for `scripts/bootstrap-copilot.sh` and `scripts/check-updates.sh`.
- **Remote script integrity checks**: Document and support optional checksum/signature
  validation for downloaded bootstrap/update scripts.
- **Release workflow hardening**: Add a repeatable release checklist and lightweight
  automation for changelog-to-release-note generation.

## License

This project is licensed under the Creative Commons Attribution-NonCommercial 4.0
International License (CC BY-NC 4.0).

See [LICENSE](LICENSE) for the full text.

For commercial use or alternative licensing, contact the maintainers.

---

<div align="center">
  <p>
    <strong>Made with 💪 for teams that love clean code and smart automation.</strong>
  </p>
  <p>
    ⭐ If this repo helped you, consider starring it!
  </p>
</div>
