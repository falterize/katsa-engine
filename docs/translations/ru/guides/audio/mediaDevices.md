# Микрофоны и веб-камеры (плагин `mediaDevices`)

Один плагин показывает список, выбирает и открывает микрофоны и веб-камеры. Включается в сцене:
`plugins = { mediaDevices = true }` (в Workspace появляются узлы `Microphone` и `Webcam`), либо из кода:

```lua
local Devices = require('source.engine.plugins').require('mediaDevices')
```

## Микрофоны

```lua
for _, mic in ipairs(Devices.getMicrophones()) do print(mic.name, mic.isDefault) end

local mic, reason = Devices.openMicrophone({ device = 'USB Microphone', sampleRate = 12000, gain = 1.5 })
if mic then
    mic:start()
    local pcm, count = mic:read()   -- int16 cdata, сэмплы с прошлого read (nil, если пусто)
    mic:getLevel()                  -- громкость последнего чтения, 0..1
    mic:setDevice('Headset')        -- смена устройства на ходу; при ошибке остаётся старое
    mic:close()
end
```

`device = nil` (или `'Default'`) — микрофон системы по умолчанию. Сэмплы моно, 16 бит. Микрофон работает через
захват OpenAL (Windows, macOS, Linux); при `KATSA_AUDIO=null` (серверы, тесты) устройств в списке нет. Разрешение
запрашивает или запрещает операционная система при открытии: `openMicrophone` возвращает это как причину.

## Веб-камеры

```lua
local cam, reason = Devices.openWebcam({ device = nil, width = 640, height = 480, fps = 30 })
if cam then
    cam:start()
    -- каждый кадр
    if cam:update() then
        local image = cam:getImage()       -- текстура, которая следует за камерой
        local pixels = cam:getImageData()  -- RGBA ImageData размера cam:getSize()
    end
end
```

Камера может отдать другой размер, чем запрошен; настоящий — `cam:getSize()`. `cam.mirror = true` отражает картинку
слева направо. `cam:getFPS()` — измеренная частота.

Камеры работают через Video4Linux2 на 64-битном Linux (YUYV и Motion-JPEG). Для Windows и macOS бэкенда веб-камер пока
нет: `getWebcams()` там пуст, а `openWebcam` возвращает причину. Бэкенд — таблица
`{ name, list() -> { { id, name } }, open(id, width, height, fps) -> capture }`; добавляется через
`Devices.registerWebcamBackend` (микрофоны: `registerMicrophoneBackend`).

## Выбор устройств

`Devices.getMicrophoneNames()` и `Devices.getWebcamNames()` возвращают список для выпадающего меню (первым `Default`).
`Devices.devicesChanged:connect(fn)` срабатывает после подключения или отключения устройства; списки проверяются раз в
две секунды в `Devices.update(dt)` (его вызывают узлы) или сразу через `Devices.refresh()`.

## Узлы

| Узел | Свойства |
| --- | --- |
| `Microphone` | `device` (список), `sampleRate`, `gain`, `active`, только для чтения `level` и `status`; `read()` забирает записанные сэмплы, `getMicrophone()` — объект |
| `Webcam` | `device` (список), `width`, `height`, `fps`, `mirror`, `active`, только для чтения `actualSize`, `measuredFps`, `status`; `getImage()`, `getWebcam()` |

Активный узел открывает устройство, переоткрывает его при смене `device` (или размера), повторяет попытку каждые две
секунды, пока устройства нет, и закрывает его, когда `active` выключен или узел уничтожен.

## Без железа

`Devices.enableTestDevices(true)` (или переменная окружения `KATSA_MEDIA_TEST=1`) добавляет «Test tone (440 Hz)»,
микрофон «Test silence» и камеру «Test pattern». Ими пользуются тесты, серверы и машины без устройств; голосовой чат
`multiplayerCars` — образцовый потребитель микрофона (`scripts/game/voice.lua`).

Проверка: `katsa . --test-v109` запускает проверки `mediaDevices` на тестовых устройствах. Настоящие микрофоны и камеры
можно проверить только на реальном железе.
