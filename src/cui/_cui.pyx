# cython: language_level=3
"""CUI: Python bindings for the CUI immediate-mode UI library.

Draw the interface every frame; what a widget returns tells you what happened
that frame.  See ``help(cui)`` and the documentation for the widget list.
"""


from builtins import bool as _pybool

from libc.stdlib cimport malloc, free
from libc.string cimport memset, memcpy
from libc.stdbool cimport bool as cbool
from libc.stddef cimport size_t

from ._version import __version__


# ---------------------------------------------------------------------------
# small helpers
# ---------------------------------------------------------------------------

class _RGBA(int):
    """Packed 0xRRGGBBAA color returned by rgb()/rgba() so r == 0 is never shifted."""


cdef inline void _check_ref(list box, str name) except *:
    if len(box) == 0:
        raise ValueError(f"{name} must be a non-empty list (e.g. [value])")


cdef bytes _truncate_utf8(bytes b, int max_bytes):
    """Truncate UTF-8 bytes to at most max_bytes without splitting a multi-byte char."""
    cdef Py_ssize_t n = len(b)
    if max_bytes <= 0:
        return b""
    if n <= max_bytes:
        return b
    n = max_bytes
    while n > 0 and ((<unsigned char>b[n]) & 0xC0) == 0x80:
        n -= 1
    return b[:n]


cdef cui_size _size(int kind, float value):
    cdef cui_size s
    s.kind = <cui_size_kind>kind
    s.value = value
    return s


cdef cui_color _color(unsigned int rgba):
    """Build a cui_color from a packed 0xRRGGBBAA value (0 = unset/transparent)."""
    cdef cui_color c
    c.r = <unsigned char>((rgba >> 24) & 0xFF)
    c.g = <unsigned char>((rgba >> 16) & 0xFF)
    c.b = <unsigned char>((rgba >> 8) & 0xFF)
    c.a = <unsigned char>(rgba & 0xFF)
    return c


def rgb(int r, int g, int b, int a=255):
    """Pack an 0xRRGGBBAA color into the int form the wrapper accepts."""
    cdef unsigned int v = ((<unsigned int>r & 0xFF) << 24 |
                           (<unsigned int>g & 0xFF) << 16 |
                           (<unsigned int>b & 0xFF) << 8 |
                           (<unsigned int>a & 0xFF))
    return _RGBA(v)


def rgba(int r, int g, int b, int a=255):
    """Pack an 0xRRGGBBAA color (alias of rgb)."""
    return rgb(r, g, b, a)


cdef unsigned int _pack_color(object c) except? 0:
    """Accept None, rgb()/rgba() values, packed ints (0xRRGGBB or 0xRRGGBBAA),
    or (r, g, b[, a]) tuples."""
    if c is None:
        return 0
    if isinstance(c, _RGBA):
        return <unsigned int>c
    if isinstance(c, int):
        if c <= 0xFFFFFF:
            return (<unsigned int>c << 8) | 0xFF
        return <unsigned int>c
    if isinstance(c, (tuple, list)) and len(c) >= 3:
        a = c[3] if len(c) > 3 else 255
        return ((int(c[0]) & 0xFF) << 24 | (int(c[1]) & 0xFF) << 16 |
                (int(c[2]) & 0xFF) << 8 | (int(a) & 0xFF))
    raise TypeError(f"expected color as None, int, or (r, g, b[, a]) tuple, got {type(c).__name__}")


def _spec(object v):
    """Size spec: number -> pixels, (kind, value) tuple -> as given."""
    if isinstance(v, (tuple, list)) and len(v) == 2:
        return int(v[0]), float(v[1])
    return CUI_SIZE_FIXED, float(v)


# size constructors (plain Python so they can be used in kwargs)
def FIT():
    return (CUI_SIZE_FIT, 0.0)

def FILL(min_value=1.0):
    return (CUI_SIZE_GROW, float(min_value))

def PX(v):
    return (CUI_SIZE_FIXED, float(v))

def PCT(p):
    return (CUI_SIZE_PERCENT, float(p))


cdef cui_size _as_size(object v):
    """Like _size, but from the Python-facing tuple/number form."""
    cdef object spec = _spec(v)
    return _size(<int>spec[0], <float>spec[1])


cdef bytes _fill_card(cui_card_opts *b, object kw):
    """Fill a cui_card_opts from keyword args; returns the id bytes to keep alive."""
    cdef object spec
    cdef bytes bid = None
    memset(b, 0, sizeof(cui_card_opts))
    if kw.get("id") is not None:
        bid = kw["id"].encode("utf-8")
        b.id = <const char*>bid
    if kw.get("width") is not None:
        b.width = _as_size(kw["width"])
    if kw.get("height") is not None:
        b.height = _as_size(kw["height"])
    b.min_width = kw.get("min_width", 0.0)
    b.max_width = kw.get("max_width", 0.0)
    b.pad = kw.get("pad", 0.0)
    b.pad_x = kw.get("pad_x", 0.0)
    b.pad_y = kw.get("pad_y", 0.0)
    b.gap = kw.get("gap", 0.0)
    b.dir = <cui_dir><int>kw.get("dir", CUI_COLUMN)
    b.align = <cui_align><int>kw.get("align", 0)
    b.wrap = kw.get("wrap", False)
    b.hoverable = kw.get("hoverable", False)
    b.muted = kw.get("muted", False)
    b.selected = kw.get("selected", False)
    return bid


cdef bytes _fill_scroll(cui_scroll_opts *b, object kw):
    """Fill a cui_scroll_opts from keyword args; returns the id bytes to keep alive."""
    cdef bytes bid = None
    memset(b, 0, sizeof(cui_scroll_opts))
    if kw.get("id") is not None:
        bid = kw["id"].encode("utf-8")
        b.id = <const char*>bid
    if kw.get("width") is not None:
        b.width = _as_size(kw["width"])
    if kw.get("height") is not None:
        b.height = _as_size(kw["height"])
    b.horizontal = kw.get("horizontal", False)
    b.pad = kw.get("pad", 0.0)
    b.gap = kw.get("gap", 0.0)
    b.fade_edges = kw.get("fade_edges", False)
    b.fade_color = _color(_pack_color(kw.get("fade_color")))
    return bid


cdef bytes _fill_box(cui_box *b, object kw, int default_dir):
    """Fill a cui_box from keyword args. Returns the encoded id (keep it alive
    until the container is begun, since b.id points into it)."""
    cdef object spec
    cdef bytes bid = None
    memset(b, 0, sizeof(cui_box))
    b.dir = <cui_dir>default_dir
    if kw.get("id") is not None:
        bid = kw["id"].encode("utf-8")
        b.id = <const char*>bid
    if kw.get("width") is not None:
        spec = _spec(kw["width"])
        b.width = _size(spec[0], spec[1])
    else:
        b.width = _size(CUI_SIZE_GROW, 1.0)
    if kw.get("height") is not None:
        spec = _spec(kw["height"])
        b.height = _size(spec[0], spec[1])
    else:
        b.height = _size(CUI_SIZE_FIT, 0.0)
    b.pad = kw.get("pad", 0.0)
    b.pad_x = kw.get("pad_x", 0.0)
    b.pad_y = kw.get("pad_y", 0.0)
    b.pad_top = kw.get("pad_top", 0.0)
    b.pad_right = kw.get("pad_right", 0.0)
    b.pad_bottom = kw.get("pad_bottom", 0.0)
    b.pad_left = kw.get("pad_left", 0.0)
    b.gap = kw.get("gap", 0.0)
    b.columns = kw.get("columns", 0)
    b.min_column_width = kw.get("min_column_width", 0.0)
    b.min_width = kw.get("min_width", 0.0)
    b.max_width = kw.get("max_width", 0.0)
    b.min_height = kw.get("min_height", 0.0)
    b.max_height = kw.get("max_height", 0.0)
    b.wrap = kw.get("wrap", False)
    b.align = <cui_align><int>kw.get("align", 0)
    b.justify = <cui_justify><int>kw.get("justify", 0)
    b.bg = _color(_pack_color(kw.get("bg")))
    b.border_color = _color(_pack_color(kw.get("border_color")))
    b.border = kw.get("border", 0.0)
    b.radius = kw.get("radius", 0.0)
    b.radius_tl = kw.get("radius_tl", 0.0)
    b.radius_tr = kw.get("radius_tr", 0.0)
    b.radius_br = kw.get("radius_br", 0.0)
    b.radius_bl = kw.get("radius_bl", 0.0)
    b.elevation = <cui_elevation><int>kw.get("elevation", 0)
    b.scroll_x = kw.get("scroll_x", False)
    b.scroll_y = kw.get("scroll_y", False)
    b.clip = kw.get("clip", False)
    b.opacity = kw.get("opacity", 0.0)
    b.direction = <cui_direction><int>kw.get("direction", 0)
    return bid


# ---------------------------------------------------------------------------
# App
# ---------------------------------------------------------------------------

