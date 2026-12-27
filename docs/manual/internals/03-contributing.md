# Contributing

Style, tests and adding a node.

**You will learn**

- the code style,
- how to add a node class,
- what every change needs.

## Style

`stylua.toml` decides: four spaces, about 100 columns, single quotes. Everything in the repository is English: code, comments, docs, test names, commit messages. Comment non-obvious invariants, units, ownership and cache invalidation, not obvious assignments.

Modules export a named table: imports, locals, the module table, helpers, functions, the final export, with explicit `create`, `new`, `build`, `install` or `register` entry points. Relative requires are used at the top of a file only:

| Require | Meaning |
| --- | --- |
| `require('./part')` | same folder |
| `require('../x.y')` | one folder up |
| `require('../../x')` | two up; farther: absolute `source.*` |

Inside a function use the absolute name and never tail-call a relative require.

Naming: enum-like values are PascalCase strings, properties camelCase, new dimension-specific classes end with `2D` or `3D`. There are no aliases: renaming removes the old name everywhere.

## Add a node class

```lua
-- fragment
world:registerNodeType('Spinner3D', {
    base = 'Node3D',
    properties = {
        speed = { type = 'number', default = 90, min = -720, max = 720 },
    },
    initialize = function(self) end,
    update = function(self, dt) self.rotationY = self.rotationY + self.speed * dt end,
})
```

An engine class declares its properties in its own file, in Inspector order: name, type, limits, options and when the row shows. That list is the single source: `create` accepts exactly these names, the Inspector shows them, `clone` copies them and the Type and Range columns of the node reference come from it.

```lua
-- fragment
local Properties = require('source.engine.nodes.core.properties')
local Spinner = Node.define('Spinner3D', 'Node3D')
Properties.define(Spinner, {
    { 'speed', type = 'number', min = -720, max = 720 },
    { 'mode', type = 'string', options = { 'Constant', 'Eased' } },
    { 'easing', type = 'number', min = 0, max = 1, visibleWhen = { key = 'mode', equals = 'Eased' } },
})
```

Write the property's description in `source/plugins/tools/devTools/hints/` (descriptions are editor text, never engine code) and run `--test-docs.reference` to update the reference.

Lifecycle hooks are `initialize`, `mount`, `start`, `update` and `onDestroy`; classes with `lateUpdate = true` run in a second pass after all others. A signal must not share a name with a method or a state field. Every node method needs a descriptive comment line above it: the reference pages are generated from it and a test checks it.

## What every change needs

- a short test in the current `validation/tests/versions/vNNN/` folder, wired into `focused.lua` (and a flag in `registry.lua`);
- documentation in English and Russian, and a line in `docs/changelog.md`;
- the regression suites and the docs checks (`--test-v109.reference`) passing.

Run a suite with `xvfb-run -a luajit tools/dev/katsa.lua . --test-<name>`. Commit with a clear English message and no tool attribution. Git cannot store empty directories: record them in `tools/project/emptyDirectories.txt`.

Never cut functionality to remove a problem: fix or improve it.
