#!/usr/bin/env python3
"""Builds Katsa's native libraries for one target.

    python tools/native/build.py <target> [library ...]

Targets:
    linux     needs clang or gcc
    windows   needs llvm-mingw (x86_64-w64-mingw32-clang) or mingw-w64 gcc on PATH
    android   needs ANDROID_NDK_HOME; builds arm64-v8a, armeabi-v7a and x86_64
    macos     run on a Mac; universal x86_64 + arm64 dylibs

Libraries (all of them when none is named):
    katsa_native   UTF-8 files, image/audio/font decoding (native/src/native/*.c)
    katsa_box2d    Box2D bridge (native/src/box2d/*.cpp + vendor/box2d)
    katsa_net      ENet bridge (native/src/net/*.c + vendor/enet)
    katsa_threads  OS threads, message queues and shared memory for actors (native/src/threads/*.c)
    katsa_video    built-in Ogg Theora/Vorbis video decoder (native/src/video/*.c + vendor/ogg, theora, vorbis)
    katsa_ffmpeg   Windows only, for the ffmpeg plugin: FFmpeg + dav1d merged into one DLL for VideoFrame. By default the
                   prebuilt DLL is fetched from the `ffmpeg-windows` branch (built by the `ffmpeg`
                   GitHub workflow from source/plugins/ffmpeg/build/build.sh). --ffmpeg=<mode> chooses:
                   fetch (default), build / build-patented (compile it here with that script;
                   needs a Linux or WSL shell), none (skip; videos then draw the checker).
    host           the katsa executable (native/src/host/*.c); built only when named or when
                   LUAJIT_PREFIX (linux, macos) / LUAJIT_WIN_LIB (windows) is set

A library may be named as `katsa_net`, `net`, `katsa_net.c` or `--katsa_net.c`; a file of
katsa_native (`font.c`, `image`, ...) selects katsa_native. Examples:

    python tools/native/build.py windows                      # everything
    python tools/native/build.py windows katsa_net threads    # only these two DLLs

Output goes to native/build/<target>/ (android: native/build/android/<abi>/).
See docs/guides/katsa/building.md.
"""
import os
import pathlib
import platform
import io
import shutil
import subprocess
import sys
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / 'native' / 'src'
VENDOR = ROOT / 'vendor'
LUAJIT = os.environ.get('LUAJIT_PREFIX', '/usr/local')

# Source lists and flags per library -------------------------------------------------------------

# Ogg Theora/Vorbis video (native/src/video/video.c, its own library katsa_video): libogg, libtheora (decoder) and libvorbis.
OGV = [VENDOR / 'ogg', VENDOR / 'theora', VENDOR / 'vorbis']
OGV_SOURCES = (
    [VENDOR / 'ogg' / 'src' / 'bitwise.c', VENDOR / 'ogg' / 'src' / 'framing.c']
    + [VENDOR / 'theora' / 'lib' / name for name in (
        'bitpack.c', 'decinfo.c', 'decode.c', 'dequant.c', 'fragment.c', 'huffdec.c', 'idct.c',
        'info.c', 'internal.c', 'quant.c', 'state.c')]
    + [VENDOR / 'vorbis' / 'lib' / name for name in (
        'analysis.c', 'bitrate.c', 'block.c', 'codebook.c', 'envelope.c', 'floor0.c', 'floor1.c',
        'info.c', 'lookup.c', 'lpc.c', 'lsp.c', 'mapping0.c', 'mdct.c', 'psy.c', 'registry.c',
        'res0.c', 'sharedbook.c', 'smallft.c', 'synthesis.c', 'window.c')]
)
OGV_FLAGS = ['-I' + str(root / 'include') for root in OGV] + [
    '-I' + str(VENDOR / 'vorbis' / 'lib'), '-I' + str(VENDOR / 'theora' / 'lib'),
    '-DOC_C64X_ASM_DISABLED',
]

COMMON_SOURCES = [SRC / 'common' / 'file.c']
NATIVE_SOURCES = sorted((SRC / 'native').glob('*.c')) + COMMON_SOURCES
NATIVE_FLAGS = ['-O2', '-fvisibility=hidden', '-I' + str(VENDOR / 'stb'),
                '-I' + str(VENDOR / 'drlibs'), '-I' + str(SRC)]

VIDEO_SOURCES = sorted((SRC / 'video').glob('*.c')) + COMMON_SOURCES + OGV_SOURCES
VIDEO_FLAGS = ['-O2', '-fvisibility=hidden', '-I' + str(SRC), *OGV_FLAGS]

BOX2D_SOURCES = sorted((VENDOR / 'box2d' / 'Box2D').rglob('*.cpp')) + sorted((SRC / 'box2d').glob('*.cpp'))
BOX2D_FLAGS = ['-O2', '-DNDEBUG', '-fvisibility=hidden', '-I' + str(VENDOR / 'box2d'), '-std=c++11']

