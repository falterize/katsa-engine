# Findings while reading the engine

Status: open / fixed. Add a line when something is found; move to the changelog when fixed.

| # | Where | Finding | Status |
| --- | --- | --- | --- |
| F-1 | signals across nodes | Event names mix `camelCase` (`changed`, `click`, `textChanged`, `finished`) and `PascalCase` (`Started`, `Stopped`, `StateChanged`, `Completed`, `Marker`, `Arrived`, `PathFailed`, `LinkReached`, `Broken`/`broken`, `AttributeChanged`). Needs one rule (owner decision). | fixed: events are camelCase |
| F-2 | `Camera2D.offset` hint | Hint text is the BillboardUI one (shared by property name in `editor/hints/common.lua`). Hints must be class specific; shared hints cannot describe different classes. | fixed: class specific hint exists |
| F-3 | `scenes/package/loader.lua` | `Loader.create` keeps a legacy `main.new` + `buildUI` path ("earlier scene archives"): a shim the rules forbid. | fixed |
| F-4 | `physicsMixed/main.lua` | Copies the system discovery loop instead of `scene.systems:discover`. | fixed |
| F-5 | pointer signals | Same signal names, different callback arguments: UI nodes `click(node, x, y, id)`, `Button3D`/`Button2D` `click(pointerId, target)`. | fixed: button signals get (button, pointerId, target) |
| F-6 | hints | 169 hints name a class other than the one that shows them (shared by property name); 1279 of 1901 property rows have no hint at all (the reference pages carry hand written text). Button3D shows `visible`/`enabled` hints that are about UI. | fixed: every property has a hint; shared texts naming another class (tileSize, shadowAlphaCutoff, Ramp, UIStroke, Constraint2D target) are class specific |
| F-7 | `ui/init.lua` | `UI:container/text/image/video/slider/scroll/canvasGroup` are one line wrappers of `create` (second way to do one thing; ~100 uses in examples). Owner decision needed. | fixed |
| F-8 | `enabled` hint | One generic hint for ~99 classes (`Node.enabled`); classes whose `enabled` means something else (lights, sounds, colliders, constraints, emitters) need their own text. Verify per class. | fixed for lights, colliders, Body2D, constraints, sounds, effects, listeners, Shader3D; emitters now have their own text; Body3D and cameras keep the generic text, which is accurate (only the per-frame update is skipped). Nav* has no node in the engine core |

## F-9 Audio effect property names (fixed)
`SoundReverb/Echo/Filter` used the lower case OpenAL names (`decaytime`, `tapdelay`, `highgain`,
`lowgain`) as node properties, against the camelCase rule. Properties are now `decayTime`,
`tapDelay`, `highGain`, `lowGain`; `effects/definition.lua` lower-cases them for
`katsa.audio.setEffect`. Tests, example scene and docs updated. Also fixed the wrong `density`
reference text for `SoundReverb` (it was the physics text).

## F-10 Per-class hints (fixed)
`enabled`, `offset`, `radius`, `includeDescendants` had one shared hint that was wrong for several
classes; they now have class specific entries. Remaining shared hints in `hints/common.lua` are
listed by F-6; the next pass is to split `color`, `size`, `status`, `density`, `shape`.
