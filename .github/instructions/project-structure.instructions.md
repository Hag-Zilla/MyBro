---
applyTo: "services/**,src/**,tests/**,scripts/**,notebooks/**"
---

## Purpose

Enforce a consistent project layout across all repositories so Copilot generates files,
imports, and references that match the expected directory structure.

## Expected Directory Layout

```text
project-root/
├── services/
│   └── api/                    # FastAPI package (services.api)
│       ├── main.py             # FastAPI application instance
│       ├── auth/               # Auth module (router/schemas/service)
│       ├── core/               # Config, security, exceptions, middleware
│       ├── database/           # SQLAlchemy session + ORM models
│       ├── routers/            # API routers (users, expenses, reports)
│       ├── schemas/            # Pydantic schemas
│       ├── services/           # Business logic layer
│       ├── utils/              # Dependencies, branding, static assets
│       ├── tests/              # Pytest test suite + load tests
│       └── pyproject.toml      # API service metadata and dependencies
├── docs/                       # Project documentation
├── scripts/                    # Utility and bootstrap scripts
├── pyproject.toml              # Workspace root (uv orchestration)
├── uv.lock                     # Locked dependency versions
└── Makefile                    # Common local development commands
```

Alternative profile (must be explicitly decided in `docs/STANDARDS.md`):
`src/<package>/` as the source root for single-package repositories.

## Guidelines

- Default source root is `services/api/`; use `src/<package>/` only when explicitly
  approved in `docs/STANDARDS.md`.
- Never place production modules at the repository root.
- Test files mirror the selected source layout.
- `notebooks/` is for exploration only; no production logic belongs there.
- `scripts/` contains executable utilities; each script must be self-contained.
- Use snake_case for all Python file and directory names.
- Each Python package directory must contain an `__init__.py`.
- New top-level directories require a justification comment in `README.md`.

### Naming Conventions

- **Functions and variables**: `snake_case` — `process_payment()`, `user_count`
- **Classes**: `PascalCase` — `UserService`, `HTTPClient`
- **Constants**: `SCREAMING_SNAKE_CASE` — `MAX_RETRIES`, `DEFAULT_TIMEOUT`
- **Private items**: `_underscore_prefix` — `_internal_helper()`, `_config_cache`
- Never use double underscore (`__`) except for Python name mangling
- Never use camelCase for Python identifiers

### Python File Internal Structure

Every Python module must follow this section order:

1. File docstring
2. Imports (stdlib → third-party → local, alphabetical within each group)
3. Constants (`SCREAMING_SNAKE_CASE`; private constants with `_prefix`)
4. Private helpers (functions and classes prefixed with `_`)
5. Public classes and functions
6. Module setup and exports (`__all__`, router registration)
7. CLI entry point (`if __name__ == "__main__":`) when applicable

## Examples

```text
# Correct (default profile): module inside services/api/
services/api/core/preprocessing.py

# Correct: matching test
services/api/tests/test_preprocessing.py

# Correct (alternative profile): module inside src/<package>/
src/myapp/core/preprocessing.py

# Wrong: module at repo root
myapp_utils.py
```
