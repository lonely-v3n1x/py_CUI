# Changelog

All notable changes to the cui-py wrapper will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [1.0.1] - 2026-11-29

### Added

- **Widget showcase**: Added `examples/showcase.py` demonstrating split panes, tabs, cards, buttons, chips, sliders, range slider, rating, form inputs, icon browser, alerts, toasts, and modal dialogs in both light and dark themes.
- **Hosted documentation**: Expanded complete API reference (`docs/api/app.md`, `docs/api/ui.md`, `docs/api/text_buttons.md`, and full 168-icon catalog in `docs/api/constants.md`) with automated GitHub Pages deployment (`.github/workflows/docs.yml`).
- **Prebuilt wheel release pipeline**: Added `cibuildwheel` workflow (`.github/workflows/release.yml`) to build and attach Linux (`manylinux`), macOS (`universal2`), and Windows (`win_amd64`) wheels + sdist to GitHub Releases (with optional PyPI Trusted Publishing).

### Fixed

- **macOS build**: Moved CUI's macOS implementation into `src/cui/_cui_impl.m` with `_DARWIN_C_SOURCE` so Clang compiles Cocoa with ARC regardless of flag ordering.
- **Windows MSVC build**: Defined `WIN32_LEAN_AND_MEAN` before `cui_single.h` to avoid `<rpcndr.h>` `small` macro collisions and linked `advapi32` for registry APIs.
- **Python compatibility & CI**: Aligned `requires-python` and CI matrix to Python `3.10`–`3.14`, fixed Ruff lint warnings, and fixed `ui.alert()` return-value documentation.

## [1.0.0] - 2026-11-15

### Added

- **Package layout**: Restructured into `src/cui/` package with proper `__init__.py`, type stubs, and vendored header.
- **Type stubs**: Complete `py.typed` and `_cui.pyi` stub files covering all public APIs.
- **HiDPI screenshot fix**: `screenshot()` and `save_png()` now correctly allocate at framebuffer pixel size using `dpi_scale()`.
- **Frame clock API**: `time()`, `delta_time()`, `needs_redraw()`, `request_redraw()`, `request_wakeup()` on `App` and `UI`.
- **Container widgets**: Context managers `row()`, `column()`, `box()`, `card()`, `scroll()`, `split()`.
- **Card widget**: `card_begin()` / `card_end()` with hoverable click detection.
- **Scroll area**: `scroll_begin()` / `scroll_end()` with scrollable child content.
- **Split view**: `split_begin()` / `split_next()` / `split_end()` for two-pane layouts.
- **Identity scopes**: `push_id()`, `push_id_int()`, `pop_id()` for scoping automatic IDs.
- **Disabled scope**: `push_disabled()`, `pop_disabled()` for conditional disabling.
- **Full icon set**: All 168 Lucide icons exposed as `ICON_*`.
- **Icon dict**: `ICONS` dictionary mapping lowercase names to Unicode glyphs.
- **PNG support**: `save_png()` writes frame directly to PNG (no Pillow needed).
- **Platform support**: macOS (Cocoa/OpenGL/ARC) and Windows (Win32) build configurations.
- **Testing suite**: Complete pytest suite with window tests, input tests, and container tests.

### Fixed

- Screenshot buffer was half-size on HiDPI displays; now correctly scaled.
- `rgb()`/`rgba()` colors with `r == 0` were mistakenly shifted as 24-bit RGB hex ints; now preserved accurately.
- `checkbox()`, `switch()`, `chip()`, and `dialog_begin()` now preserve Python `bool` state instead of writing back `int`.
- Multi-byte UTF-8 text truncation in `input()`, `textarea()`, and `search()` no longer splits codepoints.
- `UI` now retains a reference to its owning `App` and cannot be instantiated directly from raw pointers.
- `file_dialog()` now accepts `FILE_OPEN`/`FILE_SAVE`/`FILE_FOLDER`, validates `kind`, and releases the GIL while blocking.
- Fixed macOS `-framework` linker arguments and `MANIFEST.in` source distribution packaging.
- Removed stray non-ASCII characters that crept into source during edits.

### Changed

- `screenshot()` default buffer size is now framebuffer pixels, not window points.
- Renamed module file from `py_cui.pyx` to `_cui.pyx` for standard naming.

## [0.1.0] - 2026-11-14

### Added

- Initial Cython wrapper of CUI library.
- Binding of 63 core CUI functions covering:
  - Window management (`App`, `UI`)
  - Layout (`row_begin`, `column_begin`, `box_begin`, `gap`, `separator`)
  - Text (`heading`, `text`, `label`, `muted`, `code`, `kbd`)
  - Buttons (`button`, `icon_button`)
  - Selection (`checkbox`, `switch`, `radio`, `chip`, `slider`, `range_slider`, `rating`)
  - Input (`input`, `textarea`, `search`, `number`, `select`, `tabs`)
  - Feedback (`toast`, `alert`, `progress`, `spinner`, `skeleton`, `badge`)
  - Menus (`menu_begin`, `menu_end`, `menu_item`, `menu_separator`, `menu_label`)
  - Dialogs (`dialog_begin`, `dialog_end`, `dialog_footer_begin`, `dialog_footer_end`)
- Vendored `cui_single.h` (CUI amalgamated header from `master@629b6fc`).
- Basic `setup.py` with X11 linking for Linux.
- Example `hello.py` demonstrating the API.