# usd-core-arm64

`usd-core-arm64` 用于打包 Linux `aarch64` 平台的 OpenUSD Python 绑定 wheel（当前固定 OpenUSD `v26.03`）。

## Third-party 依赖管理

- OpenUSD 通过 git submodule 管理：`third_party/OpenUSD`
- `.gitmodules` 设置为 `branch = release`，方便后续按 release 分支升级
- 日常构建默认使用 superproject 已固定的 submodule commit，保证可复现

初始化:

```bash
git submodule update --init --recursive
```

如需主动跟踪 OpenUSD release 分支最新提交:

```bash
OPENUSD_TRACK_RELEASE_BRANCH=1 ./scripts/sync_third_party.sh
```

## 一键脚本（从编译到发布）

入口脚本:

```bash
./scripts/release_pipeline.sh --publish-target none
```

可选发布目标:

```bash
./scripts/release_pipeline.sh --publish-target testpypi
./scripts/release_pipeline.sh --publish-target pypi
```

发布前需要 token:

```bash
export UV_PUBLISH_TOKEN="pypi-***"
```

脚本会执行:

1. 同步 submodule（`scripts/sync_third_party.sh`）
2. 编译 OpenUSD（`scripts/build_openusd.sh`）
3. 刷新 vendored payload（`scripts/vendor_openusd.sh`）
4. `uv build --wheel`
5. wheel 烟测（`import pxr` + `Usd.GetVersion()`）
6. 按目标发布到 TestPyPI/PyPI（可选）

## 构建环境预检查

```bash
./scripts/install_build_deps.sh
```

该脚本只做工具检查（`git/cmake/uv/c++/python`），不会调用任何系统包管理器。

## GitHub Actions

工作流: `.github/workflows/release.yml`

触发方式:

- `push` tag `v*` 时自动构建并发布到 PyPI（需要 `PYPI_API_TOKEN`）
- `workflow_dispatch` 手动选择 `none/testpypi/pypi`
- 运行器使用 self-hosted SLES ARM64 标签：`self-hosted, linux, arm64, suse-enterprise`

需要配置的 Secrets:

- `PYPI_API_TOKEN`
- `TEST_PYPI_API_TOKEN`

如果需要自定义 wheel 平台 tag，可设置环境变量:

```bash
export USD_CORE_WHEEL_PLATFORM_TAG="manylinux_2_38_aarch64"
```
