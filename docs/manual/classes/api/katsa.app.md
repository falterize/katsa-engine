# katsa.app

*API module*

The application: name, icon and title.

<!-- generated:begin -->
Low-level API `katsa.app`.

## `configure`

Source: source/katsa/core/system/app.lua:24

    function App.configure(conf)

Fills the defaults and validates `conf.app`. `conf` is the whole project table.

## `get`

Source: source/katsa/core/system/app.lua:34

    function App.get()

A copy of the resolved settings.

## `getIcon`

Source: source/katsa/core/system/app.lua:84

    function App.getIcon()

Returns the current window icon as an image, or nil when the default one is in use.

## `getName`

Source: source/katsa/core/system/app.lua:43

    function App.getName()

Returns the product name from the project configuration.

## `getVersion`

Source: source/katsa/core/system/app.lua:48

    function App.getVersion()

Returns the product version from the project configuration, a string such as '1.2.0'.

## `setIcon`

Source: source/katsa/core/system/app.lua:60

    function App.setIcon(source)

Sets the window icon at run time: an image path of the project, an ImageData, or nil for the
project's configured icon (and the engine's default if there is none).

## `setProcessName`

Source: source/katsa/core/system/app.lua:95

    function App.setProcessName(name)

Renames the process as `top`, `ps` and the Linux system monitor show it (15 bytes at most).
Windows and macOS take the name from the executable, so this returns false there.

## `setTitle`

Source: source/katsa/core/system/app.lua:89

    function App.setTitle(text)

Changes the window title (what the taskbar and alt-tab show next to the icon).
<!-- generated:end -->
