# katsa.process

Child processes and channels.

start another program (typically this game as a dedicated server) and watch it.  local child = katsa.process.spawn({ command = katsa.process.getLaunchCommand({ '--scene', 'myGame', '--server', '7777' }), console = true, -- Windows: the child opens its own console window log = 'server.log', -- POSIX: where its output goes when it has no console }) if child then print(child:getPid(), child:isRunning()) end child:kill()  Supported on Windows, Linux and macOS (through the C library). Phones have no such thing: `katsa.process.isSupported()` is false there and `spawn` returns nil with a reason.

## Functions

| Function | Description |
| --- | --- |
| `katsa.process.attachConsole()` | Windows: makes sure this process has a console and that print/io.read use it (a GUI build of the runtime starts without one). Returns true when a console is available. |
| `katsa.process.getChannel()` | The channel this program was started with (`--channel name`, see `openScene`), nil without one. The same object every call. |
| `katsa.process.getId()` | Returns the operating system id of the running program. |
| `katsa.process.getLaunchCommand(extra)` | The command line that starts this same game again with `extra` game arguments. |
| `katsa.process.isAlive(pid)` | Whether a process with this id is still alive (used by a server to follow its parent). |
| `katsa.process.isSupported()` | Returns true on Windows, Linux and macOS, where child processes can be started; false on Android. |
| `katsa.process.openScene(source, options)` | Starts another copy of this program on a scene: `source` is a scene id, folder or archive, as for `--scene`. options: width, height, x, y, title, borderless (the child's window, raw pixels), args (more game arguments), channel (a name: the child gets `--channel name` and the handle's `channel` field is the host end of a message channel, see process/channel.lua), console and log (as for spawn). Returns a child handle, or nil and a reason. The child is a program of its own: it shares nothing with this one (no OpenGL context, no memory) and talks to it only through what both can reach, such as katsa.net. |
| `katsa.process.setConsoleTitle(title)` | Windows only: sets the title of the console window and returns true; returns false on other systems. |
| `katsa.process.setLaunchBase(parts, hasGamePath)` | Called once at startup with the program that started this process: the executable, the launcher script a development run has (`luajit tools/dev/katsa.lua`) and the game source path. |
| `katsa.process.spawn(options)` | options: command (list of strings), console (Windows: own console window), log (POSIX: file that receives the output). Returns a child handle, or nil and a reason. |

## Channel

| Function | Description |
| --- | --- |
| `channel:close()` | Closes it and releases its resources. |
| `channel:closeAll()` | Closes every open channel. |
| `channel:on(name, handler)` | Calls `handler(...)` for every message named `name`. Returns the channel. |
| `channel:open(name, role)` | role: 'host' (starts fresh files) or 'child'. |
| `channel:poll()` | Reads what the other side added since the last call and delivers it. Called by pollAll. |
| `channel:pollAll(dt)` | Polls every open channel, at most every POLL seconds. Called from the frame by the bootstrap. |
| `channel:send(name, ...)` | Sends a message to the other side. |

## Child

| Function | Description |
| --- | --- |
| `child:getPid()` | Returns the pid. |
| `child:isRunning()` | Returns a boolean: running. |
| `child:kill()` | Ends the child at once (use a shutdown command first when it should save or say goodbye). |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 20 of 25

[← katsa.physics](physics.md) · [Contents](../../book/README.md) · [katsa.sound →](sound.md)
<!-- /book:nav -->
