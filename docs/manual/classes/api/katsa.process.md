# katsa.process

*API module*

Running child processes and reading their output.

<!-- generated:begin -->
Low-level API `katsa.process`.

## `attachConsole`

Source: source/katsa/process/init.lua:337

    function Process.attachConsole()

Windows: makes sure this process has a console and that print/io.read use it (a GUI build of the
runtime starts without one). Returns true when a console is available.

## `getChannel`

Source: source/katsa/process/init.lua:93

    function Process.getChannel()

The channel this program was started with (`--channel name`, see `openScene`), nil without one.
The same object every call.

## `getId`

Source: source/katsa/process/init.lua:328

    function Process.getId()

Returns the operating system id of the running program.

## `getLaunchCommand`

Source: source/katsa/process/init.lua:34

    function Process.getLaunchCommand(extra)

The command line that starts this same game again with `extra` game arguments.

## `isAlive`

Source: source/katsa/process/init.lua:310

    function Process.isAlive(pid)

Whether a process with this id is still alive (used by a server to follow its parent).

## `isSupported`

Source: source/katsa/process/init.lua:107

    function Process.isSupported()

Returns true on Windows, Linux and macOS, where child processes can be started; false on Android.

## `openScene`

Source: source/katsa/process/init.lua:60

    function Process.openScene(source, options)

Starts another copy of this program on a scene: `source` is a scene id, folder or archive, as
for `--scene`. options: width, height, x, y, title, borderless (the child's window, raw pixels),
args (more game arguments), channel (a name: the child gets `--channel name` and the handle's
`channel` field is the host end of a message channel, see process/channel.lua), console and log
(as for spawn). Returns a child handle, or nil and a
reason. The child is a program of its own: it shares nothing with this one (no OpenGL context,
no memory) and talks to it only through what both can reach, such as katsa.net.

## `setConsoleTitle`

Source: source/katsa/process/init.lua:358

    function Process.setConsoleTitle(title)

Windows only: sets the title of the console window and returns true; returns false on other
systems.

## `setLaunchBase`

Source: source/katsa/process/init.lua:25

    function Process.setLaunchBase(parts, hasGamePath)

Called once at startup with the program that started this process: the executable, the
launcher script a development run has (`luajit tools/dev/katsa.lua`) and the game source path.

## `spawn`

Source: source/katsa/process/init.lua:258

    function Process.spawn(options)

options: command (list of strings), console (Windows: own console window), log (POSIX: file that
receives the output). Returns a child handle, or nil and a reason.
<!-- generated:end -->
