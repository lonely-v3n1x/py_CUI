# Feedback

## Toast

Non-blocking notification:

```python
handle = ui.toast(
    "Saved",
    "File written to disk",
    tone=cui.TONE_SUCCESS,
    duration=5.0,  # auto-dismiss after 5s
    action="Undo",
)
```

Check if action was clicked:
```python
if ui.toast_action_clicked(handle):
    undo()
```

Dismiss programmatically:
```python
ui.toast_dismiss(handle)
```

Tones: `TONE_NEUTRAL`, `TONE_INFO`, `TONE_SUCCESS`, `TONE_WARNING`, `TONE_DANGER`, `TONE_VIOLET`, `TONE_TEAL`, `TONE_ROSE`, `TONE_ACCENT`.

## Alert

Inline alert banner (returns `True` on the frame its dismiss button is clicked):

```python
if ui.alert("Notice", "Changes have not been saved", tone=cui.TONE_WARNING):
    # user dismissed the alert
    dismiss_notice()
```

## Progress bar

```python
ui.progress(0.75, height=8, tone=cui.TONE_INFO)
```

## Spinner

```python
ui.spinner(size=24)
```

## Skeleton loader

Placeholder while loading:

```python
for _ in range(5):
    ui.skeleton(width=200, height=16)
    ui.gap(8)
```

## Badge

```python
ui.badge("New", tone=cui.TONE_SUCCESS)
ui.badge("9", dot=True, solid=True)
ui.badge("Beta", tone=cui.TONE_VIOLET, solid=False)
```

Tones same as toast.