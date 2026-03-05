from __future__ import annotations

import os
import sys
import sysconfig

from setuptools import Distribution
from setuptools import setup
try:
    from setuptools.command.bdist_wheel import bdist_wheel as _bdist_wheel
except ImportError:
    from wheel.bdist_wheel import bdist_wheel as _bdist_wheel


class BinaryDistribution(Distribution):
    def has_ext_modules(self) -> bool:
        return True

    def is_pure(self) -> bool:
        return False


class bdist_wheel(_bdist_wheel):
    def finalize_options(self) -> None:
        super().finalize_options()
        self.root_is_pure = False

    def get_tag(self) -> tuple[str, str, str]:
        python_tag = f"cp{sys.version_info.major}{sys.version_info.minor}"
        platform_tag = os.environ.get("USD_CORE_WHEEL_PLATFORM_TAG")
        if not platform_tag:
            platform_tag = sysconfig.get_platform().replace("-", "_").replace(".", "_")
        return (python_tag, python_tag, platform_tag)


cmdclass = {"bdist_wheel": bdist_wheel}

setup(cmdclass=cmdclass, distclass=BinaryDistribution)
