#!/usr/bin/env python3
"""Prints a .def file exporting exactly the FFmpeg functions that source/plugins/ffmpeg/binding/libav.lua
declares, so katsa_video.dll can drop everything else (see .github/workflows/ffmpeg.yml)."""
import pathlib
import re

SOURCE = pathlib.Path(__file__).resolve().parents[3] / 'source' / 'plugins' / 'ffmpeg' / 'binding' / 'libav.lua'


def exported_names():
    text = SOURCE.read_text(encoding='utf-8')
    block = text[text.index('ffi.cdef([['):text.index(']])')]
    names = re.findall(r'\b((?:av|sws|swr)[A-Za-z0-9_]*)\s*\(', block)
    return sorted(set(names))


if __name__ == '__main__':
    print('LIBRARY katsa_video')
    print('EXPORTS')
    for name in exported_names():
        print('    ' + name)
