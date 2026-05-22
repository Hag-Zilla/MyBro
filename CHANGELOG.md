# Changelog

All notable changes to this project will be documented in this file.

The format is based on Keep a Changelog and this project aims to follow Semantic
Versioning for tagged releases.

## [Unreleased]

## [0.3.1] - 2026-05-22

### Changed

- Updated README update procedure examples to include explicit `_lib.sh` download and
  cleanup for standalone `/tmp` execution flow.

### Fixed

- `scripts/check-updates.sh` now auto-downloads `scripts/_lib.sh` when the script is
  run standalone from `/tmp` and `_lib.sh` is missing.
- `scripts/bootstrap-copilot.sh` now auto-downloads `scripts/_lib.sh` when the script
  is run standalone from `/tmp` and `_lib.sh` is missing.
- Fixed relative path extraction in `scripts/bootstrap-copilot.sh` when copying files,
  preventing incorrect destination paths during bootstrap.

## [0.3.0] - 2026-05-22

### Added

- Shared `scripts/_lib.sh` library to reduce duplication between bootstrap and update scripts.
- Comprehensive test suite for `validate_instruction_files.py` with pytest.
- Lightweight shell script test suite (`tests/test_scripts.sh`) for bootstrap and update workflows.
- `.editorconfig` file for consistent editor settings across the project.
- Bash version validation (4+) in both bootstrap and update scripts.
- Git working tree state check before applying updates in `check-updates.sh`.
- Support for flexible YAML quoting in instruction file `applyTo` patterns (single, double, unquoted).
- Improved GitHub API rate-limit detection with explicit 403 warnings.
- `--diff` mode in `check-updates.sh` for previewing file-by-file diffs before applying updates.
- `--backup` option in `check-updates.sh` to create `.bak` copies before overwriting files.
- `--force` flag in `bootstrap-copilot.sh` for controlled file overwrite.
- `docs/SCRIPT-INTEGRITY.md` documenting SHA-256 checksum and GPG signature verification.
- `docs/RELEASE-CHECKLIST.md` with repeatable release process, CI workflows, and validation steps.

### Changed

- Refactored `bootstrap-copilot.sh` and `check-updates.sh` to source common functions from `_lib.sh`.
- Enhanced `.gitignore` documentation in README Quick Start section.
- Instruction file validator now also validates TEMPLATE file with relaxed rules.
- Simplified API rate-limit fallback with explicit HTTP code detection.
- Roadmap section in README updated: all 5 planned items completed; future enhancements listed.
- Added explicit rule in `copilot-instructions.md` to keep documentation in sync with modified code.

### Fixed

- Improved fastapi-api.instructions structure to match TEMPLATE contract (Examples section).
- Fixed copilot-instructions.md rule scope for README updates (now: public-facing structure only).

## [0.1.0] - 2026-05-22

### Added

- Decisions-only `docs/STANDARDS.md` template with architecture, policy, and branch
  strategy guidance.
- Expanded golden prompt coverage across data engineering, validation, EDA,
  environments, observability, experiment tracking, and MLOps scenarios.
- `project-structure.instructions.md` aligned with the target monorepo topology.
- Dependabot configuration for GitHub Actions and Python development dependencies.
- `docs/` added to the sparse-checkout set in `bootstrap-copilot.sh` so `docs/STANDARDS.md`
  is installed into target repositories.
- `scripts/check-updates.sh` to check and apply governance updates in already-
  bootstrapped repositories.
- Frugality-first and security-non-negotiable policies in Copilot instructions.

### Changed

- Reduced `.github/copilot-instructions.md` to global governance responsibilities and
  delegated domain implementation guidance to path-specific instruction files.
- Standardized local and CI validation around Ruff, markdownlint, cspell, link checks,
  and instruction contract checks.
- Clarified README and CONTRIBUTING responsibilities around standards, branching, and
  contributor workflow.
- Aligned pre-commit `markdownlint-cli2` version from `v0.17.2` to `v0.22.1` to match
  CI and catch rules such as MD060 (table column style) locally.
- Fixed README table separator style (MD060) and CI badge URL.
- Removed outdated inline instructions for validating local bootstrap changes from README.
- Renamed `scripts/validate-instruction-files.py` to
  `scripts/validate_instruction_files.py` and updated all references in CI,
  pre-commit, and documentation.
- Added an explicit governance update approval gate with keyword
  `APPROVE-INSTRUCTIONS` for instruction/prompt file changes.
- Added a default no-emoji response preference unless explicitly requested by the user.
- Hardened link checks in local/CI workflows with retries, wait time, and CI token usage
  for improved reliability.

### Fixed

- Bootstrap script (`bootstrap-copilot.sh`) now correctly falls back to `main` when no
  GitHub release exists. The GitHub API `grep` pipeline was exiting non-zero under
  `set -euo pipefail`, aborting the script before the fallback branch could be set.
  Fixed by appending `|| true` to the pipeline.
- Corrected Python indentation in auth-security.instructions example (JWT decode).
- Updated pyproject.toml license declaration to SPDX format (CC-BY-NC-4.0).
- Added ruff rules B (bugbear) and S (security) to lint config.
- Pinned ruff version in CI to v0.9.1 for reproducibility.

### Docs

- Documented git diff behavior and managed dir ignore strategy in README Quick Start.

### Security

- Pinned GitHub Actions workflows by SHA and enforced read-only workflow permissions.
- Reworked bootstrap guidance to avoid `curl | bash` usage and prefer explicit
  download-then-run installation.
- Bumped `DavidAnson/markdownlint-cli2-action` to v23.2.0, `actions/checkout` to
  v6.0.2, and `streetsidesoftware/cspell-action` to v8.4.0 via Dependabot.
