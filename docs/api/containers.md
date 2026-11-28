# Containers

## Row

```python
ui.row_begin(width=cui.FILL(), gap=8, align=cui.ALIGN_START)
# ... children
ui.row_end()
```

Context manager:
```python
with cui.row(ui, gap=8, width=cui.FILL()):
    ui.button("A")
    ui.button("B")
```

## Column

```python
with cui.column(ui, pad=16, gap=12, bg=cui.rgb(250, 250, 252)):
    ui.heading("Settings")
    # children stack vertically
```

## Box

General-purpose container (direction, align, justify, wrap):

```python
with cui.box(ui, dir=cui.ROW, wrap=True, gap=8):
    for item in items:
        ui.button(item)
```

## Card

A bordered surface with generous padding, optionally hoverable:

```python
with cui.card(ui, pad=16, gap=8, hoverable=True):
    ui.heading("Preferences")
    ui.text("Your settings")
```

## Scroll

Scrollable area for overflowing content:

```python
with cui.scroll(ui, height=cui.PX(200), id="settings"):
    for i in range(50):
        ui.text("Item %d" % i)
```

Programmatic scroll:
```python
ui.scroll_to("settings", 100.0)
```

## Split

Two panes with a draggable divider:

```python
with cui.split(ui, "mypane", ratio=[0.3]):
    ui.text("Left (30%)")
    ui.split_next()
    ui.text("Right (70%)")
```

Vertical split:
```python
with cui.split(ui, "vert", ratio=[0.5], vertical=True):
    ui.text("Top")
    ui.split_next()
    ui.text("Bottom")
```

## Identity scopes

Scope automatic IDs:

```python
ui.push_id("settings")
# widgets here get "settings/..." IDs
ui.pop_id()
```

Disable children:
```python
ui.push_disabled()
ui.button("Can't click")
ui.pop_disabled()
```