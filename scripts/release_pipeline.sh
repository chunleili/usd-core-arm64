#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: scripts/release_pipeline.sh [options]

Options:
  --publish-target <none|testpypi|pypi>  Publish destination (default: none)
  --skip-third-party-sync                Skip submodule sync/update
  --skip-openusd-build                   Skip OpenUSD build (still runs vendoring)
  --skip-smoke-test                      Skip wheel install/import smoke test
  -h, --help                             Show this message
USAGE
}

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: required command '$1' not found." >&2
    exit 1
  fi
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

publish_target="none"
skip_third_party_sync=0
skip_openusd_build=0
skip_smoke_test=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --publish-target)
      publish_target="${2:-}"
      shift 2
      ;;
    --skip-third-party-sync)
      skip_third_party_sync=1
      shift
      ;;
    --skip-openusd-build)
      skip_openusd_build=1
      shift
      ;;
    --skip-smoke-test)
      skip_smoke_test=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

case "${publish_target}" in
  none|testpypi|pypi)
    ;;
  *)
    echo "ERROR: invalid --publish-target value: ${publish_target}" >&2
    exit 1
    ;;
esac

need_cmd uv

if [ "${skip_third_party_sync}" -eq 0 ]; then
  "${SCRIPT_DIR}/sync_third_party.sh"
fi

if [ "${skip_openusd_build}" -eq 0 ]; then
  "${SCRIPT_DIR}/build_openusd.sh"
fi

"${SCRIPT_DIR}/vendor_openusd.sh"

rm -rf "${REPO_ROOT}/dist"
uv build --wheel

wheel_path="$(ls -1 "${REPO_ROOT}"/dist/*.whl | head -n 1)"
if [ -z "${wheel_path}" ]; then
  echo "ERROR: wheel not found under dist/." >&2
  exit 1
fi

echo "Built wheel: ${wheel_path}"

if [ "${skip_smoke_test}" -eq 0 ]; then
  rm -rf "${REPO_ROOT}/.venv-verify"
  uv venv "${REPO_ROOT}/.venv-verify" --python 3.11
  uv pip install --python "${REPO_ROOT}/.venv-verify/bin/python" "${wheel_path}"
  "${REPO_ROOT}/.venv-verify/bin/python" -c "from pxr import Usd; print(Usd.GetVersion())"
fi

if [ "${publish_target}" = "testpypi" ]; then
  if [ -z "${UV_PUBLISH_TOKEN:-}" ]; then
    echo "ERROR: UV_PUBLISH_TOKEN is required for publishing." >&2
    exit 1
  fi
  uv publish --publish-url https://test.pypi.org/legacy/ "${wheel_path}"
elif [ "${publish_target}" = "pypi" ]; then
  if [ -z "${UV_PUBLISH_TOKEN:-}" ]; then
    echo "ERROR: UV_PUBLISH_TOKEN is required for publishing." >&2
    exit 1
  fi
  uv publish "${wheel_path}"
else
  echo "Publish skipped (--publish-target none)."
fi
