# Changelog

All notable changes to this project will be documented in this file.

The format is based on Keep a Changelog and this project aims to follow Semantic
Versioning for tagged releases.

## [Unreleased]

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

### Security

- Pinned GitHub Actions workflows by SHA and enforced read-only workflow permissions.
- Reworked bootstrap guidance to avoid `curl | bash` usage and prefer explicit
  download-then-run installation.
- Bumped `DavidAnson/markdownlint-cli2-action` to v23.2.0, `actions/checkout` to
  v6.0.2, and `streetsidesoftware/cspell-action` to v8.4.0 via Dependabot.
