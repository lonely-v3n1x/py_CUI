"""Shared fixtures for the cui-py test suite.

All tests use a hidden software-rendered window so nothing flashes on screen.
On Linux/BSD, window tests skip automatically when no display is available
(CI provides Xvfb); on macOS and Windows the native windowing system is used.
"""

from __future__ import annotations

import os
import sys
from pathlib import Path

import pytest

try:
    import cui
except ImportError:
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "src"))
    import cui


def display_available() -> bool:
    """Return True when a native or X11/Wayland display is available."""
    if sys.platform in ("darwin", "win32"):
        return True
    return bool(os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY"))


@pytest.fixture(scope="session")
def has_display() -> bool:
    """True when a display is available for window tests."""
    return display_available()


@pytest.fixture
def app(has_display: bool):
    """A hidden 640x480 window driven manually with app.frame()."""
    if not has_display:
        pytest.skip("no display available")
    a = cui.App(
        "pytest",
        640,
        480,
        hidden=True,
        continuous=True,
        renderer=cui.RENDERER_SOFTWARE,
    )
    yield a
    a.quit()


def pump(a: cui.App, frame, n: int = 1) -> bool:
    """Run ``frame`` for ``n`` frames; returns True if the loop closed."""
    for _ in range(n):
        if not a.frame():
            return True
        frame(a.ctx)
    return False
