# katsa.system

*API module*

System information and the clipboard.

<!-- generated:begin -->
Low-level API `katsa.system`.

## `getClipboardText`

Source: source/katsa/core/system/system.lua:28

    function System.getClipboardText()

Returns the text on the system clipboard, or an empty string when there is none.

## `getOS`

Source: source/katsa/core/system/system.lua:14

    function System.getOS()

Returns the operating system name: 'Windows', 'Linux', 'OS X' or 'Android'.

## `getPowerInfo`

Source: source/katsa/core/system/system.lua:46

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
<!-- generated:end -->
