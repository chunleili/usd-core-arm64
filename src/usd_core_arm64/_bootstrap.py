from __future__ import annotations

import os
import sys
from pathlib import Path

_ACTIVATED = False


def _prepend_env_path(var_name: str, value: Path) -> None:
    value_s = str(value)
    cur = os.environ.get(var_name)
    if not cur:
        os.environ[var_name] = value_s
        return

    parts = [p for p in cur.split(os.pathsep) if p]
    if value_s in parts:
        return

    os.environ[var_name] = value_s + os.pathsep + cur


def activate() -> None:
    global _ACTIVATED
    if _ACTIVATED:
        return

    pkg_root = Path(__file__).resolve().parent
    usd_root = pkg_root / "openusd"
    lib_root = usd_root / "lib"
    lib64_root = usd_root / "lib64"
    py_root = lib_root / "python"
    plugin_root = lib_root / "usd"

    if py_root.is_dir():
        py_root_s = str(py_root)
        if py_root_s not in sys.path:
            sys.path.insert(0, py_root_s)
        _prepend_env_path("PYTHONPATH", py_root)

    if lib_root.is_dir():
        _prepend_env_path("LD_LIBRARY_PATH", lib_root)

    if lib64_root.is_dir():
        _prepend_env_path("LD_LIBRARY_PATH", lib64_root)

    if plugin_root.is_dir():
        _prepend_env_path("PXR_PLUGINPATH_NAME", plugin_root)

    os.environ.setdefault("USD_ROOT", str(usd_root))
    _ACTIVATED = True
