# katsa.thread

Threads, shared arrays and worker actors.

OS threads that each run their own Lua state ("actors"), plus shared memory.  Threads exchange serialized messages and shared blocks only; no Lua value is shared. The engine's `Actor` node (source/engine/nodes/core/actor.lua) and `ActorPool` are built on this module.  local worker = katsa.thread.spawn({ script = 'return ...source...', name = 'pathing' }) worker:on('done', function(data) ... end) worker:request('solve', { n = 1e6 }, function(ok, result) ... end) -- every frame: worker:poll()  A worker script gets the global `Actor` (see worker.lua). When the native library or the Lua C API is unavailable `katsa.thread.isSupported()` is false and `spawn` raises a clear error.

## Functions

| Function | Description |
| --- | --- |
| `katsa.thread.destroy()` | Stops and releases the thread. A worker stuck in a long computation is detached and frees itself when it ends; nothing here blocks. |
| `katsa.thread.getCpuCount()` | Returns the number of logical processor cores. |
| `katsa.thread.getError()` | Returns the error message of a worker that failed, or nil. |
| `katsa.thread.getPending(inbox)` | Messages waiting for the worker, and (inbox = false) for this side. |
| `katsa.thread.getState()` | Returns the state of the worker: 'starting', 'running', 'finished', 'failed' or 'destroyed'. |
| `katsa.thread.isAlive()` | Returns true while the worker has not exited. |
| `katsa.thread.isSupported()` | Returns true when worker threads are available on this platform. |
| `katsa.thread.on(topic, handler)` | Handler for messages the worker sends with Actor.send(topic, data). |
| `katsa.thread.poll(limit)` | Delivers up to `limit` (default 64) pending messages and replies on the calling thread, then reports a worker failure once through `onError(message)`. Returns the number delivered. |
| `katsa.thread.request(topic, data, callback)` | Asks the worker's handler for `topic`; callback(ok, result) runs from poll(). |
| `katsa.thread.send(topic, data)` | Fire and forget: handlers registered with Actor.on(topic) receive `data` in the worker. |
| `katsa.thread.spawn(options)` | options: script (Lua source text, required), name, scriptName (chunk name for errors), args (plain table passed to the script), modules ({ moduleName = sourceText }: preloaded so the worker can require them, also from archives). |
| `katsa.thread.stop(joinMs)` | Asks the worker to finish (Actor.stopped() turns true); waits up to joinMs for it. |

## Actor

| Function | Description |
| --- | --- |
| `actor:on(topic, handler)` | Registers a handler. |
| `actor:poll(timeoutMs)` | Waits up to the timeout for the next message. |
| `actor:run()` | Runs the main loop. |
| `actor:send(topic, data)` | Sends a value. |
| `actor:sleep(milliseconds)` | Pauses the worker for some milliseconds. |
| `actor:stopped()` | Returns whether the worker was asked to stop. |

## SharedArray

| Function | Description |
| --- | --- |
| `sharedArray:add(index, amount)` | Adds an entry. |
| `sharedArray:adopt(handle, ctype, count)` | Takes over a block whose reference was handed off with giveAway() (no extra reference is added). |
| `sharedArray:attach(handle, ctype, count)` | Opens a block another thread shared (a number from getHandle()). |
| `sharedArray:compareAndSet(index, expected, desired)` | Atomically sets an element when it equals the expected value; returns whether it did. |
| `sharedArray:getByteSize()` | Returns the byte size. |
| `sharedArray:getHandle()` | The block's address as a number, safe to send in a message. |
| `sharedArray:getReferences()` | Threads holding the block. |
| `sharedArray:giveAway()` | Stops this object from releasing the block when collected and returns the handle: the reference travels with the number, to be taken over by adopt() on the receiving side. |
| `sharedArray:load(index)` | Atomic operations on slot `index` (0-based) of an int32_t array. |
| `sharedArray:new(ctype, count)` | A zero-filled array of `count` elements of C type `ctype` ('double', 'int32_t', 'uint8_t', ...). |
| `sharedArray:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `sharedArray:store(index, value)` | Stores a value at an index. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 23 of 25

[← katsa.system](system.md) · [Contents](../../book/README.md) · [katsa.timer →](timer.md)
<!-- /book:nav -->
