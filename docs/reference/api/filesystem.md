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
| `katsa.filesystem.append(path, data, size)` | Appends text to a file in the save directory, creating the file and its folders when needed. Returns true, or false and a message. size limits how many bytes are written. |
| `katsa.filesystem.createDirectory(path)` | Creates a folder in the save directory, with its parents. Returns true when it exists afterwards. |
| `katsa.filesystem.defaultSaveRoot()` | Default per-user data directory when the platform did not supply one (SDL_GetPrefPath). |
| `katsa.filesystem.exists(path)` | Returns true when the path exists in the save directory or in the game source (a folder or an archive). |
| `katsa.filesystem.getDirectoryItems(path)` | Returns the sorted names of the files and folders in a directory, merging the save directory with the game source and every mounted archive. |
| `katsa.filesystem.getIdentity()` | Returns the save identity set by setIdentity: the name of the folder inside the save root. |
| `katsa.filesystem.getInfo(path, filter, info)` | Returns a table { type = 'file' / 'directory', size, modtime, readonly } for a path, or nil when it does not exist. filter limits the answer to one type; the save directory wins over the game source, and source files are readonly. |
| `katsa.filesystem.getRealDirectory(path)` | Directory or archive that provides `path`: the save directory first, then the mounts. |
| `katsa.filesystem.getSaveDirectory()` | Returns the absolute path of the save directory (the per-user folder where write and append put files), creating the default one on first use. |
| `katsa.filesystem.getSearchPath()` | Debugging helper: describes the active search path. |
| `katsa.filesystem.getSource()` | Returns the game source: the path of the folder or archive the game was started from. |
| `katsa.filesystem.getSourceKind()` | Returns how the game source was opened, for example 'directory' or 'archive'. |
| `katsa.filesystem.getWorkingDirectory()` | Returns the working directory of the process. |
| `katsa.filesystem.isDirectory(path)` | Returns true when the path is a folder. |
| `katsa.filesystem.isFile(path)` | Returns true when the path is a file. |
| `katsa.filesystem.isFused()` | Returns true when the game source is fused to the executable. |
| `katsa.filesystem.lines(path)` | Returns an iterator over the lines of a text file (without line ends); a missing file is an error. |
| `katsa.filesystem.load(path)` | Reads a Lua file and returns it compiled as a function, or nil and a message. The chunk is named after the path, so errors point to it. |
| `katsa.filesystem.mount(archive, mountpoint, appendToPath, extra)` | Mounts an archive: a virtual path, a FileData, or a real file path. mount(path, mountpoint, append) or mount(data, archiveName, mountpoint, append) for Data objects. |
| `katsa.filesystem.newFile(path, mode)` | Creates a file object for a path. With a mode ('r', 'w', 'a') it is opened at once; nil and a message are returned when that fails. |
| `katsa.filesystem.newFileData(contents, name)` | newFileData(contents, name) or newFileData(path) |
| `katsa.filesystem.read(path, size)` | Reads a whole file as a string, from the save directory first and then from the game source and mounts. Returns the data and its length, or nil and a message. size limits how many bytes are returned. |
| `katsa.filesystem.remove(path)` | Deletes a file or a folder from the save directory. Returns true on success; the game source cannot be changed. |
| `katsa.filesystem.rename(source, target)` | Renames a file inside the save directory. |
| `katsa.filesystem.setIdentity(identity)` | Sets the save identity: the folder name under the save root where this game keeps its files. It must be a non-empty string. |
| `katsa.filesystem.setSaveDirectory(directory)` | Uses `directory` itself as the save directory (the platform's per-app data path). |
| `katsa.filesystem.setSaveRoot(directory)` | Sets the root folder that holds the save directories of all games. The host sets it from the platform; games normally do not. |
| `katsa.filesystem.setSource(source, fused)` | Sets the game source: a directory, an archive file, or an Archive object (with a label). `fused` marks an archive appended to the running executable. |
| `katsa.filesystem.unmount(archive)` | Removes a mounted archive (given by its path or the name it was mounted with). Returns false when it is not mounted or is the game source. |
| `katsa.filesystem.write(path, data, size)` | Writes a string (or file data) to a file in the save directory, replacing it and creating folders as needed. Returns true, or false and a message. size limits how many bytes are written. |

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
