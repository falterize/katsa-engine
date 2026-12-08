# SoundManager и AudioListener (v108.1)

Два модуля разделяют роли, которые раньше объединял `Sound`. `Sound` — это Node3D (см. audioNodes.md); отдельного класса AudioSource нет.

| Модуль | Роль | Файл |
| --- | --- | --- |
| `SoundManager` | Управление микшером и учёт звука сцены | `engine/audio/manager.lua` |
| `AudioListener` | Откуда сцена слышна | `engine/nodes/audio/audioListener.lua` |

## SoundManager

Каждая область Audio владеет одним менеджером, `scene.audio.manager`. Сам он ничего не хранит: громкости и флаги
заглушения живут в таблице групп области, поэтому узлы Sound, прямые вызовы `audio:play` и интерфейс используют один микс.

```lua
local sound = scene.audio.manager
sound:setMasterVolume(0.6)
sound:createGroup('vehicles', { volume = 0.5, parent = 'effects' })
sound:setGroupMuted('music', true)
local gain = sound:getGroupGain('vehicles') -- master * effects * vehicles, 0 when any ancestor is muted
local voice = sound:play('assets/audio/effects/hit.wav', { group = 'vehicles' }) -- fire and forget
sound:pauseAll(); sound:resumeAll(); sound:stopAll()
```

`getVoiceCount()`, `getGroupNames()`, `isMuted()` и `isPaused()` сообщают состояние. Громкости вне 0..1 и неизвестные
группы вызывают ошибки, а не молча обрезаются.

## AudioListener

Node3D с `enabled`. Пока существует хотя бы один включённый AudioListener, первый по порядку создания заменяет
камеру как слушатель: положение, +Z вперёд и +Y вверх передаются в OpenAL (Z отражается, как для камеры), и
затухание по расстоянию измеряется от него. Отключение или уничтожение передаёт роль следующему включённому слушателю, затем
обратно камере. `manager:getActiveListener()` возвращает текущий узел или nil.

Проверка: `katsa . --test-v108.1` выполняет 30 проверок звука на инструментированном звуке katsa (маршрутизация, затухание, выбор
слушателя, время жизни). Слышимый вывод он не проверяет.

## Живой звук: захват и воспроизведение из очереди

В `katsa.audio` есть и части, которые использует голосовой чат (`source/katsa/audio/stream.lua`):

```lua
local mic = katsa.audio.openCapture(12000)       -- mono 16-bit; nil, reason without a microphone
mic:start()
local pcm, count = mic:read()                    -- int16 cdata + samples recorded since last read
mic:stop(); mic:close()

local voice = katsa.audio.newQueueSource(12000)  -- gapless queue, 3D like any Source
voice:queue(pcm, count)
voice:setPosition(x, y, z); voice:setVolume(0.8)
voice:getQueued()                                -- buffers waiting (use it to cap latency)
voice:release()
```

С пустым драйвером (серверы, тесты, `KATSA_AUDIO=null`) `openCapture` возвращает nil, а источник
очереди поглощает данные. `source/engine/audio/muLaw.lua` сжимает 16-битные сэмплы до одного байта
(`MuLaw.encode(samples, count)` / `MuLaw.decode(bytes)`), этого хватает для речи на 8–16 кГц.
