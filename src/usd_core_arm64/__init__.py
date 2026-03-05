from __future__ import annotations


def activate() -> None:
    from ._bootstrap import activate as _activate

    _activate()
