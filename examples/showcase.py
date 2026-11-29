"""Interactive widget showcase for cui-py.

Demonstrates layouts, cards, split view, tabs, inputs, selection controls,
sliders, progress, badges, alerts, toasts, dialogs, and the Lucide icon set.

Run:
    python examples/showcase.py
    python examples/showcase.py --theme dark
"""

from __future__ import annotations

import argparse
from typing import Any

import cui


def make_state() -> dict[str, Any]:
    return {
        "split": [0.29],
        "tab": [0],
        "notify": [True],
        "autosave": [True],
        "compact": [False],
        "radio": [1],
        "chips": {
            "Python": [True],
            "Cython": [True],
            "Native": [True],
            "HiDPI": [False],
        },
        "volume": [0.72],
        "range_lo": [20.0],
        "range_hi": [85.0],
        "rating": [4],
        "name": "Yussif Sare",
        "email": "dev@example.org",
        "password": "hunter2",
        "search": "",
        "notes": "Immediate-mode native UI in Python.\nZero retained widget tree.",
        "port": [8080.0],
        "backend": [0],
        "icon_filter": "",
        "dialog": [False],
    }


def _draw_controls_tab(ui: cui.UI, state: dict[str, Any]) -> None:
    with cui.card(ui, pad=16, gap=10):
        ui.heading("Buttons & Actions", 3)
        with cui.row(ui, gap=8, wrap=True):
            if ui.button("Primary", variant=cui.BUTTON_PRIMARY, icon=cui.ICON_SPARKLES):
                ui.toast("Primary clicked", "Action dispatched", tone=cui.TONE_INFO)
            if ui.button("Secondary", variant=cui.BUTTON_SECONDARY):
                ui.toast("Secondary", tone=cui.TONE_NEUTRAL)
            if ui.button("Outline", variant=cui.BUTTON_OUTLINE, icon=cui.ICON_COPY):
                ui.toast("Copied", "Snippet ready", tone=cui.TONE_SUCCESS)
            if ui.button("Ghost", variant=cui.BUTTON_GHOST):
                ui.toast("Ghost button", tone=cui.TONE_VIOLET)
            if ui.button("Danger", variant=cui.BUTTON_DANGER, icon=cui.ICON_TRASH):
                ui.toast("Careful!", "Destructive action", tone=cui.TONE_DANGER)

        ui.separator()
        ui.label("Feature Tags")
        with cui.row(ui, gap=6, wrap=True):
            for tag, sel in state["chips"].items():
                ui.chip(tag, sel, icon=cui.ICON_TAG)

    with cui.card(ui, pad=16, gap=10):
        ui.heading("Sliders, Progress & Rating", 3)
        ui.slider(
            "Output Level",
            state["volume"],
            0.0,
            1.0,
            step=0.01,
            format="%.2f",
        )
        ui.progress(
            state["volume"][0],
            tone=cui.TONE_VIOLET,
            label="Signal",
            show_value=True,
        )
        ui.range_slider(
            "Frequency Window (%)",
            state["range_lo"],
            state["range_hi"],
            0.0,
            100.0,
        )
        with cui.row(ui, gap=12, align=cui.ALIGN_CENTER):
            ui.label("Quality Rating:")
            ui.rating("showcase_rating", state["rating"], maximum=5)
            ui.badge(f"{state['rating'][0]}/5", tone=cui.TONE_ACCENT)


def _draw_inputs_tab(ui: cui.UI, state: dict[str, Any]) -> None:
    with cui.card(ui, pad=16, gap=10):
        ui.heading("Form Inputs", 3)
        state["name"], _ = ui.input(
            "sc_name",
            state["name"],
            label="Full Name",
            placeholder="Your name",
            icon=cui.ICON_USER,
            clearable=True,
        )
        state["email"], _ = ui.input(
            "sc_email",
            state["email"],
            label="Email",
            placeholder="you@domain.com",
            icon=cui.ICON_MAIL,
            hint="Used for notifications only",
        )
        state["password"], _ = ui.input(
            "sc_pw",
            state["password"],
            label="API Secret",
            icon=cui.ICON_LOCK,
            password=True,
        )
        with cui.row(ui, gap=12):
            ui.number(
                "sc_port",
                state["port"],
                1024.0,
                65535.0,
                step=1.0,
                decimals=0,
                label="Port",
                suffix="tcp",
            )
            ui.select(
                "sc_backend",
                ["Auto (OpenGL/SW)", "OpenGL 3.3", "Software"],
                state["backend"],
                label="Renderer",
                searchable=False,
            )
        state["notes"], _ = ui.textarea(
            "sc_notes",
            state["notes"],
            label="Notes",
            height=90,
        )


