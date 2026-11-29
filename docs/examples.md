# Examples

Runnable full-app examples live in the repository's `examples/` directory:

- `python examples/hello.py` — minimal starter app
- `python examples/showcase.py` (or `--theme dark`) — full widget showcase (split view, tabs, cards, buttons, chips, sliders, form inputs, icon browser, alerts, toasts, and modal dialog)

## Hello World

```python
import cui

def frame(ui):
    ui.heading("Hello, CUI!", 1)
    if ui.button("Click me", variant=cui.BUTTON_PRIMARY):
        ui.toast("Clicked!", "Hello from Python")

app = cui.App("Hello", 400, 300)
app.run(frame)
```

## Counter with thread

```python
import cui
import threading
import time

counter = [0]

def worker():
    while True:
        time.sleep(1)
        counter[0] += 1

def frame(ui):
    ui.heading("Counter", 1)
    ui.text(f"Count: {counter[0]}")
    if ui.button("Reset"):
        counter[0] = 0
    ui.request_wakeup(0.25)

threading.Thread(target=worker, daemon=True).start()
cui.App("Counter", 300, 150).run(frame)
```

## Form with validation

```python
import cui

state = {"email": "", "name": ""}

def frame(ui):
    with cui.column(ui, pad=20, gap=12):
        ui.heading("Register", 1)

        text, flags = ui.input("email", state["email"],
                               label="Email", placeholder="you@example.com",
                               icon=cui.ICON_MAIL, width=cui.FILL())
        state["email"] = text
        if flags & cui.CHANGED:
            valid = "@" in text and "." in text
            if text and not valid:
                ui.muted("Invalid email")

        text, flags = ui.input("name", state["name"],
                               label="Name", placeholder="Your name",
                               icon=cui.ICON_USER, width=cui.FILL())
        state["name"] = text

        if ui.button("Submit", variant=cui.BUTTON_PRIMARY, disabled=not state["name"]):
            ui.toast("Welcome!", state["name"], tone=cui.TONE_SUCCESS)

cui.App("Form", 400, 300).run(frame)
```

## Settings panel with scroll and card

```python
import cui

settings = {"volume": [0.7], "dark": [False], "quality": [1]}

def frame(ui):
    with cui.column(ui, pad=16, gap=16):
        ui.heading("Settings", 1)

        with cui.card(ui, pad=16, gap=10, hoverable=True):
            ui.heading("Audio", 3)
            ui.slider("Volume", settings["volume"], 0.0, 1.0, step=0.05)
            ui.separator()
            ui.switch("Dark mode", settings["dark"])

        with cui.card(ui, pad=16, gap=10):
            ui.heading("Video", 3)
            ui.select("Quality", ["Low", "Medium", "High"], settings["quality"])

cui.App("Settings", 400, 400).run(frame)
```

## Split view editor

```python
import cui

state = {
    "ratio": [0.5],
    "left": "Left pane",
    "right": "Right pane",
}

def frame(ui):
    with cui.split(ui, "editor", ratio=state["ratio"]):
        with cui.card(ui, pad=12, gap=8):
            ui.heading("Source")
            state["left"], _ = ui.textarea("left", state["left"], height=-1)
        ui.split_next()
        with cui.card(ui, pad=12, gap=8):
            ui.heading("Preview")
            ui.text(state["right"])

cui.App("Split", 800, 500).run(frame)
```

## Toast demo

```python
import cui

def frame(ui):
    with cui.column(ui, pad=16, gap=12):
        ui.heading("Toasts", 1)
        if ui.button("Info toast", icon=cui.ICON_INFO):
            ui.toast("Info", "This is an info toast", tone=cui.TONE_INFO)
        if ui.button("Success toast"):
            ui.toast("Success", "Operation completed", tone=cui.TONE_SUCCESS)
        if ui.button("Warning toast"):
            ui.toast("Warning", "Check your input", tone=cui.TONE_WARNING)
        if ui.button("Error toast"):
            ui.toast("Error", "Something failed", tone=cui.TONE_DANGER)

cui.App("Toasts", 350, 250).run(frame)
```