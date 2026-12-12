# katsa.app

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

Source: source/katsa/core/system/app.lua:81

    function App.getIcon()

NO COMMENT

## `getName`

Source: source/katsa/core/system/app.lua:42

    function App.getName()

NO COMMENT

## `getVersion`

Source: source/katsa/core/system/app.lua:46

    function App.getVersion()

NO COMMENT

## `setIcon`

Source: source/katsa/core/system/app.lua:58

    function App.setIcon(source)

Sets the window icon at run time: an image path of the project, an ImageData, or nil for the
project's configured icon (and the engine's default if there is none).

## `setProcessName`

Source: source/katsa/core/system/app.lua:92

    function App.setProcessName(name)

Renames the process as `top`, `ps` and the Linux system monitor show it (15 bytes at most).
Windows and macOS take the name from the executable, so this returns false there.

## `setTitle`

Source: source/katsa/core/system/app.lua:86

    function App.setTitle(text)

Changes the window title (what the taskbar and alt-tab show next to the icon).