def _draw_icons_tab(ui: cui.UI, state: dict[str, Any]) -> None:
    with cui.card(ui, pad=16, gap=10):
        ui.heading(f"Lucide Icon Browser ({len(cui.ICONS)} icons)", 3)
        state["icon_filter"], _ = ui.search(
            "sc_icon_search",
            state["icon_filter"],
            placeholder="Filter icons (e.g. arrow, chart, file)...",
        )
        needle = state["icon_filter"].strip().lower()
        matches = [
            (name, glyph)
            for name, glyph in sorted(cui.ICONS.items())
            if not needle or needle in name
        ]
        ui.muted(f"Showing {len(matches)} icons")
        with (
            cui.scroll(ui, height=cui.PX(340), id="icon_scroll"),
            cui.box(ui, dir=cui.ROW, wrap=True, gap=6),
        ):
            for name, glyph in matches[:60]:
                if ui.button(name, variant=cui.BUTTON_OUTLINE, icon=glyph):
                    ui.toast("Icon selected", f"cui.ICON_{name.upper()}")


def draw_frame(ui: cui.UI, state: dict[str, Any]) -> None:
    with cui.column(ui, pad=16, gap=12):
        # Top header
        with cui.row(ui, gap=10, align=cui.ALIGN_CENTER, justify=cui.JUSTIFY_BETWEEN):
            with cui.row(ui, gap=10, width=cui.FIT(), align=cui.ALIGN_CENTER):
                ui.heading("cui-py Showcase", 1)
                ui.badge(f"v{cui.__version__}", tone=cui.TONE_VIOLET, solid=True)
                ui.badge(f"CUI {cui.CUI_VERSION}", tone=cui.TONE_SUCCESS, dot=True)
            with cui.row(ui, gap=8, width=cui.FIT()):
                if ui.button(
                    "Toast", variant=cui.BUTTON_OUTLINE, icon=cui.ICON_BELL
                ):
                    ui.toast(
                        "Hello from cui-py",
                        "Non-blocking native toast notification",
                        tone=cui.TONE_SUCCESS,
                        action="Undo",
                        show_timer=True,
                    )
                if ui.button(
                    "Dialog", variant=cui.BUTTON_PRIMARY, icon=cui.ICON_LAYERS
                ):
                    state["dialog"][0] = True

        # Main split workspace
        with cui.split(ui, "main_split", ratio=state["split"], height=cui.FILL()):
            # Sidebar
            with cui.column(ui, pad_right=10, gap=10):
                with cui.card(ui, pad=14, gap=10):
                    ui.heading("Workspace", 3)
                    ui.switch("Desktop alerts", state["notify"])
                    ui.switch("Auto-save state", state["autosave"])
                    ui.checkbox("Compact spacing", state["compact"])
                    ui.separator()
                    ui.label("Density")
                    ui.radio_group(
                        "density_rg",
                        ["Comfortable", "Standard", "Dense"],
                        state["radio"],
                    )

                ui.alert(
                    "Immediate Mode",
                    "Every widget is drawn fresh each frame.",
                    tone=cui.TONE_INFO,
                    icon=cui.ICON_INFO,
                )

            ui.split_next()

            # Right pane
            with cui.column(ui, pad_left=10, gap=10):
                ui.tabs(
                    "showcase_tabs",
                    ["Controls", "Inputs", "Icons"],
                    state["tab"],
                    variant=cui.TABS_PILL,
                )
                active = state["tab"][0]
                if active == 0:
                    _draw_controls_tab(ui, state)
                elif active == 1:
                    _draw_inputs_tab(ui, state)
                else:
                    _draw_icons_tab(ui, state)

        # Modal dialog
        if ui.dialog_begin(
            "About cui-py",
            state["dialog"],
            description="Native immediate-mode desktop UI for Python",
            width=420,
        ):
            ui.text(
                "Built with Cython over CUI 1.3.1. Supports Linux (X11), "
                "macOS (Cocoa), and Windows (Win32) with OpenGL and software "
                "rendering."
            )
            ui.dialog_footer_begin()
            if ui.button("Cancel", variant=cui.BUTTON_GHOST):
                state["dialog"][0] = False
            if ui.button("Got it", variant=cui.BUTTON_PRIMARY):
                state["dialog"][0] = False
            ui.dialog_footer_end()
            ui.dialog_end()


def main() -> None:
    parser = argparse.ArgumentParser(description="Run the cui-py widget showcase.")
    parser.add_argument(
        "--theme",
        choices=("light", "dark"),
        default="light",
        help="Color theme (default: light)",
    )
    args = parser.parse_args()

    theme = cui.THEME_DARK if args.theme == "dark" else cui.THEME_LIGHT
    state = make_state()
    app = cui.App(
        "cui-py Showcase",
        960,
        640,
        theme=theme,
        accent=cui.ACCENT_VIOLET,
        follow_system_theme=False,
    )
    app.run(lambda ui: draw_frame(ui, state))


if __name__ == "__main__":
    main()
