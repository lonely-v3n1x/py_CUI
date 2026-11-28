"""Type stubs for the CUI Python bindings."""

from __future__ import annotations

from collections.abc import Callable
from contextlib import AbstractContextManager
from typing import Any, Literal

_Color = int | tuple[int, int, int] | tuple[int, int, int, int] | None
_Size = float | tuple[int, float] | None

# ---- version --------------------------------------------------------------

__version__: str

# ---- theme constants ------------------------------------------------------

THEME_LIGHT: Literal[0]
THEME_DARK: Literal[1]

# ---- accent constants -----------------------------------------------------

ACCENT_NEUTRAL: Literal[0]
ACCENT_VIOLET: Literal[1]
ACCENT_BLUE: Literal[2]
ACCENT_GREEN: Literal[3]
ACCENT_AMBER: Literal[4]
ACCENT_ORANGE: Literal[5]
ACCENT_CORAL: Literal[6]
ACCENT_ROSE: Literal[7]
ACCENT_COUNT: Literal[8]

# ---- button variants ------------------------------------------------------

BUTTON_DEFAULT: Literal[0]
BUTTON_SECONDARY: Literal[1]
BUTTON_PRIMARY: Literal[2]
BUTTON_OUTLINE: Literal[3]
BUTTON_GHOST: Literal[4]
BUTTON_DANGER: Literal[5]
BUTTON_LINK: Literal[6]

# ---- control sizes --------------------------------------------------------

SIZE_MD: Literal[0]
SIZE_SM: Literal[1]
SIZE_LG: Literal[2]

# ---- layout directions ----------------------------------------------------

COLUMN: Literal[0]
ROW: Literal[1]
STACK: Literal[2]
GRID: Literal[3]

# ---- alignment ------------------------------------------------------------

ALIGN_DEFAULT: Literal[0]
ALIGN_START: Literal[1]
ALIGN_CENTER: Literal[2]
ALIGN_END: Literal[3]
ALIGN_STRETCH: Literal[4]

# ---- justification --------------------------------------------------------

JUSTIFY_START: Literal[0]
JUSTIFY_CENTER: Literal[1]
JUSTIFY_END: Literal[2]
JUSTIFY_BETWEEN: Literal[3]
JUSTIFY_AROUND: Literal[4]

# ---- tones ----------------------------------------------------------------

TONE_NEUTRAL: Literal[0]
TONE_INFO: Literal[1]
TONE_SUCCESS: Literal[2]
TONE_WARNING: Literal[3]
TONE_DANGER: Literal[4]
TONE_VIOLET: Literal[5]
TONE_TEAL: Literal[6]
TONE_ROSE: Literal[7]
TONE_ACCENT: Literal[8]

# ---- text alignment -------------------------------------------------------

TEXT_START: Literal[0]
TEXT_CENTER: Literal[1]
TEXT_RIGHT: Literal[2]
TEXT_LEFT: Literal[3]
TEXT_END: Literal[4]

# ---- size kinds -----------------------------------------------------------

SIZE_FIT: Literal[0]
SIZE_GROW: Literal[1]
SIZE_FIXED: Literal[2]
SIZE_PERCENT: Literal[3]

# ---- input return flags ---------------------------------------------------

CHANGED: Literal[1]
SUBMITTED: Literal[2]
FOCUSED: Literal[4]
BLURRED: Literal[8]

# ---- renderers ------------------------------------------------------------

RENDERER_AUTO: Literal[0]
RENDERER_OPENGL: Literal[1]
RENDERER_SOFTWARE: Literal[2]

# ---- file dialog kinds ----------------------------------------------------

FILE_OPEN: Literal[0]
FILE_SAVE: Literal[1]
FILE_FOLDER: Literal[2]

# ---- misc -----------------------------------------------------------------

NONE: None

# ---- placement ------------------------------------------------------------

PLACE_BOTTOM_START: Literal[0]
PLACE_BOTTOM: Literal[1]
PLACE_BOTTOM_END: Literal[2]
PLACE_TOP_START: Literal[3]
PLACE_TOP: Literal[4]
PLACE_TOP_END: Literal[5]
PLACE_RIGHT_START: Literal[6]
PLACE_LEFT_START: Literal[7]
PLACE_RIGHT: Literal[8]
PLACE_LEFT: Literal[9]

# ---- elevation ------------------------------------------------------------

