# Documentation rewrite: plan

Owner request (2026-12-15): every documentation page is written again from scratch, in the manner
of the Godot documentation. A reader who follows the manual from the first page to the end has
built and shipped a first game. Everything in English and Russian, kept in step.

Decisions (owner, 2026-12-15):

- The tutorial **Your first game** is two tutorials: a 3D platformer and a 2D game. Both run through
  the manual: the chapters after them explain what the tutorial used.
- The new set is written **next to the old one** in `docs/manual/` and is shown as the site tab
  "Manual (new)"; the old pages stay until the last stage swaps them (stage 8).
- The class reference has **one page per class** (every node class and every API module), like the
  Godot class reference. Tables are generated from the code; the description and the examples are
  written by hand.

## Shape of the new documentation

| Section | Pages | What the reader gets |
| --- | --- | --- |
| Introduction | 4 | What Katsa is, what it can and cannot do, the platforms, the words used |
| Getting started | 18 | Install and run, the project layout, the tools, then **Your first 3D game** (9 pages) and **Your first 2D game** (6 pages) |
| Core concepts | 14 | Scenes, nodes and the tree, lifecycle, worlds, transforms, prefabs, signals, globals and services, `conf.lua`, saving, localization, time, actors, errors |
| Input | 4 | InputMap, devices, pointers and picking, text |
| User interface | 12 | Layout, widgets, text, images, scrolling, styling, world-space UI, video |
| 2D | 6 | Camera2D, sprites and atlases, tile maps, 2D physics, 2D effects |
| 3D | 16 | Camera3D, models, materials, light and shadows, environment, shaders, LOD, skeletons, animation, IK, blend shapes |
| Physics | 6 | Bodies, colliders, constraints, queries, characters, vehicles |
| Audio | 3 | Sounds, 3D audio, effects |
| Effects | 3 | Particles, ribbons, post-processing |
| Networking | 4 | Server and client, replication, voice, testing |
| Plugins and tools | 7 | Plugins, uiStyler, pathfinding, the ImGui editor, console, profiler, level editor |
| Platforms and export | 4 | Running, packaging, Windows and Android, performance |
| Engine internals | 3 | Architecture, the native layer, contributing |
| **Class reference** | about 160 | One page per node class (104) and per API module (51), plus signals and globals |

About 100 hand-written manual pages and about 160 class pages. Each hand-written page is checked:
its `lua` blocks compile, a block that starts with `-- example` also runs (`--test-v109.docs`
code test), the links resolve.

## Stages

Every stage ends green (docs tests, book/site checks), committed and pushed, with English and Russian
pages together.

| # | Stage | Result |
| --- | --- | --- |
| 1 | **Foundation** (done) | This plan, the style guide, the section skeleton, the "Manual (new)" site tab, the class-page generator with three finished sample pages |
| 2 | **Introduction and Your first 3D game** (done) | Introduction (4) and Getting started (3 + the 3D tutorial, 9 pages); every tutorial step is a tested example |
| 3 | **Your first 2D game and Core concepts** (done) | The 2D tutorial (6) and Core concepts (14) |
| 4 | **Input, UI, 2D** (done) | Input (4), User interface (12), 2D (6) |
| 5 | **3D, Physics, Audio, Effects** (done; 3D has 15 pages) | 3D (16), Physics (6), Audio (3), Effects (3) |
| 6 | **Networking, Plugins and tools, Platforms, Internals** (done) | Networking (4), Plugins and tools (7), Platforms and export (4), Engine internals (3) |
| 7 | **Class reference** (done: 104 node and 51 API pages; descriptions and fragment examples) | All 160 class pages: generated tables, written descriptions and examples, Russian |
| 8 | **Switch-over** (done in v109.3) | The old guides and reference pages are removed, the navigation and the home page point to the new set, links and translations are checked, changelog |

## Working rules

- Read the code before writing a sentence: facts come from `docs/inventory` (generated from the
  runtime) and from running the example. Anything that cannot be verified here (real GPU, Windows,
  Android) says so on the page.
- No page promises a feature that is not in the code. A gap found while writing goes to
  `docs/inventory/notes/findings.md`.
- A rename or a removed name is gone from the new pages too (no aliases).
- The class tables are regenerated with `python tools/docs/buildClasses.py`
  (`--check` fails when one is stale); the inventory behind them with
  `tools/dev/runTests.sh --test-docs.inventory`.
