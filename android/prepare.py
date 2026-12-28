#!/usr/bin/env python3
"""Prepares the Android project: third-party sources, per-ABI libraries and the game archive.

    export ANDROID_NDK_HOME=/path/to/android-ndk-r26d
    python3 android/prepare.py                       # whole engine as the game, arm64-v8a + x86_64
    python3 android/prepare.py --game path/to/game   # your own game folder (must contain main.lua)
    python3 android/prepare.py --abis arm64-v8a      # fewer ABIs build faster
    python3 android/prepare.py --skip-deps           # only refresh game.katsa

Steps (each one is skipped when its output already exists):
  1. clone SDL2, OpenAL Soft and LuaJIT into android/deps/ (pinned tags, needs git and internet);
  2. cross-build a static LuaJIT per ABI with the NDK (needs make and a host C compiler;
     armeabi-v7a also needs 32-bit host support: gcc -m32);
  3. build katsa_native, katsa_box2d and katsa_net per ABI (tools/native/build.py android) and copy
     them, plus libjoltc.so, to android/app/src/main/jniLibs/<abi>/;
  4. pack the game with the Lua runtime into android/app/src/main/assets/game.katsa.
Then build the APK:  cd android && gradle assembleDebug   (see docs/manual/platforms/01-running-and-packaging.md).
"""

import argparse
import os
import pathlib
import shutil
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent
DEPS = HERE / 'deps'
JNI = HERE / 'app' / 'src' / 'main' / 'jniLibs'
ASSETS = HERE / 'app' / 'src' / 'main' / 'assets'

# Tags, or a full commit for LuaJIT (its v2.1 branch moves; a pinned commit keeps every APK built
# from the same JIT). A clone or a LuaJIT build from another revision is replaced (REVISION_FILE).
SOURCES = {
    'SDL2': ('https://github.com/libsdl-org/SDL.git', 'release-2.30.9'),
    'openal-soft': ('https://github.com/kcat/openal-soft.git', '1.23.1'),
    'LuaJIT': ('https://github.com/LuaJIT/LuaJIT.git', 'b82d612fe6d4d9901e63cb9fb9d7ddd201b03180'),
}
REVISION_FILE = '.katsa-revision'
# Android ABI -> (clang target triple, 32-bit host needed, folder of vendor/joltPhysics/native or None)
ABIS = {
    'arm64-v8a': ('aarch64-linux-android24', False, 'android-arm64'),
    'armeabi-v7a': ('armv7a-linux-androideabi24', True, 'android-arm'),
    'x86_64': ('x86_64-linux-android24', False, None),
}
LUAJIT_HEADERS = ('lua.h', 'lauxlib.h', 'lualib.h', 'luaconf.h', 'lua.hpp', 'luajit.h')


def run(command, **kwargs):
    print('+', ' '.join(str(part) for part in command))
    subprocess.run([str(part) for part in command], check=True, **kwargs)


def ndk_toolchain():
    ndk = os.environ.get('ANDROID_NDK_HOME') or os.environ.get('ANDROID_NDK_ROOT')
    if not ndk:
        sys.exit('Set ANDROID_NDK_HOME to the NDK directory (r26 or newer).')
    host = {'linux': 'linux-x86_64', 'darwin': 'darwin-x86_64', 'win32': 'windows-x86_64'}[sys.platform]
    bin_dir = pathlib.Path(ndk) / 'toolchains' / 'llvm' / 'prebuilt' / host / 'bin'
    if not bin_dir.is_dir():
        sys.exit(f'Not an NDK directory: {ndk}')
    return bin_dir


def revision_of(folder):
    stamp = folder / REVISION_FILE
    return stamp.read_text(encoding='utf-8').strip() if stamp.is_file() else None


def fetch_sources():
    DEPS.mkdir(exist_ok=True)
    for name, (url, revision) in SOURCES.items():
        target = DEPS / name
        if target.exists():
            # A clone made before the stamp existed is kept for a tag (tags do not move).
            stamp = revision_of(target)
            if stamp == revision or (stamp is None and len(revision) != 40):
                continue
            shutil.rmtree(target)
        if len(revision) == 40:
            run(['git', 'init', '-q', target])
            run(['git', '-C', target, 'fetch', '-q', '--depth', '1', url, revision])
            run(['git', '-C', target, 'checkout', '-q', 'FETCH_HEAD'])
        else:
            run(['git', 'clone', '--depth', '1', '--branch', revision, url, target])
        (target / REVISION_FILE).write_text(revision, encoding='utf-8')


def build_luajit(abi, bin_dir):
    triple, needs32, _ = ABIS[abi]
    prefix = DEPS / 'luajit' / abi
    revision = SOURCES['LuaJIT'][1]
    if (prefix / 'lib' / 'libluajit-5.1.a').is_file() and revision_of(prefix) == revision:
        return
    if sys.platform == 'win32' or not shutil.which('make'):
        sys.exit(
            f'LuaJIT for {abi} is missing and cannot be built here (it needs make and gcc). Download the '
            f'"katsa-android-luajit" artifact of the GitHub workflow and unpack it into {DEPS / "luajit"} '
            f'(so that {prefix / "lib" / "libluajit-5.1.a"} exists), then run this script again.'
        )
    source = DEPS / 'build-luajit' / abi
    shutil.rmtree(source, ignore_errors=True)
    shutil.copytree(DEPS / 'LuaJIT', source, ignore=shutil.ignore_patterns('.git'))
    suffix = '.cmd' if sys.platform == 'win32' else ''
    clang = str(bin_dir / (triple + '-clang' + suffix))
    run([
        'make', '-C', source, '-j4', 'amalg',
        'HOST_CC=gcc -m32' if needs32 else 'HOST_CC=gcc',
        'STATIC_CC=' + clang + ' -fPIC',
        'DYNAMIC_CC=' + clang + ' -fPIC',
        'TARGET_LD=' + clang,
        'TARGET_AR=' + str(bin_dir / 'llvm-ar') + ' rcus',
        'TARGET_STRIP=' + str(bin_dir / 'llvm-strip'),
        'TARGET_SYS=Linux',
    ])
    (prefix / 'lib').mkdir(parents=True, exist_ok=True)
    include = prefix / 'include' / 'luajit-2.1'
    include.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source / 'src' / 'libluajit.a', prefix / 'lib' / 'libluajit-5.1.a')
    for header in LUAJIT_HEADERS:
        shutil.copy2(source / 'src' / header, include / header)
    (prefix / REVISION_FILE).write_text(revision, encoding='utf-8')
    shutil.rmtree(source, ignore_errors=True)


