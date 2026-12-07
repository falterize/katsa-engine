# katsa.dialog

Native message and file dialogs.

native file dialogs, text prompts and notifications. Named after Godot's DisplayServer calls (file_dialog_show, dialog_input_text); the window-level wrappers live in katsa.window (`fileDialogShow`, `dialogInputText`) and katsa.notification.  Every call blocks until the player answers. Results: a list of paths or the entered text, an empty list or nil when the player cancelled, and nil plus a reason when the system has no such dialog (a phone, a Linux desktop without zenity or kdialog).

## Functions

| Function | Description |
| --- | --- |
| `katsa.dialog.inputText(options)` | options: title, description, text (the initial value), password. Returns the entered text, or nil when cancelled, or nil plus a reason when there is no dialog. |
| `katsa.dialog.normalize(options)` | Normalises the options table; `title` and the texts are always strings. |
| `katsa.dialog.pickFiles(options)` | options: mode ('openFile', 'openFiles', 'openDir', 'openAny' or 'saveFile'), title, directory, filename, showHidden, filters (Godot's '*.png, *.jpg ; Images' strings). Returns the paths (a list, empty when cancelled) and the 0-based index of the chosen filter. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 5 of 25

[← katsa.data](data.md) · [Contents](../../book/README.md) · [katsa.event →](event.md)
<!-- /book:nav -->
