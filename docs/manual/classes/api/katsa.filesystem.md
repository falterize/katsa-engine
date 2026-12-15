# katsa.filesystem

*API module*

Reading and listing files, in the save folder, the game and archives.

<!-- generated:begin -->
Low-level API `katsa.filesystem`.

## `append`

Source: ./source/katsa/core/files/filesystem/init.lua:300

    function FS.append(path, data, size)

Appends text to a file in the save directory, creating the file and its folders when needed.
Returns true, or false and a message. size limits how many bytes are written.

## `createDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:315

    function FS.createDirectory(path)

Creates a folder in the save directory, with its parents. Returns true when it exists afterwards.

## `defaultSaveRoot`

Source: ./source/katsa/core/files/filesystem/init.lua:84

    function FS.defaultSaveRoot()

Default per-user data directory when the platform did not supply one (SDL_GetPrefPath).

## `exists`

Source: ./source/katsa/core/files/filesystem/init.lua:231

    function FS.exists(path)

Returns true when the path exists in the save directory or in the game source (a folder or an
archive).

## `getDirectoryItems`

Source: ./source/katsa/core/files/filesystem/init.lua:334

    function FS.getDirectoryItems(path)

Returns the sorted names of the files and folders in a directory, merging the save directory with
the game source and every mounted archive.

## `getIdentity`

Source: ./source/katsa/core/files/filesystem/init.lua:107

    function FS.getIdentity()

Returns the save identity set by setIdentity: the name of the folder inside the save root.

## `getInfo`

Source: ./source/katsa/core/files/filesystem/init.lua:191

    function FS.getInfo(path, filter, info)

Returns a table { type = 'file' | 'directory', size, modtime, readonly } for a path, or nil when
it does not exist. filter limits the answer to one type; the save directory wins over the game
source, and source files are readonly.

## `getRealDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:422

    function FS.getRealDirectory(path)

Directory or archive that provides `path`: the save directory first, then the mounts.

## `getSaveDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:113

    function FS.getSaveDirectory()

Returns the absolute path of the save directory (the per-user folder where write and append put
files), creating the default one on first use.

## `getSearchPath`

Source: ./source/katsa/core/files/filesystem/init.lua:516

    function FS.getSearchPath()

Debugging helper: describes the active search path.

## `getSource`

Source: ./source/katsa/core/files/filesystem/init.lua:121

    function FS.getSource()

Returns the game source: the path of the folder or archive the game was started from.

## `getSourceKind`

Source: ./source/katsa/core/files/filesystem/init.lua:165

    function FS.getSourceKind()

Returns how the game source was opened, for example 'directory' or 'archive'.

## `getWorkingDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:126

    function FS.getWorkingDirectory()

Returns the working directory of the process.

## `isDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:241

    function FS.isDirectory(path)

Returns true when the path is a folder.

## `isFile`

Source: ./source/katsa/core/files/filesystem/init.lua:236

    function FS.isFile(path)

Returns true when the path is a file.

## `isFused`

Source: ./source/katsa/core/files/filesystem/init.lua:131

    function FS.isFused()

Returns true when the game source is fused to the executable.

## `lines`

Source: ./source/katsa/core/files/filesystem/init.lua:362

    function FS.lines(path)

Returns an iterator over the lines of a text file (without line ends); a missing file is an
error.

## `load`

Source: ./source/katsa/core/files/filesystem/init.lua:369

    function FS.load(path)

Reads a Lua file and returns it compiled as a function, or nil and a message. The chunk is named
after the path, so errors point to it.

## `mount`

Source: ./source/katsa/core/files/filesystem/init.lua:457

    function FS.mount(archive, mountpoint, appendToPath, extra)

Mounts an archive: a virtual path, a FileData, or a real file path.
mount(path, mountpoint, append) or mount(data, archiveName, mountpoint, append) for Data objects.

## `newFile`

Source: ./source/katsa/core/files/filesystem/init.lua:400

    function FS.newFile(path, mode)

Creates a file object for a path. With a mode ('r', 'w', 'a') it is opened at once; nil and a
message are returned when that fails.

## `newFileData`

Source: ./source/katsa/core/files/filesystem/init.lua:437

    function FS.newFileData(contents, name)

newFileData(contents, name) or newFileData(path)

## `read`

Source: ./source/katsa/core/files/filesystem/init.lua:248

    function FS.read(path, size)

Reads a whole file as a string, from the save directory first and then from the game source and
mounts. Returns the data and its length, or nil and a message. size limits how many bytes are
returned.

## `remove`

Source: ./source/katsa/core/files/filesystem/init.lua:323

    function FS.remove(path)

Deletes a file or a folder from the save directory. Returns true on success; the game source
cannot be changed.

## `rename`

Source: ./source/katsa/core/files/filesystem/init.lua:412

    function FS.rename(source, target)

Renames a file inside the save directory.

## `setIdentity`

Source: ./source/katsa/core/files/filesystem/init.lua:100

    function FS.setIdentity(identity)

Sets the save identity: the folder name under the save root where this game keeps its files. It
must be a non-empty string.

## `setSaveDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:65

    function FS.setSaveDirectory(directory)

Uses `directory` itself as the save directory (the platform's per-app data path).

## `setSaveRoot`

Source: ./source/katsa/core/files/filesystem/init.lua:79

    function FS.setSaveRoot(directory)

Sets the root folder that holds the save directories of all games. The host sets it from the
platform; games normally do not.

## `setSource`

Source: ./source/katsa/core/files/filesystem/init.lua:137

    function FS.setSource(source, fused)

Sets the game source: a directory, an archive file, or an Archive object (with a label).
`fused` marks an archive appended to the running executable.

## `unmount`

Source: ./source/katsa/core/files/filesystem/init.lua:503

    function FS.unmount(archive)

Removes a mounted archive (given by its path or the name it was mounted with). Returns false when
it is not mounted or is the game source.

## `write`

Source: ./source/katsa/core/files/filesystem/init.lua:276

    function FS.write(path, data, size)

Writes a string (or file data) to a file in the save directory, replacing it and creating folders
as needed. Returns true, or false and a message. size limits how many bytes are written.
<!-- generated:end -->