cdef class App:
    """A CUI window: create it, then loop with run() or frame()."""

    cdef cui_app *_app
    cdef bytes _title

    def __cinit__(self, str title="CUI", int width=1080, int height=720,
                  int min_width=360, int min_height=280,
                  bint fixed_size=False, bint continuous=False,
                  bint no_vsync=False, bint hidden=False,
                  int renderer=0, int theme=0, int accent=0,
                  bint follow_system_theme=True):
        cdef cui_app_desc desc
        memset(&desc, 0, sizeof(cui_app_desc))
        self._title = title.encode("utf-8")
        desc.title = <const char*>self._title
        desc.width = width
        desc.height = height
        desc.min_width = min_width
        desc.min_height = min_height
        desc.fixed_size = fixed_size
        desc.continuous = continuous
        desc.no_vsync = no_vsync
        desc.hidden = hidden
        desc.renderer = <cui_renderer_kind>renderer
        desc.theme = <cui_theme_mode>theme
        desc.accent = <cui_accent>accent
        desc.follow_system_theme = follow_system_theme

        self._app = cui_app_create(&desc)
        if self._app == NULL:
            raise RuntimeError("cui_app_create failed (no window / display?)")

    def __dealloc__(self):
        if self._app != NULL:
            cui_app_destroy(self._app)
            self._app = NULL

    # -- lifecycle ---------------------------------------------------------
    def frame(self):
        """Present the last frame, wait for input/animation, begin a new one.
        Returns False once the window was closed (or quit() was called).

        The event wait runs without the GIL, so other Python threads (and
        callbacks into this module) can run while the window is idle."""
        cdef cui_app *app = self._app
        cdef cbool ok
        if app == NULL:
            return False
        with nogil:
            ok = cui_app_frame(app)
        return ok

    @property
    def ctx(self):
        """The UI context to draw with (valid inside the frame loop)."""
        if self._app == NULL:
            return None
        return _make_ui(self, cui_app_ui(self._app))

    # -- frame clock ---------------------------------------------------------
    def time(self):
        """Seconds since the app was created (CUI's clock)."""
        if self._app == NULL:
            return 0.0
        return cui_time(cui_app_ui(self._app))

    def delta_time(self):
        """Seconds since the previous frame."""
        if self._app == NULL:
            return 0.0
        return cui_delta_time(cui_app_ui(self._app))

    def dpi_scale(self):
        """Pixels per logical point: 1.0 at 100%, 2.0 on a Retina display."""
        if self._app == NULL:
            return 1.0
        return cui_dpi_scale(cui_app_ui(self._app))

    def needs_redraw(self):
        """True while something still animates and another frame is due."""
        if self._app == NULL:
            return False
        return cui_needs_redraw(cui_app_ui(self._app))

    def request_redraw(self):
        """Ask for one more frame right away (no input needed)."""
        if self._app != NULL:
            cui_request_redraw(cui_app_ui(self._app))

    def request_wakeup(self, float seconds):
        """Ask for a frame within `seconds` even with no input: a clock ticking.

        Call it every frame for as long as it is needed; an idle app then
        sleeps until the soonest wakeup instead of redrawing continuously.
        """
        if self._app != NULL:
            cui_request_wakeup(cui_app_ui(self._app), seconds)


    def run(self, callback):
        """Loop until the window closes, calling callback(ui) every frame."""
        if not callable(callback):
            raise TypeError("callback must be callable")
        while self.frame():
            callback(_make_ui(self, cui_app_ui(self._app)))

    def quit(self):
        if self._app != NULL:
            cui_app_quit(self._app)

    # -- window ------------------------------------------------------------
    def set_title(self, str title):
        cdef bytes b = title.encode("utf-8")
        if self._app != NULL:
            cui_app_set_title(self._app, <const char*>b)

    def set_size(self, int width, int height):
        if self._app != NULL:
            cui_app_set_size(self._app, width, height)

    def size(self):
        cdef cui_vec2 v
        if self._app == NULL:
            return (0.0, 0.0)
        v = cui_app_size(self._app)
        return (v.x, v.y)

    def is_software(self):
        if self._app == NULL:
            return False
        return cui_app_is_software(self._app)

    def backend(self):
        cdef const char *b
        if self._app == NULL:
            return ""
        b = cui_app_backend(self._app)
        return (<bytes>b).decode("utf-8") if b != NULL else ""

    def native_window(self):
        if self._app == NULL:
            return 0
        return <size_t>cui_app_native_window(self._app)

    # -- misc ----------------------------------------------------------------
    def file_dialog(self, kind="open", str title=None, str filter_name=None,
                    str filter=None, str default_name=None):
        """Native file dialog (blocking). Returns the path or None.

        ``kind`` may be ``"open"``, ``"save"``, ``"folder"`` or one of
        ``FILE_OPEN``, ``FILE_SAVE``, ``FILE_FOLDER``. Releases the GIL
        while the OS dialog is open.
        """
        cdef cui_file_dialog_opts opts
        cdef char out[4096]
        cdef bytes bt, bfn, bf, bdn
        cdef cui_app *app = self._app
        cdef cbool ok
        if app == NULL:
            return None
        memset(&opts, 0, sizeof(cui_file_dialog_opts))
        if isinstance(kind, str):
            if kind == "open":
                opts.kind = CUI_FILE_OPEN
            elif kind == "save":
                opts.kind = CUI_FILE_SAVE
            elif kind == "folder":
                opts.kind = CUI_FILE_FOLDER
            else:
                raise ValueError(
                    f"invalid file_dialog kind {kind!r}: expected 'open', 'save', or 'folder'"
                )
        elif isinstance(kind, int) and not isinstance(kind, _pybool) and kind in (
            CUI_FILE_OPEN, CUI_FILE_SAVE, CUI_FILE_FOLDER
        ):
            opts.kind = <cui_file_dialog_kind><int>kind
        else:
            raise ValueError(
                f"invalid file_dialog kind {kind!r}: expected 'open', 'save', 'folder', "
                "FILE_OPEN, FILE_SAVE, or FILE_FOLDER"
            )
        if title is not None:
            bt = title.encode("utf-8")
            opts.title = <const char*>bt
        if filter_name is not None:
            bfn = filter_name.encode("utf-8")
            opts.filter_name = <const char*>bfn
        if filter is not None:
            bf = filter.encode("utf-8")
            opts.filter = <const char*>bf
        if default_name is not None:
            bdn = default_name.encode("utf-8")
            opts.default_name = <const char*>bdn
        with nogil:
            ok = cui_app_file_dialog(app, &opts, out, 4096)
        if ok:
            return (<bytes>out).decode("utf-8", "replace")
        return None

    cdef tuple _capture_rgba(self, int width, int height):
        cdef void *buf
        cdef unsigned char[:] view
        cdef cui_vec2 sz
        cdef float scale = 1.0
        cdef int w = width
        cdef int h = height
        if self._app == NULL:
            return (None, 0, 0)
        if w <= 0 or h <= 0:
            sz = cui_app_size(self._app)
            scale = cui_dpi_scale(cui_app_ui(self._app))
            w = <int>(sz.x * scale + 0.5)
            h = <int>(sz.y * scale + 0.5)
        if w <= 0 or h <= 0:
            return (None, 0, 0)
        buf = malloc(<size_t>w * <size_t>h * 4)
        if buf == NULL:
            raise MemoryError()
        try:
            if not cui_app_screenshot(self._app, buf, w, h):
                raise ValueError(
                    "screenshot failed: a %dx%d buffer is too small for the window"
                    % (w, h))
            view = <unsigned char[:<size_t>w * <size_t>h * 4]>buf
            return (bytes(view), w, h)
        finally:
            free(buf)

    def screenshot(self, int width=0, int height=0):
        """Render the frame into RGBA bytes (call it inside the frame, after drawing).

        CUI renders at ``window points * dpi_scale`` pixels. With no arguments
        the buffer matches the whole framebuffer, so it is pixel-for-pixel
        correct on a Retina display too: its size is ``app.size()`` scaled by
        ``app.dpi_scale()``, not just ``app.size()``. If ``width`` and
        ``height`` are given explicitly, both must be at least the framebuffer
        dimensions in pixels.

        Returns ``bytes`` of length ``width * height * 4`` in RGBA order.
        """
        data, _, _ = self._capture_rgba(width, height)
        return data

    def save_png(self, str path, int width=0, int height=0):
        """Render the frame and write it to ``path`` as a PNG (no Pillow needed).

        Same size rules as screenshot(). Returns True on success.
        """
        cdef bytes bp = path.encode("utf-8")
        cdef bytes data
        cdef int w, h
        data, w, h = self._capture_rgba(width, height)
        if not data:
            return False
        return cui_write_png(<const char*>bp, <const void*>data, w, h, w * 4)

    @staticmethod
    def open_url(str url):
        cdef bytes b = url.encode("utf-8")
        return cui_app_open_url(<const char*>b)


def open_url(url):
    """Open a URL or file with the system's default handler."""
    cdef bytes b = str(url).encode("utf-8")
    return cui_app_open_url(<const char*>b)


# ---------------------------------------------------------------------------
# UI context
# ---------------------------------------------------------------------------

cdef UI _make_ui(App owner, cui_ctx *ctx):
    cdef UI ui
    if ctx == NULL:
        raise RuntimeError("null cui_ctx")
    ui = UI.__new__(UI)
    ui._owner = owner
    ui._ctx = ctx
    return ui


