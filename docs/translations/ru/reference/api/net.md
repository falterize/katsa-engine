# katsa.net

Сеть хост/пир поверх UDP с обнаружением в LAN.

UDP-сеть (ENet) с надёжными/ненадёжными каналами и обнаружением в LAN.  local host = katsa.net.listen({ port = 7777, maxPeers = 16 }) local client = katsa.net.connect({ address = '127.0.0.1', port = 7777 }) for event in host:poll() do ... end

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.net.connect(options)` | options: address, port, channels, timeout (секунды, после которых подключение без ответа сдаётся). Возвращённый Host имеет `server` — Peer удалённого сервера. |
| `katsa.net.listen(options)` | options: port (0 выбирает свободный), address (адрес привязки, по умолчанию все), maxPeers, channels. |
| `katsa.net.shutdown()` | Закрывает каждый сокет, который держит нативный сетевой слой. Вызывается при завершении программы. |
| `katsa.net.unthrottled()` | True, когда нативная библиотека держит троттлинг ненадёжных пакетов ENet выключенным (см. binding.lua). |

## Host

| Функция | Описание |
| --- | --- |
| `host:broadcast(data, channel)` | Отправляет данные каждому подключённому пиру. |
| `host:close()` | Закрывает его и освобождает ресурсы. |
| `host:flush()` | Отправляет буферизованные данные сейчас. |
| `host:getPeer(id)` | Возвращает пир. |
| `host:getPeerCount()` | Возвращает число пиров. |
| `host:new(handle, channels, isServer)` | Создаёт новый экземпляр. |
| `host:poll(timeout)` | Итератор по ожидающим событиям: { type = 'connect'\|'disconnect'\|'receive', peer, channel, data, reason }. `data` — копия полезной нагрузки как строки Lua. `timeout` ждёт первое событие до стольких секунд (по умолчанию 0, без блокировки). |

## Peer

| Функция | Описание |
| --- | --- |
| `peer:disconnect(reason, mode)` | mode: nil (обычное рукопожатие; неотправленные пакеты отбрасываются), 'now' (без рукопожатия) или 'later' (ждёт доставки пакетов из очереди). |
| `peer:getAddress()` | Возвращает адрес. |
| `peer:getLoss()` | Доля потерянных пакетов, 0..1. |
| `peer:getPing()` | Время кругового обхода в миллисекундах. |
| `peer:getState()` | Возвращает состояние. |
| `peer:isConnected()` | Возвращает boolean: подключён ли. |
| `peer:new(host, id)` | Создаёт новый экземпляр. |
| `peer:send(data, channel)` | Отправляет значение. |
