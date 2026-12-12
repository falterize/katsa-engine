# Findings while reading the engine

Status: open / fixed. Add a line when something is found; move to the changelog when fixed.

| # | Where | Finding | Status |
| --- | --- | --- | --- |
| F-1 | signals across nodes | Event names mix `camelCase` (`changed`, `click`, `textChanged`, `finished`) and `PascalCase` (`Started`, `Stopped`, `StateChanged`, `Completed`, `Marker`, `Arrived`, `PathFailed`, `LinkReached`, `Broken`/`broken`, `AttributeChanged`). Needs one rule (owner decision). | open |
| F-2 | `Camera2D.offset` hint | Hint text is the BillboardUI one (shared by property name in `editor/hints/common.lua`). Hints must be class specific; shared hints cannot describe different classes. | open |
| F-3 | `scenes/package/loader.lua` | `Loader.create` keeps a legacy `main.new` + `buildUI` path ("earlier scene archives"): a shim the rules forbid. | open |
| F-4 | `physicsMixed/main.lua` | Copies the system discovery loop instead of `Systems.discover`. | open |
