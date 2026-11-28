# Constants

## Theme

```python
THEME_LIGHT = 0
THEME_DARK = 1
```

## Accent colors

```python
ACCENT_NEUTRAL = 0
ACCENT_VIOLET = 1
ACCENT_BLUE = 2
ACCENT_GREEN = 3
ACCENT_AMBER = 4
ACCENT_ORANGE = 5
ACCENT_CORAL = 6
ACCENT_ROSE = 7
ACCENT_COUNT = 8
```

## Layout directions

```python
COLUMN = 0
ROW = 1
STACK = 2
GRID = 3
```

## Button variants

```python
BUTTON_DEFAULT = 0
BUTTON_SECONDARY = 1
BUTTON_PRIMARY = 2
BUTTON_OUTLINE = 3
BUTTON_GHOST = 4
BUTTON_DANGER = 5
BUTTON_LINK = 6
```

## Control sizes

```python
SIZE_MD = 0
SIZE_SM = 1
SIZE_LG = 2
```

## Alignment / Justification

```python
ALIGN_DEFAULT = 0
ALIGN_START = 1
ALIGN_CENTER = 2
ALIGN_END = 3
ALIGN_STRETCH = 4

JUSTIFY_START = 0
JUSTIFY_CENTER = 1
JUSTIFY_END = 2
JUSTIFY_BETWEEN = 3
JUSTIFY_AROUND = 4
```

## Toast tones

```python
TONE_NEUTRAL = 0
TONE_INFO = 1
TONE_SUCCESS = 2
TONE_WARNING = 3
TONE_DANGER = 4
TONE_VIOLET = 5
TONE_TEAL = 6
TONE_ROSE = 7
TONE_ACCENT = 8
```

## Text alignment

```python
TEXT_START = 0
TEXT_CENTER = 1
TEXT_RIGHT = 2
TEXT_LEFT = 3
TEXT_END = 4
```

## Size kinds

```python
SIZE_FIT = 0
SIZE_GROW = 1
SIZE_FIXED = 2
SIZE_PERCENT = 3
```

## Input flags

```python
CHANGED = 1
SUBMITTED = 2
FOCUSED = 4
BLURRED = 8
```

## Renderers

```python
RENDERER_AUTO = 0
RENDERER_OPENGL = 1
RENDERER_SOFTWARE = 2
```

## File dialog kinds

```python
FILE_OPEN = 0
FILE_SAVE = 1
FILE_FOLDER = 2
```

## Tab variants

```python
TABS_UNDERLINE = 0
TABS_PILL = 1
```

## Elevation (shadows)

```python
ELEVATION_NONE = 0
ELEVATION_RESTING = 1
ELEVATION_RAISED = 2
ELEVATION_FLOATING = 3
```

## Menu placements

```python
PLACE_BOTTOM_START = 0
PLACE_BOTTOM = 1
PLACE_BOTTOM_END = 2
PLACE_TOP_START = 3
PLACE_TOP = 4
PLACE_TOP_END = 5
PLACE_RIGHT_START = 6
PLACE_LEFT_START = 7
PLACE_RIGHT = 8
PLACE_LEFT = 9
```

## Direction

```python
DIRECTION_INHERIT = 0
DIRECTION_LTR = 1
DIRECTION_RTL = 2
DIRECTION_AUTO = 3
```

## Icons

All 168 Lucide icons exposed as `ICON_*` and in the `ICONS` dict:

```python
ICON_CHECK, ICON_X, ICON_PLUS, ICON_MINUS, ICON_CHEVRON_DOWN, ...
```

Access via dict (lowercase):
```python
cui.ICONS["check"]
```