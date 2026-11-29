# cui-py

Python bindings (`import cui`) for [CUI](https://github.com/yappologistic/CUI), an immediate-mode native UI library.

![cui-py Showcase Light](assets/showcase-light.png)

![cui-py Showcase Dark](assets/showcase-dark.png)

## What is immediate mode?

Unlike retained-mode UI (Qt, GTK, Tkinter), immediate mode means you describe the **entire interface every frame**. Widgets don't persist; their return values tell you what happened *that frame*:

```python
def frame(ui):
    if ui.button("Click me"):      # returns True only on the frame clicked
        print("clicked")
    ui.heading("Hello", 1)
```

There's no event loop to register callbacks with — the frame loop *is* the event loop.

## Install

System dependencies (Linux):
```bash
sudo apt install libx11-dev
```

Install from GitHub:
```bash
pip install git+https://github.com/lonely-v3n1x/py_CUI.git
```

## Minimal example

```python
import cui

def frame(ui):
    ui.heading("Hello, CUI!", 1)
    if ui.button("Click me", variant=cui.BUTTON_PRIMARY):
        ui.toast("Clicked!", "Hello from Python")

app = cui.App("My app", 800, 600)
app.run(frame)
```

## Running the demos

```bash
python examples/hello.py
python examples/showcase.py --theme dark
```

## Next steps

- [Quickstart](quickstart.md) — core concepts and frame loop
- [App Reference](api/app.md) & [UI Context](api/ui.md) — window lifecycle and widget overview
- [Text, Buttons & Helpers](api/text_buttons.md) — typography, buttons, colors, and size specs
- [Containers](api/containers.md), [Inputs](api/inputs.md), [Selection](api/selection.md), [Feedback](api/feedback.md), [Menus & Dialogs](api/menu_dialog.md)
- [Constants & 168 Lucide Icons](api/constants.md) — full constant and icon catalog
- [Examples](examples.md) — runnable snippets