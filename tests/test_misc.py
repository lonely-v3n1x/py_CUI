"""Tests for file_dialog validation and open_url helpers.

Tests that actually invoke native OS modal dialogs or spawn the user's browser
are gated behind ``CUI_INTERACTIVE_TESTS=1`` so automated test runs and CI
never hang or open desktop windows unexpectedly.
"""

from __future__ import annotations

import os

import pytest

import cui

interactive = pytest.mark.skipif(
    not os.environ.get("CUI_INTERACTIVE_TESTS"),
    reason="set CUI_INTERACTIVE_TESTS=1 to run interactive OS dialog/browser tests",
)


def test_file_dialog_invalid_kind_raises(app):
    with pytest.raises(ValueError, match="invalid file_dialog kind"):
        app.file_dialog(kind="invalid")
    with pytest.raises(ValueError, match="invalid file_dialog kind"):
        app.file_dialog(kind=999)


def test_open_url_api_present():
    assert callable(cui.open_url)
    assert callable(cui.App.open_url)


@interactive
def test_file_dialog_open(app):
    result = app.file_dialog(
        kind="open", title="Open file", filter_name="Text", filter="txt"
    )
    assert result is None or isinstance(result, str)


@interactive
def test_file_dialog_save(app):
    result = app.file_dialog(kind=cui.FILE_SAVE, title="Save", default_name="test.txt")
    assert result is None or isinstance(result, str)


@interactive
def test_file_dialog_folder(app):
    result = app.file_dialog(kind=cui.FILE_FOLDER, title="Choose folder")
    assert result is None or isinstance(result, str)


@interactive
def test_open_url():
    assert isinstance(cui.open_url("https://example.com"), bool)
