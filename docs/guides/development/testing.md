# Testing

Katsa tests run inside the engine itself: a test flag starts the normal runtime with a **suite** as
the scene, the suite prints one `PASS` or `FAIL` line per check, and the process exits with a status.
Every test lives under `validation/tests` and is registered in `validation/tests/registry.lua`.

## Running a suite

```text
tools/dev/runTests.sh --test-v109 600
```

The script runs the flag on the dev host under Xvfb, writes the log to `/tmp/katsa-<flag>.log` (set
`KATSA_LOG` to change it) and prints `passed`, `failed` and the first failures. Many suites build the
example scenes, so it mounts a sibling `katsa-engine-examples` checkout (`KATSA_PROJECT=<folder>`
chooses another). By hand:

```text
xvfb-run -a luajit tools/dev/katsa.lua ../katsa-engine-examples --test-v109
```

Set `KATSA_TEST_INTERPRETER=1` to run a suite with the JIT off. The sandbox and CI render with
software OpenGL (Mesa llvmpipe): suites check logic, shaders and images, **not** real-GPU timing,
window and DPI behaviour, audio output, the Windows executable or Android. Confirm those on devices.

## The suites

| Flag | What it covers |
| --- | --- |
| `--test-v109` | The current focused suite: structure, projects, reference docs, UI, rendering, nodes, input, physics, networking, cars. It includes every focused suite of the earlier lines (`v108.x`), which are also runnable alone. |
| `--test-v106.8` | The large regression suite (about 1100 checks) for rendering, UI, scenes and both physics backends. Must always pass. |
| `--test-v108.8`, `--test-v108.9`, `--test-v108.7` ... | The focused suite of one line: what that line added. |
| `--test-v109.reference`, `--test-docs.reference`, `--test-docs.inventory` | The documentation: the reference pages against the runtime, regeneration of the reference pages, the feature inventory ([Documentation tooling](#documentation-tests)). |
| `--test-physics2d`, `--test-foundation`, `--test-soak` | 2D physics, persistence and frame pacing, a long idle and scene-cycling soak. |
| `--test` | The scene, package and lifecycle contracts of every scene folder and archive format. |

Two older checks fail for reasons that are known and not caused by recent work (`--test-v105`,
`--test-v50`); compare with the last good branch before touching them. Suites named `.shots`,
`.cars`, `.profile` and the like are **probes**: they write screenshots or timings and are read by a
person, not graded.

## Probes and screenshots

`validation/tests/versions/v108_4/shadowProbe.lua` renders frames to the save folder under `tmp/<dir>`:

```text
KATSA_SHOT=tmp/shadows KATSA_SCENE=<scene> KATSA_FRAMES=8 \
    xvfb-run -a luajit tools/dev/katsa.lua ../katsa-engine-examples --test-v108.4.shadow
```

`KATSA_CAM="x,y,z,pitch,yaw"` places the camera, `KATSA_SHADOWVIEW` and `KATSA_NORMALVIEW` switch the
debug views. Open the PNGs to check anything visual instead of reasoning about it.

## Writing a test

Keep tests short: a handful of checks per feature. A test is a module with `run(self)` that calls
`self:check(condition, 'An English sentence describing the expectation')`:

```lua
-- fragment
local Module = {}

function Module.run(self)
    local Signals = require('source.engine.nodes.core.signals')
    self:check(Signals.suggest('clicked') == 'click', "'clicked' suggests 'click'")
end

return Module
```

Wire it into the current line's `validation/tests/versions/vNNN/focused.lua` (one `require(...).run(self)`
line), add an entry to `registry.lua` only when it needs its own flag, and update the docs and
`docs/changelog.md` in the same change. A change to shared physics or spatial code needs tests for **both**
dimensions, a scene smoke test and a mixed-world lifecycle check.

## Documentation tests

`--test-v109.reference` fails when a reference page disagrees with the runtime: a node, property,
default or method missing or extra, a function without a source comment, or a Lua block in the guides that
does not compile. A block starting with `-- example` is also run against an empty world; one starting with
`-- fragment` is not meant to be a whole program. After editing hints or source comments run
`--test-docs.reference` to rewrite the generated rows, then `python tools/docs/buildBook.py` and
`python tools/docs/buildSite.py`.

## Static checks and packages

```text
python tools/testing/checkStyle.py                     # line length, quotes, function layout, module size
luajit validation/tests/katsa/run.lua                  # the katsa runtime layer on its own
python tools/build/jolt/generateBindings.py --check    # generated Jolt bindings match
python tools/build/packageProject.py --output dist     # the .katsa archive
```

Format first-party Lua with `stylua --syntax LuaJIT` (see [Code conventions](codeStyle.md)); vendor code
and historical comparison fixtures keep their formatting. `packageProject.py --with-validation` includes
`validation/` so an archive can run its own suites with `--test`; by default it is omitted. Run suites one
at a time: they share the save directory of their identity.

See also [Repeatable validation](validation.md) for the soak run, the benchmark and the release runners.

<!-- book:nav -->
---
**Katsa book** · chapter 10, Tools and workflow · page 12 of 13

[← Profiling and budgets](../performance/profiling.md) · [Contents](../../book/README.md) · [Repeatable validation →](validation.md)
<!-- /book:nav -->