cdef class UI:
    """Draw calls for one frame. Every widget is called every frame."""

    cdef App _owner
    cdef cui_ctx *_ctx

    def __init__(self):
        raise TypeError("UI cannot be instantiated directly; use app.ctx or app.run(callback)")

    # -- containers ---------------------------------------------------------
    def row_begin(self, **kw):
        cdef cui_box b
        cdef bytes keep = _fill_box(&b, kw, CUI_ROW)
        return cui_row_begin(self._ctx, &b)

    def column_begin(self, **kw):
        cdef cui_box b
        cdef bytes keep = _fill_box(&b, kw, CUI_COLUMN)
        return cui_column_begin(self._ctx, &b)

    def box_begin(self, **kw):
        cdef cui_box b
        cdef bytes keep = _fill_box(&b, kw, <int>kw.get("dir", CUI_COLUMN))
        return cui_box_begin(self._ctx, &b)

    def box_end(self):
        cui_box_end(self._ctx)

    def row_end(self):
        cui_box_end(self._ctx)

    def column_end(self):
        cui_box_end(self._ctx)

    # -- card ---------------------------------------------------------------
    def card_begin(self, **kw):
        """Card surface: returns True when it is clicked (pass hoverable=True)."""
        cdef cui_card_opts b
        cdef bytes keep = _fill_card(&b, kw)
        return cui_card_begin(self._ctx, &b)

    def card_end(self):
        cui_card_end(self._ctx)

    # -- scroll area ---------------------------------------------------------
    def scroll_begin(self, **kw):
        cdef cui_scroll_opts b
        cdef bytes keep = _fill_scroll(&b, kw)
        cui_scroll_begin(self._ctx, &b)

    def scroll_end(self):
        cui_scroll_end(self._ctx)

    def scroll_to(self, str scroll_id, float y):
        cdef bytes b = scroll_id.encode("utf-8")
        cui_scroll_to(self._ctx, <const char*>b, y)

    # -- split view ----------------------------------------------------------
    def split_begin(self, str ident, list ratio, bint vertical=False,
                    float min_first=0, float min_second=0,
                    width=None, height=None):
        """Two panes with a draggable divider. ratio[0] is the first pane's 0..1 size.

        Lay out pane one, call split_next(), then pane two, then split_end().
        """
        cdef cui_split_opts b
        cdef bytes bi = ident.encode("utf-8")
        cdef float r
        _check_ref(ratio, "ratio")
        r = float(ratio[0])
        memset(&b, 0, sizeof(cui_split_opts))
        b.vertical = vertical
        b.min_first = min_first
        b.min_second = min_second
        if width is not None:
            b.width = _as_size(width)
        if height is not None:
            b.height = _as_size(height)
        cui_split_begin(self._ctx, <const char*>bi, &r, &b)
        ratio[0] = r

    def split_next(self):
        cui_split_next(self._ctx)

    def split_end(self):
        cui_split_end(self._ctx)

    # -- identity ------------------------------------------------------------
    def push_id(self, str value):
        """Scope the automatic ids of the widgets drawn until pop_id()."""
        cdef bytes b = value.encode("utf-8")
        cui_push_id(self._ctx, <const char*>b)

    def push_id_int(self, int value):
        cui_push_id_int(self._ctx, value)

    def pop_id(self):
        cui_pop_id(self._ctx)

    def push_disabled(self, bint disabled=True):
        cui_push_disabled(self._ctx, disabled)

    def pop_disabled(self):
        cui_pop_disabled(self._ctx)

    # -- frame clock ---------------------------------------------------------
    def time(self):
        """Seconds since the app was created."""
        return cui_time(self._ctx)

    def delta_time(self):
        """Seconds since the previous frame."""
        return cui_delta_time(self._ctx)

    def dpi_scale(self):
        """Pixels per logical point: 1.0 at 100%, 2.0 on a Retina display."""
        return cui_dpi_scale(self._ctx)

    def needs_redraw(self):
        """True while something still animates and another frame is due."""
        return cui_needs_redraw(self._ctx)

    def request_redraw(self):
        """Ask for one more frame right away (no input needed)."""
        cui_request_redraw(self._ctx)

    def request_wakeup(self, float seconds):
        """Ask for a frame within `seconds` even with no input: a clock ticking.

        Call it every frame for as long as it is needed; an idle app then
        sleeps until the soonest wakeup instead of redrawing continuously.
        """
        cui_request_wakeup(self._ctx, seconds)


    def gap(self, float size):
        cui_gap(self._ctx, size)

    def separator(self):
        cui_separator(self._ctx)

    # -- text ---------------------------------------------------------------
    def text(self, str text, font=0, float size=0, color=None, int align=0,
             bint nowrap=False, bint tabular=False, width=None,
             float line_height=0, int direction=0):
        cdef cui_text_opts o
        cdef bytes b = text.encode("utf-8")
        cdef object spec
        memset(&o, 0, sizeof(cui_text_opts))
        o.font = font
        o.size = size
        o.color = _color(_pack_color(color))
        o.align = <cui_text_align>align
        o.nowrap = nowrap
        o.tabular = tabular
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        o.line_height = line_height
        o.direction = <cui_direction>direction
        cui_text_ex(self._ctx, <const char*>b, &o)

    def heading(self, str text, int level=1):
        cdef bytes b = text.encode("utf-8")
        cui_heading(self._ctx, <const char*>b, level)

    def label(self, str text):
        cdef bytes b = text.encode("utf-8")
        cui_label(self._ctx, <const char*>b)

    def secondary(self, str text):
        cdef bytes b = text.encode("utf-8")
        cui_secondary(self._ctx, <const char*>b)

    def muted(self, str text):
        cdef bytes b = text.encode("utf-8")
        cui_muted(self._ctx, <const char*>b)

    def code(self, str text):
        cdef bytes b = text.encode("utf-8")
        cui_code(self._ctx, <const char*>b)

    def kbd(self, str keys):
        cdef bytes b = keys.encode("utf-8")
        cui_kbd(self._ctx, <const char*>b)

    def link(self, str text):
        cdef bytes b = text.encode("utf-8")
        return cui_link(self._ctx, <const char*>b)

    def icon(self, str name, float size=16, color=None):
        cdef bytes b = name.encode("utf-8")
        cdef cui_color c = _color(_pack_color(color))
        cui_icon(self._ctx, <const char*>b, size, c)

    # -- buttons -------------------------------------------------------------
    def button(self, str label, int variant=0, int size=0, str icon=None,
               str icon_right=None, bint disabled=False, bint loading=False,
               bint full_width=False, bint selected=False, str tooltip=None,
               str shortcut=None, width=None, color=None):
        cdef cui_button_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bi, bir, bt, bs
        cdef object spec
        memset(&o, 0, sizeof(cui_button_opts))
        o.variant = <cui_button_variant>variant
        o.size = <cui_control_size>size
        if icon is not None:
            bi = icon.encode("utf-8")
            o.icon = <const char*>bi
        if icon_right is not None:
            bir = icon_right.encode("utf-8")
            o.icon_right = <const char*>bir
        o.disabled = disabled
        o.loading = loading
        o.full_width = full_width
        o.selected = selected
        if tooltip is not None:
            bt = tooltip.encode("utf-8")
            o.tooltip = <const char*>bt
        if shortcut is not None:
            bs = shortcut.encode("utf-8")
            o.shortcut = <const char*>bs
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        o.color = _color(_pack_color(color))
        return cui_button_ex(self._ctx, <const char*>b, &o)

    def icon_button(self, str icon, int variant=0, int size=0,
                    str tooltip=None, bint selected=False, color=None):
        cdef cui_button_opts o
        cdef bytes b = icon.encode("utf-8")
        cdef bytes bt
        memset(&o, 0, sizeof(cui_button_opts))
        o.variant = <cui_button_variant>variant
        o.size = <cui_control_size>size
        o.selected = selected
        if tooltip is not None:
            bt = tooltip.encode("utf-8")
            o.tooltip = <const char*>bt
        o.color = _color(_pack_color(color))
        return cui_icon_button_ex(self._ctx, <const char*>b, &o)

    # -- selection ------------------------------------------------------------
    def checkbox(self, str label, list value, str description=None,
                 bint disabled=False, bint indeterminate=False):
        cdef cui_check_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bd
        cdef cbool v
        _check_ref(value, "value")
        v = True if value[0] else False
        memset(&o, 0, sizeof(cui_check_opts))
        if description is not None:
            bd = description.encode("utf-8")
            o.description = <const char*>bd
        o.disabled = disabled
        o.indeterminate = indeterminate
        r = cui_checkbox_ex(self._ctx, <const char*>b, &v, &o)
        value[0] = True if v else False
        return r

    def switch(self, str label, list value, str description=None,
               bint disabled=False):
        cdef cui_check_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bd
        cdef cbool v
        _check_ref(value, "value")
        v = True if value[0] else False
        memset(&o, 0, sizeof(cui_check_opts))
        if description is not None:
            bd = description.encode("utf-8")
            o.description = <const char*>bd
        o.disabled = disabled
        r = cui_switch_ex(self._ctx, <const char*>b, &v, &o)
        value[0] = True if v else False
        return r

    def radio(self, str label, list value, int option, str description=None,
              bint disabled=False):
        cdef cui_check_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bd
        cdef int v
        _check_ref(value, "value")
        v = int(value[0])
        memset(&o, 0, sizeof(cui_check_opts))
        if description is not None:
            bd = description.encode("utf-8")
            o.description = <const char*>bd
        o.disabled = disabled
        r = cui_radio_ex(self._ctx, <const char*>b, &v, option, &o)
        value[0] = v
        return r

    def radio_group(self, str ident, list items, list index):
        cdef char **arr
        cdef bytes b = ident.encode("utf-8")
        cdef list keep = []
        cdef int i
        cdef int idx
        _check_ref(index, "index")
        idx = int(index[0])
        arr = <char**>malloc((len(items) if len(items) > 0 else 1) * sizeof(char*))
        if arr == NULL:
            raise MemoryError()
        try:
            for i in range(len(items)):
                keep.append(items[i].encode("utf-8"))
                arr[i] = <char*>(<bytes>keep[i])
            r = cui_radio_group(self._ctx, <const char*>b,
                                <const char**>arr, len(items), &idx)
            index[0] = idx
            return r
        finally:
            free(arr)

    def chip(self, str label, list selected, str icon=None, bint disabled=False):
        """Toggleable chip/tag. Returns True when toggled this frame."""
        cdef cui_chip_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bi
        cdef cbool v
        _check_ref(selected, "selected")
        v = True if selected[0] else False
        memset(&o, 0, sizeof(cui_chip_opts))
        if icon is not None:
            bi = icon.encode("utf-8")
            o.icon = <const char*>bi
        o.disabled = disabled
        r = cui_chip_ex(self._ctx, <const char*>b, &v, &o)
        selected[0] = True if v else False
        return r

    def slider(self, str label, list value, float lo, float hi,
               float step=0, bint show_value=True, str format=None,
               bint disabled=False, width=None):
        cdef cui_slider_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bf
        cdef float v
        cdef object spec
        _check_ref(value, "value")
        v = float(value[0])
        memset(&o, 0, sizeof(cui_slider_opts))
        o.step = step
        o.show_value = show_value
        if format is not None:
            bf = format.encode("utf-8")
            o.format = <const char*>bf
        o.disabled = disabled
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        r = cui_slider_ex(self._ctx, <const char*>b, &v, lo, hi, &o)
        value[0] = v
        return r

    def range_slider(self, str label, list lo_value, list hi_value,
                     float lo, float hi):
        cdef bytes b = label.encode("utf-8")
        cdef float a
        cdef float c
        _check_ref(lo_value, "lo_value")
        _check_ref(hi_value, "hi_value")
        a = float(lo_value[0])
        c = float(hi_value[0])
        r = cui_range_slider(self._ctx, <const char*>b, &a, &c, lo, hi)
        lo_value[0] = a
        hi_value[0] = c
        return r

    def rating(self, str ident, list value, int maximum=5):
        cdef bytes b = ident.encode("utf-8")
        cdef int v
        _check_ref(value, "value")
        v = int(value[0])
        r = cui_rating(self._ctx, <const char*>b, &v, maximum)
        value[0] = v
        return r

    # -- text input ------------------------------------------------------------
    def input(self, str ident, str text="", int cap=4096, str label=None,
              str placeholder=None, str icon=None, str hint=None, str error=None,
              bint password=False, bint disabled=False, bint clearable=False,
              bint autofocus=False, bint read_only=False, int size=0,
              width=None, float height=0, str prefix=None, str suffix=None):
        """Text field. Returns (text, flags) where flags has CHANGED/SUBMITTED."""
        cdef cui_input_opts o
        cdef bytes b = ident.encode("utf-8")
        cdef bytes bt = text.encode("utf-8")
        cdef bytes bl, bp, bi, bh, be, bx, bs
        cdef char *buf
        cdef object spec
        memset(&o, 0, sizeof(cui_input_opts))
        if label is not None:
            bl = label.encode("utf-8"); o.label = <const char*>bl
        if placeholder is not None:
            bp = placeholder.encode("utf-8"); o.placeholder = <const char*>bp
        if icon is not None:
            bi = icon.encode("utf-8"); o.icon = <const char*>bi
        if hint is not None:
            bh = hint.encode("utf-8"); o.hint = <const char*>bh
        if error is not None:
            be = error.encode("utf-8"); o.error = <const char*>be
        if prefix is not None:
            bx = prefix.encode("utf-8"); o.prefix = <const char*>bx
        if suffix is not None:
            bs = suffix.encode("utf-8"); o.suffix = <const char*>bs
        o.password = password
        o.disabled = disabled
        o.clearable = clearable
        o.autofocus = autofocus
        o.read_only = read_only
        o.size = <cui_control_size>size
        o.height = height
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        if cap < 2:
            cap = 2
        bt = _truncate_utf8(bt, cap - 1)
        buf = <char*>malloc(cap)
        if buf == NULL:
            raise MemoryError()
        try:
            memcpy(buf, <const char*>bt, len(bt) + 1)
            flags = cui_input_ex(self._ctx, <const char*>b, buf, cap, &o)
            out = (<bytes>buf).decode("utf-8", "replace")
            return (out, flags)
        finally:
            free(buf)

    def textarea(self, str ident, str text="", int cap=65536, str label=None,
                 str placeholder=None, bint disabled=False, bint read_only=False,
                 width=None, float height=0):
        cdef cui_input_opts o
        cdef bytes b = ident.encode("utf-8")
        cdef bytes bt = text.encode("utf-8")
        cdef bytes bl, bp
        cdef char *buf
        cdef object spec
        memset(&o, 0, sizeof(cui_input_opts))
        if label is not None:
            bl = label.encode("utf-8"); o.label = <const char*>bl
        if placeholder is not None:
            bp = placeholder.encode("utf-8"); o.placeholder = <const char*>bp
        o.disabled = disabled
        o.read_only = read_only
        o.height = height
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        if cap < 2:
            cap = 2
        bt = _truncate_utf8(bt, cap - 1)
        buf = <char*>malloc(cap)
        if buf == NULL:
            raise MemoryError()
        try:
            memcpy(buf, <const char*>bt, len(bt) + 1)
            flags = cui_textarea_ex(self._ctx, <const char*>b, buf, cap, &o)
            out = (<bytes>buf).decode("utf-8", "replace")
            return (out, flags)
        finally:
            free(buf)

    def search(self, str ident, str text="", int cap=4096, str placeholder=None,
               str hint=None, bint disabled=False, width=None):
        cdef cui_input_opts o
        cdef bytes b = ident.encode("utf-8")
        cdef bytes bt = text.encode("utf-8")
        cdef bytes bp, bh
        cdef char *buf
        cdef object spec
        memset(&o, 0, sizeof(cui_input_opts))
        if placeholder is not None:
            bp = placeholder.encode("utf-8"); o.placeholder = <const char*>bp
        if hint is not None:
            bh = hint.encode("utf-8"); o.hint = <const char*>bh
        o.disabled = disabled
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        if cap < 2:
            cap = 2
        bt = _truncate_utf8(bt, cap - 1)
        buf = <char*>malloc(cap)
        if buf == NULL:
            raise MemoryError()
        try:
            memcpy(buf, <const char*>bt, len(bt) + 1)
            flags = cui_search_ex(self._ctx, <const char*>b, buf, cap, &o)
            out = (<bytes>buf).decode("utf-8", "replace")
            return (out, flags)
        finally:
            free(buf)

    def number(self, str ident, list value, double lo, double hi,
               float step=1.0, int decimals=0, bint disabled=False,
               str label=None, str suffix=None, width=None):
        cdef cui_number_opts o
        cdef bytes b = ident.encode("utf-8")
        cdef bytes bl, bs
        cdef double v
        cdef object spec
        _check_ref(value, "value")
        v = float(value[0])
        memset(&o, 0, sizeof(cui_number_opts))
        o.step = step
        o.decimals = decimals
        o.disabled = disabled
        if label is not None:
            bl = label.encode("utf-8"); o.label = <const char*>bl
        if suffix is not None:
            bs = suffix.encode("utf-8"); o.suffix = <const char*>bs
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        r = cui_number_ex(self._ctx, <const char*>b, &v, lo, hi, &o)
        value[0] = v
        return r

    # -- select / tabs ------------------------------------------------------------
    def select(self, str ident, list items, list index, str label=None,
               str placeholder=None, bint searchable=True, bint disabled=False,
               width=None):
        cdef cui_select_opts o
        cdef bytes b = ident.encode("utf-8")
        cdef bytes bl, bp
        cdef char **arr
        cdef list keep = []
        cdef int i
        cdef int idx
        cdef object spec
        _check_ref(index, "index")
        idx = int(index[0])
        memset(&o, 0, sizeof(cui_select_opts))
        if label is not None:
            bl = label.encode("utf-8"); o.label = <const char*>bl
        if placeholder is not None:
            bp = placeholder.encode("utf-8"); o.placeholder = <const char*>bp
        o.searchable = searchable
        o.disabled = disabled
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        arr = <char**>malloc((len(items) if len(items) > 0 else 1) * sizeof(char*))
        if arr == NULL:
            raise MemoryError()
        try:
            for i in range(len(items)):
                keep.append(items[i].encode("utf-8"))
                arr[i] = <char*>(<bytes>keep[i])
            r = cui_select_ex(self._ctx, <const char*>b,
                              <const char**>arr, len(items), &idx, &o)
            index[0] = idx
            return r
        finally:
            free(arr)

    def tabs(self, str ident, list items, list index, int variant=0,
             bint full_width=False):
        cdef cui_tabs_opts o
        cdef bytes b = ident.encode("utf-8")
        cdef char **arr
        cdef list keep = []
        cdef int i
        cdef int idx
        _check_ref(index, "index")
        idx = int(index[0])
        memset(&o, 0, sizeof(cui_tabs_opts))
        o.variant = <cui_tabs_variant>variant
        o.full_width = full_width
        arr = <char**>malloc((len(items) if len(items) > 0 else 1) * sizeof(char*))
        if arr == NULL:
            raise MemoryError()
        try:
            for i in range(len(items)):
                keep.append(items[i].encode("utf-8"))
                arr[i] = <char*>(<bytes>keep[i])
            r = cui_tabs_ex(self._ctx, <const char*>b,
                            <const char**>arr, len(items), &idx, &o)
            index[0] = idx
            return r
        finally:
            free(arr)

    # -- menu ----------------------------------------------------------------------
    def menu_begin(self, str label, int variant=0, str icon=None,
                   int placement=0, float width=0, bint icon_only=False):
        """Dropdown menu button. Draw items only while this returns True:

            if ui.menu_begin("File"):
                if ui.menu_item("Save"):
                    ...
                ui.menu_end()
        """
        cdef cui_menu_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bi
        memset(&o, 0, sizeof(cui_menu_opts))
        o.variant = <cui_button_variant>variant
        o.placement = <cui_placement>placement
        o.width = width
        o.icon_only = icon_only
        if icon is not None:
            bi = icon.encode("utf-8")
            o.icon = <const char*>bi
        return cui_menu_begin(self._ctx, <const char*>b, &o)

    def menu_end(self):
        cui_menu_end(self._ctx)

    def menu_item(self, str label, str icon=None, str shortcut=None,
                  bint danger=False, bint disabled=False, bint checked=False):
        cdef cui_menu_item_opts o
        cdef bytes b = label.encode("utf-8")
        cdef bytes bi, bs
        memset(&o, 0, sizeof(cui_menu_item_opts))
        if icon is not None:
            bi = icon.encode("utf-8")
            o.icon = <const char*>bi
        if shortcut is not None:
            bs = shortcut.encode("utf-8")
            o.shortcut = <const char*>bs
        o.danger = danger
        o.disabled = disabled
        o.checked = checked
        return cui_menu_item_ex(self._ctx, <const char*>b, &o)

    def menu_separator(self):
        cui_menu_separator(self._ctx)

    def menu_label(self, str text):
        cdef bytes b = text.encode("utf-8")
        cui_menu_label(self._ctx, <const char*>b)

    def tooltip(self, str text):
        cdef bytes b = text.encode("utf-8")
        cui_tooltip(self._ctx, <const char*>b)

    # -- dialogs ---------------------------------------------------------------------
    def dialog_begin(self, str title, list open, str description=None,
                     float width=440, bint no_close_button=False,
                     bint persistent=False):
        """Modal dialog, shown while open[0] is true (closing sets it False).
        Draw the contents and call dialog_end() only while this returns True:

            if ui.dialog_begin("Name", dlg_open):
                ui.input("name", ...)
                ui.dialog_end()
        """
        cdef cui_dialog_opts o
        cdef bytes b = title.encode("utf-8")
        cdef bytes bd
        cdef cbool v
        _check_ref(open, "open")
        v = True if open[0] else False
        memset(&o, 0, sizeof(cui_dialog_opts))
        if description is not None:
            bd = description.encode("utf-8")
            o.description = <const char*>bd
        o.width = width
        o.no_close_button = no_close_button
        o.persistent = persistent
        r = cui_dialog_begin(self._ctx, <const char*>b, &v, &o)
        open[0] = True if v else False
        return r

    def dialog_end(self):
        cui_dialog_end(self._ctx)

    def dialog_footer_begin(self):
        cui_dialog_footer_begin(self._ctx)

    def dialog_footer_end(self):
        cui_dialog_footer_end(self._ctx)

    def toast(self, str title, str description=None, int tone=0,
              float duration=4.0, str action=None, bint show_timer=False):
        """Queue a toast. Call once (on the event), not every frame.
        duration: seconds (default 4); negative keeps it until dismissed.
        Returns a handle for toast_action_clicked()/toast_dismiss()."""
        cdef cui_toast_opts o
        cdef bytes b = title.encode("utf-8")
        cdef bytes bd, ba
        memset(&o, 0, sizeof(cui_toast_opts))
        if description is not None:
            bd = description.encode("utf-8")
            o.description = <const char*>bd
        o.tone = <cui_tone>tone
        o.duration = duration
        if action is not None:
            ba = action.encode("utf-8")
            o.action = <const char*>ba
        o.show_timer = show_timer
        return cui_toast_ex(self._ctx, <const char*>b, &o)

    def toast_action_clicked(self, int handle):
        return cui_toast_action_clicked(self._ctx, handle)

    def toast_dismiss(self, int handle):
        cui_toast_dismiss(self._ctx, handle)

    def alert(self, str title, str description=None, int tone=0,
              str icon=None, bint dismissible=True):
        cdef cui_alert_opts o
        cdef bytes b = title.encode("utf-8")
        cdef bytes bd, bi
        memset(&o, 0, sizeof(cui_alert_opts))
        if description is not None:
            bd = description.encode("utf-8")
            o.description = <const char*>bd
        o.tone = <cui_tone>tone
        if icon is not None:
            bi = icon.encode("utf-8")
            o.icon = <const char*>bi
        o.dismissible = dismissible
        return cui_alert_ex(self._ctx, <const char*>b, &o)

    # -- feedback ----------------------------------------------------------------------
    def progress(self, float value, float height=0, int tone=0,
                 bint indeterminate=False, str label=None,
                 bint show_value=False, width=None):
        cdef cui_progress_opts o
        cdef bytes bl
        cdef object spec
        memset(&o, 0, sizeof(cui_progress_opts))
        o.indeterminate = indeterminate
        o.tone = <cui_tone>tone
        o.height = height
        o.show_value = show_value
        if label is not None:
            bl = label.encode("utf-8")
            o.label = <const char*>bl
        if width is not None:
            spec = _spec(width)
            o.width = _size(spec[0], spec[1])
        cui_progress_ex(self._ctx, value, &o)

    def spinner(self, float size=20):
        cui_spinner(self._ctx, size)

    def skeleton(self, width, float height=16):
        cdef object spec = _spec(width)
        cui_skeleton(self._ctx, _size(spec[0], spec[1]), height)

    def badge(self, str text, int tone=0, bint dot=False, bint solid=False,
              str icon=None, int size=0):
        cdef cui_badge_opts o
        cdef bytes b = text.encode("utf-8")
        cdef bytes bi
        memset(&o, 0, sizeof(cui_badge_opts))
        o.tone = <cui_tone>tone
        o.dot = dot
        o.solid = solid
        o.size = <cui_control_size>size
        if icon is not None:
            bi = icon.encode("utf-8")
            o.icon = <const char*>bi
        cui_badge_ex(self._ctx, <const char*>b, &o)


