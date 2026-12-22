# engine.core.resources

*Модуль API*

Загрузка и кэширование общих ресурсов: изображений, моделей, шрифтов и звуков.

<!-- generated:begin -->
Engine module `source.engine.core.resources`.

## `cached`

Source: source/engine/core/resources/init.lua:84

    function Resources:cached(kind, key, loader)

NO COMMENT

## `canonical`

Source: source/engine/core/resources/init.lua:69

    function Resources:canonical(path)

NO COMMENT

## `define`

Source: source/engine/core/resources/init.lua:210

    function Resources:define(name, entry)

Names an image of this scene: `resources:define('stone', { path = 'shared://x.png', filter =
'nearest' })` (or just the path). Later `colorMap = 'stone'` and `resources:image('stone')` find it.

## `hold`

Source: source/engine/core/resources/init.lua:20

    function Resources.hold()

NO COMMENT

## `image`

Source: source/engine/core/resources/init.lua:216

    function Resources:image(name)

NO COMMENT

## `imageVariant`

Source: source/engine/core/resources/init.lua:222

    function Resources:imageVariant(name, pixel, wrap)

`wrap` is 'repeat' (default) or 'clamp'. A clamped image is a texture of its own, so the
shared repeating copy that other users sample is never changed.

## `isMissingImage`

Source: source/engine/core/resources/init.lua:305

    function Resources:isMissingImage(name)

NO COMMENT

## `loadImage`

Source: source/engine/core/resources/init.lua:145

    function Resources:loadImage(source, label)

NO COMMENT

## `loadModel`

Source: source/engine/core/resources/init.lua:121

    function Resources:loadModel(path)

Loads a model file as data, without building nodes: `model.parts`, `model.nodes`, clips. Each
call returns an own copy of the shared import. To put a model into a world use
`world3D:loadModel(path, settings)`.

## `new`

Source: source/engine/core/resources/init.lua:39

    function Resources.new(manifest, store, paths)

NO COMMENT

## `own`

Source: source/engine/core/resources/init.lua:64

    function Resources:own(value)

NO COMMENT

## `preload`

Source: source/engine/core/resources/init.lua:313

    function Resources:preload(items)

NO COMMENT

## `release`

Source: source/engine/core/resources/init.lua:344

    function Resources:release()

NO COMMENT

## `releaseAsset`

Source: source/engine/core/resources/init.lua:125

    function Resources:releaseAsset(kind, key)

NO COMMENT

## `releaseOwned`

Source: source/engine/core/resources/init.lua:334

    function Resources:releaseOwned(value)

NO COMMENT

## `reloadImage`

Source: source/engine/core/resources/init.lua:286

    function Resources:reloadImage(path)

Hot reload: replaces the pixels of every loaded copy of an image file (one per sampler filter).
`path` is the file path as the store keys it. Returns how many textures changed, or false when
the file now has another size and the textures must be created again.

## `scope`

Source: source/engine/core/resources/init.lua:59

    function Resources:scope(manifest, paths)

NO COMMENT

## `settle`

Source: source/engine/core/resources/init.lua:24

    function Resources.settle()

NO COMMENT
<!-- generated:end -->
