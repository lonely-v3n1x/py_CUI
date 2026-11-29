"""Version numbers for the distribution and the C library it binds.

Kept in a plain module (no relative imports, no C extension) so the build
backend can read it without importing the package.
"""

#: Version of the cui-py Python distribution.
__version__ = "1.0.1"

#: Version of the bundled CUI C header (src/cui/vendor/cui_single.h).
CUI_VERSION = "1.3.1"
