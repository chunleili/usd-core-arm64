#!/usr/bin/env bash
set -euo pipefail

need_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "ERROR: required command '$1' not found." >&2
    exit 1
  fi
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
OPENUSD_SRC="${OPENUSD_SRC:-${REPO_ROOT}/third_party/OpenUSD}"
OPENUSD_INSTALL_DIR="${OPENUSD_INSTALL_DIR:-${REPO_ROOT}/.build/openusd-install}"
OPENUSD_BUILD_DIR="${OPENUSD_BUILD_DIR:-${REPO_ROOT}/.build/openusd-build}"
OPENUSD_SRC_CACHE="${OPENUSD_SRC_CACHE:-${REPO_ROOT}/.build/openusd-src}"
TOOLS_VENV="${OPENUSD_TOOLS_VENV:-${REPO_ROOT}/.build/openusd-tools-venv}"

if [ -n "${PYTHON_BIN:-}" ]; then
  python_bin="${PYTHON_BIN}"
elif [ -x "${HOME}/.local/bin/python3.11" ]; then
  python_bin="${HOME}/.local/bin/python3.11"
elif command -v python3.11 >/dev/null 2>&1; then
  python_bin="$(command -v python3.11)"
else
  python_bin="$(command -v python3)"
fi

if [ -n "${JOBS:-}" ]; then
  jobs="${JOBS}"
else
  jobs="$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 4)"
fi

need_cmd uv
need_cmd cmake
need_cmd c++
need_cmd "${python_bin}"

if [ ! -d "${OPENUSD_SRC}" ]; then
  echo "ERROR: OpenUSD source path not found: ${OPENUSD_SRC}" >&2
  exit 1
fi

# GCC 7 does not support -Wmismatched-tags; remove it from OpenUSD defaults.
compat_file="${OPENUSD_SRC}/cmake/defaults/gccclangshareddefaults.cmake"
if [ -f "${compat_file}" ]; then
  sed -i 's/ -Wmismatched-tags//g' "${compat_file}"
fi

mkdir -p "${REPO_ROOT}/.build"
uv venv "${TOOLS_VENV}" --python "${python_bin}" --clear
uv pip install --python "${TOOLS_VENV}/bin/python" "jinja2>=3.1"

build_py="${TOOLS_VENV}/bin/python"
python_include="$("${build_py}" -c 'import sysconfig; print(sysconfig.get_path("include"))')"
python_libdir="$("${build_py}" -c 'import sysconfig; print(sysconfig.get_config_var("LIBDIR") or "")')"
python_ldlibrary="$("${build_py}" -c 'import sysconfig; print(sysconfig.get_config_var("LDLIBRARY") or "")')"
python_version="$("${build_py}" -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"

if [ -z "${python_libdir}" ] || [ -z "${python_ldlibrary}" ]; then
  echo "ERROR: unable to resolve Python library for ${build_py}" >&2
  exit 1
fi

python_library="${python_libdir}/${python_ldlibrary}"
if [ ! -f "${python_library}" ]; then
  echo "ERROR: Python library not found: ${python_library}" >&2
  exit 1
fi

rm -rf "${OPENUSD_INSTALL_DIR}" "${OPENUSD_BUILD_DIR}" "${OPENUSD_SRC_CACHE}"

"${build_py}" "${OPENUSD_SRC}/build_scripts/build_usd.py" \
  --jobs "${jobs}" \
  --build "${OPENUSD_BUILD_DIR}" \
  --src "${OPENUSD_SRC_CACHE}" \
  --build-variant release \
  --build-shared \
  --no-tests \
  --no-examples \
  --no-tutorials \
  --no-tools \
  --no-docs \
  --no-python-docs \
  --python \
  --no-imaging \
  --no-ptex \
  --no-openvdb \
  --no-openimageio \
  --no-opencolorio \
  --no-alembic \
  --no-draco \
  --no-materialx \
  --no-vulkan \
  --no-embree \
  --no-prman \
  --build-python-info "${build_py}" "${python_include}" "${python_library}" "${python_version}" \
  "${OPENUSD_INSTALL_DIR}"

echo "OpenUSD installed to ${OPENUSD_INSTALL_DIR}"
