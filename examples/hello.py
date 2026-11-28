"""Minimal CUI app driven from Python.

Install:  pip install -e .
Run:      python examples/hello.py
"""

from __future__ import annotations

import cui

state = {
    "name": "Ada",
    "notify": [True],
    "volume": [0.6],
    "dialog": [False],
}


def frame(ui: cui.UI) -> None:
    with cui.column(ui, pad=18, gap=10, bg=cui.rgb(250, 250, 252)):
        ui.heading("Hello, CUI", 1)
        ui.secondary("A Cython binding for the CUI immediate-mode library")

        with cui.row(ui, gap=8):
            if ui.button("Say hi", variant=cui.BUTTON_PRIMARY, icon=cui.ICON_BELL):
                ui.toast("Hello", "Sent from Python", tone=cui.TONE_SUCCESS)
            if ui.button("About", variant=cui.BUTTON_OUTLINE):
                state["dialog"][0] = True

        text, flags = ui.input(
            "name",
            state["name"],
            label="Name",
            placeholder="your name",
            icon=cui.ICON_USER,
        )
        state["name"] = text
        if flags & cui.SUBMITTED:
            ui.toast("Submitted", text, tone=cui.TONE_INFO)

        ui.checkbox("Desktop notifications", state["notify"])
        ui.slider("Volume", state["volume"], 0.0, 1.0, step=0.01, format="%.2f")
        ui.progress(state["volume"][0], label="Level", show_value=True)
        ui.badge("live", tone=cui.TONE_SUCCESS, dot=True)

        if ui.dialog_begin(
            "About", state["dialog"], description=f"Built with CUI {cui.CUI_VERSION}"
        ):
            ui.text("Wrapped with Cython (cui._cui)")
            ui.dialog_footer_begin()
            if ui.button("Close", variant=cui.BUTTON_PRIMARY):
                state["dialog"][0] = False
            ui.dialog_footer_end()
            ui.dialog_end()


def main() -> None:
    app = cui.App(
        "Hello CUI",
        560,
        460,
        theme=cui.THEME_LIGHT,
        accent=cui.ACCENT_VIOLET,
    )
    app.run(frame)


if __name__ == "__main__":
    main()
