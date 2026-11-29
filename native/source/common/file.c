/*
 * Shared file helper, compiled into every library that opens files itself (katsa_native,
 * katsa_video): fopen with a UTF-8 path. Windows reads narrow paths in the ANSI code page, so a
 * folder such as "Админ" only opens through the wide-character API.
 */
#include <stdio.h>
#include <stdlib.h>

#include "common/file.h"

#if defined(_WIN32)
#include <windows.h>
#endif

FILE* katsa_open_file(const char* path, const char* mode) {
#if defined(_WIN32)
    wchar_t wide_mode[8];
    size_t i = 0;
    for (; mode[i] != '\0' && i + 1 < sizeof wide_mode / sizeof wide_mode[0]; i++) {
        wide_mode[i] = (wchar_t)mode[i];
    }
    wide_mode[i] = L'\0';
    int count = MultiByteToWideChar(CP_UTF8, 0, path, -1, NULL, 0);
    if (count <= 0) {
        return NULL;
    }
    wchar_t* wide = (wchar_t*)malloc((size_t)count * sizeof(wchar_t));
    if (!wide) {
        return NULL;
    }
    MultiByteToWideChar(CP_UTF8, 0, path, -1, wide, count);
    FILE* file = _wfopen(wide, wide_mode);
    free(wide);
    return file;
#else
    return fopen(path, mode);
#endif
}