# ---------------------------------------------------------------------------
# module constants and container context managers
# ---------------------------------------------------------------------------

from contextlib import contextmanager

@contextmanager
def row(ui, **kw):
    ui.row_begin(**kw)
    try:
        yield ui
    finally:
        ui.row_end()

@contextmanager
def column(ui, **kw):
    ui.column_begin(**kw)
    try:
        yield ui
    finally:
        ui.column_end()

@contextmanager
def box(ui, **kw):
    ui.box_begin(**kw)
    try:
        yield ui
    finally:
        ui.box_end()


@contextmanager
def card(ui, **kw):
    """Card surface. Bind the click event with ``as clicked``."""
    ok = ui.card_begin(**kw)
    try:
        yield ok
    finally:
        ui.card_end()


@contextmanager
def scroll(ui, **kw):
    """Scroll area: contents taller than it scroll with the wheel."""
    ui.scroll_begin(**kw)
    try:
        yield ui
    finally:
        ui.scroll_end()


@contextmanager
def split(ui, ident, **kw):
    """Two panes with a draggable divider; call ``ui.split_next()`` between them."""
    ui.split_begin(ident, **kw)
    try:
        yield ui
    finally:
        ui.split_end()


# ---------------------------------------------------------------------------
# Python-level constants
# ---------------------------------------------------------------------------
# The CUI_* spellings are not assigned here (those names are C declarations
# from _cui.pxd); a module __getattr__ below maps them to these aliases.

