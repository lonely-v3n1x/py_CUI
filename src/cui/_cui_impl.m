/* Dedicated Objective-C translation unit for CUI's macOS Cocoa backend.
 *
 * Using the .m extension ensures Clang compiles this file as Objective-C
 * regardless of compiler flag ordering, while keeping Cython's generated
 * _cui.c as plain C.
 *
 * Defining _DARWIN_C_SOURCE keeps Apple SDK BSD types (u_char, u_short, etc.)
 * visible to <Cocoa/Cocoa.h> even though cui_single.h defines _POSIX_C_SOURCE
 * partway through the amalgamated header.
 */
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE 1
#endif

#define CUI_IMPLEMENTATION
#include "cui_single.h"
