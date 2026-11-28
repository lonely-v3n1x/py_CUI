"""Tests for feedback widgets (toast, alert, progress, spinner, skeleton, badge)."""

from __future__ import annotations

import cui


def test_toast(app):
    handles: list[int] = []

    def frame(ui):
        if not handles:
            handles.append(ui.toast("Hello", "This is a toast", tone=cui.TONE_INFO))

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert len(handles) == 1
    assert isinstance(handles[0], int)


def test_toast_action_and_dismiss(app):
    handle: int | None = None

    def frame(ui):
        nonlocal handle
        if handle is None:
            handle = ui.toast(
                "Auto-dismiss",
                "With action",
                tone=cui.TONE_SUCCESS,
                action="Undo",
                duration=5.0,
            )
        else:
            assert ui.toast_action_clicked(handle) is False
            ui.toast_dismiss(handle)

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert isinstance(handle, int)


def test_alert(app):
    def frame(ui):
        dismissed = ui.alert(
            "Alert!",
            "This is an alert",
            tone=cui.TONE_WARNING,
            icon=cui.ICON_TRIANGLE_ALERT,
            dismissible=True,
        )
        assert isinstance(dismissed, bool)

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_progress_and_spinner(app):
    def frame(ui):
        ui.progress(
            0.5,
            height=12,
            tone=cui.TONE_INFO,
            label="Loading",
            show_value=True,
            width=cui.FILL(),
        )
        ui.separator()
        ui.spinner(size=24)

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_skeleton(app):
    def frame(ui):
        for _ in range(3):
            ui.skeleton(width=200, height=16)
            ui.gap(8)

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_badge(app):
    def frame(ui):
        ui.badge("Active", tone=cui.TONE_SUCCESS)
        ui.gap(8)
        ui.badge("New", dot=True, solid=False, icon=cui.ICON_SPARKLES)

    for _ in range(3):
        app.frame()
        frame(app.ctx)
