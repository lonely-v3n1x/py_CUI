# Inputs

## Text field

```python
text, flags = ui.input(
    "email",
    text="",
    label="Email",
    placeholder="you@example.com",
    icon=cui.ICON_MAIL,
    cap=4096,
    width=cui.FILL(),
)
if flags & cui.SUBMITTED:   # Enter pressed
    print("submitted:", text)
if flags & cui.CHANGED:     # text changed
    print("typing:", text)
```

Return: `(text, flags)` where flags is a bitmask of `CHANGED`, `SUBMITTED`, `FOCUSED`, `BLURRED`.

## Textarea (multi-line)

```python
text, flags = ui.textarea(
    "notes",
    text="",
    cap=65536,
    label="Notes",
    width=cui.FILL(),
    height=200,
)
```

## Search field

```python
text, flags = ui.search(
    "search",
    text="",
    cap=4096,
    placeholder="Search...",
)
```

## Number field

```python
value = [42.0]
ui.number(
    "age",
    value,
    0.0,
    150.0,
    step=1,
    decimals=0,
    label="Age",
    suffix="years",
)
```

Returns `bool` — True if the value changed this frame.

## Size specs

```python
cui.PX(100)        # exactly 100 pixels
cui.FILL(50)       # grow, minimum 50
cui.FIT()          # fit content
cui.PCT(0.5)       # 50% of parent
```