# themes
THEME_LIGHT = 0
THEME_DARK = 1

# accents
ACCENT_NEUTRAL = 0
ACCENT_VIOLET = 1
ACCENT_BLUE = 2
ACCENT_GREEN = 3
ACCENT_AMBER = 4
ACCENT_ORANGE = 5
ACCENT_CORAL = 6
ACCENT_ROSE = 7
ACCENT_COUNT = 8

# button variants
BUTTON_DEFAULT = 0
BUTTON_SECONDARY = 1
BUTTON_PRIMARY = 2
BUTTON_OUTLINE = 3
BUTTON_GHOST = 4
BUTTON_DANGER = 5
BUTTON_LINK = 6

# control sizes
SIZE_MD = 0
SIZE_SM = 1
SIZE_LG = 2

# layout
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

# tones
TONE_NEUTRAL = 0
TONE_INFO = 1
TONE_SUCCESS = 2
TONE_WARNING = 3
TONE_DANGER = 4
TONE_VIOLET = 5
TONE_TEAL = 6
TONE_ROSE = 7
TONE_ACCENT = 8

# text align
TEXT_START = 0
TEXT_CENTER = 1
TEXT_RIGHT = 2
TEXT_LEFT = 3
TEXT_END = 4

# size kinds (for PX/PCT/FILL tuples)
SIZE_FIT = 0
SIZE_GROW = 1
SIZE_FIXED = 2
SIZE_PERCENT = 3

