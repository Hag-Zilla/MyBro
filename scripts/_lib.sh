#!/usr/bin/env bash
# _lib.sh — Common functions and constants for bootstrap and update scripts.
#
# Usage in other scripts:
#   source "$(dirname "$0")/_lib.sh"

set -euo pipefail

# ── Bash version check ────────────────────────────────────────────────────────

if (( BASH_VERSINFO[0] < 4 )); then
  echo "Error: bash 4+ is required (your version: ${BASH_VERSINFO[0]}.${BASH_VERSINFO[1]})" >&2
  exit 1
fi

# ── Constants ────────────────────────────────────────────────────────────────

MYBRO_REPO="https://github.com/Hag-Zilla/MyBro.git"
MYBRO_MANAGED_DIRS=(".github/instructions" ".github/prompts" ".github/golden-prompts" "docs")

# ── Functions ────────────────────────────────────────────────────────────────

# Resolve the latest release tag from GitHub API; fall back to main branch.
# Detects transient failures (rate-limit, network) vs no release published yet.
# Outputs the branch/tag name.
get_mybro_ref() {
  local http_response
  local http_code
  local latest_tag

  # Capture HTTP status code from curl.
  http_response=$(curl -sSfL -w "\n%{http_code}" \
    "https://api.github.com/repos/Hag-Zilla/MyBro/releases/latest" 2>/dev/null || true)

  http_code=$(echo "${http_response}" | tail -1)
  latest_tag=$(echo "${http_response}" | head -1 | grep '"tag_name"' | cut -d'"' -f4 || true)

  if [[ "${http_code}" == "200" && -n "${latest_tag}" ]]; then
    echo "${latest_tag}"
  elif [[ "${http_code}" == "403" ]]; then
    echo "Warning: GitHub API rate-limited (HTTP 403). Using main branch." >&2
    echo "main"
  elif [[ "${http_code}" == "404" ]]; then
    # 404 is expected when no releases exist yet.
    echo "main"
  else
    # Transient error or network issue; fall back to main.
    echo "main"
  fi
}

# Copy a file, logging action (create/update/skip).
# Args: src dest target_repo
copy_file() {
  local src="$1"
  local dest="$2"
  local target_repo="$3"

  mkdir -p "$(dirname "${dest}")"
  if [[ -f "${dest}" ]]; then
    if diff -q "${src}" "${dest}" > /dev/null 2>&1; then
      echo "  [skip]    ${dest#"${target_repo}/"} (unchanged)"
      return
    fi
    echo "  [update]  ${dest#"${target_repo}/"}"
  else
    echo "  [create]  ${dest#"${target_repo}/"}"
  fi
  cp "${src}" "${dest}"
}
