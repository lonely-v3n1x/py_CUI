"""Import tests: the package should expose the full public API."""

from __future__ import annotations

import pytest

import cui


def test_version():
    assert cui.__version__ == "1.0.0"
    assert cui.CUI_VERSION == "1.3.1"


def test_icon_table():
    assert "check" in cui.ICONS
    assert "trash" in cui.ICONS
    assert cui.ICONS["check"] == cui.ICON_CHECK
    assert cui.ICON_TRASH == cui.ICON_TRASH_2
    assert len(cui.ICONS) == 169


def test_cui_aliases():
    # CUI_* aliases should map to the same values
    assert cui.CUI_BUTTON_PRIMARY == cui.BUTTON_PRIMARY
    assert cui.CUI_THEME_DARK == cui.THEME_DARK
    assert cui.CUI_ICON_CHECK == cui.ICON_CHECK
    assert cui.CUI_ACCENT_COUNT == cui.ACCENT_COUNT == 8
    assert cui.CUI_ROW == cui.ROW


def test_unknown_attr_raises():
    with pytest.raises(AttributeError):
        _ = cui.NONEXISTENT_SYMBOL_XYZ


def test_color_constructors():
    assert cui.rgb(255, 0, 0) == 0xFF0000FF
    assert cui.rgb(0, 0, 255) == 0x0000FFFF
    assert cui.rgba(12, 34, 56, 78) == (12 << 24) | (34 << 16) | (56 << 8) | 78


def test_size_ctors():
    assert cui.PX(10) == (cui.SIZE_FIXED, 10.0)
    assert cui.FIT() == (cui.SIZE_FIT, 0.0)
    assert cui.PCT(0.5) == (cui.SIZE_PERCENT, 0.5)
    assert cui.FILL(100) == (cui.SIZE_GROW, 100.0)


def test_app_class(has_display: bool):
    assert cui.App is not None
    if not has_display:
        pytest.skip("no display available")
    a = cui.App(
        "test",
        320,
        240,
        hidden=True,
        continuous=False,
        renderer=cui.RENDERER_SOFTWARE,
    )
    assert a.size() == (320.0, 240.0)
    assert a.backend() in ("x11", "cocoa", "win32", "")
    a.quit()


def test_ui_class_available_and_protected():
    from cui._cui import UI

    assert UI is not None
    with pytest.raises(TypeError):
        UI()


def test_context_managers():
    from cui import box, card, column, row, scroll, split

    assert callable(row)
    assert callable(column)
    assert callable(box)
    assert callable(card)
    assert callable(scroll)
    assert callable(split)
