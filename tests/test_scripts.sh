#!/usr/bin/env bash
# test_scripts.sh — Lightweight tests for bootstrap and update scripts.
#
# Run from repo root:
#   bash tests/test_scripts.sh
#
# Requirements: git, bash 4+

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BOOTSTRAP="${REPO_ROOT}/scripts/bootstrap-copilot.sh"
CHECK_UPDATES="${REPO_ROOT}/scripts/check-updates.sh"

PASS=0
FAIL=0

assert_exit() {
  local desc="$1"
  local expected="$2"
  local actual="$3"
  if [[ "${actual}" -eq "${expected}" ]]; then
    echo "  PASS  ${desc}"
    (( PASS++ )) || true
  else
    echo "  FAIL  ${desc} (expected exit=${expected}, got=${actual})"
    (( FAIL++ )) || true
  fi
}

assert_contains() {
  local desc="$1"
  local needle="$2"
  local haystack="$3"
  if echo "${haystack}" | grep -q -F -- "${needle}"; then
    echo "  PASS  ${desc}"
    (( PASS++ )) || true
  else
    echo "  FAIL  ${desc} (expected '${needle}' in output)"
    (( FAIL++ )) || true
  fi
}

# ── Test: bootstrap --help / usage ───────────────────────────────────────────

echo ""
echo "=== bootstrap-copilot.sh ==="

output=$(bash "${BOOTSTRAP}" --invalid 2>&1) && rc=$? || rc=$?
assert_exit "rejects unknown flag" 1 "${rc}"

# ── Test: bootstrap requires git repo ────────────────────────────────────────

TMP_NOROOT="$(mktemp -d)"
trap 'rm -rf "${TMP_NOROOT}"' EXIT

output=$(cd "${TMP_NOROOT}" && bash "${BOOTSTRAP}" 2>&1) && rc=$? || rc=$?
assert_exit "fails outside git repo" 1 "${rc}"
assert_contains "error message mentions git" "git repository" "${output}"

# ── Test: check-updates.sh --help ────────────────────────────────────────────

echo ""
echo "=== check-updates.sh ==="

output=$(bash "${CHECK_UPDATES}" --help 2>&1) && rc=$? || rc=$?
assert_exit "--help exits 0" 0 "${rc}"
assert_contains "--help shows --check" "--check" "${output}"
assert_contains "--help shows --diff" "--diff" "${output}"
assert_contains "--help shows --apply" "--apply" "${output}"
assert_contains "--help shows --backup" "--backup" "${output}"

output=$(bash "${CHECK_UPDATES}" --invalid 2>&1) && rc=$? || rc=$?
assert_exit "rejects unknown flag" 2 "${rc}"

output=$(bash "${CHECK_UPDATES}" --backup 2>&1) && rc=$? || rc=$?
assert_exit "--backup without --apply fails" 2 "${rc}"

# Requires git repo
output=$(cd "${TMP_NOROOT}" && bash "${CHECK_UPDATES}" 2>&1) && rc=$? || rc=$?
assert_exit "fails outside git repo" 1 "${rc}"
assert_contains "error message mentions git" "git repository" "${output}"

# Requires bootstrap (no copilot-instructions.md)
TMP_GIT="$(mktemp -d)"
git -C "${TMP_GIT}" init --quiet
output=$(cd "${TMP_GIT}" && bash "${CHECK_UPDATES}" 2>&1) && rc=$? || rc=$?
assert_exit "fails when not bootstrapped" 1 "${rc}"
assert_contains "error mentions bootstrapped" "bootstrapped" "${output}"
rm -rf "${TMP_GIT}"

# ── Test: _lib.sh functions ───────────────────────────────────────────────────

echo ""
echo "=== _lib.sh ==="

# shellcheck source=../scripts/_lib.sh
source "${REPO_ROOT}/scripts/_lib.sh"

# copy_file: creates file if missing
TMP_COPY="$(mktemp -d)"
echo "hello" > "${TMP_COPY}/src.txt"
copy_file "${TMP_COPY}/src.txt" "${TMP_COPY}/sub/dest.txt" "${TMP_COPY}" > /dev/null
assert_exit "copy_file creates destination" 0 "$([[ -f ${TMP_COPY}/sub/dest.txt ]] && echo 0 || echo 1)"
rm -rf "${TMP_COPY}"

# ── Summary ──────────────────────────────────────────────────────────────────

echo ""
echo "Results: ${PASS} passed, ${FAIL} failed"
if [[ "${FAIL}" -gt 0 ]]; then
  exit 1
fi
