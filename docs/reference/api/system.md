# katsa.system

Operating-system information and clipboard.

operating system queries and shell integration.

## Functions

| Function | Description |
| --- | --- |
| `katsa.system.canShare()` | Whether shareFile can open a share sheet here (Android). |
| `katsa.system.getClipboardText()` | Returns the text on the system clipboard, or an empty string when there is none. |
| `katsa.system.getOS()` | Returns the operating system name: 'Windows', 'Linux', 'OS X' or 'Android'. |
| `katsa.system.getPowerInfo()` | Returns 'unknown', nil, nil: battery state is not read on any platform yet. |
| `katsa.system.getProcessorCount()` | Returns the number of logical processor cores. |
| `katsa.system.openURL(url)` | Opens a web address (or a file path) in the default program of the system. Returns true on success. |
| `katsa.system.setClipboardText(text)` | Puts text on the system clipboard. |
| `katsa.system.setPlatform(p)` | Connects the window layer that reads the system. Called once by the host at start; games do not call it. |
| `katsa.system.shareFile(path, title)` | Opens the system share sheet with a file from the save directory, so the person can send it to any app (a messenger, mail, a drive): `katsa.system.shareFile('logs/latest.log', 'Send the log')`. `title` heads the sheet. Returns true when the sheet opened; false, reason where there is no share sheet (desktop) or the file is missing. |
