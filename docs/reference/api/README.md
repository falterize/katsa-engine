# katsa API reference

Every public function of the `katsa.*` runtime API, by module. Function descriptions come from the comments in `source/katsa`; where the code has none, the text was written for this reference from the function name and implementation. Examples were not run in the documentation build; they use only functions listed on these pages.

Modules load lazily: `katsa.graphics` is required the first time you touch it.

## Application and system

- [katsa (root)](katsa.md) — The root table. Modules load lazily on first access (`katsa.graphics`, `katsa.audio`, ...). Version and argument helpers live here. (4 functions, 24 callbacks)
- [katsa.app](app.md) — Application information and lifecycle. (8 functions)
- [katsa.system](system.md) — Operating-system information and clipboard. (7 functions)
- [katsa.window](window.md) — Window creation, size, mode and display information. (99 functions)
- [katsa.event](event.md) — Event queue. (8 functions)
- [katsa.timer](timer.md) — Monotonic clock, frame delta and FPS. (6 functions)
- [katsa.log](log.md) — In-memory log with levels and windows. (15 functions)
- [katsa.math](math.md) — Random numbers and math helpers. (12 functions)
- [katsa.data](data.md) — Binary data: byte buffers, encoding, hashing and packing. (15 functions)

## Input

- [katsa.keyboard](keyboard.md) — Key state and text input. (13 functions)
- [katsa.mouse](mouse.md) — Mouse position, buttons and cursor. (25 functions)
- [katsa.gamepad](gamepad.md) — Gamepads and joysticks. (19 functions)

## Files, images and sound data

- [katsa.filesystem](filesystem.md) — Virtual file system: the save directory, mounted directories and archives, files and file data. (60 functions)
- [katsa.image](image.md) — Image data: load, edit pixels, encode. (18 functions)
- [katsa.sound](sound.md) — Decoded sound data. (16 functions)

## Graphics

- [katsa.graphics](graphics.md) — 2D renderer on OpenGL 3.3 core / GLES 3.0. Coordinates are logical units with y pointing down. (194 functions)

## Audio

- [katsa.audio](audio.md) — OpenAL audio: sources, queues, listener, spatial settings and effects. (99 functions)

## Physics

- [katsa.physics](physics.md) — 2D physics over Box2D 2.3.1. Lengths are given in pixels and divided by the meter scale. (171 functions)

## Networking, threads and processes

- [katsa.net](net.md) — Host/peer networking over UDP, with LAN discovery. (19 functions)
- [katsa.net.lan](net.lan.md) — LAN discovery: announcers and browsers. (8 functions)
- [katsa.thread](thread.md) — Threads, shared arrays and worker actors. (31 functions)
- [katsa.process](process.md) — Child processes and channels. (20 functions)

## System dialogs

- [katsa.dialog](dialog.md) — Native message and file dialogs. (3 functions)
- [katsa.notification](notification.md) — System notifications. (5 functions)

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 1 of 25

[← Plugin nodes](../nodes/plugins.md) · [Contents](../../book/README.md) · [katsa.app →](app.md)
<!-- /book:nav -->