ELEVATION_NONE: Literal[0]
ELEVATION_RESTING: Literal[1]
ELEVATION_RAISED: Literal[2]
ELEVATION_FLOATING: Literal[3]

# ---- tab variants ---------------------------------------------------------

TABS_UNDERLINE: Literal[0]
TABS_PILL: Literal[1]

# ---- text direction -------------------------------------------------------

DIRECTION_INHERIT: Literal[0]
DIRECTION_LTR: Literal[1]
DIRECTION_RTL: Literal[2]
DIRECTION_AUTO: Literal[3]

# ---- icons (168 Lucide icons + ICON_TRASH alias) --------------------------

ICONS: dict[str, str]

ICON_CHECK: str
ICON_X: str
ICON_PLUS: str
ICON_MINUS: str
ICON_CHEVRON_DOWN: str
ICON_CHEVRON_UP: str
ICON_CHEVRON_LEFT: str
ICON_CHEVRON_RIGHT: str
ICON_CHEVRONS_UP_DOWN: str
ICON_CHEVRONS_LEFT: str
ICON_CHEVRONS_RIGHT: str
ICON_SEARCH: str
ICON_SETTINGS: str
ICON_USER: str
ICON_USERS: str
ICON_HOUSE: str
ICON_BELL: str
ICON_MAIL: str
ICON_CALENDAR: str
ICON_CLOCK: str
ICON_TRASH_2: str
ICON_PENCIL: str
ICON_COPY: str
ICON_CHECK_CHECK: str
ICON_EYE: str
ICON_EYE_OFF: str
ICON_LOCK: str
ICON_UNLOCK: str
ICON_STAR: str
ICON_HEART: str
ICON_INFO: str
ICON_CIRCLE_ALERT: str
ICON_TRIANGLE_ALERT: str
ICON_CIRCLE_CHECK: str
ICON_CIRCLE_X: str
ICON_CIRCLE_HELP: str
ICON_ELLIPSIS: str
ICON_ELLIPSIS_VERTICAL: str
ICON_MENU: str
ICON_PANEL_LEFT: str
ICON_SUN: str
ICON_MOON: str
ICON_MONITOR: str
ICON_DOWNLOAD: str
ICON_UPLOAD: str
ICON_FILE: str
ICON_FOLDER: str
ICON_FOLDER_OPEN: str
ICON_IMAGE: str
ICON_LINK: str
ICON_EXTERNAL_LINK: str
ICON_LOG_OUT: str
ICON_LOG_IN: str
ICON_ARROW_RIGHT: str
ICON_ARROW_LEFT: str
ICON_ARROW_UP: str
ICON_ARROW_DOWN: str
ICON_ARROW_UP_RIGHT: str
ICON_REFRESH_CW: str
ICON_ROTATE_CCW: str
ICON_FILTER: str
ICON_SLIDERS_HORIZONTAL: str
ICON_GRIP_VERTICAL: str
ICON_LAYOUT_DASHBOARD: str
ICON_CHART_BAR: str
ICON_CHART_LINE: str
ICON_CHART_PIE: str
ICON_INBOX: str
ICON_SEND: str
ICON_MESSAGE_SQUARE: str
ICON_BOOKMARK: str
ICON_TAG: str
ICON_ZAP: str
ICON_SPARKLES: str
ICON_SHIELD: str
ICON_CREDIT_CARD: str
ICON_GLOBE: str
ICON_MAP_PIN: str
ICON_PHONE: str
ICON_PLAY: str
ICON_PAUSE: str
ICON_SQUARE_TERMINAL: str
ICON_CODE: str
ICON_TERMINAL: str
ICON_COMMAND: str
ICON_KEYBOARD: str
ICON_SAVE: str
ICON_SHARE_2: str
ICON_CLOUD: str
ICON_DATABASE: str
ICON_SERVER: str
ICON_CPU: str
ICON_WIFI: str
ICON_BATTERY: str
ICON_VOLUME_2: str
ICON_VOLUME_X: str
ICON_MIC: str
ICON_CAMERA: str
ICON_VIDEO: str
ICON_MUSIC: str
ICON_PALETTE: str
ICON_TYPE: str
ICON_BOLD: str
ICON_ITALIC: str
ICON_UNDERLINE: str
ICON_ALIGN_LEFT: str
ICON_LIST: str
ICON_LIST_CHECKS: str
ICON_GRID_3X3: str
ICON_MAXIMIZE_2: str
ICON_MINIMIZE_2: str
ICON_MOVE: str
ICON_ZOOM_IN: str
ICON_ZOOM_OUT: str
ICON_UNDO_2: str
ICON_REDO_2: str
ICON_LOADER_CIRCLE: str
ICON_CIRCLE_DOT: str
ICON_DOT: str
ICON_PLUS_CIRCLE: str
ICON_PACKAGE: str
ICON_BOX: str
ICON_LAYERS: str
ICON_GIT_BRANCH: str
ICON_ACTIVITY: str
ICON_TRENDING_UP: str
ICON_TRENDING_DOWN: str
ICON_DOLLAR_SIGN: str
ICON_SHOPPING_CART: str
ICON_WALLET: str
ICON_BRIEFCASE: str
ICON_BUILDING_2: str
ICON_FLAG: str
ICON_GIFT: str
ICON_AWARD: str
ICON_THUMBS_UP: str
ICON_THUMBS_DOWN: str
ICON_SMILE: str
ICON_AT_SIGN: str
ICON_HASH: str
ICON_PERCENT: str
ICON_PAPERCLIP: str
ICON_PRINTER: str
ICON_SCISSORS: str
ICON_CLIPBOARD: str
ICON_FILE_TEXT: str
ICON_NOTEBOOK_PEN: str
ICON_SQUARE_PEN: str
ICON_BADGE_CHECK: str
ICON_CIRCLE_USER: str
ICON_USER_PLUS: str
ICON_KEY_ROUND: str
ICON_FINGERPRINT: str
ICON_BUG: str
ICON_ROCKET: str
ICON_TARGET: str
ICON_COMPASS: str
ICON_HISTORY: str
ICON_ARCHIVE: str
ICON_CIRCLE: str
ICON_SQUARE_CHECK: str
ICON_SQUARE: str
ICON_SKIP_BACK: str
ICON_SKIP_FORWARD: str
ICON_SHUFFLE: str
ICON_REPEAT: str
ICON_RADIO: str
ICON_AUDIO_LINES: str
ICON_TRASH: str

