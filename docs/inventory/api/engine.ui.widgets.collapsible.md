# engine.ui.widgets.collapsible

Engine module `source.engine.ui.widgets.collapsible`.

## `adopt`

Source: source/engine/ui/widgets/collapsible.lua:54

    function Collapsible.adopt(scene, title, nodes, onAdopt)

Loose scene controls (buttons, sliders) that have no panel of their own. A scene module that
presents controls itself (the `controlPanel` hook) mirrors them in one window and hides the
engine nodes; without such a module nothing changes.
`nodes` is the list of controls in display order.

## `create`

Source: source/engine/ui/widgets/collapsible.lua:6

    function Collapsible.create(scene, panel, title, position, options)

`options.demo` marks a panel that is the scene's demonstration content (a gallery of widgets),
not controls: scene modules leave it as engine UI.
