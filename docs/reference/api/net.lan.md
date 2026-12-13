# katsa.net.lan

LAN discovery: announcers and browsers.

LAN server discovery over UDP broadcast. A server runs an Announcer that answers queries with an opaque info string; a client runs a Browser that broadcasts a query and collects replies.

## Functions

| Function | Description |
| --- | --- |
| `katsa.net.lan.announce(options)` | port: the discovery port (default 7776). info: string describing the server (name, game port...). |
| `katsa.net.lan.browse(options)` | Opens a LAN browser that finds servers on the local network. options.port (default 7776) and options.timeout in seconds (default 5). Call refresh to send a query and update every frame to collect the answers. |

## Announcer

| Function | Description |
| --- | --- |
| `announcer:close()` | Closes it and releases its resources. |
| `announcer:setInfo(info)` | Sets the info. |
| `announcer:update()` | Advances it by one step. |

## Browser

| Function | Description |
| --- | --- |
| `browser:close()` | Closes it and releases its resources. |
| `browser:refresh(address)` | Broadcast a query. Replies arrive during update(). |
| `browser:update(now)` | Collects replies; returns { address, port, info, seen } entries sorted by address. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 17 of 25

[← katsa.net](net.md) · [Contents](../../book/README.md) · [katsa.notification →](notification.md)
<!-- /book:nav -->
