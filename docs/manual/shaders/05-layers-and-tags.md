# Layers, tags and order

Which shader acts on what, in which order, and which one wins.

**You will learn**

- the scope of a `Shader3D` and a `Shader2D`,
- shader layers: priority and the interaction matrix,
- tags that bind a shader to nodes anywhere in the tree.

## Scope

**Shader3D.** Acts on its parent and every 3D node below it (meshes, model parts, particles,
beams, trails). Parented to the world, it acts on every 3D object. It stops at 2D worlds and
interface nodes. `enabled = false` switches it off without removing it.

**sky and fog.** A `Shader3D` whose file is `shader_type sky` or `shader_type fog` acts on the whole
world wherever it sits; the first enabled one of each kind is used.

**Shader2D.** Acts on its parent: the parent's own picture, with everything drawn inside it, and
never on its neighbours. It has no position or size of its own. Under the `World2D` it acts on the
whole screen, and, if its layer reaches 3D, on the 3D render too. A modifier cannot hold it (a
`Shader2D` under a `UICorner` is an error). `enabled = false` switches it off without removing it.

## Order

On one object, active `Shader3D`s run in order of their shader layer's priority, then of their
`zIndex`, lowest first. Each one sees what the previous one left in `ALBEDO`, `NORMAL` and the
other built-ins; for `light()`, every shader that defines it adds its light.

`Shader2D` effects on one parent run in order of their shader layer's priority, then of their
`zIndex`, then of the tree order. Each one processes the picture the previous one left. Effects on
a child run before the effects on its parent, so nested effects stack from the inside out. A
`CanvasGroup` with effects runs them on the group's picture, then fades it by its `transparency`.

## Shader layers

Every world has a table of shader layers in `world.shaderLayers`. A layer has a name, a priority
and an interaction with every other layer.

| Layer | Priority | Used by |
| --- | --- | --- |
| `Default3D` | 0 | `Shader3D` nodes and the engine's 3D systems (lighting, shadows, fog, tone mapping). |
| `Default2D` | 0 | `Shader2D` nodes. |

```lua
-- fragment
local layers = world.shaderLayers
layers:add('Water', 10)                       -- priority above the defaults
layers:add('Toon', 20)
layers:setInteracts('Toon', 'Default3D', false)
layers:setPriority('Water', 15)
layers:rename('Water', 'Liquid')
layers:remove('Liquid')
print(layers:interacts('Toon', 'Default3D'))  -- false
```

A node picks its layer with `shaderLayer = 'Toon'`.

**The rule.** Two layers that interact combine: their shaders stack on the same object or region.
Two layers that do not interact cannot combine: where both would act, the higher priority layer
wins and the lower one is switched off there. A new layer interacts with every layer;
`Default2D` and `Default3D` do not interact with each other at start.

### Replacing engine systems

The engine's own lighting, shadows, fog and tone mapping sit on layers too, named in
`Environment.systemLayers` (all `Default3D` at start). A shader on a higher layer that does not
interact with a system's layer switches that system off on the objects it covers. A toon shader
that brings its own lighting and should not be fogged:

```lua
-- fragment
world.shaderLayers:add('Toon', 20)
world.shaderLayers:setInteracts('Toon', 'Default3D', false)
world:create('Shader3D', { shaderPath = 'scene://shaders/toon.glsl', shaderLayer = 'Toon' }, hero)
```

With the lighting system off, the engine's ambient light and light model are gone from those
objects. If one of their shaders defines `light()`, it still receives every light and lights the
surface alone: the toon ramp above, with no ambient under it. Without `light()` the objects are
drawn flat, in their own colour.

### Shader2D and the 3D render

A `Shader2D` processes the 3D render only when its layer interacts with `Default3D` or with the
layer of an enabled `Shader3D`; otherwise it works on the interface alone and leaves the 3D render
untouched. [Screen, depth and other engine textures](04-engine-textures.md) shows both cases.

## Tags

Tags bind a shader to nodes wherever they are in the tree, through the ordinary tag system.

| Tag | On | Effect |
| --- | --- | --- |
| `#shader-<group>` | a shader node | The shader acts only on nodes with the same tag, and their descendants. |
| `#shader-<group>` | any node | The group's shaders act on this node and its descendants. |
| `#noshader-<group>` | any node | The group's shaders skip this node and its descendants. |

```lua
-- fragment
local glow = world:create('Shader3D', { shaderPath = 'scene://shaders/glow.glsl' })
glow:addTag('#shader-glow')
coin:addTag('#shader-glow')          -- every coin glows, wherever it is
coinShadow:addTag('#noshader-glow')  -- except this child
```

How deep a tag reaches is counted in tree levels, the tagged node being level 0: the node's
attribute `shaderDepth.<group>` limits an inclusion, `noShaderDepth.<group>` an exclusion (-1 or
none = unlimited). For one object the nearest tagged ancestor (the object itself counts) decides,
and at one node an exclusion beats an inclusion. Tagged shaders that share a group stack by layer
priority.

A tagged `Shader2D` acts on each interface node that carries its tag, as if it were its parent,
instead of its own parent; children of that node excluded with `#noshader-<group>` are cut out of
the effect.

## Mixing effect strength

`transparency` on a `Shader2D` blends its result with the untouched picture: 0 is the full
effect, 1 shows nothing of it. Animate it to fade an effect in and out; at 1 the effect costs
nothing.

**Next:** [Examples](06-examples.md).
