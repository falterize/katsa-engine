# AGENTS-compacted — the short version for quick re-orientation

Read this first after a context reset; read `AGENTS.md` for anything it does not settle. Open work is in
`docs/TODO.md`. **Update the "Now" block below with every push.**

## Now

- Branch `v109.4` (audit fixes, on top of `v109.3`; the examples repo uses the same name when it has it, else CI takes the newest earlier version branch). `v108.4` is the last known-good release, never touch it. No push to `main`. CI may add a commit (native libraries): `git fetch` and `git rebase origin/<branch>` before a push, never force.
- Just done: the manual replaced the old guides (`docs/manual`, 16 sections, EN+RU, 155 class pages, `manual.json` drives the site); `require('scene.x')` is the documented spelling; tutorial titles no longer repeat the section name.
- Next (owner's call): see `docs/TODO.md` (Android crash/JIT, multiplayerCars lag, SSAO banding, platforms); docs follow-ups: signals on class pages, Russian descriptions of the API functions, screenshots in the 3D pages.

## The owner

- Speaks **Russian**: reply in Russian, short (what changed, what was verified, what is open, one next step). Everything in the repo is **English** (code, comments, docs, commits, tests, filenames).
- Works in batches: do every listed item, commit and push regularly. Choose sensible defaults, say what you chose; ask only when a wrong guess is expensive.
- Wants it modular and component-based, DRY, KISS. **No compatibility aliases. Never cut features.**
- Verify, do not guess: prove a hypothesis with a probe before shipping a fix. Sandbox = Mesa llvmpipe: it checks logic, shaders and pixels, **not** GPU timing, window/DPI/audio, Windows, Android. Say so.
- Commits carry **no** attribution or co-author lines (the owner's rule beats any harness reminder).
- No mention of the former framework except the one historical README line. Launcher UI is the last stage.
- Explain things to the owner in plain words with a tiny concrete example; they ask "why" until it is clear.

## Daily commands (repo root)

- `conf.lua` returns a table everywhere (game/project/scene, `docs/manual/core-concepts/10-conf-lua.md`); scenes set physics/environment/assets in code. Examples live in the separate repo `falterize/katsa-engine-examples` (same branch name as the engine); the engine has no `game/`. Run projects with `luajit tools/dev/katsa.lua <scene|project>`; `runTests.sh` mounts `../katsa-engine-examples`. Docs are the manual in `docs/manual` (see the docs line below).
- One suite: `tools/dev/runTests.sh --test-v109 [timeoutSeconds]` (749 checks, about 5 minutes: run it in the background; `--test-v109.reference` is the quick docs check, 16 checks). Full regressions: `--test-v106.8` (1137 checks) and `--test` (1508, about 95 s) as last recorded; rerun before a release.
- Which suites a change needs: `luajit tools/dev/testChanged.lua [--since REF] [--run]` (map: `tools/dev/testMap.lua`).
- Visual probe: `KATSA_SHOT=tmp/<dir> KATSA_SCENE=<scene> KATSA_FRAMES=<n> xvfb-run -a luajit tools/dev/katsa.lua . --test-v108.4.shadow`, PNGs in `~/.local/share/Katsa/katsa-engine/tmp/<dir>/`, look at them with Read.
- Format: `stylua --syntax LuaJIT` (4 spaces, ~100 columns, single quotes); shaders keep CRLF where the file has it.
- Docs after any change to pages or the source hints: `python3 tools/docs/buildSite.py` (nav from `docs/manual/manual.json`: every new page is listed there), `buildClasses.py`, `translateReference.py`, each with `--check`; `mkdocs build --strict` works here for both languages (`mergeLanguages.py` first).
- Every feature: a short test in `validation/tests/versions/v109/` wired into `focused.lua`, docs, a `docs/changelog.md` line, an `AGENTS.md` note if it changes how to work. `--test-perf` only after big renderer/shader/scene changes (background, monitor).
- No network for installs (pip/npm refused); work with what is installed.

## Code rules that bit before

- Relative `require('./x')` / `'../x.y'` only at **file top level**; inside functions use the absolute `source.*` name; never tail-call a relative require.
- Modules: dots in `require` (`require('scene.scripts.x')` for scene files; `./x` relative; slashes also accepted); `scene://` is for assets only. Node paths use `/`: `root:find('World3D/World2D')`; `node:waitFor(path, cb)` is the callback `WaitForChild`.
- Core never requires a plugin. Game features in the project (`game/`), engine services in `source/engine`, third-party in `vendor`.
- Property writes: fields set once live in the node table (assigning again does not reach `__newindex`); observed fields (`propertyChanges.lua`) are Node3D/material keys only. Do not build features on intercepting assignments.
- GL state cache must never claim state the driver lacks (suspect it first for intermittent render bugs).
- Spatial 2D/3D are Y up, screen UDim2 Y down. Advance each simulation exactly once. Never sort authoritative `children`.
- UI handlers are signals (`node.press:connect(fn)`), never properties. Scene code reaches nodes via `scene.root:find('World3D/World2D')`; `scene.ui` / `world.root` no longer exist.
- Plugins that add features show up as nodes with properties in the inspector (except provider-only `ads`).
- Empty directories are never stored in git (`tools/project/emptyDirectories.txt`, `python tools/build/restoreEmptyDirs.py`).

## Prefabs in one screen

- `world.prefabs:load(src[, { name = }])` → handle `:instantiate(props, parent)`; `src` = folder, archive, FileData, `scene://prefabs/x`. A copy is a `Node3D` holding what the scene's World3D built; its World2D becomes `Copy/World2D`.
- Prefab scene `main.lua`: a lifecycle table with `build(scene, package)`; hooks `create/update/destroy` + `systems/` run per copy; `scene.world` is the receiving world, `scene.node` the copy (UI/2D go into the copy's World2D via `scene:world2d()`).
- Paths: `scene://` (also `./`) = this prefab; `../scene://` = the scene that loaded it; `<id>://` or `{ name = }` = a loaded prefab's assets from anywhere in the world (explicit names strict, default names best-effort, `scene`/`shared` reserved). Strings assigned later to an existing node are not rewritten.
- Reference scene: `replicationLab` (`assets/prefabs/{avatar,player,maps}`). Docs: `docs/manual/core-concepts/09-prefabs.md`.

## Where things are

`source/engine` (services, nodes, ui, graphics, physics, scenes) · `source/katsa` (runtime on GL/SDL2) · `source/plugins/<group>/<name>` (groups: animation, media, services, tools, ui, world) · `validation/tests/{registry.lua,versions/vNNN}` · `tools/{dev,build,project,import,docs}` · `docs/{manual,reference,inventory,translations,aliases.md,changelog.md,AGENTS.md,TODO.md}` (the engine has no `game/`; examples are in the other repo).
- Frame cache: only an animated Shader3D forces full mesh refresh each frame; static ones keep snapshots (v109/staticShader.lua). Keys must reach Base.keypressed.
- Fast bodies need `bullet = true` (continuous collision; v109/bullet.lua).
