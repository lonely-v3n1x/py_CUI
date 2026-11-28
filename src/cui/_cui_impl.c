/* Dedicated translation unit for CUI's single-header implementation.
 *
 * Including cui_single.h here with CUI_IMPLEMENTATION defined (before any
 * other header, as CUI requires) keeps the C implementation separate from
 * Cython's generated _cui.c so incremental rebuilds of _cui.pyx stay fast.
 */
#define CUI_IMPLEMENTATION
#include "cui_single.h"
