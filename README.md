# usd-core-arm64

[中文 README](README.zh-CN.md)

`usd-core-arm64` packages OpenUSD Python bindings for Linux `aarch64`.
Current pinned OpenUSD version: `v26.03`.

## Third-party dependency management

- OpenUSD is managed as a git submodule: `third_party/OpenUSD`
- `.gitmodules` is set to `branch = release` for easier future upgrades
- Daily builds use the superproject-pinned submodule commit for reproducibility

Initialize submodules:

```bash
git submodule update --init --recursive
```

Track the latest `release` branch commit manually:

```bash
OPENUSD_TRACK_RELEASE_BRANCH=1 ./scripts/sync_third_party.sh
```

## One-command pipeline (build to publish)

Entry command:

```bash
./scripts/release_pipeline.sh --publish-target none
```

Optional publish targets:

```bash
./scripts/release_pipeline.sh --publish-target testpypi
./scripts/release_pipeline.sh --publish-target pypi
```

Set token before publishing:

```bash
export UV_PUBLISH_TOKEN="pypi-***"
```

Pipeline steps:

1. Sync submodule (`scripts/sync_third_party.sh`)
2. Build OpenUSD (`scripts/build_openusd.sh`)
3. Refresh vendored payload (`scripts/vendor_openusd.sh`)
4. `uv build --wheel`
5. Smoke test (`import pxr` + `Usd.GetVersion()`)
6. Publish to TestPyPI/PyPI (optional)

## Build environment precheck

```bash
./scripts/install_build_deps.sh
```

This script only checks required tools (`git/cmake/uv/c++/python`) and does **not** call any system package manager.

## GitHub Actions

Workflow: `.github/workflows/release.yml`

Triggers:

- Push tag `v*` to auto build and publish to PyPI (requires `PYPI_API_TOKEN`)
- `workflow_dispatch` with `none/testpypi/pypi`
- Runner labels: `self-hosted, linux, arm64, suse-enterprise`

Required secrets:

- `PYPI_API_TOKEN`
- `TEST_PYPI_API_TOKEN`

Optional platform tag override:

```bash
export USD_CORE_WHEEL_PLATFORM_TAG="manylinux_2_38_aarch64"
```