ENET = VENDOR / 'enet'
NET_SOURCES = [
    ENET / name
    for name in ('callbacks.c', 'compress.c', 'host.c', 'list.c', 'packet.c', 'peer.c', 'protocol.c')
] + sorted((SRC / 'net').glob('*.c'))
NET_FLAGS = ['-O2', '-fvisibility=hidden', '-DHAS_SOCKLEN_T', '-I' + str(ENET / 'include'),
             '-I' + str(SRC)]

THREADS_SOURCES = sorted((SRC / 'threads').glob('*.c'))
THREADS_FLAGS = ['-O2', '-fvisibility=hidden', '-I' + str(SRC)]

# android.c compiles to nothing off Android; Android builds the host with CMake instead.
HOST_SOURCES = sorted((SRC / 'host').glob('*.c'))

LIBRARIES = ['katsa_native', 'katsa_box2d', 'katsa_net', 'katsa_threads', 'katsa_video',
             'katsa_ffmpeg', 'host']


# Helpers ----------------------------------------------------------------------------------------

def run(command):
    command = [str(part) for part in command]
    print(' '.join(command))
    subprocess.run(command, check=True)


def compiler(*names):
    for name in names:
        path = shutil.which(name)
        if path:
            return path
    sys.exit('No compiler found; tried: ' + ', '.join(names))


class Toolchain:
    """How one target compiles and names a shared library.

    cc / cxx    C and C++ compilers
    shared      flags that make a shared library
    prefix      file name prefix ('lib' everywhere except Windows)
    extension   '.so', '.dll' or '.dylib'
    static      link flags that bundle the compiler runtime into the library
    cxx_static  the same for C++ libraries
    """

    def __init__(self, cc, cxx, shared, prefix, extension, static, cxx_static):
        self.cc, self.cxx = cc, cxx
        self.shared = shared
        self.prefix, self.extension = prefix, extension
        self.static, self.cxx_static = static, cxx_static

    def library(self, out, name):
        return out / (self.prefix + name + self.extension)


def linux_toolchain():
    return Toolchain(
        compiler('clang', 'gcc', 'cc'),
        lambda: compiler('clang++', 'g++', 'c++'),
        ['-shared', '-fPIC'], 'lib', '.so', [], ['-static-libstdc++'],
    )


def windows_toolchain():
    return Toolchain(
        compiler('x86_64-w64-mingw32-clang', 'x86_64-w64-mingw32-gcc'),
        lambda: compiler('x86_64-w64-mingw32-clang++', 'x86_64-w64-mingw32-g++'),
        ['-shared'], '', '.dll', ['-static'], ['-static'],
    )


def macos_toolchain():
    # Oldest macOS the libraries should run on; override with MACOSX_DEPLOYMENT_TARGET.
    os.environ.setdefault('MACOSX_DEPLOYMENT_TARGET', '10.13')
    universal = ['-dynamiclib', '-arch', 'x86_64', '-arch', 'arm64']
    return Toolchain(
        compiler('clang'), lambda: compiler('clang++'), universal, 'lib', '.dylib', [], [],
    )


# One function per library; each takes the toolchain, the output folder and the target name. ----

def build_native(tc, out, target):
    libs = [] if target == 'windows' else ['-lm']
    run([tc.cc, *tc.shared, *NATIVE_FLAGS, *NATIVE_SOURCES, *libs, *tc.static,
         '-o', tc.library(out, 'katsa_native')])


def build_box2d(tc, out, target):
    run([tc.cxx(), *tc.shared, *BOX2D_FLAGS, *BOX2D_SOURCES, *tc.cxx_static,
         '-o', tc.library(out, 'katsa_box2d')])


def build_net(tc, out, target):
    if target == 'windows':
        platform_source, libs = ENET / 'win32.c', ['-static', '-lws2_32', '-lwinmm']
    else:
        platform_source, libs = ENET / 'unix.c', []
    run([tc.cc, *tc.shared, *NET_FLAGS, *NET_SOURCES, platform_source, *libs,
         '-o', tc.library(out, 'katsa_net')])


def build_threads(tc, out, target):
    libs = {'linux': ['-lpthread'], 'windows': ['-static']}.get(target, [])
    run([tc.cc, *tc.shared, *THREADS_FLAGS, *THREADS_SOURCES, *libs,
         '-o', tc.library(out, 'katsa_threads')])


FFMPEG_BRANCH = 'ffmpeg-windows'
FFMPEG_ARCHIVE = 'katsa-ffmpeg-windows-x64.zip'


FFMPEG_MODE = 'fetch'
FFMPEG_MODES = ('fetch', 'build', 'build-patented', 'none')


