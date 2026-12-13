# katsa.system

Operating-system information and clipboard.

operating system queries and shell integration.

## Functions

| Function | Description |
| --- | --- |
| `katsa.system.getClipboardText()` | Returns the text on the system clipboard, or an empty string when there is none. |
| `katsa.system.getOS()` | Returns the operating system name: 'Windows', 'Linux', 'OS X' or 'Android'. |
| `katsa.system.getPowerInfo()` | Returns 'unknown', nil, nil: battery state is not read on any platform yet. |
| `katsa.system.getProcessorCount()` | Returns the number of logical processor cores. |
| `katsa.system.openURL(url)` | Opens a web address (or a file path) in the default program of the system. Returns true on success. |
| `katsa.system.setClipboardText(text)` | Puts text on the system clipboard. |
| `katsa.system.setPlatform(p)` | Connects the window layer that reads the system. Called once by the host at start; games do not call it. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 22 of 25

[← katsa.sound](sound.md) · [Contents](../../book/README.md) · [katsa.thread →](thread.md)
<!-- /book:nav -->
