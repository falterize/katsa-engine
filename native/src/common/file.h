/*
 * Shared native helpers that more than one katsa_native module needs.
 */
#ifndef KATSA_COMMON_FILE_H
#define KATSA_COMMON_FILE_H

#include <stdio.h>

/* fopen with a UTF-8 path (a wide-character open on Windows). `mode` is plain ASCII, e.g. "rb".
 * Defined in native/filesystem.c; internal, not exported to Lua. */
FILE* katsa_open_file(const char* path, const char* mode);

#endif
