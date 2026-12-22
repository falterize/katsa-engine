# engine.graphics.geometry.primitives

*Модуль API*

Строит вершинные данные для ящиков, сфер, капсул, плоскостей и квадов.

<!-- generated:begin -->
Engine module `source.engine.graphics.geometry.primitives`.

## `capsule`

Source: source/engine/graphics/geometry/primitives.lua:178

    function G.capsule(ratio)

NO COMMENT

## `cube`

Source: source/engine/graphics/geometry/primitives.lua:61

    function G.cube()

NO COMMENT

## `mesh`

Source: source/engine/graphics/geometry/primitives.lua:27

    function G.mesh(vertices, skinned, usage)

`usage` is the mesh's update hint: 'static' (default), or 'dynamic' when the vertices change
later (blend shapes, dents).

## `normals`

Source: source/engine/graphics/geometry/primitives.lua:46

    function G.normals(v)

NO COMMENT

## `plane`

Source: source/engine/graphics/geometry/primitives.lua:96

    function G.plane()

NO COMMENT

## `quad`

Source: source/engine/graphics/geometry/primitives.lua:107

    function G.quad()

NO COMMENT

## `rounded`

Source: source/engine/graphics/geometry/primitives.lua:121

    function G.rounded(kind, segments, rings, ratio)

A sphere, or a capsule whose mesh is built for `size = { diameter, height, diameter }`: the
geometry is scaled by `size`, so `ratio` (diameter / height, 1 at most) is baked into the
vertices to keep the caps round at any height.

## `sphere`

Source: source/engine/graphics/geometry/primitives.lua:174

    function G.sphere()

NO COMMENT
<!-- generated:end -->
