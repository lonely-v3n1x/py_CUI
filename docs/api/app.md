# App

`cui.App` owns the native OS window, renderer (OpenGL with automatic software fallback), and frame loop.

## Constructor

```python
app = cui.App(
    title="CUI",
    width=1080,
    height=720,
    min_width=360,
    min_height=280,
    fixed_size=False,
    continuous=False,
    no_vsync=False,
    hidden=False,
    renderer=cui.RENDERER_AUTO,
    theme=cui.THEME_LIGHT,
    accent=cui.ACCENT_NEUTRAL,
    follow_system_theme=True,
)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `title` | `str` | `"CUI"` | Window title bar text. |
| `width`, `height` | `int` | `1080`, `720` | Initial logical window size in points. |
| `min_width`, `min_height` | `int` | `360`, `280` | Minimum resizable window size in points. |
| `fixed_size` | `bool` | `False` | Disable window resizing when `True`. |
| `continuous` | `bool` | `False` | Redraw every frame even when idle (otherwise event-driven). |
| `no_vsync` | `bool` | `False` | OpenGL: do not wait for display vsync. |
| `hidden` | `bool` | `False` | Create the window hidden (useful for headless tests and screenshot generation). |
| `renderer` | `int` | `RENDERER_AUTO` | `RENDERER_AUTO`, `RENDERER_OPENGL`, or `RENDERER_SOFTWARE`. |
| `theme` | `int` | `THEME_LIGHT` | Initial theme (`THEME_LIGHT` or `THEME_DARK`). |
| `accent` | `int` | `ACCENT_NEUTRAL` | Accent color (`ACCENT_*`). |
| `follow_system_theme` | `bool` | `True` | Follow the OS light/dark appearance when available. |

## Lifecycle

### `app.run(callback)`
Run the event/frame loop until the window closes or `app.quit()` is called, invoking `callback(ui)` each frame.

```python
def frame(ui: cui.UI) -> None:
    ui.heading("Hello, CUI!", 1)

app = cui.App("My App", 640, 480)
app.run(frame)
```

### `app.frame() -> bool`
Manual frame loop step: presents the previous frame, waits for input/animation (releasing the Python GIL while idle so background threads run), and begins a new frame. Returns `False` once the window closes.

```python
while app.frame():
    ui = app.ctx
    ui.heading("Manual loop", 1)
```

### `app.ctx -> UI`
Property returning the `UI` drawing context bound to this `App`.

### `app.quit() -> None`
Request the window loop to terminate cleanly after the current frame.

## Window Control & Inspection

| Method | Returns | Description |
| --- | --- | --- |
| `app.set_title(title: str)` | `None` | Change the window title. |
| `app.set_size(width: int, height: int)` | `None` | Resize the window (logical points). |
| `app.size()` | `tuple[float, float]` | Current logical `(width, height)` in points. |
| `app.is_software()` | `bool` | `True` if rendering via the software fallback instead of OpenGL. |
| `app.backend()` | `str` | Active window backend (`"x11"`, `"cocoa"`, or `"win32"`). |
| `app.native_window()` | `int` | Platform native window handle as an integer pointer/XID. |

## Frame Clock & Redraw Scheduling

| Method | Returns | Description |
| --- | --- | --- |
| `app.time()` | `float` | Elapsed seconds since `App` creation. |
| `app.delta_time()` | `float` | Seconds elapsed since the previous frame. |
| `app.dpi_scale()` | `float` | Framebuffer pixels per logical point (`1.0` standard, `2.0` Retina/HiDPI). |
| `app.needs_redraw()` | `bool` | `True` while an animation/transition requires another frame. |
| `app.request_redraw()` | `None` | Request an immediate next frame without waiting for user input. |
| `app.request_wakeup(seconds: float)` | `None` | Wake the event loop after `seconds` (e.g., for polling background state or clocks). |

## Screenshots & PNG Export

### `app.screenshot(width: int = 0, height: int = 0) -> bytes | None`
Render the current frame (call inside the frame after drawing) and return raw RGBA bytes of length `w * h * 4`. When `width` and `height` are `0` (default), uses the full HiDPI framebuffer size (`app.size() * app.dpi_scale()`). If specified explicitly, both must be at least the framebuffer dimensions in pixels.

### `app.save_png(path: str, width: int = 0, height: int = 0) -> bool`
Render the current frame and write a PNG file directly to `path` (no Pillow required). Returns `True` on success.

```python
app = cui.App("Snapshot", 400, 300, hidden=True, continuous=True, renderer=cui.RENDERER_SOFTWARE)
if app.frame():
    app.ctx.heading("Rendered offscreen", 1)
    app.save_png("snapshot.png")
app.quit()
```

## Native OS Helpers

### `app.file_dialog(kind="open", title=None, filter_name=None, filter=None, default_name=None) -> str | None`
Open a blocking native OS file/folder dialog (releases the GIL while open). Returns the chosen path or `None` if cancelled.

- `kind`: `"open"`, `"save"`, `"folder"`, or `cui.FILE_OPEN` / `cui.FILE_SAVE` / `cui.FILE_FOLDER` (raises `ValueError` for invalid values).
- `filter`: semicolon-separated extensions (e.g. `"png;jpg"`).

### `cui.open_url(url: str) -> bool` / `cui.App.open_url(url: str) -> bool`
Open a URL or local file path with the operating system's default handler.
