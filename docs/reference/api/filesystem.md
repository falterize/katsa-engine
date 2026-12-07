# katsa.filesystem

Virtual file system: the save directory, mounted directories and archives, files and file data.

virtual file system over directories and ZIP-style archives (.katsa, .zip, or an archive appended to the executable) plus a writable save directory. Reads search the save directory first and then the mounted sources; writes go only to the save directory; paths use '/' and may not contain '..'.

```lua
katsa.filesystem.write('save.txt', 'level=3')
local text = katsa.filesystem.read('save.txt')
```

## Functions

| Function | Description |
| --- | --- |
| `katsa.filesystem.append(path, data, size)` | Appends data at the end. |
| `katsa.filesystem.createDirectory(path)` | Creates a directory (and missing parents) in the save directory. |
| `katsa.filesystem.defaultSaveRoot()` | Default per-user data directory when the platform did not supply one (SDL_GetPrefPath). |
| `katsa.filesystem.exists(path)` | Returns whether the path exists. |
| `katsa.filesystem.getDirectoryItems(path)` | Returns the directory items. |
| `katsa.filesystem.getIdentity()` | Returns the identity. |
| `katsa.filesystem.getInfo(path, filter, info)` | Returns the info. |
| `katsa.filesystem.getRealDirectory(path)` | Directory or archive that provides `path`: the save directory first, then the mounts. |
| `katsa.filesystem.getSaveDirectory()` | Returns the save directory. |
| `katsa.filesystem.getSearchPath()` | Debugging helper: describes the active search path. |
| `katsa.filesystem.getSource()` | Returns the source. |
| `katsa.filesystem.getSourceKind()` | Returns the source kind. |
| `katsa.filesystem.getWorkingDirectory()` | Returns the working directory. |
| `katsa.filesystem.isDirectory(path)` | Returns a boolean: directory. |
| `katsa.filesystem.isFile(path)` | Returns a boolean: file. |
| `katsa.filesystem.isFused()` | Returns a boolean: fused. |
| `katsa.filesystem.lines(path)` | Returns an iterator over the lines of a file. |
| `katsa.filesystem.load(path)` | Reads a Lua file and returns it as a function (or `nil` and a message). |
| `katsa.filesystem.mount(archive, mountpoint, appendToPath, extra)` | Mounts an archive: a virtual path, a FileData, or a real file path. mount(path, mountpoint, append) or mount(data, archiveName, mountpoint, append) for Data objects. |
| `katsa.filesystem.newFile(path, mode)` | Creates a new file. |
| `katsa.filesystem.newFileData(contents, name)` | newFileData(contents, name) or newFileData(path) |
| `katsa.filesystem.read(path, size)` | Reads data. |
| `katsa.filesystem.remove(path)` | Removes an entry. |
| `katsa.filesystem.rename(source, target)` | Renames a file inside the save directory. |
| `katsa.filesystem.setIdentity(identity)` | Sets the identity. |
| `katsa.filesystem.setSaveDirectory(directory)` | Uses `directory` itself as the save directory (the platform's per-app data path). |
| `katsa.filesystem.setSaveRoot(directory)` | Sets the save root. |
| `katsa.filesystem.setSource(source, fused)` | Sets the game source: a directory, an archive file, or an Archive object (with a label). `fused` marks an archive appended to the running executable. |
| `katsa.filesystem.unmount(archive)` | Unmounts an archive or directory. |
| `katsa.filesystem.write(path, data, size)` | Writes data. |

## File

| Function | Description |
| --- | --- |
| `file:close()` | Closes it and releases its resources. |
| `file:flush()` | Sends buffered data now. |
| `file:getBuffer()` | Returns the buffer. |
| `file:getFilename()` | Returns the filename. |
| `file:getMode()` | Returns the mode. |
| `file:getSize()` | Returns the size. |
| `file:isEOF()` | Returns a boolean: eof. |
| `file:isOpen()` | Returns a boolean: open. |
| `file:lines()` | Returns an iterator over the lines of a file. |
| `file:new(filename, resolver)` | `resolver` supplies the file system hooks: realPath(path, write) and readVirtual(path). |
| `file:open(mode)` | Opens it. |
| `file:read(size)` | read([size]) -> contents, bytesRead. Without a size the rest of the file is returned. |
| `file:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `file:seek(position)` | Moves to the given position. |
| `file:setBuffer()` | Sets the buffer. |
| `file:tell()` | Returns the current position. |
| `file:type()` | Returns the type name of the object. |
| `file:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |
| `file:write(data, size)` | Writes data. |

## FileData

| Function | Description |
| --- | --- |
| `fileData:clone()` | Returns an independent copy. |
| `fileData:getExtension()` | Returns the extension. |
| `fileData:getFFIPointer()` | Returns the ffipointer. |
| `fileData:getFilename()` | Returns the filename. |
| `fileData:getPointer()` | Returns the pointer. |
| `fileData:getSize()` | Returns the size. |
| `fileData:getString()` | Returns the string. |
| `fileData:new(data, name)` | Creates a new instance. |
| `fileData:release()` | Frees the native resources of the object now instead of waiting for garbage collection. |
| `fileData:type()` | Returns the type name of the object. |
| `fileData:typeOf(name)` | Returns `true` when the object is of the given type name or derives from it. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 7 of 25

[← katsa.event](event.md) · [Contents](../../book/README.md) · [katsa.gamepad →](gamepad.md)
<!-- /book:nav -->
