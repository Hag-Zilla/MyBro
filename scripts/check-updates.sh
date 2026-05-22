#!/usr/bin/env bash
# check-updates.sh — Check and apply governance updates in an already-bootstrapped repo.
#
# Usage from target repository root:
#
#   curl -sSfL https://raw.githubusercontent.com/Hag-Zilla/MyBro/main/scripts/check-updates.sh \
#     -o /tmp/check-updates.sh
#   bash /tmp/check-updates.sh --check
#   bash /tmp/check-updates.sh --apply
#   rm /tmp/check-updates.sh
#
# Requirements: git, bash 4+

set -euo pipefail

MODE="check"
BACKUP=0

usage() {
  cat <<'EOF'
Usage: check-updates.sh [--check|--diff|--apply [--backup]]

  --check    Show which managed files would be updated (default)
  --diff     Show file-by-file diffs for all pending updates
  --apply    Copy updates into the current repository
  --backup   (with --apply) Write a .bak copy next to each replaced file
EOF
}

if [[ $# -gt 2 ]]; then
  usage >&2
  exit 2
fi

if [[ $# -ge 1 ]]; then
  case "$1" in
    --check)
      MODE="check"
      ;;
    --diff)
      MODE="diff"
      ;;
    --apply)
      MODE="apply"
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
fi

if [[ $# -eq 2 ]]; then
  case "$2" in
    --backup)
      if [[ "${MODE}" != "apply" ]]; then
        echo "Error: --backup is only valid with --apply" >&2
        exit 2
      fi
      BACKUP=1
      ;;
    *)
      usage >&2
      exit 2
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

if [[ ! -f "${TARGET_REPO}/.github/copilot-instructions.md" ]]; then
  echo "Error: this repository does not appear bootstrapped yet." >&2
  echo "Run bootstrap-copilot.sh first, then run this script." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "Fetching governance files from ${MYBRO_REPO} (${MYBRO_BRANCH})..."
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

updates=()

collect_update_if_needed() {
  local src="$1"
  local dest="$2"
  local rel="$3"

  if [[ ! -f "${dest}" ]]; then
    updates+=("${rel}")
    return
  fi

  if ! diff -q "${src}" "${dest}" >/dev/null 2>&1; then
    updates+=("${rel}")
  fi
}

if [[ -f "${TMP_DIR}/.github/copilot-instructions.md" ]]; then
  collect_update_if_needed \
    "${TMP_DIR}/.github/copilot-instructions.md" \
    "${TARGET_REPO}/.github/copilot-instructions.md" \
    ".github/copilot-instructions.md"
fi

for dir in ".github/instructions" ".github/prompts" ".github/golden-prompts" "docs"; do
  if [[ -d "${TMP_DIR}/${dir}" ]]; then
    while IFS= read -r -d '' src_file; do
      rel="${src_file#"${TMP_DIR}/"}"
      collect_update_if_needed "${src_file}" "${TARGET_REPO}/${rel}" "${rel}"
    done < <(find "${TMP_DIR}/${dir}" -type f -print0)
  fi
done

if [[ ${#updates[@]} -eq 0 ]]; then
  echo "Repository is up to date with MyBro governance files."
  exit 0
fi

echo "Updates available (${#updates[@]}):"
for rel in "${updates[@]}"; do
  echo "  - ${rel}"
done

if [[ "${MODE}" == "check" ]]; then
  echo ""
  echo "Run with '--diff' to preview changes or '--apply' to apply them."
  exit 0
fi

if [[ "${MODE}" == "diff" ]]; then
  echo ""
  echo "Showing diffs for pending updates:"
  for rel in "${updates[@]}"; do
    echo ""
    echo "── ${rel} ──"
    if [[ -f "${TARGET_REPO}/${rel}" ]]; then
      diff --unified=3 "${TARGET_REPO}/${rel}" "${TMP_DIR}/${rel}" || true
    else
      echo "  (new file)"
    fi
  done
  echo ""
  echo "Run with '--apply' to apply these updates."
  exit 0
fi

# Before applying, check if any managed file has uncommitted changes.
echo ""
echo "Checking git working tree state..."
dirty_files=()
for dir in ".github/instructions" ".github/prompts" ".github/golden-prompts" "docs"; do
  if [[ -d "${dir}" ]]; then
    while IFS= read -r file; do
      dirty_files+=("${file}")
    done < <(git diff --name-only -- "${dir}" 2>/dev/null || true)
  fi
done

if [[ ${#dirty_files[@]} -gt 0 ]]; then
  echo "Error: The following managed files have uncommitted changes:" >&2
  for file in "${dirty_files[@]}"; do
    echo "  ${file}" >&2
  done
  echo "" >&2
  echo "Please commit or stash these changes before applying updates." >&2
  exit 1
fi

echo "Applying updates..."
for rel in "${updates[@]}"; do
  dest="${TARGET_REPO}/${rel}"
  if [[ "${BACKUP}" -eq 1 && -f "${dest}" ]]; then
    cp "${dest}" "${dest}.bak"
    echo "  [backup]  ${rel}.bak"
  fi
  copy_file "${TMP_DIR}/${rel}" "${dest}" "${TARGET_REPO}"
  echo "  [update]  ${rel}"
done

echo ""
echo "Done. Review changes, then commit:"
echo ""
echo "  git add .github/copilot-instructions.md .github/instructions .github/prompts .github/golden-prompts docs"
echo "  git commit -m \"chore: update Copilot instructions from MyBro\""
