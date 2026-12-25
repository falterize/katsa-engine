# engine.plugins

*Модуль API*

Обнаружение, активация и параметры плагинов.

<!-- generated:begin -->
Engine module `source.engine.plugins`.

## `activate`

Source: source/engine/plugins/init.lua:265

    function Plugins.activate(world, names, options)

NO COMMENT

## `activateFor`

Source: source/engine/plugins/init.lua:254

    function Plugins.activateFor(world, plugins)

Activates what a scene's conf asks for, on top of the project's defaults.

## `afterImport`

Source: source/engine/plugins/init.lua:334

    function Plugins.afterImport(world, model, objects, settings)

Runs the importers of the plugins active in `world` on a model that was just instantiated.

## `checked`

Source: source/engine/plugins/init.lua:203

    function Plugins.checked(plugins, label)

Validates a conf `plugins` table: `{ name = true | false | { settings } }`.

## `debugSections`

Source: source/engine/plugins/init.lua:348

    function Plugins.debugSections(world)

NO COMMENT

## `drawDebug`

Source: source/engine/plugins/init.lua:353

    function Plugins.drawDebug(world, camera)

Runs the draw hook of every enabled plugin debug section (called by the renderer).

## `forScene`

Source: source/engine/plugins/init.lua:249

    function Plugins.forScene(plugins)

The sorted names a scene runs with: project defaults plus the scene's table.

## `has`

Source: source/engine/plugins/init.lua:59

    function Plugins.has(name)

NO COMMENT

## `installServices`

Source: source/engine/plugins/init.lua:185

    function Plugins.installServices(manager)

Services replace what the engine keeps as a null object on the scene manager (`profiler`): a
manifest names `services = { profiler = './profiler' }`, a module whose `new(manager)` returns the
service. Installed once per manager from the project's enabled plugins; a slot the manager does
not have is an error. Without the plugin the null object stays and costs nothing.

## `list`

Source: source/engine/plugins/init.lua:77

    function Plugins.list()

NO COMMENT

## `manifest`

Source: source/engine/plugins/init.lua:63

    function Plugins.manifest(name)

NO COMMENT

## `module`

Source: source/engine/plugins/init.lua:47

    function Plugins.module(name)

The module name of a plugin's folder ('source.plugins.group.name'), nil for an unknown plugin.

## `names`

Source: source/engine/plugins/init.lua:68

    function Plugins.names()

Names of the plugins present in this build (in any folder under source/plugins), sorted.

## `options`

Source: source/engine/plugins/init.lua:261

    function Plugins.options(world, name)

The settings `name` runs with in `world` (its manifest defaults plus the conf's), nil when the
plugin is not active there.

## `owner`

Source: source/engine/plugins/init.lua:87

    function Plugins.owner(className)

The plugin whose manifest declares the node class (`nodes`) or extends it (`extend`), nil when
no plugin does. Used to say which plugin to enable when a class is unknown.

## `qualityValues`

Source: source/engine/plugins/init.lua:341

    function Plugins.qualityValues(world, profile)

Extra Environment.render values the active plugins give a quality profile (or nil).

## `require`

Source: source/engine/plugins/init.lua:97

    function Plugins.require(name)

Loads (once) and returns the plugin API. Dependencies listed in `requires` load first.

## `resolve`

Source: source/engine/plugins/init.lua:216

    function Plugins.resolve(plugins)

What a scene runs with: `{ names = sorted plugin names, options = { name = settings } }`. The
project's table and the scene's are laid together (`false` switches a plugin off for the scene, a
table of settings is merged key by key onto the project's) and each plugin's settings are checked
against the `options` its manifest declares (`options = { cellSize = 2 }`: name -> default).

## `scan`

Source: source/engine/plugins/init.lua:22

    function Plugins.scan(root, prefix, found, depth)

Finds every plugin under `root`: a folder that holds a `plugin.lua` is a plugin (named by its
folder), any other folder is only a group and is searched deeper, to `MAX_DEPTH` levels, so plugins
can be sorted into folders freely. Returns `name -> module prefix` ('source.plugins.group.name').

## `sceneModules`

Source: source/engine/plugins/init.lua:170

    function Plugins.sceneModules(names)

The scene modules (absolute names) of the given plugins, in plugin order: what a scene host
installs where its module list says '@plugins'. A manifest lists them as `sceneModules`.

## `setDefaults`

Source: source/engine/plugins/init.lua:198

    function Plugins.setDefaults(plugins)

NO COMMENT
<!-- generated:end -->
