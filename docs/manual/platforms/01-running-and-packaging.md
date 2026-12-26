# Running and packaging

Three ways to start a game, and how to ship one.

**You will learn**

- running from source, with the generic runtime, and as an executable,
- packaging with the scripts,
- naming and the icon.

## How Katsa runs

Katsa is LuaJIT plus a small host program (`katsa`, `katsa.exe`) with SDL2, OpenGL and the native libraries. A game is a folder or a ZIP appended to the host. There are three ways to start it:

| Way | Command |
| --- | --- |
| From source (development) | `luajit tools/dev/katsa.lua <scene or project folder>` |
| Generic runtime | `katsa <folder or .katsa file>` |
| Fused executable | `mygame.exe`: the host with the game appended |

Useful flags of the development host: `--scene <id>` selects a scene of a collection, `--shared <folder>` adds shared assets, `--physics-jolt` or `--physics-oimo` picks the 3D backend, and `--test-<name>` runs a test suite.

## Packaging

```text
python tools/build/packageProject.py --output dist --platform windows
python tools/build/packageProject.py --project ../my-game --host katsa.exe --platform windows --output dist
python tools/build/packageKatsa.py --source <game> --output dist/mygame --host <host binary>
```

`packageProject.py` packs the project and omits `validation/` unless `--with-validation` is given; `--platform` is `windows`, `linux` or `macos`. `--project <folder>` lays a game project over the engine (its files replace same-named ones) and takes the program name, the icon and the version from that project's `conf.lua`: with `--platform windows` they are written into the `.exe`. `packageKatsa.py` makes the archive from any folder: `--runtime-only` ships only the runtime, `--convert-blend` converts `.blend` models first. Empty directories are recreated from `tools/project/emptyDirectories.txt` (git cannot keep them), and `restoreEmptyDirs.py` does this after cloning.

The native libraries are looked up for the platform and architecture in `KATSA_LIB_DIR`, then the executable's folder, then `lib/`. To build them: `python tools/native/build.py <target> [lib]`.

## Name and icon

The `app` block of the project's `conf.lua`:

```lua
-- fragment
return {
    app = { assemblyName = 'MyGame', icon = 'assets/icon.png' },
    window = { title = 'My game', width = 1280, height = 720 },
}
```

At run time `katsa.app.setIcon(path)` and `katsa.app.setTitle(text)` change them.

!!! info "Real hardware"
    The sandbox builds on Linux with software OpenGL. The Windows executable, macOS builds and Android packages must be checked on real machines.

**Next:** [Windows and windows](02-windows.md).
