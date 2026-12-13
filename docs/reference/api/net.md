# katsa.net

Host/peer networking over UDP, with LAN discovery.

UDP networking (ENet) with reliable/unreliable channels and LAN discovery.  local host = katsa.net.listen({ port = 7777, maxPeers = 16 }) local client = katsa.net.connect({ address = '127.0.0.1', port = 7777 }) for event in host:poll() do ... end

## Functions

| Function | Description |
| --- | --- |
| `katsa.net.connect(options)` | options: address, port, channels, timeout (seconds before an unanswered connect gives up). The returned Host has `server`, the Peer of the remote server. |
| `katsa.net.listen(options)` | options: port (0 picks a free port), address (bind address, default all), maxPeers, channels. |
| `katsa.net.shutdown()` | Closes every socket the native network layer holds. Called when the program ends. |
| `katsa.net.unthrottled()` | True when the native library keeps ENet's unreliable-packet throttle off (see binding.lua). |

## Host

| Function | Description |
| --- | --- |
| `host:broadcast(data, channel)` | Sends data to every connected peer. |
| `host:close()` | Closes it and releases its resources. |
| `host:flush()` | Sends buffered data now. |
| `host:getPeer(id)` | Returns the peer. |
| `host:getPeerCount()` | Returns the peer count. |
| `host:new(handle, channels, isServer)` | Creates a new instance. |
| `host:poll(timeout)` | Iterator over pending events: { type = 'connect'\|'disconnect'\|'receive', peer, channel, data, reason }. `data` is a Lua string copy of the payload. `timeout` waits up to that many seconds for the first event (default 0, non-blocking). |

## Peer

| Function | Description |
| --- | --- |
| `peer:disconnect(reason, mode)` | mode: nil (normal handshake; unsent packets are dropped), 'now' (no handshake) or 'later' (waits until queued packets are delivered). |
| `peer:getAddress()` | Returns the address. |
| `peer:getLoss()` | Fraction of packets lost, 0..1. |
| `peer:getPing()` | Round trip time in milliseconds. |
| `peer:getState()` | Returns the state. |
| `peer:isConnected()` | Returns a boolean: connected. |
| `peer:new(host, id)` | Creates a new instance. |
| `peer:send(data, channel)` | Sends a value. |

<!-- book:nav -->
---
**Katsa book** · chapter 12, API reference · page 16 of 25

[← katsa.mouse](mouse.md) · [Contents](../../book/README.md) · [katsa.net.lan →](net.lan.md)
<!-- /book:nav -->
