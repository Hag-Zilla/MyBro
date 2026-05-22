#!/usr/bin/env bash
# bootstrap-copilot.sh — Fetch Copilot instruction files from MyBro into the current repo.
#
# Run this script from the ROOT of a new local git repository:
#
#   curl -sSfL https://raw.githubusercontent.com/Hag-Zilla/MyBro/main/scripts/bootstrap-copilot.sh \
#     -o /tmp/bootstrap-copilot.sh
#   bash /tmp/bootstrap-copilot.sh [--force]
#   rm /tmp/bootstrap-copilot.sh
#
#   — or, if you have the script locally —
#
#   bash /path/to/MyBro/scripts/bootstrap-copilot.sh [--force]
#
# Options:
#   --force    Overwrite existing files without prompting.
#
# What is fetched from Hag-Zilla/MyBro (main branch):
#   .github/copilot-instructions.md   — global Copilot behaviour rules
#   .github/instructions/             — all path-specific instruction files
#   .github/prompts/                  — all reusable prompt templates
#   .github/golden-prompts/           — scenario references and scorecards
#   docs/                             — repository standards and governance docs
#
# Requirements: git, bash 4+

set -euo pipefail

FORCE_OVERWRITE=0

if [[ $# -gt 0 ]]; then
  case "$1" in
    --force)
      FORCE_OVERWRITE=1
      ;;
    *)
      echo "Usage: bootstrap-copilot.sh [--force]" >&2
      exit 1
      ;;
  esac
fi

# Source common functions and constants.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_PATH="${SCRIPT_DIR}/_lib.sh"
LIB_URL="https://raw.githubusercontent.com/Hag-Zilla/MyBro/main/scripts/_lib.sh"

if [[ ! -f "${LIB_PATH}" ]]; then
  echo "Downloading missing _lib.sh to ${LIB_PATH}..."
  if ! curl -sSfL "${LIB_URL}" -o "${LIB_PATH}"; then
    echo "Error: failed to download required dependency _lib.sh" >&2
    exit 1
  fi
fi

# shellcheck source=_lib.sh
source "${LIB_PATH}"

# ── Resolve ref and check repo ────────────────────────────────────────────────

MYBRO_BRANCH=$(get_mybro_ref)
echo "Using MyBro: ${MYBRO_BRANCH}"

TARGET_REPO="${PWD}"

if [[ ! -d "${TARGET_REPO}/.git" ]]; then
  echo "Error: run this script from the root of a git repository." >&2
  echo "Current directory: ${TARGET_REPO}" >&2
  exit 1
fi

# ── Sparse checkout into a temp dir ──────────────────────────────────────────

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "Fetching Copilot instructions from ${MYBRO_REPO} (${MYBRO_BRANCH})..."
echo ""

git clone \
  --depth 1 \
  --filter=blob:none \
  --sparse \
  --branch "${MYBRO_BRANCH}" \
  "${MYBRO_REPO}" \
  "${TMP_DIR}" \
  --quiet

git -C "${TMP_DIR}" sparse-checkout set \
  ".github/copilot-instructions.md" \
  ".github/instructions" \
  ".github/prompts" \
  ".github/golden-prompts" \
  "docs"

# ── Copy into current repo ────────────────────────────────────────────────────

if [[ -f "${TMP_DIR}/.github/copilot-instructions.md" ]]; then
  copy_file \
    "${TMP_DIR}/.github/copilot-instructions.md" \
    "${TARGET_REPO}/.github/copilot-instructions.md" \
    "${TARGET_REPO}"
fi

for dir in "${MYBRO_MANAGED_DIRS[@]}"; do
  if [[ -d "${TMP_DIR}/${dir}" ]]; then
    while IFS= read -r -d '' src_file; do
      rel="${src_file#"${TMP_DIR}/"}"
      copy_file "${src_file}" "${TARGET_REPO}/${rel}" "${TARGET_REPO}"
    done < <(find "${TMP_DIR}/${dir}" -type f -print0)
  fi
done

echo ""
echo "Done. Review the added files, then commit:"
echo ""
echo "  git add .github/copilot-instructions.md .github/instructions .github/prompts .github/golden-prompts docs"
echo "  git commit -m \"chore: add Copilot instructions from MyBro\""
