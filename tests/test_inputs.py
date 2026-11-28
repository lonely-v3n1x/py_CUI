"""Tests for input and selection widgets (input, textarea, search, checkbox, etc.)."""

from __future__ import annotations

import pytest

import cui


def test_text_input_basic(app):
    state = {"text": "hello"}

    def frame(ui):
        text, _ = ui.input("name", state["text"], label="Name")
        state["text"] = text

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert state["text"] == "hello"


def test_textarea_basic(app):
    state = {"text": "line 1\nline 2"}

    def frame(ui):
        text, _ = ui.textarea("desc", state["text"], cap=4096)
        state["text"] = text

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert state["text"] == "line 1\nline 2"


def test_search_basic(app):
    state = {"query": "cui"}

    def frame(ui):
        text, _ = ui.search("find", state["query"], placeholder="Search...")
        state["query"] = text

    for _ in range(2):
        app.frame()
        frame(app.ctx)

    assert state["query"] == "cui"


def test_utf8_truncation_preserves_valid_codepoints(app):
    """Regression test: truncating multibyte UTF-8 at cap must not raise UnicodeDecodeError."""
    rocket_str = "\U0001f680" * 10  # 40 UTF-8 bytes
    app.frame()
    ui = app.ctx
    out_in, _ = ui.input("u_in", rocket_str, cap=10)
    out_ta, _ = ui.textarea("u_ta", rocket_str, cap=10)
    out_sr, _ = ui.search("u_sr", rocket_str, cap=10)
    assert out_in == "\U0001f680" * 2
    assert out_ta == "\U0001f680" * 2
    assert out_sr == "\U0001f680" * 2


def test_number_input(app):
    value = [0.5]

    def frame(ui):
        ui.number("slider", value, 0.0, 1.0, step=0.1, label="Intensity")

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_select_dropdown(app):
    items = ["One", "Two", "Three"]
    index = [0]

    def frame(ui):
        ui.select("choice", items, index)

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert index[0] in (0, 1, 2)


def test_tabs(app):
    items = ["A", "B", "C"]
    index = [0]

    def frame(ui):
        ui.tabs("tabset", items, index)

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_checkbox_preserves_bool(app):
    value = [True]

    def frame(ui):
        ui.checkbox("agree", value, description="I agree")

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert value[0] is True


def test_switch_preserves_bool(app):
    value = [False]

    def frame(ui):
        ui.switch("toggle", value)

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert value[0] is False


def test_radio(app):
    value = [0]

    def frame(ui):
        ui.radio("opt1", value, 0, description="Option 1")
        ui.radio("opt2", value, 1, description="Option 2")

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_chip_preserves_bool(app):
    selected = [True]

    def frame(ui):
        ui.chip("toggle", selected)

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert selected[0] is True


def test_slider(app):
    value = [0.5]

    def frame(ui):
        ui.slider("Value", value, 0.0, 1.0, step=0.01)

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_range_slider(app):
    lo = [0.2]
    hi = [0.8]

    def frame(ui):
        ui.range_slider("Range", lo, hi, 0.0, 1.0)

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_rating(app):
    value = [3]

    def frame(ui):
        ui.rating("stars", value, maximum=5)

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_empty_state_list_raises_value_error(app):
    app.frame()
    ui = app.ctx
    with pytest.raises(ValueError, match="non-empty list"):
        ui.checkbox("bad", [])
    with pytest.raises(ValueError, match="non-empty list"):
        ui.slider("bad", [], 0.0, 1.0)
    with pytest.raises(ValueError, match="non-empty list"):
        ui.select("bad", ["A"], [])
