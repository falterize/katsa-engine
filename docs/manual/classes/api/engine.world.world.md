# engine.world.world

*API module*

The World3D service: creating nodes, stepping the simulation and the clock.

<!-- generated:begin -->
Engine module `source.engine.world.world`.

## `addCamera`

Source: source/engine/world/cameras.lua:10

    function World3D:addCamera(settings, parent)

NO COMMENT

## `addLayer`

Source: source/engine/world/world.lua:112

    function World3D:addLayer(name)

NO COMMENT

## `addLight`

Source: source/engine/world/world.lua:278

    function World3D:addLight(l)

NO COMMENT

## `addObject`

Source: source/engine/world/objects.lua:29

    function World3D:addObject(o)

NO COMMENT

## `configure`

Source: source/engine/world/world.lua:229

    function World3D:configure(values)

Sets Environment values from a table: `world:configure({ sky = { enabled = false }, ambient = {
180, 180, 180 } })`. Nested tables are merged into the existing settings.

## `create`

Source: source/engine/world/world.lua:151

    function World3D:create(className, properties, parent)

NO COMMENT

## `createPhysics`

Source: source/engine/world/world.lua:97

    function World3D:createPhysics(settings)

NO COMMENT

## `initializeLayerGroups`

Source: source/engine/world/rendering/layerGroups.lua:6

    function World3D:initializeLayerGroups()

NO COMMENT

## `invalidateRender`

Source: source/engine/world/world.lua:263

    function World3D:invalidateRender()

NO COMMENT

## `loadModel`

Source: source/engine/world/world.lua:204

    function World3D:loadModel(path, settings)

NO COMMENT

## `new`

Source: source/engine/world/world.lua:39

    function World3D.new(resources, lighting, options)

NO COMMENT

## `occluded`

Source: source/engine/world/world.lua:320

    function World3D:occluded(camera, x, y, distance)

Picking occurs only on a press, never as per-frame CPU triangle rendering.

## `registerName`

Source: source/engine/world/world.lua:355

    function World3D:registerName(object, name)

`byName[name]` is a convenience for the first live object with that name; names may repeat
(the copies of a prefab), so address the others through their parent (`find`).

## `registerNodeType`

Source: source/engine/world/world.lua:211

    function World3D:registerNodeType(name, definition)

NO COMMENT

## `release`

Source: source/engine/world/world.lua:267

    function World3D:release()

NO COMMENT

## `removeBillboard`

Source: source/engine/world/world.lua:411

    function World3D:removeBillboard(billboard)

NO COMMENT

## `removeLight`

Source: source/engine/world/world.lua:397

    function World3D:removeLight(light)

NO COMMENT

## `removeObject`

Source: source/engine/world/world.lua:383

    function World3D:removeObject(object)

NO COMMENT

## `renameObject`

Source: source/engine/world/world.lua:377

    function World3D:renameObject(object, name)

NO COMMENT

## `resolveLayerGroup`

Source: source/engine/world/rendering/layerGroups.lua:29

    function World3D:resolveLayerGroup(node)

NO COMMENT

## `setCamera`

Source: source/engine/world/cameras.lua:29

    function World3D:setCamera(camera, seconds)

NO COMMENT

## `setInteractionSource`

Source: source/engine/world/world.lua:215

    function World3D:setInteractionSource(node)

NO COMMENT

## `setLayerVisible`

Source: source/engine/world/world.lua:116

    function World3D:setLayerVisible(camera, name, enabled)

NO COMMENT

## `setQualityProfile`

Source: source/engine/world/world.lua:234

    function World3D:setQualityProfile(name)

NO COMMENT

## `unregisterName`

Source: source/engine/world/world.lua:362

    function World3D:unregisterName(object)

NO COMMENT

## `updateAppearance`

Source: source/engine/world/objects.lua:92

    function World3D:updateAppearance(o)

NO COMMENT

## `updateCameras`

Source: source/engine/world/world.lua:122

    function World3D:updateCameras(dt)

NO COMMENT

## `updateNodes`

Source: source/engine/world/world.lua:249

    function World3D:updateNodes(dt)

NO COMMENT

## `updateObject`

Source: source/engine/world/objects.lua:114

    function World3D:updateObject(o, renderPose, geometryOnly)

NO COMMENT
<!-- generated:end -->
