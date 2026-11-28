# Menus & Dialogs

## Menu

```python
if ui.menu_begin("File", variant=cui.BUTTON_GHOST):
    if ui.menu_item("New", icon=cui.ICON_PLUS, shortcut="Ctrl+N"):
        new_file()
    if ui.menu_item("Open", icon=cui.ICON_FOLDER_OPEN, shortcut="Ctrl+O"):
        open_file()
    ui.menu_separator()
    ui.menu_label("Recent")
    ui.menu_item("file1.txt")
    ui.menu_item("file2.txt")
    ui.menu_end()
```

Placements (for the menu dropdown):
```python
if ui.menu_begin("Options", placement=cui.PLACE_BOTTOM_START):
    ...
    ui.menu_end()
# PLACE_BOTTOM_START, PLACE_BOTTOM, PLACE_BOTTOM_END
# PLACE_TOP_START, PLACE_TOP, PLACE_TOP_END
# PLACE_LEFT_START, PLACE_LEFT, PLACE_RIGHT_START, PLACE_RIGHT
```

## Dialog

```python
dialog_open = [True]
if ui.dialog_begin("Confirm", dialog_open,
                   description="Are you sure?",
                   width=440,
                   no_close_button=False,
                   persistent=False):
    ui.heading("Delete item")
    ui.text("This action cannot be undone.")

    ui.dialog_footer_begin()
    if ui.button("Cancel"):
        dialog_open[0] = False
    if ui.button("Delete", variant=cui.BUTTON_DANGER):
        delete()
        dialog_open[0] = False
    ui.dialog_footer_end()
    ui.dialog_end()
```

## Tooltip

```python
ui.button("Hover me", tooltip="This is a tooltip")
```