# ---- color helpers --------------------------------------------------------

def rgb(r: int, g: int, b: int, a: int = 255) -> int: ...
def rgba(r: int, g: int, b: int, a: int = 255) -> int: ...

# ---- size constructors ----------------------------------------------------

def FIT() -> tuple[Literal[0], float]: ...  # noqa: N802
def FILL(min_value: float = 1.0) -> tuple[Literal[1], float]: ...  # noqa: N802
def PX(v: float) -> tuple[Literal[2], float]: ...  # noqa: N802
def PCT(p: float) -> tuple[Literal[3], float]: ...  # noqa: N802

# ---- container context managers -------------------------------------------

def row(ui: UI, **kw: Any) -> AbstractContextManager[UI]: ...
def column(ui: UI, **kw: Any) -> AbstractContextManager[UI]: ...
def box(ui: UI, **kw: Any) -> AbstractContextManager[UI]: ...
def card(ui: UI, **kw: Any) -> AbstractContextManager[bool]: ...
def scroll(ui: UI, **kw: Any) -> AbstractContextManager[UI]: ...
def split(ui: UI, ident: str, **kw: Any) -> AbstractContextManager[UI]: ...

# ---- module-level helpers -------------------------------------------------

def open_url(url: str) -> bool: ...

# ---- App ------------------------------------------------------------------

class App:
    def __init__(
        self,
        title: str = "CUI",
        width: int = 1080,
        height: int = 720,
        min_width: int = 360,
        min_height: int = 280,
        fixed_size: bool = False,
        continuous: bool = False,
        no_vsync: bool = False,
        hidden: bool = False,
        renderer: int = 0,
        theme: int = 0,
        accent: int = 0,
        follow_system_theme: bool = True,
    ) -> None: ...
    @property
    def ctx(self) -> UI: ...
    def frame(self) -> bool: ...
    def run(self, callback: Callable[[UI], None]) -> None: ...
    def quit(self) -> None: ...

    # window
    def set_title(self, title: str) -> None: ...
    def set_size(self, width: int, height: int) -> None: ...
    def size(self) -> tuple[float, float]: ...
    def is_software(self) -> bool: ...
    def backend(self) -> str: ...
    def native_window(self) -> int: ...

    # frame clock
    def time(self) -> float: ...
    def delta_time(self) -> float: ...
    def dpi_scale(self) -> float: ...
    def needs_redraw(self) -> bool: ...
    def request_redraw(self) -> None: ...
    def request_wakeup(self, seconds: float) -> None: ...

    # misc
    def file_dialog(
        self,
        kind: str | int = "open",
        title: str | None = None,
        filter_name: str | None = None,
        filter: str | None = None,
        default_name: str | None = None,
    ) -> str | None: ...
    def screenshot(self, width: int = 0, height: int = 0) -> bytes | None: ...
    def save_png(self, path: str, width: int = 0, height: int = 0) -> bool: ...
    @staticmethod
    def open_url(url: str) -> bool: ...

