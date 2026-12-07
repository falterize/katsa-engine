# katsa (root)

The root table. Modules load lazily on first access (`katsa.graphics`, `katsa.audio`, ...). Version and argument helpers live here.

the engine's own runtime API (graphics, audio, physics, filesystem, ...). Modules load lazily; heavy ones (graphics, audio, physics) are only required when first touched.

## Functions

| Function | Description |
| --- | --- |
| `katsa.katsa.attachPlatform(platform)` | Wires the core modules to a platform backend. |
| `katsa.katsa.errorhandler(message)` | Last-resort error handler: reports to stderr and exits with status 1. The engine installs a richer one. |
| `katsa.katsa.getVersion()` | Runtime version: major, minor, revision, codename. |
| `katsa.katsa.run()` | Default frame loop (games may replace katsa.run, as the engine does). |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 11 of 25

[← katsa.image](image.md) · [Contents](../../book/README.md) · [katsa.keyboard →](keyboard.md)
<!-- /book:nav -->