FFMPEG_PLUGIN = ROOT / 'source' / 'plugins' / 'ffmpeg' / 'native' / 'win-x64'
FFMPEG_RECIPE = ROOT / 'source' / 'plugins' / 'ffmpeg' / 'build' / 'build.sh'


def build_video(tc, out, target):
    libs = [] if target == 'windows' else ['-lm']
    run([tc.cc, *tc.shared, *VIDEO_FLAGS, *VIDEO_SOURCES, *libs, *tc.static,
         '-o', tc.library(out, 'katsa_video')])


def build_ffmpeg(tc, out, target):
    """Windows: puts katsa_ffmpeg.dll (FFmpeg, one DLL) into the ffmpeg plugin's native folder.

    The plugin loads it from there (not from lib/); the result is the `ffmpeg-windows` branch's zip
    or a local build.

    FFmpeg is built by the `ffmpeg` GitHub workflow (.github/workflows/ffmpeg.yml), which keeps
    the result as a zip on that branch; the other systems load the system FFmpeg instead.
    """
    if target != 'windows':
        print('Skipped katsa_ffmpeg: ' + target + ' uses the system FFmpeg libraries (ffmpeg plugin)')
        return
    mode = FFMPEG_MODE
    if mode == 'none':
        print('Skipped katsa_ffmpeg: --ffmpeg=none')
        return
    if mode in ('build', 'build-patented'):
        # Compiles FFmpeg + dav1d here (Linux or WSL with mingw-w64; see the script's header).
        flag = ['patented'] if mode == 'build-patented' else []
        subprocess.run(['bash', str(FFMPEG_RECIPE), str(FFMPEG_PLUGIN)] + flag,
                       check=True)
        return
    print('git fetch origin ' + FFMPEG_BRANCH)
    subprocess.run(['git', 'fetch', '--depth', '1', 'origin', FFMPEG_BRANCH], cwd=ROOT, check=True)
    archive = subprocess.run(['git', 'show', 'FETCH_HEAD:' + FFMPEG_ARCHIVE], cwd=ROOT,
                             check=True, stdout=subprocess.PIPE).stdout
    with zipfile.ZipFile(io.BytesIO(archive)) as package:
        FFMPEG_PLUGIN.mkdir(parents=True, exist_ok=True)
        package.extractall(FFMPEG_PLUGIN)
    print('katsa_ffmpeg.dll is in ' + str(FFMPEG_PLUGIN.relative_to(ROOT)))


def build_host(tc, out, target, required):
    """The executable links LuaJIT statically and exports its C API for katsa_threads.

    Returns True when it was built; without the LuaJIT variable it is skipped (an error only
    when the host was named explicitly)."""
    if target == 'windows':
        lib = os.environ.get('LUAJIT_WIN_LIB')
        if not lib:
            if required:
                sys.exit('Set LUAJIT_WIN_LIB to a Windows libluajit-5.1.a '
                         '(see docs/guides/katsa/building.md)')
            return False
        include = os.environ.get('LUAJIT_WIN_INCLUDE', LUAJIT + '/include/luajit-2.1')
        subsystem = '-mwindows' if os.environ.get('KATSA_GUI') else '-mconsole'
        # katsa_threads finds lua_* with GetProcAddress on the executable (LuaJIT's ffi.C), so
        # the statically linked LuaJIT must be in the export table; without this Actors in a
        # packaged Windows game always fall back to the main thread.
        exports = '-Wl,--export-all-symbols'
        # shell32: CommandLineToArgvW (UTF-8 arguments, see host/main.c).
        run([tc.cc, '-O2', '-I' + include, *HOST_SOURCES, lib, '-static', subsystem, exports,
             '-lshell32', '-o', out / 'katsa.exe'])
        return True
    if not os.environ.get('LUAJIT_PREFIX'):
        if required:
            sys.exit('Set LUAJIT_PREFIX to the LuaJIT install that has lib/libluajit-5.1.a')
        return False
    flags = ['-O2', '-rdynamic']
    if target == 'macos':
        # LuaJIT on x86_64 macOS needs the low 4 GB free, so the executable is linked with a small
        # page zero at a high image base. arm64 needs neither flag. The host is built for the Mac
        # that runs the script (a static libluajit-5.1.a is single-architecture).
        arch = 'arm64' if platform.machine() in ('arm64', 'aarch64') else 'x86_64'
        flags = ['-arch', arch, '-O2', '-Wl,-export_dynamic']
        if arch == 'x86_64':
            flags += ['-Wl,-pagezero_size,10000', '-Wl,-image_base,100000000']
    run([tc.cc, *flags, '-I' + LUAJIT + '/include/luajit-2.1', *HOST_SOURCES,
         LUAJIT + '/lib/libluajit-5.1.a', '-lm', '-ldl', '-o', out / 'katsa'])
    return True


