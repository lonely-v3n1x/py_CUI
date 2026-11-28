# Selection

## Checkbox

```python
agree = [False]
ui.checkbox("I agree to terms", agree, description="Required")
```

## Switch

```python
dark = [False]
ui.switch("Dark mode", dark)
```

## Radio group

```python
choice = [0]
ui.radio("Option A", choice, 0, description="First")
ui.radio("Option B", choice, 1, description="Second")
ui.radio("Option C", choice, 2, description="Third")
```

Convenience for multiple radios:
```python
items = ["A", "B", "C"]
index = [0]
ui.radio_group("grp", items, index)
```

## Chip

Toggleable tag:
```python
selected = [False]
if ui.chip("filter", selected, icon=cui.ICON_FILTER):
    print("toggled:", selected[0])
```

## Slider

```python
value = [0.5]
ui.slider("Volume", value, 0.0, 1.0, step=0.01, show_value=True, format="%.2f")
```

## Range slider

```python
lo = [0.2]
hi = [0.8]
ui.range_slider("Range", lo, hi, 0.0, 1.0)
```

## Rating

```python
stars = [3]
ui.rating("rating", stars, maximum=5)
```

## Select / Combo box

```python
items = ["Red", "Green", "Blue"]
index = [0]
ui.select("color", items, index,
          label="Color",
          placeholder="Choose...",
          searchable=True)
```

## Tabs

```python
items = ["Tab 1", "Tab 2", "Tab 3"]
index = [0]
ui.tabs("mytabs", items, index, variant=cui.TABS_UNDERLINE)
```

Variants: `TABS_UNDERLINE` (default), `TABS_PILL`.