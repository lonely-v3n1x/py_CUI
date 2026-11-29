"""Build script for cui-py.

The package metadata lives in pyproject.toml. This file only describes the C
extension, because it needs platform-specific link libraries that setuptools
cannot infer from the sources alone.

The bundled CUI header is amalgamated: ``src/cui/vendor/cui_single.h`` holds
the whole library and emits its implementation in ``src/cui/_cui_impl.c``,
which defines ``CUI_IMPLEMENTATION`` before including the header. Cython
compiles ``src/cui/_cui.pyx`` against the declarations only, keeping rebuilds
fast while linking CUI directly into the extension module.

On Linux the window backend is X11. libGL is loaded with ``dlopen`` at run
time (so the wheel also works on machines without a GPU), which leaves
``X11``, ``dl``, ``pthread`` and ``m`` as the only link-time dependencies.
"""

import sys

from Cython.Build import cythonize
from setuptools import Extension, setup
from setuptools.command.build_ext import build_ext


def libraries() -> list[str]:
    if sys.platform.startswith("linux"):
        return ["X11", "dl", "pthread", "m"]
    if sys.platform == "darwin":
        # Cocoa, QuartzCore and OpenGL are frameworks; libc and libdl are implicit.
        return []
    if sys.platform == "win32":
        # user32/gdi32/opengl32/shell32/imm32/dwmapi/comdlg32/ole32: the Win32
        # backend's requirements. MSVC links them from the code's own directives
        # where they are pragmas, but naming them here keeps MinGW working.
        return [
            "user32",
            "gdi32",
            "opengl32",
            "shell32",
            "imm32",
            "dwmapi",
            "comdlg32",
            "ole32",
            "advapi32",
        ]
    return []


class BuildExt(build_ext):
    """Apply compiler-specific flags cleanly for MSVC, MinGW, GCC, and Clang."""

    def build_extensions(self) -> None:
        compiler_type = self.compiler.compiler_type
        if sys.platform == "darwin" and ".m" not in self.compiler.src_extensions:
            self.compiler.src_extensions.append(".m")
        for ext in self.extensions:
            if sys.platform == "darwin":
                # _cui_impl.m compiles as Objective-C via its .m suffix;
                # CUI's Cocoa backend requires ARC.
                ext.extra_compile_args = list(ext.extra_compile_args) + ["-fobjc-arc"]
            elif sys.platform == "win32":
                if compiler_type == "msvc":
                    ext.extra_compile_args = list(ext.extra_compile_args) + ["/utf-8"]
                else:
                    ext.extra_compile_args = list(ext.extra_compile_args) + [
                        "-std=c99",
                        "-finput-charset=UTF-8",
                    ]
            else:
                # CUI's X11 backend uses clock_gettime and fd_set.
                ext.extra_compile_args = list(ext.extra_compile_args) + ["-std=c99"]
        super().build_extensions()


extra_link_args: list[str] = []
if sys.platform == "darwin":
    for framework in ("Cocoa", "QuartzCore", "OpenGL"):
        extra_link_args += ["-framework", framework]

impl_source = (
    "src/cui/_cui_impl.m" if sys.platform == "darwin" else "src/cui/_cui_impl.c"
)

ext = Extension(
    name="cui._cui",
    sources=["src/cui/_cui.pyx", impl_source],
    include_dirs=["src/cui/vendor"],
    depends=["src/cui/_cui.pxd", "src/cui/vendor/cui_single.h"],
    libraries=libraries(),
    extra_link_args=extra_link_args,
)

setup(
    cmdclass={"build_ext": BuildExt},
    ext_modules=cythonize(
        [ext],
        language_level="3",
        compiler_directives={"binding": True, "embedsignature": False},
        # The .c file is a build artefact; shipping it is not required.
        build_dir="build/cython",
    ),
)
