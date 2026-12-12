# katsa.filesystem

Low-level API `katsa.filesystem`.

## `append`

Source: ./source/katsa/core/files/filesystem/init.lua:275

    function FS.append(path, data, size)

NO COMMENT

## `createDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:289

    function FS.createDirectory(path)

NO COMMENT

## `defaultSaveRoot`

Source: ./source/katsa/core/files/filesystem/init.lua:82

    function FS.defaultSaveRoot()

Default per-user data directory when the platform did not supply one (SDL_GetPrefPath).

## `exists`

Source: ./source/katsa/core/files/filesystem/init.lua:215

    function FS.exists(path)

NO COMMENT

## `getDirectoryItems`

Source: ./source/katsa/core/files/filesystem/init.lua:304

    function FS.getDirectoryItems(path)

NO COMMENT

## `getIdentity`

Source: ./source/katsa/core/files/filesystem/init.lua:102

    function FS.getIdentity()

NO COMMENT

## `getInfo`

Source: ./source/katsa/core/files/filesystem/init.lua:177

    function FS.getInfo(path, filter, info)

NO COMMENT

## `getRealDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:386

    function FS.getRealDirectory(path)

Directory or archive that provides `path`: the save directory first, then the mounts.

## `getSaveDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:106

    function FS.getSaveDirectory()

NO COMMENT

## `getSearchPath`

Source: ./source/katsa/core/files/filesystem/init.lua:478

    function FS.getSearchPath()

Debugging helper: describes the active search path.

## `getSource`

Source: ./source/katsa/core/files/filesystem/init.lua:113

    function FS.getSource()

NO COMMENT

## `getSourceKind`

Source: ./source/katsa/core/files/filesystem/init.lua:154

    function FS.getSourceKind()

NO COMMENT

## `getWorkingDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:117

    function FS.getWorkingDirectory()

NO COMMENT

## `isDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:223

    function FS.isDirectory(path)

NO COMMENT

## `isFile`

Source: ./source/katsa/core/files/filesystem/init.lua:219

    function FS.isFile(path)

NO COMMENT

## `isFused`

Source: ./source/katsa/core/files/filesystem/init.lua:121

    function FS.isFused()

NO COMMENT

## `lines`

Source: ./source/katsa/core/files/filesystem/init.lua:330

    function FS.lines(path)

NO COMMENT

## `load`

Source: ./source/katsa/core/files/filesystem/init.lua:335

    function FS.load(path)

NO COMMENT

## `mount`

Source: ./source/katsa/core/files/filesystem/init.lua:421

    function FS.mount(archive, mountpoint, appendToPath, extra)

Mounts an archive: a virtual path, a FileData, or a real file path.
mount(path, mountpoint, append) or mount(data, archiveName, mountpoint, append) for Data objects.

## `newFile`

Source: ./source/katsa/core/files/filesystem/init.lua:364

    function FS.newFile(path, mode)

NO COMMENT

## `newFileData`

Source: ./source/katsa/core/files/filesystem/init.lua:401

    function FS.newFileData(contents, name)

newFileData(contents, name) or newFileData(path)

## `read`

Source: ./source/katsa/core/files/filesystem/init.lua:227

    function FS.read(path, size)

NO COMMENT

## `remove`

Source: ./source/katsa/core/files/filesystem/init.lua:295

    function FS.remove(path)

NO COMMENT

## `rename`

Source: ./source/katsa/core/files/filesystem/init.lua:376

    function FS.rename(source, target)

Renames a file inside the save directory.

## `setIdentity`

Source: ./source/katsa/core/files/filesystem/init.lua:96

    function FS.setIdentity(identity)

NO COMMENT

## `setSaveDirectory`

Source: ./source/katsa/core/files/filesystem/init.lua:65

    function FS.setSaveDirectory(directory)

Uses `directory` itself as the save directory (the platform's per-app data path).

## `setSaveRoot`

Source: ./source/katsa/core/files/filesystem/init.lua:77

    function FS.setSaveRoot(directory)

NO COMMENT

## `setSource`

Source: ./source/katsa/core/files/filesystem/init.lua:127

    function FS.setSource(source, fused)

Sets the game source: a directory, an archive file, or an Archive object (with a label).
`fused` marks an archive appended to the running executable.

## `unmount`

Source: ./source/katsa/core/files/filesystem/init.lua:465

    function FS.unmount(archive)

NO COMMENT

## `write`

Source: ./source/katsa/core/files/filesystem/init.lua:253

    function FS.write(path, data, size)

NO COMMENT