def build_katsa_libraries(abis):
    run([sys.executable, ROOT / 'tools' / 'native' / 'build.py', 'android'])
    for abi in abis:
        target = JNI / abi
        target.mkdir(parents=True, exist_ok=True)
        built = sorted((ROOT / 'native' / 'build' / 'android' / abi).glob('*.so'))
        # An APK without katsa_native starts and dies in dlopen; fail the build instead.
        if not any(library.name == 'libkatsa_native.so' for library in built):
            sys.exit(f'libkatsa_native.so was not built for {abi}; see native/build/android/{abi}')
        for library in built:
            shutil.copy2(library, target / library.name)
        jolt = ABIS[abi][2]
        if jolt:
            shutil.copy2(ROOT / 'vendor' / 'joltPhysics' / 'native' / jolt / 'libjoltc.so', target / 'libjoltc.so')
        else:
            print(f'note: no Jolt binary for {abi}; 3D physics uses the Oimo backend there')


def pack_game(game, project=None):
    sys.path.insert(0, str(ROOT / 'tools' / 'build'))
    import packageKatsa

    ASSETS.mkdir(parents=True, exist_ok=True)
    files, empty = packageKatsa.write_zip(str(ASSETS / 'game.katsa'), str(game), runtime=True, project=str(project) if project else None)
    print(f'packed {files} files, {empty} empty folders -> {ASSETS / "game.katsa"}')


def write_app_info(game, project=None):
    """Writes the `app` block of conf.lua into what Gradle reads: katsa-app.properties and the
    launcher icons (res/mipmap-*). The project's conf.lua wins over the game folder's."""
    sys.path.insert(0, str(ROOT / 'tools' / 'build'))
    import appInfo
    import icons

    folder = project if project and (project / 'conf.lua').is_file() else game
    try:
        info = appInfo.read(folder)
    except RuntimeError as problem:
        # The manifest always points at @mipmap/ic_launcher, so the engine icon must exist.
        print(f'note: {problem}; the APK keeps the default name and the engine icon')
        info = None
    icon = icons.choose(folder, info) if info else icons.DEFAULT_ICON
    built = icons.build(icon, HERE / 'build' / 'icons')
    for density in icons.ANDROID:
        target = HERE / 'app' / 'src' / 'main' / 'res' / f'mipmap-{density}'
        target.mkdir(parents=True, exist_ok=True)
        shutil.copy2(built['android'] / f'mipmap-{density}' / 'ic_launcher.png', target / 'ic_launcher.png')
    if info is None:
        return
    numbers = [int(n) for n in info['fileVersion'].split('.')]
    # versionCode: major * 1_000_000 + minor * 10_000 + patch * 100 + build (fits Google Play's limit)
    code = numbers[0] * 1000000 + numbers[1] * 10000 + numbers[2] * 100 + min(numbers[3], 99)
    lines = {
        'appId': info['packageId'], 'appName': info['product'],
        'versionName': info['version'], 'versionCode': str(max(code, 1)),
        # conf.lua app.orientation, resolved by source/katsa/core/system/orientations.lua.
        'screenOrientation': info['screenOrientation'],
    }
    (HERE / 'app' / 'katsa-app.properties').write_text(
        ''.join(f'{key}={value}\n' for key, value in lines.items()), encoding='utf-8'
    )
    print(f'app info: {info["product"]} {info["version"]} ({info["packageId"]}) -> katsa-app.properties')


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('--game', type=pathlib.Path, default=ROOT, help='game folder with main.lua (default: this repository)')
    parser.add_argument('--project', type=pathlib.Path, help='Katsa project folder (conf.lua, game/, assets/) packed together with the engine, e.g. ../katsa-engine-examples')
    parser.add_argument('--abis', default='arm64-v8a,x86_64', help='comma separated: ' + ', '.join(ABIS))
    parser.add_argument('--skip-deps', action='store_true', help='only repack game.katsa')
    args = parser.parse_args()
    abis = [abi.strip() for abi in args.abis.split(',') if abi.strip()]
    for abi in abis:
        if abi not in ABIS:
            sys.exit(f'Unknown ABI {abi}; use {", ".join(ABIS)}')
    if not (args.game / 'main.lua').is_file():
        sys.exit(f'Game folder is missing main.lua: {args.game}')

    if not args.skip_deps:
        bin_dir = ndk_toolchain()
        fetch_sources()
        for abi in abis:
            build_luajit(abi, bin_dir)
        build_katsa_libraries(abis)
    pack_game(args.game, args.project)
    write_app_info(args.game, args.project)
    print('\nNext: cd android && gradle assembleDebug   (APK: android/app/build/outputs/apk/debug/)')


if __name__ == '__main__':
    main()
