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

### Changed

- Reduced `.github/copilot-instructions.md` to global governance responsibilities and
  delegated domain implementation guidance to path-specific instruction files.
- Standardized local and CI validation around Ruff, markdownlint, cspell, link checks,
  and instruction contract checks.
- Clarified README and CONTRIBUTING responsibilities around standards, branching, and
  contributor workflow.

### Security

- Pinned GitHub Actions workflows by SHA and enforced read-only workflow permissions.
- Reworked bootstrap guidance to avoid `curl | bash` usage and prefer explicit
  download-then-run installation.
