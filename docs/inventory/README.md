# Engine inventory

Raw material for the documentation rewrite. Nothing here is user documentation: it is what the
engine actually does, checked against the code, so the guides and the reference can be written
without guessing.

| Folder | Content | How it is made |
| --- | --- | --- |
| `nodes/<Class>.md` | Every node class: base chain, every inspector property with type, default, range, options, visibility rule and the hint text, own methods with source line | `tools/dev/runTests.sh --test-docs.inventory` (generated, do not edit) |
| `api/<module>.md` | Every public function of `katsa.*` and of the engine services a game uses: signature, source line, the comment above it (`NO COMMENT` when there is none) | the same command (generated) |
| `notes/<area>.md` | What was read in the code, area by area: how it really works, wrong or missing documentation, bugs and naming problems found | written by hand while reading the code |
| `notes/findings.md` | One list of problems found while reading (rule breaks, inconsistent names, dead code), with a status | by hand |

Regenerate the generated folders after any change to a node class or a public function, then read
the diff: a changed default or a new property is a documentation change.

## Coverage of the reading (hand-checked notes)

| Area | Notes | Status |
| --- | --- | --- |
| Scene host, lifecycle, systems, modules, time | `notes/scenes.md` | done |
| Input (InputMap, pointers, clicks) | `notes/input.md` | done (a few semantics to verify by running) |
| UI nodes, layout, events | `notes/ui.md` | first pass (Frame, Label, ImageRect, Slider, TextBox, CanvasGroup, ScrollFrame, layout); VideoFrame, ViewportFrame, TileMap, Shader2D, BillboardUI, SurfaceUI to do |
| Spatial nodes, cameras, worlds | — | reference rows and method comments done; guide pages still to write |
| Rendering nodes, lighting, environment | — | not started |
| Physics 2D / 3D nodes | — | not started |
| Animation, IK, ragdoll | — | not started |
| Audio | — | not started |
| Effects, particles, ribbons, tilemap | — | not started |
| Plugins | — | not started |
| Prefabs, packaging, project layout, conf.lua | — | partly in `notes/scenes.md` |
| Networking, replication | — | not started |
| `katsa.*` low-level API | — | not started |
| Tools (`createProject`, packagers, editor, devTools) | — | not started |