BUILDERS = {
    'katsa_native': build_native,
    'katsa_box2d': build_box2d,
    'katsa_net': build_net,
    'katsa_threads': build_threads,
    'katsa_video': build_video,
    'katsa_ffmpeg': build_ffmpeg,
}


# Targets ----------------------------------------------------------------------------------------

def build_desktop(toolchain, out, target, names, host_named):
    """Builds the named libraries and returns the names actually built."""
    built = []
    for name in names:
        if name == 'host':
            if build_host(toolchain, out, target, host_named):
                built.append(name)
            else:
                variable = 'LUAJIT_WIN_LIB' if target == 'windows' else 'LUAJIT_PREFIX'
                print('Skipped host: ' + variable + ' is not set')
        else:
            BUILDERS[name](toolchain, out, target)
            built.append(name)
    return built


def build_android(out, names):
    ndk = os.environ.get('ANDROID_NDK_HOME') or os.environ.get('ANDROID_NDK_ROOT')
    if not ndk:
        sys.exit('Set ANDROID_NDK_HOME to your NDK directory')
    host = {'linux': 'linux-x86_64', 'darwin': 'darwin-x86_64', 'win32': 'windows-x86_64'}[sys.platform]
    bin_dir = pathlib.Path(ndk) / 'toolchains' / 'llvm' / 'prebuilt' / host / 'bin'
    suffix = '.cmd' if sys.platform == 'win32' else ''
    abis = {
        'arm64-v8a': 'aarch64-linux-android24',
        'armeabi-v7a': 'armv7a-linux-androideabi24',
        'x86_64': 'x86_64-linux-android24',
    }
    for abi, triple in abis.items():
        target_dir = out / abi
        target_dir.mkdir(parents=True, exist_ok=True)
        cc = bin_dir / (triple + '-clang' + suffix)
        cxx = bin_dir / (triple + '-clang++' + suffix)
        toolchain = Toolchain(cc, lambda cxx=cxx: cxx, ['-shared', '-fPIC'], 'lib', '.so', [],
                              ['-static-libstdc++'])
        for name in names:
            if name != 'host':  # Android runs the engine from its own activity, not this host.
                BUILDERS[name](toolchain, target_dir, 'android')


TOOLCHAINS = {'linux': linux_toolchain, 'windows': windows_toolchain, 'macos': macos_toolchain}
TARGETS = ['linux', 'windows', 'macos', 'android']


# Source file names (without extension) that select the library they belong to, so
# `build.py windows font.c` builds katsa_native. File names shared by several libraries are
# left out on purpose.
FILE_LIBRARIES = {
    'katsa_native': ('native', 'core', 'filesystem', 'audio', 'font'),
    'katsa_video': ('video',),
    'katsa_box2d': ('box2d', 'bridge', 'world', 'body', 'shape', 'fixture', 'contact', 'joint'),
    'katsa_net': ('net', 'lan'),
    'katsa_threads': ('threads', 'platform', 'queue', 'actor', 'shared'),
}


def library_name(argument):
    """'--katsa_net.c', 'katsa_net.c', 'katsa_net', 'net' and file names such as 'font.c'."""
    name = argument.lstrip('-')
    for ending in ('.cpp', '.c', '.h'):
        if name.endswith(ending):
            name = name[: -len(ending)]
    for library, files in FILE_LIBRARIES.items():
        if name in files:
            return library
    if not name.startswith('katsa_') and name != 'host':
        name = 'katsa_' + name
    if name not in LIBRARIES:
        sys.exit('Unknown library: ' + argument + '\nKnown: ' + ', '.join(LIBRARIES))
    return name


def main():
    global FFMPEG_MODE
    arguments = []
    for argument in sys.argv[1:]:
        if argument.startswith('--ffmpeg='):
            FFMPEG_MODE = argument.split('=', 1)[1]
            if FFMPEG_MODE not in FFMPEG_MODES:
                sys.exit('--ffmpeg must be one of: ' + ', '.join(FFMPEG_MODES))
        else:
            arguments.append(argument)
    if len(arguments) < 1 or arguments[0] not in TARGETS:
        sys.exit(__doc__)
    target = arguments[0]
    requested = [library_name(argument) for argument in arguments[1:]]
    names = [name for name in LIBRARIES if not requested or name in requested]
    out = ROOT / 'native' / 'build' / target
    out.mkdir(parents=True, exist_ok=True)
    if target == 'android':
        build_android(out, names)
        built = [name for name in names if name != 'host']
    else:
        built = build_desktop(TOOLCHAINS[target](), out, target, names, 'host' in requested)
    print('Built ' + ', '.join(built) + ' into', out)


if __name__ == '__main__':
    main()
