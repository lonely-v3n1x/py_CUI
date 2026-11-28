"""CUI: Python bindings for the CUI immediate-mode UI library.

CUI draws native desktop interfaces from plain function calls. You
describe the whole interface every frame and CUI works out what changed:

    import cui

    def frame(ui):
        ui.heading("Hello, CUI", 1)
        if ui.button("Click me", variant=cui.BUTTON_PRIMARY):
            ui.toast("Clicked", "from Python")

    app = cui.App("My app", 900, 600)
    app.run(frame)

The compiled part lives in ``cui._cui``; this package re-exports it, adds the
typing surface and the icon table, and keeps the ``CUI_*`` aliases working
(``cui.CUI_BUTTON_PRIMARY`` is ``cui.BUTTON_PRIMARY``).

Threading: an ``App`` and the ``UI`` it hands to your frame callback belong to
one thread. Do slow work on another thread, share plain data with it, and read
that data in the frame callback. ``App.frame()`` releases the GIL while it
waits for input, so other Python threads keep running while the window is
idle.
"""

from __future__ import annotations

from . import _cui
from ._cui import *  # noqa: F401,F403
from ._cui import __getattr__  # noqa: F401  (the CUI_* alias lookup)
from ._version import CUI_VERSION, __version__

__all__ = [name for name in dir(_cui) if not name.startswith("_")] + [
    "__version__",
    "CUI_VERSION",
]
