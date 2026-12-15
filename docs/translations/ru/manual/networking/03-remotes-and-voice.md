# Удалённые вызовы и голос

События между машинами и потоковая передача микрофона.

**Вы узнаете**

- про удалённые события и запросы,
- про ненадёжные remote,
- про микрофоны, веб-камеры и голосовой кодек.

## Remote

Remote — именованный канал сообщений между клиентом и сервером:

```lua
-- fragment
server:remote('Chat'):onServer(function(player, text)           -- клиент -> сервер
    server:remote('Chat'):fireAll(player.name, text)             -- сервер -> все клиенты
end)
client:remote('Chat'):onClient(function(author, text) end)
client:remote('Chat'):fireServer('hello')

server:remote('Buy'):onRequest(function(player, item) return true, 'ok' end)
client:remote('Buy'):request(function(success, status) end, 'nitro')
```

Аргументы могут быть nil, булевыми, числами, строками и таблицами со строковыми ключами или массивами. **Никогда не доверяйте аргументам клиента**: проверяйте их в обработчике на сервере (длина, диапазон, кому можно вызывать). `fireOthers(player, ...)` пропускает одного клиента.

Каждое сообщение проходит охрану `net/link`: данные, нарушающие формат, логируются и отбрасываются, а счёт нарушений отправителя растёт; при 8 игрок отключается с `Too many invalid messages`. Обработчик, который падает, логируется с трассировкой и не записывается на счёт отправителя. Пароля и шифрования нет: публичный сервер сам проверяет имена и аргументы.

`server:kick(player, 'reason')` отключает игрока и сообщает ему причину; игрок может подключиться снова.

## Ненадёжные remote

```lua
-- fragment
server:remote('voice'):unreliable():onServer(function(player, bytes)
    server:remote('voice'):fireOthers(player, player.id, bytes)
end)
client:remote('voice'):unreliable():onClient(function(speakerId, bytes) play(bytes) end)
```

У ненадёжного remote нет повторной отправки, он может терять и переставлять пакеты: подходит для голоса и эффектов, не подходит для того, что обязано дойти.

## Микрофоны и веб-камеры

Плагин `mediaDevices` (`plugins = { mediaDevices = true }`) перечисляет и открывает их:

```lua
-- fragment
local Devices = require('source.engine.plugins').require('mediaDevices')
local mic, reason = Devices.openMicrophone({ sampleRate = 12000, gain = 1.5 })
if mic then
    mic:start()
    local pcm, count = mic:read()    -- отсчёты int16 с прошлого чтения или nil
    local level = mic:getLevel()     -- громкость от 0 до 1
end
```

Операционная система запрашивает разрешение при открытии устройства; отказ приходит как `reason`. Веб-камеры (`openWebcam`) работают на Linux через Video4Linux2; в Windows и macOS бэкенда веб-камер пока нет, и возвращается причина.

## Голосовой чат

Пример `multiplayerCars` отправляет голос по нажатию: микрофон читается, пока нажата V, сжимается μ-law (`source.engine.audio.muLaw`: 12 кГц, один байт на отсчёт) и отправляется пакетами по 80 мс через ненадёжный remote; сервер ретранслирует их, а каждый клиент декодирует в очередной источник, поставленный на динамик, поэтому голос получается 3D. Для своего потока используйте `MuLaw.encode(samples, count)` и `MuLaw.decode(bytes)`.

!!! info "Реальное железо"
    Диалоги разрешений микрофона, задержка и эхо зависят от устройства и операционной системы. В песочнице нет аудиооборудования.

**Дальше:** [Хостинг и тесты](04-hosting-and-testing.md).
