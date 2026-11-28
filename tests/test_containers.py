"""Tests for container widgets (row, column, box, card, scroll, split) and scopes."""

from __future__ import annotations

import cui


def test_card_begin_end(app):
    def frame(ui):
        clicked = ui.card_begin(pad=16, gap=8, hoverable=True)
        ui.heading("Card")
        ui.text("Content")
        ui.card_end()
        return clicked

    clicked = [False, False, False]
    for i in range(3):
        app.frame()
        clicked[i] = frame(app.ctx)
    assert clicked == [False, False, False]


def test_scroll_begin_end(app):
    def frame(ui):
        ui.scroll_begin(height=cui.PX(100), id="sc")
        for i in range(10):
            ui.text(f"Row {i}")
        ui.scroll_end()

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_scroll_to(app):
    def frame(ui):
        ui.scroll_begin(height=cui.PX(100), id="sc2")
        for i in range(100):
            ui.text(f"Item {i}")
        ui.scroll_to("sc2", 50)
        ui.scroll_end()

    for _ in range(2):
        app.frame()
        frame(app.ctx)


def test_split_begin_next_end(app):
    ratio = [0.3]

    def frame(ui):
        ui.split_begin("mysplit", ratio=ratio)
        ui.text("left pane")
        ui.split_next()
        ui.text("right pane")
        ui.split_end()

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_container_context_managers(app):
    ratio = [0.4]

    def frame(ui):
        with cui.column(ui, pad=8, gap=6):
            with cui.row(ui, gap=6):
                ui.text("A")
                ui.text("B")
            with cui.box(ui, dir=cui.ROW, gap=4):
                ui.text("C")
            with cui.card(ui, pad=8, hoverable=True) as clicked:
                assert isinstance(clicked, bool)
                ui.text("In card")
            with cui.scroll(ui, height=cui.PX(80), id="ctx_scroll"):
                ui.text("Scrollable")
            with cui.split(ui, "ctx_split", ratio=ratio):
                ui.text("Left")
                ui.split_next()
                ui.text("Right")

    for _ in range(2):
        app.frame()
        frame(app.ctx)


def test_identity_scopes(app):
    def frame(ui):
        ui.push_id("scope1")
        ui.push_id_int(42)
        ui.pop_id()
        ui.pop_id()

    for _ in range(2):
        app.frame()
        frame(app.ctx)


def test_disabled_push_pop(app):
    def frame(ui):
        ui.push_disabled()
        result = ui.button("Disabled")
        ui.pop_disabled()
        return result

    for _ in range(3):
        app.frame()
        assert frame(app.ctx) is False