# text-input return flags
CHANGED = 1
SUBMITTED = 2
FOCUSED = 4
BLURRED = 8

# renderers
RENDERER_AUTO = 0
RENDERER_OPENGL = 1
RENDERER_SOFTWARE = 2

# file dialog kinds
FILE_OPEN = 0
FILE_SAVE = 1
FILE_FOLDER = 2

# placeholders (empty string == unset color / size)
NONE = None

# Lucide icons (UTF-8 private-use glyphs; use them alone or inside any label).
# All 168 icons in CUI 1.3.1 are exposed as ICON_<NAME>.

ICON_CHECK = (<bytes>CUI_ICON_CHECK).decode("utf-8")
ICON_X = (<bytes>CUI_ICON_X).decode("utf-8")
ICON_PLUS = (<bytes>CUI_ICON_PLUS).decode("utf-8")
ICON_MINUS = (<bytes>CUI_ICON_MINUS).decode("utf-8")
ICON_CHEVRON_DOWN = (<bytes>CUI_ICON_CHEVRON_DOWN).decode("utf-8")
ICON_CHEVRON_UP = (<bytes>CUI_ICON_CHEVRON_UP).decode("utf-8")
ICON_CHEVRON_LEFT = (<bytes>CUI_ICON_CHEVRON_LEFT).decode("utf-8")
ICON_CHEVRON_RIGHT = (<bytes>CUI_ICON_CHEVRON_RIGHT).decode("utf-8")
ICON_CHEVRONS_UP_DOWN = (<bytes>CUI_ICON_CHEVRONS_UP_DOWN).decode("utf-8")
ICON_CHEVRONS_LEFT = (<bytes>CUI_ICON_CHEVRONS_LEFT).decode("utf-8")
ICON_CHEVRONS_RIGHT = (<bytes>CUI_ICON_CHEVRONS_RIGHT).decode("utf-8")
ICON_SEARCH = (<bytes>CUI_ICON_SEARCH).decode("utf-8")
ICON_SETTINGS = (<bytes>CUI_ICON_SETTINGS).decode("utf-8")
ICON_USER = (<bytes>CUI_ICON_USER).decode("utf-8")
ICON_USERS = (<bytes>CUI_ICON_USERS).decode("utf-8")
ICON_HOUSE = (<bytes>CUI_ICON_HOUSE).decode("utf-8")
ICON_BELL = (<bytes>CUI_ICON_BELL).decode("utf-8")
ICON_MAIL = (<bytes>CUI_ICON_MAIL).decode("utf-8")
ICON_CALENDAR = (<bytes>CUI_ICON_CALENDAR).decode("utf-8")
ICON_CLOCK = (<bytes>CUI_ICON_CLOCK).decode("utf-8")
ICON_TRASH_2 = (<bytes>CUI_ICON_TRASH_2).decode("utf-8")
ICON_PENCIL = (<bytes>CUI_ICON_PENCIL).decode("utf-8")
ICON_COPY = (<bytes>CUI_ICON_COPY).decode("utf-8")
ICON_CHECK_CHECK = (<bytes>CUI_ICON_CHECK_CHECK).decode("utf-8")
ICON_EYE = (<bytes>CUI_ICON_EYE).decode("utf-8")
ICON_EYE_OFF = (<bytes>CUI_ICON_EYE_OFF).decode("utf-8")
ICON_LOCK = (<bytes>CUI_ICON_LOCK).decode("utf-8")
ICON_UNLOCK = (<bytes>CUI_ICON_UNLOCK).decode("utf-8")
ICON_STAR = (<bytes>CUI_ICON_STAR).decode("utf-8")
ICON_HEART = (<bytes>CUI_ICON_HEART).decode("utf-8")
ICON_INFO = (<bytes>CUI_ICON_INFO).decode("utf-8")
ICON_CIRCLE_ALERT = (<bytes>CUI_ICON_CIRCLE_ALERT).decode("utf-8")
ICON_TRIANGLE_ALERT = (<bytes>CUI_ICON_TRIANGLE_ALERT).decode("utf-8")
ICON_CIRCLE_CHECK = (<bytes>CUI_ICON_CIRCLE_CHECK).decode("utf-8")
ICON_CIRCLE_X = (<bytes>CUI_ICON_CIRCLE_X).decode("utf-8")
ICON_CIRCLE_HELP = (<bytes>CUI_ICON_CIRCLE_HELP).decode("utf-8")
ICON_ELLIPSIS = (<bytes>CUI_ICON_ELLIPSIS).decode("utf-8")
ICON_ELLIPSIS_VERTICAL = (<bytes>CUI_ICON_ELLIPSIS_VERTICAL).decode("utf-8")
ICON_MENU = (<bytes>CUI_ICON_MENU).decode("utf-8")
ICON_PANEL_LEFT = (<bytes>CUI_ICON_PANEL_LEFT).decode("utf-8")
ICON_SUN = (<bytes>CUI_ICON_SUN).decode("utf-8")
ICON_MOON = (<bytes>CUI_ICON_MOON).decode("utf-8")
ICON_MONITOR = (<bytes>CUI_ICON_MONITOR).decode("utf-8")
ICON_DOWNLOAD = (<bytes>CUI_ICON_DOWNLOAD).decode("utf-8")
ICON_UPLOAD = (<bytes>CUI_ICON_UPLOAD).decode("utf-8")
ICON_FILE = (<bytes>CUI_ICON_FILE).decode("utf-8")
ICON_FOLDER = (<bytes>CUI_ICON_FOLDER).decode("utf-8")
ICON_FOLDER_OPEN = (<bytes>CUI_ICON_FOLDER_OPEN).decode("utf-8")
ICON_IMAGE = (<bytes>CUI_ICON_IMAGE).decode("utf-8")
ICON_LINK = (<bytes>CUI_ICON_LINK).decode("utf-8")
ICON_EXTERNAL_LINK = (<bytes>CUI_ICON_EXTERNAL_LINK).decode("utf-8")
ICON_LOG_OUT = (<bytes>CUI_ICON_LOG_OUT).decode("utf-8")
ICON_LOG_IN = (<bytes>CUI_ICON_LOG_IN).decode("utf-8")
ICON_ARROW_RIGHT = (<bytes>CUI_ICON_ARROW_RIGHT).decode("utf-8")
ICON_ARROW_LEFT = (<bytes>CUI_ICON_ARROW_LEFT).decode("utf-8")
ICON_ARROW_UP = (<bytes>CUI_ICON_ARROW_UP).decode("utf-8")
ICON_ARROW_DOWN = (<bytes>CUI_ICON_ARROW_DOWN).decode("utf-8")
ICON_ARROW_UP_RIGHT = (<bytes>CUI_ICON_ARROW_UP_RIGHT).decode("utf-8")
ICON_REFRESH_CW = (<bytes>CUI_ICON_REFRESH_CW).decode("utf-8")
ICON_ROTATE_CCW = (<bytes>CUI_ICON_ROTATE_CCW).decode("utf-8")
ICON_FILTER = (<bytes>CUI_ICON_FILTER).decode("utf-8")
ICON_SLIDERS_HORIZONTAL = (<bytes>CUI_ICON_SLIDERS_HORIZONTAL).decode("utf-8")
ICON_GRIP_VERTICAL = (<bytes>CUI_ICON_GRIP_VERTICAL).decode("utf-8")
ICON_LAYOUT_DASHBOARD = (<bytes>CUI_ICON_LAYOUT_DASHBOARD).decode("utf-8")
ICON_CHART_BAR = (<bytes>CUI_ICON_CHART_BAR).decode("utf-8")
ICON_CHART_LINE = (<bytes>CUI_ICON_CHART_LINE).decode("utf-8")
ICON_CHART_PIE = (<bytes>CUI_ICON_CHART_PIE).decode("utf-8")
ICON_INBOX = (<bytes>CUI_ICON_INBOX).decode("utf-8")
ICON_SEND = (<bytes>CUI_ICON_SEND).decode("utf-8")
ICON_MESSAGE_SQUARE = (<bytes>CUI_ICON_MESSAGE_SQUARE).decode("utf-8")
ICON_BOOKMARK = (<bytes>CUI_ICON_BOOKMARK).decode("utf-8")
ICON_TAG = (<bytes>CUI_ICON_TAG).decode("utf-8")
ICON_ZAP = (<bytes>CUI_ICON_ZAP).decode("utf-8")
ICON_SPARKLES = (<bytes>CUI_ICON_SPARKLES).decode("utf-8")
ICON_SHIELD = (<bytes>CUI_ICON_SHIELD).decode("utf-8")
ICON_CREDIT_CARD = (<bytes>CUI_ICON_CREDIT_CARD).decode("utf-8")
ICON_GLOBE = (<bytes>CUI_ICON_GLOBE).decode("utf-8")
ICON_MAP_PIN = (<bytes>CUI_ICON_MAP_PIN).decode("utf-8")
ICON_PHONE = (<bytes>CUI_ICON_PHONE).decode("utf-8")
ICON_PLAY = (<bytes>CUI_ICON_PLAY).decode("utf-8")
ICON_PAUSE = (<bytes>CUI_ICON_PAUSE).decode("utf-8")
ICON_SQUARE_TERMINAL = (<bytes>CUI_ICON_SQUARE_TERMINAL).decode("utf-8")
ICON_CODE = (<bytes>CUI_ICON_CODE).decode("utf-8")
ICON_TERMINAL = (<bytes>CUI_ICON_TERMINAL).decode("utf-8")
ICON_COMMAND = (<bytes>CUI_ICON_COMMAND).decode("utf-8")
ICON_KEYBOARD = (<bytes>CUI_ICON_KEYBOARD).decode("utf-8")
ICON_SAVE = (<bytes>CUI_ICON_SAVE).decode("utf-8")
ICON_SHARE_2 = (<bytes>CUI_ICON_SHARE_2).decode("utf-8")
ICON_CLOUD = (<bytes>CUI_ICON_CLOUD).decode("utf-8")
ICON_DATABASE = (<bytes>CUI_ICON_DATABASE).decode("utf-8")
ICON_SERVER = (<bytes>CUI_ICON_SERVER).decode("utf-8")
ICON_CPU = (<bytes>CUI_ICON_CPU).decode("utf-8")
ICON_WIFI = (<bytes>CUI_ICON_WIFI).decode("utf-8")
ICON_BATTERY = (<bytes>CUI_ICON_BATTERY).decode("utf-8")
ICON_VOLUME_2 = (<bytes>CUI_ICON_VOLUME_2).decode("utf-8")
ICON_VOLUME_X = (<bytes>CUI_ICON_VOLUME_X).decode("utf-8")
ICON_MIC = (<bytes>CUI_ICON_MIC).decode("utf-8")
ICON_CAMERA = (<bytes>CUI_ICON_CAMERA).decode("utf-8")
ICON_VIDEO = (<bytes>CUI_ICON_VIDEO).decode("utf-8")
ICON_MUSIC = (<bytes>CUI_ICON_MUSIC).decode("utf-8")
ICON_PALETTE = (<bytes>CUI_ICON_PALETTE).decode("utf-8")
ICON_TYPE = (<bytes>CUI_ICON_TYPE).decode("utf-8")
ICON_BOLD = (<bytes>CUI_ICON_BOLD).decode("utf-8")
ICON_ITALIC = (<bytes>CUI_ICON_ITALIC).decode("utf-8")
ICON_UNDERLINE = (<bytes>CUI_ICON_UNDERLINE).decode("utf-8")
ICON_ALIGN_LEFT = (<bytes>CUI_ICON_ALIGN_LEFT).decode("utf-8")
ICON_LIST = (<bytes>CUI_ICON_LIST).decode("utf-8")
ICON_LIST_CHECKS = (<bytes>CUI_ICON_LIST_CHECKS).decode("utf-8")
ICON_GRID_3X3 = (<bytes>CUI_ICON_GRID_3X3).decode("utf-8")
ICON_MAXIMIZE_2 = (<bytes>CUI_ICON_MAXIMIZE_2).decode("utf-8")
ICON_MINIMIZE_2 = (<bytes>CUI_ICON_MINIMIZE_2).decode("utf-8")
ICON_MOVE = (<bytes>CUI_ICON_MOVE).decode("utf-8")
ICON_ZOOM_IN = (<bytes>CUI_ICON_ZOOM_IN).decode("utf-8")
ICON_ZOOM_OUT = (<bytes>CUI_ICON_ZOOM_OUT).decode("utf-8")
ICON_UNDO_2 = (<bytes>CUI_ICON_UNDO_2).decode("utf-8")
ICON_REDO_2 = (<bytes>CUI_ICON_REDO_2).decode("utf-8")
ICON_LOADER_CIRCLE = (<bytes>CUI_ICON_LOADER_CIRCLE).decode("utf-8")
ICON_CIRCLE_DOT = (<bytes>CUI_ICON_CIRCLE_DOT).decode("utf-8")
ICON_DOT = (<bytes>CUI_ICON_DOT).decode("utf-8")
ICON_PLUS_CIRCLE = (<bytes>CUI_ICON_PLUS_CIRCLE).decode("utf-8")
ICON_PACKAGE = (<bytes>CUI_ICON_PACKAGE).decode("utf-8")
ICON_BOX = (<bytes>CUI_ICON_BOX).decode("utf-8")
ICON_LAYERS = (<bytes>CUI_ICON_LAYERS).decode("utf-8")
ICON_GIT_BRANCH = (<bytes>CUI_ICON_GIT_BRANCH).decode("utf-8")
ICON_ACTIVITY = (<bytes>CUI_ICON_ACTIVITY).decode("utf-8")
ICON_TRENDING_UP = (<bytes>CUI_ICON_TRENDING_UP).decode("utf-8")
ICON_TRENDING_DOWN = (<bytes>CUI_ICON_TRENDING_DOWN).decode("utf-8")
ICON_DOLLAR_SIGN = (<bytes>CUI_ICON_DOLLAR_SIGN).decode("utf-8")
ICON_SHOPPING_CART = (<bytes>CUI_ICON_SHOPPING_CART).decode("utf-8")
ICON_WALLET = (<bytes>CUI_ICON_WALLET).decode("utf-8")
ICON_BRIEFCASE = (<bytes>CUI_ICON_BRIEFCASE).decode("utf-8")
ICON_BUILDING_2 = (<bytes>CUI_ICON_BUILDING_2).decode("utf-8")
ICON_FLAG = (<bytes>CUI_ICON_FLAG).decode("utf-8")
ICON_GIFT = (<bytes>CUI_ICON_GIFT).decode("utf-8")
ICON_AWARD = (<bytes>CUI_ICON_AWARD).decode("utf-8")
ICON_THUMBS_UP = (<bytes>CUI_ICON_THUMBS_UP).decode("utf-8")
ICON_THUMBS_DOWN = (<bytes>CUI_ICON_THUMBS_DOWN).decode("utf-8")
ICON_SMILE = (<bytes>CUI_ICON_SMILE).decode("utf-8")
ICON_AT_SIGN = (<bytes>CUI_ICON_AT_SIGN).decode("utf-8")
ICON_HASH = (<bytes>CUI_ICON_HASH).decode("utf-8")
ICON_PERCENT = (<bytes>CUI_ICON_PERCENT).decode("utf-8")
ICON_PAPERCLIP = (<bytes>CUI_ICON_PAPERCLIP).decode("utf-8")
ICON_PRINTER = (<bytes>CUI_ICON_PRINTER).decode("utf-8")
ICON_SCISSORS = (<bytes>CUI_ICON_SCISSORS).decode("utf-8")
ICON_CLIPBOARD = (<bytes>CUI_ICON_CLIPBOARD).decode("utf-8")
ICON_FILE_TEXT = (<bytes>CUI_ICON_FILE_TEXT).decode("utf-8")
ICON_NOTEBOOK_PEN = (<bytes>CUI_ICON_NOTEBOOK_PEN).decode("utf-8")
ICON_SQUARE_PEN = (<bytes>CUI_ICON_SQUARE_PEN).decode("utf-8")
ICON_BADGE_CHECK = (<bytes>CUI_ICON_BADGE_CHECK).decode("utf-8")
ICON_CIRCLE_USER = (<bytes>CUI_ICON_CIRCLE_USER).decode("utf-8")
ICON_USER_PLUS = (<bytes>CUI_ICON_USER_PLUS).decode("utf-8")
ICON_KEY_ROUND = (<bytes>CUI_ICON_KEY_ROUND).decode("utf-8")
ICON_FINGERPRINT = (<bytes>CUI_ICON_FINGERPRINT).decode("utf-8")
ICON_BUG = (<bytes>CUI_ICON_BUG).decode("utf-8")
ICON_ROCKET = (<bytes>CUI_ICON_ROCKET).decode("utf-8")
ICON_TARGET = (<bytes>CUI_ICON_TARGET).decode("utf-8")
ICON_COMPASS = (<bytes>CUI_ICON_COMPASS).decode("utf-8")
ICON_HISTORY = (<bytes>CUI_ICON_HISTORY).decode("utf-8")
ICON_ARCHIVE = (<bytes>CUI_ICON_ARCHIVE).decode("utf-8")
ICON_CIRCLE = (<bytes>CUI_ICON_CIRCLE).decode("utf-8")
ICON_SQUARE_CHECK = (<bytes>CUI_ICON_SQUARE_CHECK).decode("utf-8")
ICON_SQUARE = (<bytes>CUI_ICON_SQUARE).decode("utf-8")
ICON_SKIP_BACK = (<bytes>CUI_ICON_SKIP_BACK).decode("utf-8")
ICON_SKIP_FORWARD = (<bytes>CUI_ICON_SKIP_FORWARD).decode("utf-8")
ICON_SHUFFLE = (<bytes>CUI_ICON_SHUFFLE).decode("utf-8")
ICON_REPEAT = (<bytes>CUI_ICON_REPEAT).decode("utf-8")
ICON_RADIO = (<bytes>CUI_ICON_RADIO).decode("utf-8")
ICON_AUDIO_LINES = (<bytes>CUI_ICON_AUDIO_LINES).decode("utf-8")

