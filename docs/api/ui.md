# UI Context

A `UI` instance is passed to your frame callback (`app.run(frame)`) or accessed via `app.ctx`. You cannot construct `UI()` directly from Python; it is owned by `App` and keeps the underlying C context alive safely.

Because CUI is **immediate mode**, call the widget methods every frame to describe your interface:

```python
def frame(ui: cui.UI) -> None:
    with cui.column(ui, pad=16, gap=10):
        ui.heading("Dashboard", 1)
        if ui.button("Refresh", variant=cui.BUTTON_PRIMARY, icon=cui.ICON_REFRESH_CW):
            ui.toast("Refreshed", tone=cui.TONE_SUCCESS)
```

## Widget Categories

| Category | Reference Page | Key Methods |
| --- | --- | --- |
| Text, Buttons, Colors & Sizes | [Text, Buttons & Helpers](text_buttons.md) | `heading`, `text`, `label`, `secondary`, `muted`, `code`, `kbd`, `link`, `icon`, `button`, `icon_button`, `rgb`, `rgba`, `PX`, `FILL`, `FIT`, `PCT` |
| Layout & Containers | [Containers](containers.md) | `row`, `column`, `box`, `card`, `scroll`, `split`, `gap`, `separator`, `push_id`, `push_disabled` |
| Text & Numeric Inputs | [Inputs](inputs.md) | `input`, `textarea`, `search`, `number` |
| Selection & Sliders | [Selection](selection.md) | `checkbox`, `switch`, `radio`, `radio_group`, `chip`, `slider`, `range_slider`, `rating`, `select`, `tabs` |
| Feedback & Status | [Feedback](feedback.md) | `toast`, `toast_action_clicked`, `toast_dismiss`, `alert`, `progress`, `spinner`, `skeleton`, `badge` |
| Menus, Tooltips & Dialogs | [Menus & Dialogs](menu_dialog.md) | `menu_begin`/`end`, `menu_item`, `menu_separator`, `menu_label`, `tooltip`, `dialog_begin`/`end`, `dialog_footer_begin`/`end` |
| Constants & Icons | [Constants & Icons](constants.md) | `THEME_*`, `ACCENT_*`, `BUTTON_*`, `TONE_*`, `ICON_*`, `ICONS`, `CUI_*` aliases |

## Frame Clock Methods on `UI`

The same frame-clock helpers on `App` are also available directly on `ui` inside your frame callback:

- `ui.time() -> float` — seconds since app creation
- `ui.delta_time() -> float` — seconds since the previous frame
- `ui.dpi_scale() -> float` — pixels per logical point
- `ui.needs_redraw() -> bool` — `True` while animations are active
- `ui.request_redraw() -> None` — schedule an immediate redraw
- `ui.request_wakeup(seconds: float) -> None` — schedule a wakeup after `seconds`

## Identity & Disabled Scopes

Widgets automatically derive their identity from call order and labels. Use `##key` in labels to keep identical visible text distinct (`"Delete##row1"`), or push explicit ID scopes for dynamic lists:

```python
for i, item in enumerate(items):
    ui.push_id_int(i)
    if ui.button("Delete", variant=cui.BUTTON_DANGER):
        delete_item(i)
    ui.pop_id()
```

String ID scopes and disabled scopes work the same way:

```python
ui.push_id("billing")
ui.push_disabled(not is_admin)
ui.button("Charge card")
ui.pop_disabled()
ui.pop_id()
```

## Mutable State Pattern

Widgets that edit scalar values (`checkbox`, `switch`, `radio`, `chip`, `slider`, `range_slider`, `rating`, `number`, `select`, `tabs`, `split`, `dialog_begin`) take a single-element list (e.g. `enabled = [False]`) so CUI can update `enabled[0]` in place while returning `True` on the frame the value changed. Passing an empty list `[]` raises `ValueError`.
