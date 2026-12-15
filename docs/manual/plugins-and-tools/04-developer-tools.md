# Developer tools

The F-keys, the Workspace, the inspector and the ImGui windows.

**You will learn**

- the hotkeys,
- the Workspace and Properties,
- your own ImGui windows.

## Hotkeys

| Key | Tool |
| --- | --- |
| F1 | Console: the log with level filters ([Console and logs](05-console-and-logs.md)) |
| F2 | Editor: the Workspace tree and Properties |
| F3 | Stats: frame time, draw calls, memory |
| F4 | Debug: physics, rendering, directions, diagnostics, the profiler |
| F6 | export the Stats log |
| F10 | the ImGui Tools menu bar |

Each key is an input action named `tool.<id>`: the player can rebind it like any other action. Tool actions have priority 1000 and `consume`, so a game action on the same key does not fire together with them; give your action a higher priority if it must win the key. They yield to text typing. On a phone, touch the screen with three fingers at once to open the console.

The tools come from the `devTools` plugin (it requires `imgui` and `profiler`). Without Dear ImGui loading, simple built-in panels remain. `plugins = { devTools = false }` in a scene's `conf.lua` removes them.

## Workspace and Properties

The Workspace shows the node tree of the running scene; Properties edit the selected node with the hints written for each property. This is the quickest way to learn what a node can do: select a `Mesh3D` and read its rows. Edits apply at once and are lost on restart, so write the values you like back into the scene code. A list of properties that the editor cannot change is in the [class reference](../index.md).

## ImGui windows of your own

A scene opts in with `plugins = { imgui = true }`; a window is a node:

```lua
-- fragment
local layer = world:create('ImGuiLayer', { name = 'Gui', theme = 'Dark', scale = 1 })
layer.gui:connect(function(ig)
    if ig.begin('Spawner') then
        if ig.button('Spawn') then spawn() end
        ig.text('Bodies: ' .. count)
    end
    ig.finish()              -- always, even when the window is collapsed
end)
```

`ig` wraps the common calls (`button`, `checkbox`, `sliderFloat`, `combo`, `inputText`, tables, menus) and falls back to the raw C function: `ig.Name(...)` calls `igName(...)`. The mouse and touch are captured only over a window, so the game keeps everything else.

## Toolbar

`host:addToolbarItem({ id, label, order, tool or onClick, active })` adds a button to the tool bar. A project adds its own, such as Menu and Pause in the examples.

!!! tip
    Developer tools are for you, not for players. Ship with them off by setting `devTools = false` for the release build, or keep the key actions unbound.

**Next:** [Console and logs](05-console-and-logs.md).
