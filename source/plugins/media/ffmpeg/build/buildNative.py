#!/usr/bin/env python3
"""Builds the FFmpeg library of the plugin into native/win-x64/ (ffmpeg_merged.dll).

FFmpeg and dav1d are linked statically into ONE DLL that exports only the functions
binding/libav.lua declares. The recipe is build.sh; this script runs it the way the ImGui plugin's
buildNative.py runs its compiler: nothing outside this plugin is touched, and the result is
committed. Needs a Linux or WSL shell with mingw-w64, nasm, meson, ninja, make, curl, xz.

    python source/plugins/media/ffmpeg/build/buildNative.py             royalty-free decoders only
    python source/plugins/media/ffmpeg/build/buildNative.py --patented  adds H.264, H.265, MPEG-4, MPEG-2, AAC

Other platforms use the system's FFmpeg until a binary is added under native/<os>-<arch>/.
"""
import argparse
import pathlib
import subprocess

PLUGIN = pathlib.Path(__file__).resolve().parent.parent


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--patented', action='store_true',
                        help='also build the patent-encumbered decoders (a commercial release may owe royalties)')
    options = parser.parse_args()
    output = PLUGIN / 'native' / 'win-x64'
    command = ['bash', str(PLUGIN / 'build' / 'build.sh'), str(output)]
    if options.patented:
        command.append('patented')
    print(' '.join(command))
    subprocess.run(command, check=True)
    dll = output / 'ffmpeg_merged.dll'
    print(f'built {dll} ({dll.stat().st_size} bytes)')


if __name__ == '__main__':
    main()
