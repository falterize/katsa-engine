# engine.plugins

*Модуль API*

Обнаружение, активация и параметры плагинов.

<!-- generated:begin -->
Engine module `source.engine.plugins`.

## `activate`

Source: source/engine/plugins/init.lua:250

    function Plugins.activate(world, names)

NO COMMENT

## `activateFor`

Source: source/engine/plugins/init.lua:246

    function Plugins.activateFor(world, plugins)

Activates what a scene's conf asks for, on top of the project's defaults.

## `afterImport`

Source: source/engine/plugins/init.lua:316

    function Plugins.afterImport(world, model, objects, settings)

Runs the importers of the plugins active in `world` on a model that was just instantiated.

## `checked`

Source: source/engine/plugins/init.lua:199

    function Plugins.checked(plugins, label)

Validates a conf `plugins` table: `{ name = true | false }`.

## `debugSections`

Source: source/engine/plugins/init.lua:330

    function Plugins.debugSections(world)

NO COMMENT

## `drawDebug`

Source: source/engine/plugins/init.lua:335

    function Plugins.drawDebug(world, camera)

Runs the draw hook of every enabled plugin debug section (called by the renderer).

## `forScene`

Source: source/engine/plugins/init.lua:211

    function Plugins.forScene(plugins)

The sorted names a scene runs with: project defaults plus the scene's table.

## `has`

Source: source/engine/plugins/init.lua:58

    function Plugins.has(name)

NO COMMENT

## `installServices`

Source: source/engine/plugins/init.lua:181

    function Plugins.installServices(manager)

Services replace what the engine keeps as a null object on the scene manager (`profiler`): a
manifest names `services = { profiler = './profiler' }`, a module whose `new(manager)` returns the
service. Installed once per manager from the project's enabled plugins; a slot the manager does
not have is an error. Without the plugin the null object stays and costs nothing.

## `list`

Source: source/engine/plugins/init.lua:76

    function Plugins.list()

NO COMMENT

## `manifest`

Source: source/engine/plugins/init.lua:62

    function Plugins.manifest(name)

NO COMMENT

## `module`

Source: source/engine/plugins/init.lua:46

    function Plugins.module(name)

The module name of a plugin's folder ('source.plugins.group.name'), nil for an unknown plugin.

## `names`

Source: source/engine/plugins/init.lua:67

    function Plugins.names()

Names of the plugins present in this build (in any folder under source/plugins), sorted.

## `owner`

Source: source/engine/plugins/init.lua:86

    function Plugins.owner(className)

The plugin whose manifest declares the node class (`nodes`) or extends it (`extend`), nil when
no plugin does. Used to say which plugin to enable when a class is unknown.

## `qualityValues`

Source: source/engine/plugins/init.lua:323

    function Plugins.qualityValues(world, profile)

Extra Environment.render values the active plugins give a quality profile (or nil).

## `require`

Source: source/engine/plugins/init.lua:96

    function Plugins.require(name)

Loads (once) and returns the plugin API. Dependencies listed in `requires` load first.

## `scan`

Source: source/engine/plugins/init.lua:21

    function Plugins.scan(root, prefix, found, depth)

Finds every plugin under `root`: a folder that holds a `plugin.lua` is a plugin (named by its
folder), any other folder is only a group and is searched deeper, to `MAX_DEPTH` levels, so plugins
can be sorted into folders freely. Returns `name -> module prefix` ('source.plugins.group.name').

## `sceneModules`

Source: source/engine/plugins/init.lua:166

    function Plugins.sceneModules(names)

The scene modules (absolute names) of the given plugins, in plugin order: what a scene host
installs where its module list says '@plugins'. A manifest lists them as `sceneModules`.

## `setDefaults`

Source: source/engine/plugins/init.lua:194

    function Plugins.setDefaults(plugins)

NO COMMENT
<!-- generated:end -->
