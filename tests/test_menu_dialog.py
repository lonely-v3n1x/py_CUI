"""Tests for menu, tooltip, and dialog widgets."""

from __future__ import annotations

import cui


def test_menu_begin_end(app):
    def frame(ui):
        if ui.menu_begin("Options", variant=cui.BUTTON_GHOST):
            ui.menu_item("Item 1")
            ui.menu_item("Item 2", icon=cui.ICON_SETTINGS)
            ui.menu_separator()
            ui.menu_label("Group")
            ui.menu_end()

    for _ in range(3):
        app.frame()
        frame(app.ctx)


def test_menu_item_click(app):
    clicked: list[bool] = []

    def frame(ui):
        if ui.menu_begin("Actions"):
            if ui.menu_item("Do thing"):
                clicked.append(True)
            ui.menu_end()

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert clicked == []


def test_dialog_begin_end(app):
    dlg_open = [True]

    def frame(ui):
        if ui.dialog_begin("Test Dialog", dlg_open):
            ui.heading("Dialog Content")
            ui.text("Inside dialog.")
            ui.dialog_end()

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert dlg_open[0] is True


def test_dialog_footer(app):
    dlg_open = [True]

    def frame(ui):
        if ui.dialog_begin("Confirm", dlg_open):
            ui.heading("Confirm")
            ui.dialog_footer_begin()
            if ui.button("OK"):
                dlg_open[0] = False
            ui.dialog_footer_end()
            ui.dialog_end()

    for _ in range(3):
        app.frame()
        frame(app.ctx)

    assert dlg_open[0] is True


def test_tooltip(app):
    def frame(ui):
        ui.button("With tooltip", tooltip="This is a tooltip")
        ui.tooltip("Standalone tooltip")

    for _ in range(3):
        app.frame()
        frame(app.ctx)