ICONS = {
    "check": ICON_CHECK,
    "x": ICON_X,
    "plus": ICON_PLUS,
    "minus": ICON_MINUS,
    "chevron_down": ICON_CHEVRON_DOWN,
    "chevron_up": ICON_CHEVRON_UP,
    "chevron_left": ICON_CHEVRON_LEFT,
    "chevron_right": ICON_CHEVRON_RIGHT,
    "chevrons_up_down": ICON_CHEVRONS_UP_DOWN,
    "chevrons_left": ICON_CHEVRONS_LEFT,
    "chevrons_right": ICON_CHEVRONS_RIGHT,
    "search": ICON_SEARCH,
    "settings": ICON_SETTINGS,
    "user": ICON_USER,
    "users": ICON_USERS,
    "house": ICON_HOUSE,
    "bell": ICON_BELL,
    "mail": ICON_MAIL,
    "calendar": ICON_CALENDAR,
    "clock": ICON_CLOCK,
    "trash_2": ICON_TRASH_2,
    "pencil": ICON_PENCIL,
    "copy": ICON_COPY,
    "check_check": ICON_CHECK_CHECK,
    "eye": ICON_EYE,
    "eye_off": ICON_EYE_OFF,
    "lock": ICON_LOCK,
    "unlock": ICON_UNLOCK,
    "star": ICON_STAR,
    "heart": ICON_HEART,
    "info": ICON_INFO,
    "circle_alert": ICON_CIRCLE_ALERT,
    "triangle_alert": ICON_TRIANGLE_ALERT,
    "circle_check": ICON_CIRCLE_CHECK,
    "circle_x": ICON_CIRCLE_X,
    "circle_help": ICON_CIRCLE_HELP,
    "ellipsis": ICON_ELLIPSIS,
    "ellipsis_vertical": ICON_ELLIPSIS_VERTICAL,
    "menu": ICON_MENU,
    "panel_left": ICON_PANEL_LEFT,
    "sun": ICON_SUN,
    "moon": ICON_MOON,
    "monitor": ICON_MONITOR,
    "download": ICON_DOWNLOAD,
    "upload": ICON_UPLOAD,
    "file": ICON_FILE,
    "folder": ICON_FOLDER,
    "folder_open": ICON_FOLDER_OPEN,
    "image": ICON_IMAGE,
    "link": ICON_LINK,
    "external_link": ICON_EXTERNAL_LINK,
    "log_out": ICON_LOG_OUT,
    "log_in": ICON_LOG_IN,
    "arrow_right": ICON_ARROW_RIGHT,
    "arrow_left": ICON_ARROW_LEFT,
    "arrow_up": ICON_ARROW_UP,
    "arrow_down": ICON_ARROW_DOWN,
    "arrow_up_right": ICON_ARROW_UP_RIGHT,
    "refresh_cw": ICON_REFRESH_CW,
    "rotate_ccw": ICON_ROTATE_CCW,
    "filter": ICON_FILTER,
    "sliders_horizontal": ICON_SLIDERS_HORIZONTAL,
    "grip_vertical": ICON_GRIP_VERTICAL,
    "layout_dashboard": ICON_LAYOUT_DASHBOARD,
    "chart_bar": ICON_CHART_BAR,
    "chart_line": ICON_CHART_LINE,
    "chart_pie": ICON_CHART_PIE,
    "inbox": ICON_INBOX,
    "send": ICON_SEND,
    "message_square": ICON_MESSAGE_SQUARE,
    "bookmark": ICON_BOOKMARK,
    "tag": ICON_TAG,
    "zap": ICON_ZAP,
    "sparkles": ICON_SPARKLES,
    "shield": ICON_SHIELD,
    "credit_card": ICON_CREDIT_CARD,
    "globe": ICON_GLOBE,
    "map_pin": ICON_MAP_PIN,
    "phone": ICON_PHONE,
    "play": ICON_PLAY,
    "pause": ICON_PAUSE,
    "square_terminal": ICON_SQUARE_TERMINAL,
    "code": ICON_CODE,
    "terminal": ICON_TERMINAL,
    "command": ICON_COMMAND,
    "keyboard": ICON_KEYBOARD,
    "save": ICON_SAVE,
    "share_2": ICON_SHARE_2,
    "cloud": ICON_CLOUD,
    "database": ICON_DATABASE,
    "server": ICON_SERVER,
    "cpu": ICON_CPU,
    "wifi": ICON_WIFI,
    "battery": ICON_BATTERY,
    "volume_2": ICON_VOLUME_2,
    "volume_x": ICON_VOLUME_X,
    "mic": ICON_MIC,
    "camera": ICON_CAMERA,
    "video": ICON_VIDEO,
    "music": ICON_MUSIC,
    "palette": ICON_PALETTE,
    "type": ICON_TYPE,
    "bold": ICON_BOLD,
    "italic": ICON_ITALIC,
    "underline": ICON_UNDERLINE,
    "align_left": ICON_ALIGN_LEFT,
    "list": ICON_LIST,
    "list_checks": ICON_LIST_CHECKS,
    "grid_3x3": ICON_GRID_3X3,
    "maximize_2": ICON_MAXIMIZE_2,
    "minimize_2": ICON_MINIMIZE_2,
    "move": ICON_MOVE,
    "zoom_in": ICON_ZOOM_IN,
    "zoom_out": ICON_ZOOM_OUT,
    "undo_2": ICON_UNDO_2,
    "redo_2": ICON_REDO_2,
    "loader_circle": ICON_LOADER_CIRCLE,
    "circle_dot": ICON_CIRCLE_DOT,
    "dot": ICON_DOT,
    "plus_circle": ICON_PLUS_CIRCLE,
    "package": ICON_PACKAGE,
    "box": ICON_BOX,
    "layers": ICON_LAYERS,
    "git_branch": ICON_GIT_BRANCH,
    "activity": ICON_ACTIVITY,
    "trending_up": ICON_TRENDING_UP,
    "trending_down": ICON_TRENDING_DOWN,
    "dollar_sign": ICON_DOLLAR_SIGN,
    "shopping_cart": ICON_SHOPPING_CART,
    "wallet": ICON_WALLET,
    "briefcase": ICON_BRIEFCASE,
    "building_2": ICON_BUILDING_2,
    "flag": ICON_FLAG,
    "gift": ICON_GIFT,
    "award": ICON_AWARD,
    "thumbs_up": ICON_THUMBS_UP,
    "thumbs_down": ICON_THUMBS_DOWN,
    "smile": ICON_SMILE,
    "at_sign": ICON_AT_SIGN,
    "hash": ICON_HASH,
    "percent": ICON_PERCENT,
    "paperclip": ICON_PAPERCLIP,
    "printer": ICON_PRINTER,
    "scissors": ICON_SCISSORS,
    "clipboard": ICON_CLIPBOARD,
    "file_text": ICON_FILE_TEXT,
    "notebook_pen": ICON_NOTEBOOK_PEN,
    "square_pen": ICON_SQUARE_PEN,
    "badge_check": ICON_BADGE_CHECK,
    "circle_user": ICON_CIRCLE_USER,
    "user_plus": ICON_USER_PLUS,
    "key_round": ICON_KEY_ROUND,
    "fingerprint": ICON_FINGERPRINT,
    "bug": ICON_BUG,
    "rocket": ICON_ROCKET,
    "target": ICON_TARGET,
    "compass": ICON_COMPASS,
    "history": ICON_HISTORY,
    "archive": ICON_ARCHIVE,
    "circle": ICON_CIRCLE,
    "square_check": ICON_SQUARE_CHECK,
    "square": ICON_SQUARE,
    "skip_back": ICON_SKIP_BACK,
    "skip_forward": ICON_SKIP_FORWARD,
    "shuffle": ICON_SHUFFLE,
    "repeat": ICON_REPEAT,
    "radio": ICON_RADIO,
    "audio_lines": ICON_AUDIO_LINES,
}

# tabs
TABS_UNDERLINE = 0
TABS_PILL = 1

# elevation
ELEVATION_NONE = 0
ELEVATION_RESTING = 1
ELEVATION_RAISED = 2
ELEVATION_FLOATING = 3

# menu / tooltip placement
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

# text direction
DIRECTION_INHERIT = 0
DIRECTION_LTR = 1
DIRECTION_RTL = 2
DIRECTION_AUTO = 3

# friendly aliases
ICON_TRASH = ICON_TRASH_2
ICONS["trash"] = ICON_TRASH


# CUI_* aliases (CUI_THEME_LIGHT, CUI_BUTTON_PRIMARY, CUI_ICON_CHECK, ...)
_CUI_ALIASES = {"CUI_" + _k: _v for _k, _v in globals().items()
                if _k.isupper() and not _k.startswith("_")}


def __getattr__(name):
    try:
        return _CUI_ALIASES[name]
    except KeyError:
        raise AttributeError("module 'cui' has no attribute %r" % (name,)) from None
