"""End-to-end window, rendering, color, and screenshot tests."""

from __future__ import annotations

import gc
from pathlib import Path

import pytest

import cui


def test_window_creation_and_close(app):
    assert app.frame() is True
    assert app.ctx is not None
    app.quit()


def test_screenshot_buffer_size(app):
    """Verify screenshot buffer size matches framebuffer pixels (width * height * 4)."""

    def frame(ui):
        clicked = ui.card_begin(pad=16)
        ui.heading("Test")
        ui.card_end()
        return clicked

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    app.frame()
    frame(app.ctx)
    shot = app.screenshot()
    assert shot is not None
    w, h = app.size()
    dpi = app.dpi_scale()
    expected = int(w * dpi + 0.5) * int(h * dpi + 0.5) * 4
    assert len(shot) == expected


@pytest.mark.parametrize(
    ("color", "expected_rgba"),
    [
        (cui.rgb(0, 0, 255), (0, 0, 255, 255)),
        (cui.rgb(0, 0, 0), (0, 0, 0, 255)),
        (cui.rgb(255, 0, 0), (255, 0, 0, 255)),
        ((0, 255, 0), (0, 255, 0, 255)),
        (0x0080FF, (0, 128, 255, 255)),
    ],
)
def test_rgb_colors_render_accurately(app, color, expected_rgba):
    """Regression test: rgb() with r == 0 must not be shifted by _pack_color."""
    w_pt, h_pt = app.size()

    def frame(ui):
        with cui.box(ui, bg=color, width=cui.PX(w_pt), height=cui.PX(h_pt)):
            pass

    for _ in range(2):
        app.frame()
        frame(app.ctx)

    shot = app.screenshot()
    assert shot is not None
    dpi = app.dpi_scale()
    w_px = int(w_pt * dpi + 0.5)
    h_px = int(h_pt * dpi + 0.5)
    idx = ((h_px // 2) * w_px + (w_px // 2)) * 4
    assert tuple(shot[idx : idx + 4]) == expected_rgba


def test_button_click_flag(app):
    """Verify UI.button returns False when not clicked."""
    clicked = [False]

    def frame(ui):
        if ui.button("Test Button"):
            clicked[0] = True

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    clicked[0] = False
    app.frame()
    frame(app.ctx)
    assert clicked[0] is False


def test_dpi_scale(app):
    """dpi_scale should be a positive float."""
    scale = app.dpi_scale()
    assert isinstance(scale, float)
    assert scale > 0


def test_screenshot_and_png(app, tmp_path: Path):
    """screenshot() returns RGBA bytes; save_png() writes a valid PNG file."""

    def frame(ui):
        ui.heading("PNG test", 2)

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    png_path = tmp_path / "test_screenshot.png"
    result = app.save_png(str(png_path))
    assert result is True
    assert png_path.exists()
    data = png_path.read_bytes()
    assert data.startswith(b"\x89PNG\r\n\x1a\n")
    assert len(data) > 100


def test_frame_clock(app):
    """Frame clock should advance monotonically each frame."""
    t0 = app.time()
    for _ in range(3):
        app.frame()
        t1 = app.time()
        assert t1 >= t0
        t0 = t1


def test_disabled_scope(app):
    """push_disabled/pop_disabled should work without error."""

    def frame(ui):
        ui.push_disabled()
        ui.button("Disabled")
        ui.pop_disabled()

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_ui_keeps_app_alive(has_display: bool):
    """Holding a UI reference after deleting App must not use-after-free."""
    if not has_display:
        pytest.skip("no display available")
    a = cui.App(
        "lifetime",
        320,
        240,
        hidden=True,
        continuous=True,
        renderer=cui.RENDERER_SOFTWARE,
    )
    assert a.frame() is True
    ui = a.ctx
    del a
    gc.collect()
    ui.heading("Still safe")
    assert ui.dpi_scale() > 0
