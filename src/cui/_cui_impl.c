/* Dedicated translation unit for CUI's single-header implementation.
 *
 * Including cui_single.h here with CUI_IMPLEMENTATION defined (before any
 * other header, as CUI requires) keeps the C implementation separate from
 * Cython's generated _cui.c so incremental rebuilds of _cui.pyx stay fast.
 *
 * On Windows, defining WIN32_LEAN_AND_MEAN before cui_single.h prevents
 * <windows.h> from pulling in <rpcndr.h> (which defines `#define small char`
 * and conflicts with local variables named `small` inside cui_single.h).
 */
#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef _CRT_SECURE_NO_WARNINGS
#define _CRT_SECURE_NO_WARNINGS
#endif
#endif

#define CUI_IMPLEMENTATION
#include "cui_single.h"
