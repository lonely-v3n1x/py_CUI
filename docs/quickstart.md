# Quickstart

## The frame callback

Your app is a single function called every frame:

```python
import cui

def my_frame(ui):
    ui.heading("Settings", 1)
    ui.secondary("Adjust your preferences")

    with cui.row(ui, gap=8):
        if ui.button("Save", variant=cui.BUTTON_PRIMARY):
            print("save clicked")
        if ui.button("Cancel"):
            print("cancel clicked")

app = cui.App("Settings", 500, 300)
app.run(my_frame)
```

## Layout

Use rows, columns, and boxes:

```python
with cui.column(ui, pad=16, gap=12):
    ui.heading("Form", 2)

    with cui.row(ui, gap=8):
        ui.label("Name:")
        text, _ = ui.input("name", "", label=None)

    with cui.card(ui, pad=16, gap=8, hoverable=True):
        ui.heading("Card", 3)
        ui.text("Content inside card")
```

## Text widgets

```python
ui.heading("Title", 1)      # big heading
ui.label("Form label")
ui.text("Regular text")
ui.secondary("Muted text")
ui.muted("Even quieter")
ui.code("print('code')")
ui.kbd("Ctrl+S")
```

## Selection widgets

Values are passed as single-element lists so the widget can mutate them:

```python
agree = [False]
volume = [0.5]

ui.checkbox("I agree", agree)
ui.slider("Volume", volume, 0.0, 1.0, step=0.01)
ui.switch("Dark mode", dark_mode)
ui.select("Color", ["Red", "Green", "Blue"], index)
```

## Input fields

```python
text, flags = ui.input("email", value, label="Email",
                       placeholder="you@example.com")
if flags & cui.SUBMITTED:   # Enter pressed
    process(text)
```

## Feedback

```python
ui.progress(0.7)            # 70% bar
ui.spinner()                # loading indicator
ui.toast("Saved", "File written", tone=cui.TONE_SUCCESS)
ui.alert("Error", "Something went wrong", tone=cui.TONE_DANGER)
```

## Frame clock

```python
dt = app.delta_time()       # seconds since last frame
if app.needs_redraw():      # animations still running?
    app.request_wakeup(0.1) # wake up in 100ms
```

## Icons

All 168 Lucide icons are available:

```python
ui.button("Save", icon=cui.ICON_SAVE)
ui.icon(cui.ICON_STAR, size=24)
```

## Threading

The frame runs on the UI thread. For slow work:

```python
import threading
import time

results = [None]

def worker():
    time.sleep(2)
    results[0] = "done"

def frame(ui):
    if results[0] is None:
        ui.spinner()
        ui.text("Working...")
        ui.request_wakeup(0.1)
    else:
        ui.text("Result: " + results[0])

app = cui.App("Thread demo", 400, 200)
threading.Thread(target=worker, daemon=True).start()
app.run(frame)
```