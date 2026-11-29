# Text, Buttons & Helpers

## Text Widgets

### `ui.text(...)`
General-purpose text widget with font, size, color, alignment, wrapping, and bidi direction control.

```python
ui.text(
    "Hello, CUI!",
    font=0,
    size=14,
    color=cui.rgb(40, 40, 50),
    align=cui.TEXT_START,
    nowrap=False,
    tabular=False,
    width=cui.FILL(),
    line_height=1.45,
    direction=cui.DIRECTION_INHERIT,
)
```

### Convenience Text Styles

| Method | Description |
| --- | --- |
| `ui.heading(text: str, level: int = 1)` | Section heading (`level` 1–4). |
| `ui.label(text: str)` | Form field label. |
| `ui.secondary(text: str)` | Subdued secondary copy. |
| `ui.muted(text: str)` | Low-contrast helper/caption text. |
| `ui.code(text: str)` | Monospace inline code pill. |
| `ui.kbd(keys: str)` | Keyboard shortcut badge (e.g. `"Ctrl+S"`). |
| `ui.link(text: str) -> bool` | Clickable hyperlink-styled text (returns `True` when clicked). |
| `ui.icon(name: str, size: float = 16, color=None)` | Render a Lucide icon glyph (e.g. `cui.ICON_STAR`). |

```python
ui.heading("Release Notes", 1)
ui.secondary("Version 1.0.0")
ui.code("pip install git+https://github.com/lonely-v3n1x/py_CUI.git")
ui.kbd("Ctrl+K")
if ui.link("View repository"):
    cui.open_url("https://github.com/lonely-v3n1x/py_CUI")
ui.icon(cui.ICON_ROCKET, size=20, color=cui.rgb(124, 58, 237))
```

## Buttons

### `ui.button(...) -> bool`
Returns `True` on the frame the button is clicked.

```python
if ui.button(
    "Save",
    variant=cui.BUTTON_PRIMARY,
    size=cui.SIZE_MD,
    icon=cui.ICON_SAVE,
    icon_right=None,
    disabled=False,
    loading=False,
    full_width=False,
    selected=False,
    tooltip="Save changes",
    shortcut="Ctrl+S",
    width=None,
    color=None,
):
    save()
```

Button variants: `BUTTON_DEFAULT`, `BUTTON_SECONDARY`, `BUTTON_PRIMARY`, `BUTTON_OUTLINE`, `BUTTON_GHOST`, `BUTTON_DANGER`, `BUTTON_LINK`.

### `ui.icon_button(...) -> bool`
Compact icon-only button returning `True` when clicked.

```python
if ui.icon_button(
    cui.ICON_SETTINGS,
    variant=cui.BUTTON_GHOST,
    size=cui.SIZE_MD,
    tooltip="Preferences",
    selected=False,
    color=None,
):
    open_settings()
```

## Layout Spacing

- `ui.gap(size: float)` — insert explicit spacing in logical points.
- `ui.separator()` — horizontal divider line.

## Color Helpers

Color parameters (`bg`, `border_color`, `color`, `fade_color`) accept:

- `None` (default / theme color)
- `cui.rgb(r, g, b, a=255)` or `cui.rgba(r, g, b, a=255)` — packed `0xRRGGBBAA` color
- `(r, g, b)` or `(r, g, b, a)` tuples (0–255 per channel)
- `0xRRGGBB` 24-bit integer hex literals (opaque alpha `0xFF` added automatically)

```python
primary_blue = cui.rgb(0, 122, 255)
translucent  = cui.rgba(0, 0, 0, 128)
hex_orange   = 0xFF8800
tuple_green  = (34, 197, 94)
```

## Size Constructors

Size parameters (`width`, `height`) accept either a raw number (pixels/points) or one of:

| Constructor | Meaning |
| --- | --- |
| `cui.FIT()` | Shrink-wrap to child content. |
| `cui.FILL(min_value=1.0)` | Grow to fill remaining parent space (with optional minimum points). |
| `cui.PX(v)` | Exact logical size in points. |
| `cui.PCT(p)` | Fraction of parent size (`0.5` = 50%). |
