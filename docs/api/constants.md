# Constants & Icons

All constants are available directly on `cui` (e.g. `cui.BUTTON_PRIMARY`) as well as via `CUI_*` aliases matching the C header (e.g. `cui.CUI_BUTTON_PRIMARY`).

## Theme

```python
THEME_LIGHT = 0
THEME_DARK = 1
```

## Accent Colors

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

## Button Variants & Control Sizes

```python
BUTTON_DEFAULT = 0
BUTTON_SECONDARY = 1
BUTTON_PRIMARY = 2
BUTTON_OUTLINE = 3
BUTTON_GHOST = 4
BUTTON_DANGER = 5
BUTTON_LINK = 6

SIZE_MD = 0
SIZE_SM = 1
SIZE_LG = 2
```

## Layout Directions, Alignment & Justification

```python
COLUMN = 0
ROW = 1
STACK = 2
GRID = 3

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

## Tones (Toast, Alert, Progress, Badge)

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

## Text Alignment & Direction

```python
TEXT_START = 0
TEXT_CENTER = 1
TEXT_RIGHT = 2
TEXT_LEFT = 3
TEXT_END = 4

DIRECTION_INHERIT = 0
DIRECTION_LTR = 1
DIRECTION_RTL = 2
DIRECTION_AUTO = 3
```

## Size Kinds & Input Flags

```python
SIZE_FIT = 0
SIZE_GROW = 1
SIZE_FIXED = 2
SIZE_PERCENT = 3

CHANGED = 1
SUBMITTED = 2
FOCUSED = 4
BLURRED = 8
```

## Renderers, File Dialogs, Tabs, Elevation & Placement

```python
RENDERER_AUTO = 0
RENDERER_OPENGL = 1
RENDERER_SOFTWARE = 2

FILE_OPEN = 0
FILE_SAVE = 1
FILE_FOLDER = 2

TABS_UNDERLINE = 0
TABS_PILL = 1

ELEVATION_NONE = 0
ELEVATION_RESTING = 1
ELEVATION_RAISED = 2
ELEVATION_FLOATING = 3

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

## Icons (168 Lucide Icons)

All 168 Lucide icons bundled in CUI 1.3.1 are exposed as uppercase `ICON_*` string constants (plus the convenience alias `ICON_TRASH = ICON_TRASH_2`) and as lowercase keys in `cui.ICONS`:

```python
ui.button("Delete", icon=cui.ICON_TRASH)
ui.icon(cui.ICONS["check"], size=20)
```

### Complete Icon Name Catalog

`activity`, `align_left`, `archive`, `arrow_down`, `arrow_left`, `arrow_right`, `arrow_up`, `arrow_up_right`, `at_sign`, `audio_lines`, `award`, `badge_check`, `battery`, `bell`, `bold`, `bookmark`, `box`, `briefcase`, `bug`, `building_2`, `calendar`, `camera`, `chart_bar`, `chart_line`, `chart_pie`, `check`, `check_check`, `chevron_down`, `chevron_left`, `chevron_right`, `chevron_up`, `chevrons_left`, `chevrons_right`, `chevrons_up_down`, `circle`, `circle_alert`, `circle_check`, `circle_dot`, `circle_help`, `circle_user`, `circle_x`, `clipboard`, `clock`, `cloud`, `code`, `command`, `compass`, `copy`, `cpu`, `credit_card`, `database`, `dollar_sign`, `dot`, `download`, `ellipsis`, `ellipsis_vertical`, `external_link`, `eye`, `eye_off`, `file`, `file_text`, `filter`, `fingerprint`, `flag`, `folder`, `folder_open`, `gift`, `git_branch`, `globe`, `grid_3x3`, `grip_vertical`, `hash`, `heart`, `history`, `house`, `image`, `inbox`, `info`, `italic`, `key_round`, `keyboard`, `layers`, `layout_dashboard`, `link`, `list`, `list_checks`, `loader_circle`, `lock`, `log_in`, `log_out`, `mail`, `map_pin`, `maximize_2`, `menu`, `message_square`, `mic`, `minimize_2`, `minus`, `monitor`, `moon`, `move`, `music`, `notebook_pen`, `package`, `palette`, `panel_left`, `paperclip`, `pause`, `pencil`, `percent`, `phone`, `play`, `plus`, `plus_circle`, `printer`, `radio`, `redo_2`, `refresh_cw`, `repeat`, `rocket`, `rotate_ccw`, `save`, `scissors`, `search`, `send`, `server`, `settings`, `share_2`, `shield`, `shopping_cart`, `shuffle`, `skip_back`, `skip_forward`, `sliders_horizontal`, `smile`, `sparkles`, `square`, `square_check`, `square_pen`, `square_terminal`, `star`, `sun`, `tag`, `target`, `terminal`, `thumbs_down`, `thumbs_up`, `trash` *(alias for `trash_2`)*, `trash_2`, `trending_down`, `trending_up`, `triangle_alert`, `type`, `underline`, `undo_2`, `unlock`, `upload`, `user`, `user_plus`, `users`, `video`, `volume_2`, `volume_x`, `wallet`, `wifi`, `x`, `zap`, `zoom_in`, `zoom_out`.
