# cui-py

[![CI](https://github.com/lonely-v3n1x/py_CUI/actions/workflows/ci.yml/badge.svg)](https://github.com/lonely-v3n1x/py_CUI/actions/workflows/ci.yml)
[![Docs](https://github.com/lonely-v3n1x/py_CUI/actions/workflows/docs.yml/badge.svg)](https://lonely-v3n1x.github.io/py_CUI/)
[![Python 3.10+](https://img.shields.io/badge/python-3.10%2B-blue.svg)](https://www.python.org/downloads/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Python bindings (`import cui`) for [CUI](https://github.com/yappologistic/CUI), an immediate-mode native UI library written in C.

<table>
  <tr>
    <td><img src="docs/assets/showcase-light.png" alt="cui-py Showcase (Light Theme)" /></td>
    <td><img src="docs/assets/showcase-dark.png" alt="cui-py Showcase (Dark Theme)" /></td>
  </tr>
</table>

## Features

- **Cross-platform**: Linux (X11), macOS (Cocoa), Windows (Win32)
- **Native rendering**: OpenGL with automatic software rendering fallback
- **Cython-powered**: Native performance via a single compiled extension (no external `libcui` required)
- **Full icon set**: All 168 Lucide icons included as `ICON_*` constants and `ICONS` dict
- **Type-aware**: Complete PEP 561 type stubs (`py.typed`, `_cui.pyi`) for IDE and `mypy --strict` support

## Quickstart

```python
import cui

def frame(ui: cui.UI) -> None:
    with cui.column(ui, pad=18, gap=10):
        ui.heading("Hello, CUI!", 1)
        if ui.button("Click me", variant=cui.BUTTON_PRIMARY):
            ui.toast("Clicked!", "Hello from Python", tone=cui.TONE_SUCCESS)

app = cui.App("My app", 800, 600)
app.run(frame)
```

## Installation

**Requirements:**
- Python 3.10+
- A C compiler (GCC/Clang on Linux, Xcode Command Line Tools on macOS, MSVC or MinGW on Windows)
- On Linux, X11 development headers (`libx11-dev` / `libX11-devel`)

Install system dependencies on Linux:

```bash
# Debian/Ubuntu
sudo apt install libx11-dev

# Fedora
sudo dnf install libX11-devel
```

Prebuilt wheels for Linux, macOS (Universal2), and Windows are attached to every [GitHub Release](https://github.com/lonely-v3n1x/py_CUI/releases).

Install directly from GitHub:

```bash
pip install git+https://github.com/lonely-v3n1x/py_CUI.git
```

Or clone and install locally:

```bash
git clone https://github.com/lonely-v3n1x/py_CUI.git
cd py_CUI
pip install .
```

## Development

```bash
git clone https://github.com/lonely-v3n1x/py_CUI.git
cd py_CUI
pip install -e ".[dev]"
python -m pytest tests/ -v
```

On headless Linux (no `$DISPLAY`), run tests under Xvfb:

```bash
xvfb-run -a python -m pytest tests/ -v
```

Run the example apps:

```bash
python examples/hello.py
python examples/showcase.py           # light theme
python examples/showcase.py --theme dark
```

## API Overview

### `App` class

```python
app = cui.App(
    title="Title",
    width=800,
    height=600,
    hidden=False,
    continuous=False,
    renderer=cui.RENDERER_AUTO,
    theme=cui.THEME_LIGHT,
    accent=cui.ACCENT_BLUE,
)

# Window control
app.set_title("New title")
app.set_size(1024, 768)
app.quit()

# Frame clock
app.time()               # seconds since creation
app.delta_time()         # seconds since previous frame
app.dpi_scale()          # 1.0 on standard, 2.0 on Retina
app.needs_redraw()       # true while animating
app.request_redraw()     # force another frame
app.request_wakeup(0.1)  # wakeup after N seconds
```

### `UI` context

Your frame callback receives a `UI` object:

```python
ui.text("Hello")
ui.heading("Title", level=1)
clicked = ui.button("Label", variant=cui.BUTTON_PRIMARY)
changed = ui.checkbox("Agree", agree)                 # agree = [False]
text, flags = ui.input("id", text, label="Name")      # flags: CHANGED | SUBMITTED | ...
```

### Containers

```python
with cui.card(ui, pad=16, gap=8):
    ui.heading("Card")

with cui.scroll(ui, height=cui.PX(200)):
    ui.text("Scrollable content")

ratio = [0.3]
with cui.split(ui, "split", ratio=ratio):
    ui.text("left")
    ui.split_next()
    ui.text("right")
```

### Constants

```python
cui.BUTTON_PRIMARY, cui.BUTTON_DANGER, ...  # button variants
cui.TONE_SUCCESS, cui.TONE_WARNING, ...     # toast/alert/badge tones
cui.ACCENT_BLUE, cui.ACCENT_GREEN, ...      # theme accents
cui.THEME_LIGHT, cui.THEME_DARK
cui.ICON_CHECK, cui.ICON_X, cui.ICON_PLUS, ...  # 168 icons (+ ICONS dict)
```

## Documentation

Full hosted documentation is available at **[lonely-v3n1x.github.io/py_CUI](https://lonely-v3n1x.github.io/py_CUI/)**, or browse the Markdown docs directly:

- [Quickstart](docs/quickstart.md) & [Examples](docs/examples.md)
- [App Reference](docs/api/app.md) & [UI Context](docs/api/ui.md)
- [Text, Buttons & Helpers](docs/api/text_buttons.md)
- [Containers](docs/api/containers.md), [Inputs](docs/api/inputs.md), [Selection](docs/api/selection.md)
- [Feedback](docs/api/feedback.md), [Menus & Dialogs](docs/api/menu_dialog.md)
- [Constants & 168 Lucide Icons](docs/api/constants.md)

## Limitations

- **Immediate mode** — describe the entire UI every frame (no retained Python widget tree)
- **No async event loop** — blocking window loop; run slow work on background threads (`App.frame()` releases the GIL while waiting for events)
- **X11 on Linux** — uses X11 directly (works on Wayland via XWayland)

## License

MIT — see [LICENSE](LICENSE) and the bundled third-party licenses in `src/cui/vendor/` (CUI MIT, Inter & Geist SIL OFL 1.1, Lucide ISC, Unicode License V3, and stb Public Domain/MIT).

## Changelog

See [CHANGELOG.md](CHANGELOG.md).
