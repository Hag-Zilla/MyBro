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
10. [Support](#-support)
11. [License](#license)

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

1. Clone the repository:

    ```bash
    git clone https://github.com/Hag-Zilla/MyBro.git
    cd MyBro
    ```

1. Set up the development environment:

    ```bash
    uv sync --group dev
    uv run pre-commit install
    uv run pre-commit install-hooks
    ```

1. Validate everything locally:

    ```bash
    uv run pre-commit run --all-files
    ```

1. Use the bootstrap script in a target repository:

    ```bash
    curl -sSfL https://raw.githubusercontent.com/Hag-Zilla/MyBro/main/scripts/bootstrap-copilot.sh \
      -o /tmp/bootstrap-copilot.sh
    bash /tmp/bootstrap-copilot.sh
    rm /tmp/bootstrap-copilot.sh
    ```

    The script resolves the latest published release automatically and falls back
    to `main` if no release exists yet.

1. After bootstrap, adapt the target repository before relying on Copilot output:

- review `.github/copilot-instructions.md`
- tailor `./docs/STANDARDS.md` to the target project
- keep only the instruction and prompt files that match the target stack

The bootstrap installs:

- `.github/copilot-instructions.md`
- `.github/instructions/`
- `.github/prompts/`
- `.github/golden-prompts/`

  In target repositories, `./docs/STANDARDS.md` is the local source of truth for project
  decisions. Keep architectural decisions there, and keep implementation guidance in
  `.github/instructions/`.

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
|---|---|---|---|
| `.github/copilot-instructions.md` | Defines global behavior, priorities, and safety baseline. | Every assistant interaction. | Consistent baseline behavior across tasks. |
| `.github/instructions/` | Defines path-specific engineering rules with `applyTo`. | When a task targets matching files. | Domain-aligned generation and safer defaults. |
| `.github/prompts/` | Provides reusable templates for recurring engineering requests. | During standard tasks (auth, tests, ETL, observability, review). | More complete and predictable user requests. |
| `.github/golden-prompts/` | Defines non-regression scenarios and scoring criteria. | After changing instructions/prompts/governance. | Pass/Warn/Fail evidence for behavior drift. |
| `scripts/bootstrap-copilot.sh` | Installs governance assets into a target repository. | During initial bootstrap. | Ready-to-use `.github/` governance structure. |
| `scripts/validate-instruction-files.py` | Validates instruction/prompt contracts (frontmatter, sections, references). | In local checks and CI gates. | Explicit failure messages before merge. |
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
│   ├── check-links.sh
│   └── validate-instruction-files.py
├── CONTRIBUTING.md
├── README.md
├── LICENSE
├── followup.txt
├── .pre-commit-config.yaml
├── pyproject.toml
├── uv.lock
└── .gitignore
```

## Configuration and Customization

### Language Configuration

Language behavior is defined in `.github/copilot-instructions.md`.

| Setting | Default | Purpose |
|---|---|---|
| Interaction language | English | Language for user-facing assistant responses |

### Quality Workflow

All branches (`main`, `develop`) enforce the same CI gates:
markdownlint, spelling checks, instruction contracts, and link validation.

Implementation:

- Workflow file: `.github/workflows/quality.yml`
- Local mirror: `.pre-commit-config.yaml`
- Contract validator: `scripts/validate-instruction-files.py`

## Changelog

Release notes and notable governance changes are tracked in [CHANGELOG.md](CHANGELOG.md).

## Contributing

Contributions are welcome. Keep changes focused and testable.

Use this workflow:

1. Create a focused branch from `develop`.
1. Update instructions/prompts/scenarios with clear intent.
1. Run local validation: `uv run pre-commit run --all-files`
1. Open a PR with rationale, conflict risks, and CI passing.

See [CONTRIBUTING.md](CONTRIBUTING.md) for full details.

### Adding or Extending Instructions

To add a new domain instruction:

1. Copy `.github/instructions/TEMPLATE.instructions.md`
2. Set a precise `applyTo` pattern
3. Add actionable guidelines with one realistic example
4. Reference `.github/copilot-instructions.md`

For prompt templates in `.github/prompts/`:

- State clear objective
- Add explicit constraints
- Include measurable expected outputs
- Reference instructions with `#file:` tags

### Branch Strategy

Branch naming, merge policy, and release tagging are defined in
[docs/STANDARDS.md](docs/STANDARDS.md). Contribution workflow is in
[CONTRIBUTING.md](CONTRIBUTING.md).

## Roadmap

Planned features for future releases:

- **Custom agent modes** (`.github/agents/`):
  Define named VS Code Copilot agents with dedicated instructions, tool restrictions, and
  interaction modes (e.g., a `DataReviewer` agent or a `MLOpsDebugger` agent). These
  complement the existing instruction files with persistent, selectable agent personas.
- **Automated golden-prompt evaluation**: Script-driven scenario evaluation replacing
  the current manual copy-paste workflow, compatible with CI.
- **Update script for bootstrapped repositories**: A `check-updates.sh` that pulls the
  latest instruction files from MyBro into an already-bootstrapped target repository.

## 💬 Support

---

Maintained by [Hag-Zilla](https://github.com/Hag-Zilla)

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
