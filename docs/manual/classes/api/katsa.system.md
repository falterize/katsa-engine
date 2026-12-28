# katsa.system

*API module*

System information and the clipboard.

<!-- generated:begin -->
Low-level API `katsa.system`.

## `canShare`

Source: source/katsa/core/system/system.lua:48

    function System.canShare()

Whether shareFile can open a share sheet here (Android).

## `getClipboardText`

Source: source/katsa/core/system/system.lua:28

    function System.getClipboardText()

Returns the text on the system clipboard, or an empty string when there is none.

## `getOS`

Source: source/katsa/core/system/system.lua:14

    function System.getOS()

Returns the operating system name: 'Windows', 'Linux', 'OS X' or 'Android'.

## `getPowerInfo`

Source: source/katsa/core/system/system.lua:79

    function System.getPowerInfo()

Returns 'unknown', nil, nil: battery state is not read on any platform yet.

## `getProcessorCount`

Source: source/katsa/core/system/system.lua:23

    function System.getProcessorCount()

Returns the number of logical processor cores.

## `openURL`

Source: source/katsa/core/system/system.lua:41

    function System.openURL(url)

Opens a web address (or a file path) in the default program of the system. Returns true on
success.

## `setClipboardText`

Source: source/katsa/core/system/system.lua:33

    function System.setClipboardText(text)

Puts text on the system clipboard.

## `setPlatform`

Source: source/katsa/core/system/system.lua:9

    function System.setPlatform(p)

Connects the window layer that reads the system. Called once by the host at start; games do not
call it.

## `shareFile`

Source: source/katsa/core/system/system.lua:56

    function System.shareFile(path, title)

Opens the system share sheet with a file from the save directory, so the person can send it to
any app (a messenger, mail, a drive): `katsa.system.shareFile('logs/latest.log', 'Send the log')`.
`title` heads the sheet. Returns true when the sheet opened; false, reason where there is no
share sheet (desktop) or the file is missing.
<!-- generated:end -->
