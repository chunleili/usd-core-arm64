from __future__ import annotations

from pathlib import Path

from usd_core_arm64 import activate as _activate

_activate()

_vendor_pxr = (
    Path(__file__).resolve().parent.parent
    / "usd_core_arm64"
    / "openusd"
    / "lib"
    / "python"
    / "pxr"
)
if _vendor_pxr.is_dir():
    _vendor_pxr_s = str(_vendor_pxr)
    if _vendor_pxr_s not in __path__:
        __path__.append(_vendor_pxr_s)

__all__ = [
    "Tf",
    "Gf",
    "Trace",
    "Work",
    "Plug",
    "Vt",
    "Ts",
    "Ar",
    "Kind",
    "Sdf",
    "Sdr",
    "Pcp",
    "Usd",
    "UsdGeom",
    "UsdVol",
    "UsdMedia",
    "UsdShade",
    "UsdLux",
    "UsdProc",
    "UsdRender",
    "UsdHydra",
    "UsdRi",
    "UsdSemantics",
    "UsdSkel",
    "UsdUI",
    "UsdUtils",
    "UsdPhysics",
    "UsdValidation",
]
