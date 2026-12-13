# katsa.app

Application information and lifecycle.

what the application says about itself (name, company, version, icon). The values come from the `app` block of conf.lua (docs/book/conf.md) and are the same ones the packager writes into the .exe, Info.plist, AndroidManifest and .desktop file. At run time the window icon, the window title and (on Linux) the process name can be changed; the properties baked into the executable by the packager cannot.

## Functions

| Function | Description |
| --- | --- |
| `katsa.app.configure(conf)` | Fills the defaults and validates `conf.app`. `conf` is the whole project table. |
| `katsa.app.get()` | A copy of the resolved settings. |
| `katsa.app.getIcon()` | Returns the current window icon as an image, or nil when the default one is in use. |
| `katsa.app.getName()` | Returns the product name from the project configuration. |
| `katsa.app.getVersion()` | Returns the product version from the project configuration, a string such as '1.2.0'. |
| `katsa.app.setIcon(source)` | Sets the window icon at run time: an image path of the project, an ImageData, or nil for the project's configured icon (and the engine's default if there is none). |
| `katsa.app.setProcessName(name)` | Renames the process as `top`, `ps` and the Linux system monitor show it (15 bytes at most). Windows and macOS take the name from the executable, so this returns false there. |
| `katsa.app.setTitle(text)` | Changes the window title (what the taskbar and alt-tab show next to the icon). |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 2 of 25

[← katsa API reference](README.md) · [Contents](../../book/README.md) · [katsa.audio →](audio.md)
<!-- /book:nav -->
