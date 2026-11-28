# Contributing

Thanks for your interest in contributing to cui-py!

## Code style

- Python: formatted with `ruff format`
- Cython: follows PEP 8 where possible
- Line length: 88 characters

```bash
ruff check --fix .
ruff format .
```

## Building

```bash
pip install -e ".[dev]"
```

## Running tests

```bash
python -m pytest tests/ -v
```

Tests requiring a display skip automatically on headless Linux if `DISPLAY` and `WAYLAND_DISPLAY` are not set. Under headless Linux or CI, use `xvfb-run -a python -m pytest tests/ -v`. Interactive native file dialog / browser tests are opt-in via `CUI_INTERACTIVE_TESTS=1`.

## Pull requests

1. Say who wrote it (human or AI agent)
2. Back every claim with evidence (code changes, test output)

## AI contributions

All AI contributions must be disclosed in the issue/PR description.

## Reporting issues

Please use the GitHub issue tracker. Include:
- Python version
- OS and version
- CUI version (shown by `cui.CUI_VERSION`)
- Minimal reproducible example