# ---- UI -------------------------------------------------------------------

class UI:
    # containers
    def row_begin(self, **kw: Any) -> int: ...
    def column_begin(self, **kw: Any) -> int: ...
    def box_begin(self, **kw: Any) -> int: ...
    def box_end(self) -> None: ...
    def row_end(self) -> None: ...
    def column_end(self) -> None: ...

    # card
    def card_begin(self, **kw: Any) -> bool: ...
    def card_end(self) -> None: ...

    # scroll
    def scroll_begin(self, **kw: Any) -> None: ...
    def scroll_end(self) -> None: ...
    def scroll_to(self, scroll_id: str, y: float) -> None: ...

    # split
    def split_begin(
        self,
        ident: str,
        ratio: list[float],
        vertical: bool = False,
        min_first: float = 0,
        min_second: float = 0,
        width: _Size = None,
        height: _Size = None,
    ) -> None: ...
    def split_next(self) -> None: ...
    def split_end(self) -> None: ...

    # identity
    def push_id(self, value: str) -> None: ...
    def push_id_int(self, value: int) -> None: ...
    def pop_id(self) -> None: ...
    def push_disabled(self, disabled: bool = True) -> None: ...
    def pop_disabled(self) -> None: ...

    # frame clock
    def time(self) -> float: ...
    def delta_time(self) -> float: ...
    def dpi_scale(self) -> float: ...
    def needs_redraw(self) -> bool: ...
    def request_redraw(self) -> None: ...
    def request_wakeup(self, seconds: float) -> None: ...

    # layout
    def gap(self, size: float) -> None: ...
    def separator(self) -> None: ...

    # text
    def text(
        self,
        text: str,
        font: int = 0,
        size: float = 0,
        color: _Color = None,
        align: int = 0,
        nowrap: bool = False,
        tabular: bool = False,
        width: _Size = None,
        line_height: float = 0,
        direction: int = 0,
    ) -> None: ...
    def heading(self, text: str, level: int = 1) -> None: ...
    def label(self, text: str) -> None: ...
    def secondary(self, text: str) -> None: ...
    def muted(self, text: str) -> None: ...
    def code(self, text: str) -> None: ...
    def kbd(self, keys: str) -> None: ...
    def link(self, text: str) -> bool: ...
    def icon(self, name: str, size: float = 16, color: _Color = None) -> None: ...

    # buttons
    def button(
        self,
        label: str,
        variant: int = 0,
        size: int = 0,
        icon: str | None = None,
        icon_right: str | None = None,
        disabled: bool = False,
        loading: bool = False,
        full_width: bool = False,
        selected: bool = False,
        tooltip: str | None = None,
        shortcut: str | None = None,
        width: _Size = None,
        color: _Color = None,
    ) -> bool: ...
    def icon_button(
        self,
        icon: str,
        variant: int = 0,
        size: int = 0,
        tooltip: str | None = None,
        selected: bool = False,
        color: _Color = None,
    ) -> bool: ...

    # selection
    def checkbox(
        self,
        label: str,
        value: list[bool],
        description: str | None = None,
        disabled: bool = False,
        indeterminate: bool = False,
    ) -> bool: ...
    def switch(
        self,
        label: str,
        value: list[bool],
        description: str | None = None,
        disabled: bool = False,
    ) -> bool: ...
    def radio(
        self,
        label: str,
        value: list[int],
        option: int,
        description: str | None = None,
        disabled: bool = False,
    ) -> bool: ...
    def radio_group(
        self, ident: str, items: list[str], index: list[int]
    ) -> bool: ...
    def chip(
        self,
        label: str,
        selected: list[bool],
        icon: str | None = None,
        disabled: bool = False,
    ) -> bool: ...

    # sliders & rating
    def slider(
        self,
        label: str,
        value: list[float],
        lo: float,
        hi: float,
        step: float = 0,
        show_value: bool = True,
        format: str | None = None,
        disabled: bool = False,
        width: _Size = None,
    ) -> bool: ...
    def range_slider(
        self,
        label: str,
        lo_value: list[float],
        hi_value: list[float],
        lo: float,
        hi: float,
    ) -> bool: ...
    def rating(self, ident: str, value: list[int], maximum: int = 5) -> bool: ...

    # text & numeric inputs
    def input(
        self,
        ident: str,
        text: str = "",
        cap: int = 4096,
        label: str | None = None,
        placeholder: str | None = None,
        icon: str | None = None,
        hint: str | None = None,
        error: str | None = None,
        password: bool = False,
        disabled: bool = False,
        clearable: bool = False,
        autofocus: bool = False,
        read_only: bool = False,
        size: int = 0,
        width: _Size = None,
        height: float = 0,
        prefix: str | None = None,
        suffix: str | None = None,
    ) -> tuple[str, int]: ...
    def textarea(
        self,
        ident: str,
        text: str = "",
        cap: int = 65536,
        label: str | None = None,
        placeholder: str | None = None,
        disabled: bool = False,
        read_only: bool = False,
        width: _Size = None,
        height: float = 0,
    ) -> tuple[str, int]: ...
    def search(
        self,
        ident: str,
        text: str = "",
        cap: int = 4096,
        placeholder: str | None = None,
        hint: str | None = None,
        disabled: bool = False,
        width: _Size = None,
    ) -> tuple[str, int]: ...
    def number(
        self,
        ident: str,
        value: list[float],
        lo: float,
        hi: float,
        step: float = 1.0,
        decimals: int = 0,
        disabled: bool = False,
        label: str | None = None,
        suffix: str | None = None,
        width: _Size = None,
    ) -> bool: ...

    # select & tabs
    def select(
        self,
        ident: str,
        items: list[str],
        index: list[int],
        label: str | None = None,
        placeholder: str | None = None,
        searchable: bool = True,
        disabled: bool = False,
        width: _Size = None,
    ) -> bool: ...
    def tabs(
        self,
        ident: str,
        items: list[str],
        index: list[int],
        variant: int = 0,
        full_width: bool = False,
    ) -> bool: ...

    # menus & tooltips
    def menu_begin(
        self,
        label: str,
        variant: int = 0,
        icon: str | None = None,
        placement: int = 0,
        width: float = 0,
        icon_only: bool = False,
    ) -> bool: ...
    def menu_end(self) -> None: ...
    def menu_item(
        self,
        label: str,
        icon: str | None = None,
        shortcut: str | None = None,
        danger: bool = False,
        disabled: bool = False,
        checked: bool = False,
    ) -> bool: ...
    def menu_separator(self) -> None: ...
    def menu_label(self, text: str) -> None: ...
    def tooltip(self, text: str) -> None: ...

    # dialogs
    def dialog_begin(
        self,
        title: str,
        open: list[bool],
        description: str | None = None,
        width: float = 440,
        no_close_button: bool = False,
        persistent: bool = False,
    ) -> bool: ...
    def dialog_end(self) -> None: ...
    def dialog_footer_begin(self) -> None: ...
    def dialog_footer_end(self) -> None: ...

    # toasts & alerts
    def toast(
        self,
        title: str,
        description: str | None = None,
        tone: int = 0,
        duration: float = 4.0,
        action: str | None = None,
        show_timer: bool = False,
    ) -> int: ...
    def toast_action_clicked(self, handle: int) -> bool: ...
    def toast_dismiss(self, handle: int) -> None: ...
    def alert(
        self,
        title: str,
        description: str | None = None,
        tone: int = 0,
        icon: str | None = None,
        dismissible: bool = True,
    ) -> bool: ...

    # feedback
    def progress(
        self,
        value: float,
        height: float = 0,
        tone: int = 0,
        indeterminate: bool = False,
        label: str | None = None,
        show_value: bool = False,
        width: _Size = None,
    ) -> None: ...
    def spinner(self, size: float = 20) -> None: ...
    def skeleton(self, width: _Size, height: float = 16) -> None: ...
    def badge(
        self,
        text: str,
        tone: int = 0,
        dot: bool = False,
        solid: bool = False,
        icon: str | None = None,
        size: int = 0,
    ) -> None: ...

# ---- CUI_* module-level aliases -------------------------------------------

def __getattr__(name: str) -> Any: ...
