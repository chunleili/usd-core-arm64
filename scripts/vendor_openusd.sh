#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OPENUSD_INSTALL_DIR="${OPENUSD_INSTALL_DIR:-${REPO_ROOT}/.build/openusd-install}"
VENDOR_DIR="${REPO_ROOT}/src/usd_core_arm64/openusd"

if [ ! -d "${OPENUSD_INSTALL_DIR}" ]; then
  echo "ERROR: OpenUSD install path not found: ${OPENUSD_INSTALL_DIR}" >&2
  exit 1
fi

mkdir -p "${VENDOR_DIR}"

find "${VENDOR_DIR}" -mindepth 1 -maxdepth 1 ! -name "set_usd_env.sh" -exec rm -rf {} +

for item in bin include lib lib64 share; do
  if [ -d "${OPENUSD_INSTALL_DIR}/${item}" ]; then
    cp -a "${OPENUSD_INSTALL_DIR}/${item}" "${VENDOR_DIR}/"
  fi
done

if [ ! -d "${VENDOR_DIR}/lib/python/pxr" ]; then
  echo "ERROR: expected Python bindings missing: ${VENDOR_DIR}/lib/python/pxr" >&2
  exit 1
fi

echo "Vendored OpenUSD payload refreshed at ${VENDOR_DIR}"
