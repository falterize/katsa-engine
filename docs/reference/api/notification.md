# katsa.notification

System notifications.

a message from the program to the person that stays outside the window.  if katsa.notification.requestPermission() then katsa.notification.show('Download finished', 'level3.zip is ready', { type = 'info', id = 7 }) end  Windows shows a balloon in the notification area, Linux uses notify-send, macOS the notification centre (osascript), Android a notification in the status bar (channel "Katsa"). Godot's core has none; its notification plugins offer the same permission / show / cancel set that is here. Notifications appear now: scheduling for a later time while the program is closed is not part of this module.

## Functions

| Function | Description |
| --- | --- |
| `katsa.notification.cancel(id)` | Removes a shown notification (the id given to `show`; on Windows and desktops there is one). |
| `katsa.notification.hasPermission()` | Android 13 and newer ask the player once; everywhere else this is true. |
| `katsa.notification.isSupported()` | Returns true when the platform can show notifications (Android). |
| `katsa.notification.requestPermission()` | Asks for the permission when it is missing (the system shows its own dialog). Returns the current state; on Android the answer arrives later, so ask once, then check `hasPermission`. |
| `katsa.notification.show(title, message, options)` | options: type ('info', 'warning' or 'error'), id (a small integer; a new notification with the same id replaces the old one on Android). Returns whether it was handed to the system. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 18 of 25

[← katsa.net.lan](net.lan.md) · [Contents](../../book/README.md) · [katsa.physics →](physics.md)
<!-- /book:nav -->
