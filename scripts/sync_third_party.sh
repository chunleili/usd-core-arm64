#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OPENUSD_DIR="${REPO_ROOT}/third_party/OpenUSD"
OPENUSD_REF="${OPENUSD_REF:-}"
TRACK_RELEASE_BRANCH="${OPENUSD_TRACK_RELEASE_BRANCH:-0}"

if [ ! -d "${REPO_ROOT}/.git" ]; then
  echo "ERROR: ${REPO_ROOT} is not a git repository." >&2
  exit 1
fi

git -C "${REPO_ROOT}" submodule sync --recursive
git -C "${REPO_ROOT}" submodule update --init --recursive third_party/OpenUSD

if [ "${TRACK_RELEASE_BRANCH}" = "1" ]; then
  git -C "${OPENUSD_DIR}" fetch origin release
  git -C "${OPENUSD_DIR}" checkout release
  git -C "${OPENUSD_DIR}" pull --ff-only origin release
fi

if [ -n "${OPENUSD_REF}" ]; then
  git -C "${OPENUSD_DIR}" fetch --tags --force origin
  git -C "${OPENUSD_DIR}" checkout "${OPENUSD_REF}"
fi

echo "OpenUSD submodule commit: $(git -C "${OPENUSD_DIR}" rev-parse HEAD)"
echo "OpenUSD submodule describe: $(git -C "${OPENUSD_DIR}" describe --tags --always --dirty)"
