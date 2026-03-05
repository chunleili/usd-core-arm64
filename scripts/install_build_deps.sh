#!/usr/bin/env bash
set -euo pipefail

missing=()

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    missing+=("$1")
  fi
}

require_cmd git
require_cmd cmake
require_cmd uv

if ! command -v c++ >/dev/null 2>&1 && ! command -v g++ >/dev/null 2>&1; then
  missing+=("c++/g++")
fi

if ! command -v python3.11 >/dev/null 2>&1 && ! command -v python3 >/dev/null 2>&1; then
  missing+=("python3.11/python3")
fi

if [ "${#missing[@]}" -gt 0 ]; then
  echo "ERROR: missing required build tools:" >&2
  for item in "${missing[@]}"; do
    echo "  - ${item}" >&2
  done
  echo "This script intentionally does not use package managers." >&2
  exit 1
fi

echo "Build environment check passed."
echo "No package manager command was executed."

if command -v python3.11 >/dev/null 2>&1; then
  py_bin="$(command -v python3.11)"
else
  py_bin="$(command -v python3)"
fi

echo "Detected tools:"
echo "  git:   $(command -v git)"
echo "  cmake: $(command -v cmake)"
echo "  uv:    $(command -v uv)"
if command -v c++ >/dev/null 2>&1; then
  echo "  c++:   $(command -v c++)"
else
  echo "  g++:   $(command -v g++)"
fi
echo "  python:${py_bin}"

if command -v ninja >/dev/null 2>&1; then
  echo "  ninja: $(command -v ninja)"
else
  echo "  ninja: not found (will fall back to makefiles)"
fi
