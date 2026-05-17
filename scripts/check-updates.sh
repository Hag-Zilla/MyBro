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

MYBRO_REPO="https://github.com/Hag-Zilla/MyBro.git"
MODE="check"

usage() {
  cat <<'EOF'
Usage: check-updates.sh [--check|--apply]

  --check   Show which managed files would be updated (default)
  --apply   Copy updates into the current repository
EOF
}

if [[ $# -gt 1 ]]; then
  usage >&2
  exit 2
fi

if [[ $# -eq 1 ]]; then
  case "$1" in
    --check)
      MODE="check"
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

# Resolve the latest release tag from the GitHub API; fall back to main.
_latest_tag=$(curl -sSfL "https://api.github.com/repos/Hag-Zilla/MyBro/releases/latest" \
  2>/dev/null | grep '"tag_name"' | cut -d'"' -f4 || true)

if [[ -n "${_latest_tag}" ]]; then
  MYBRO_BRANCH="${_latest_tag}"
  echo "Using latest release: ${MYBRO_BRANCH}"
else
  MYBRO_BRANCH="main"
  echo "No release found - using branch: ${MYBRO_BRANCH}"
fi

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

ensure_gitignore_line() {
  local line="$1"
  local gitignore_path="${TARGET_REPO}/.gitignore"

  if [[ ! -f "${gitignore_path}" ]]; then
    touch "${gitignore_path}"
  fi

  if grep -Fxq "${line}" "${gitignore_path}"; then
    echo "  [skip]    .gitignore (${line})"
    return
  fi

  printf '%s\n' "${line}" >> "${gitignore_path}"
  echo "  [update]  .gitignore (${line})"
}

copy_file() {
  local src="$1"
  local dest="$2"

  mkdir -p "$(dirname "${dest}")"
  cp "${src}" "${dest}"
}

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
  echo "Run with '--apply' to copy these updates into the current repository."
  exit 0
fi

echo ""
echo "Applying updates..."
for rel in "${updates[@]}"; do
  copy_file "${TMP_DIR}/${rel}" "${TARGET_REPO}/${rel}"
  echo "  [update]  ${rel}"
done

echo ""
echo "Updating .gitignore..."
ensure_gitignore_line "# Managed by MyBro bootstrap"
ensure_gitignore_line ".github/instructions/"
ensure_gitignore_line ".github/prompts/"
ensure_gitignore_line ".github/golden-prompts/"
ensure_gitignore_line "docs/"

echo ""
echo "Done. Review changes, then commit:"
echo ""
echo "  git add .github/copilot-instructions.md .github/instructions .github/prompts .github/golden-prompts docs .gitignore"
echo "  git commit -m \"chore: update Copilot instructions from MyBro\""
