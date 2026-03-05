# usd-core-arm64

[English README](README.md)

`usd-core-arm64` 用于打包 Linux `aarch64` 平台的 OpenUSD Python 绑定。
当前固定 OpenUSD 版本：`v26.03`。

## 第三方依赖管理

- OpenUSD 通过 git submodule 管理：`third_party/OpenUSD`
- `.gitmodules` 设为 `branch = release`，便于后续升级
- 日常构建默认使用 superproject 固定的 submodule commit，保证可复现

初始化 submodule：

```bash
git submodule update --init --recursive
```

如需手动跟踪 `release` 分支最新提交：

```bash
OPENUSD_TRACK_RELEASE_BRANCH=1 ./scripts/sync_third_party.sh
```

## 一条命令流水线（编译到发布）

入口命令：

```bash
./scripts/release_pipeline.sh --publish-target none
```

可选发布目标：

```bash
./scripts/release_pipeline.sh --publish-target testpypi
./scripts/release_pipeline.sh --publish-target pypi
```

发布前设置 token：

```bash
export UV_PUBLISH_TOKEN="pypi-***"
```

流水线步骤：

1. 同步 submodule（`scripts/sync_third_party.sh`）
2. 编译 OpenUSD（`scripts/build_openusd.sh`）
3. 刷新 vendored payload（`scripts/vendor_openusd.sh`）
4. `uv build --wheel`
5. 烟测（`import pxr` + `Usd.GetVersion()`）
6. 发布到 TestPyPI/PyPI（可选）

## 构建环境预检查

```bash
./scripts/install_build_deps.sh
```

该脚本只检查必要工具（`git/cmake/uv/c++/python`），**不会**调用系统包管理器。

## GitHub Actions

工作流：`.github/workflows/release.yml`

触发方式：

- push `v*` tag 自动构建并发布到 PyPI（需要 `PYPI_API_TOKEN`）
- `workflow_dispatch` 手动选择 `none/testpypi/pypi`
- 运行器标签：`self-hosted, linux, arm64, suse-enterprise`

需要配置的 secrets：

- `PYPI_API_TOKEN`
- `TEST_PYPI_API_TOKEN`

可选平台 tag 覆盖：

```bash
export USD_CORE_WHEEL_PLATFORM_TAG="manylinux_2_38_aarch64"
```
