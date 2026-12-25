# katsa.audio

Звук на OpenAL: источники, очереди, слушатель, пространственные настройки и эффекты.

источники, слушатель и эффекты. Состояние воспроизведения хранится здесь; драйвер (OpenAL или тихий null-драйвер для серверов и тестов) превращает его в звук.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.audio.getActiveEffects()` | Возвращает отсортированные имена эффектов, заданных через setEffect. |
| `katsa.audio.getActiveSourceCount()` | Возвращает, сколько источников играет сейчас. |
| `katsa.audio.getDistanceModel()` | Возвращает модель затухания по расстоянию, по умолчанию 'inverseclamped'. |
| `katsa.audio.getDopplerScale()` | Возвращает масштаб эффекта Доплера (1 — реалистично, 0 — выключено). |
| `katsa.audio.getDriver()` | Возвращает аудиодрайвер, который проигрывает источники. |
| `katsa.audio.getEffect(name)` | Возвращает таблицу настроек, с которой был задан эффект, или nil. |
| `katsa.audio.getMaxSourceEffects()` | Возвращает, сколько эффектов может одновременно использовать один источник (0, если эффекты не поддерживаются). |
| `katsa.audio.getOrientation()` | Возвращает ориентацию слушателя: вперёд x, y, z и вверх x, y, z. |
| `katsa.audio.getPosition()` | Возвращает позицию слушателя: x, y, z. |
| `katsa.audio.getSourceCount()` | Возвращает, сколько источников играет сейчас (то же, что getActiveSourceCount). |
| `katsa.audio.getVelocity()` | Возвращает скорость слушателя для эффекта Доплера: x, y, z. |
| `katsa.audio.getVolume()` | Возвращает общую громкость, от 0 до 1. |
| `katsa.audio.isEffectsSupported()` | Возвращает true, когда аудиодрайвер поддерживает эффекты вроде реверберации и эха. |
| `katsa.audio.newQueueSource(sampleRate, channels)` | `channels` — 1 (по умолчанию, позиционный) или 2 (стерео, без позиции). |
| `katsa.audio.newSource(a, kind)` | Создаёт источник из пути к файлу, данных файла или звуковых данных. kind — 'stream' (по умолчанию: файл декодируется во время игры, для музыки и длинных звуков) или 'static' (декодируется один раз в память, для коротких частых звуков). Звуковые данные всегда играют из памяти. |
| `katsa.audio.pause(...)` | Ставит на паузу заданные источники (или списки источников); без аргументов паузит каждый играющий источник и возвращает список тех, что поставил на паузу. |
| `katsa.audio.play(...)` | Запускает заданные источники или списки источников. |
| `katsa.audio.setDistanceModel(model)` | Задаёт, как громкость падает с расстоянием: 'none', 'inverse', 'inverseclamped', 'linear', 'linearclamped', 'exponent' или 'exponentclamped'. |
| `katsa.audio.setDopplerScale(value)` | Задаёт масштаб эффекта Доплера: 1 — реалистично, 0 — выключено. |
| `katsa.audio.setDriver(newDriver)` | Заменяет аудиодрайвер. Используется хостом и тестами; игры это не вызывают. |
| `katsa.audio.setEffect(name, settings)` | Определяет именованный эффект по таблице настроек или удаляет его, если settings равно false. Источники и группы звука ссылаются на него по имени. |
| `katsa.audio.setOrientation(fx, fy, fz, ux, uy, uz)` | Задаёт ориентацию слушателя: вектор вперёд fx, fy, fz и вектор вверх ux, uy, uz. |
| `katsa.audio.setPosition(x, y, z)` | Задаёт позицию слушателя в 3D мировых единицах. |
| `katsa.audio.setVelocity(x, y, z)` | Задаёт скорость слушателя для эффекта Доплера. |
| `katsa.audio.setVolume(value)` | Задаёт общую громкость, от 0 (тишина) до 1 (полная). |
| `katsa.audio.startCapture(options)` | Начинает запись микса, который играет игра. options: rate (48000), channels (2 или 1), volume (1). Возвращает захват или nil и причину (нет аудиоустройства, нет поддержки loopback). |
| `katsa.audio.stop(...)` | Останавливает заданные источники; без аргументов останавливает каждый источник. |
| `katsa.audio.update()` | Раз в кадр (вызывает цикл кадров): отпускает доигравшие источники и подкармливает потоковые источники данными. |

## QueueSource

| Функция | Описание |
| --- | --- |
| `queueSource:clear()` | Останавливает и сбрасывает всё в очереди (перемотка); счётчик проигранного времени начинается с нуля. |
| `queueSource:getChannelCount()` | Возвращает число каналов. |
| `queueSource:getPlayedSeconds()` | Секунды звука, действительно проигранные с начала (или с последней очистки): главные часы воспроизведения видео. |
| `queueSource:getQueued()` | Сколько сэмплов звука ещё ждёт воспроизведения (управляет jitter-буфером). |
| `queueSource:isPlaying()` | Возвращает boolean: играет ли. |
| `queueSource:pause()` | Ставит на паузу; `resume` или `play` продолжают. |
| `queueSource:play()` | Как у источника, play: запускает (или продолжает) очередь, не давая ей умереть при опустошении. |
| `queueSource:queue(pcm, count)` | Добавляет int16-сэмплы; запускает (или перезапускает после опустошения) воспроизведение. |
| `queueSource:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `queueSource:resume()` | Запускает источник, который был на паузе или чьи первые буферы поставлены в очередь, но ещё не играют. |
| `queueSource:setAttenuationDistances(reference, maximum)` | Задаёт дистанции затухания. |
| `queueSource:setEffect(name, filter)` | Задаёт эффект. |
| `queueSource:setFilter(settings)` | Задаёт фильтр. |
| `queueSource:setLooping()` | Живая очередь не зацикливается: подающий снова ставит данные в очередь. |
| `queueSource:setPitch(value)` | Задаёт высоту тона. |
| `queueSource:setPosition(x, y, z)` | Задаёт позицию. |
| `queueSource:setRelative(value)` | Задаёт относительность. |
| `queueSource:setRolloff(value)` | Задаёт rolloff. |
| `queueSource:setVolume(volume)` | Задаёт громкость. |
| `queueSource:stop()` | Как у источника, stop: останавливает воспроизведение и ничего не оставляет в очереди. |

## RecordingDevice

| Функция | Описание |
| --- | --- |
| `recordingDevice:close()` | Закрывает его и освобождает ресурсы. |
| `recordingDevice:isRunning()` | Возвращает boolean: идёт ли запись. |
| `recordingDevice:read()` | Забирает всё записанное с прошлого чтения: int16 cdata, число сэмплов; nil, если пусто. |
| `recordingDevice:start()` | Запускает его. |
| `recordingDevice:stop()` | Останавливает его. |

## Source

| Функция | Описание |
| --- | --- |
| `source:clone()` | Возвращает независимую копию. |
| `source:getActiveEffects()` | Возвращает активные эффекты. |
| `source:getAirAbsorption()` | Возвращает поглощение воздухом. |
| `source:getAttenuationDistances()` | Возвращает дистанции затухания. |
| `source:getChannelCount()` | Возвращает число каналов. |
| `source:getCone()` | Возвращает конус. |
| `source:getDirection()` | Возвращает направление. |
| `source:getDuration(unit)` | Возвращает длительность. |
| `source:getEffect(name)` | Возвращает эффект. |
| `source:getFilter()` | Возвращает фильтр. |
| `source:getPitch()` | Возвращает высоту тона. |
| `source:getPosition()` | Возвращает позицию. |
| `source:getRolloff()` | Возвращает rolloff. |
| `source:getType()` | Возвращает тип. |
| `source:getVelocity()` | Возвращает скорость. |
| `source:getVolume()` | Возвращает громкость. |
| `source:getVolumeLimits()` | Возвращает пределы громкости. |
| `source:isLooping()` | Возвращает boolean: зациклен ли. |
| `source:isPaused()` | Возвращает boolean: на паузе ли. |
| `source:isPlaying()` | Возвращает boolean: играет ли. |
| `source:isRelative()` | Возвращает boolean: относительный ли. |
| `source:isStopped()` | Возвращает boolean: остановлен ли. |
| `source:pause()` | Ставит на паузу; `resume` или `play` продолжают. |
| `source:play()` | Запускает или продолжает воспроизведение. |
| `source:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `source:resume()` | Продолжает после `pause`. |
| `source:rewind()` | Возвращается к началу. |
| `source:seek(offset, unit)` | Переходит к заданной позиции. |
| `source:setAirAbsorption(value)` | Задаёт поглощение воздухом. |
| `source:setAttenuationDistances(ref, max)` | Задаёт дистанции затухания. |
| `source:setCone(inner, outer, gain)` | Задаёт конус. |
| `source:setDirection(x, y, z)` | Задаёт направление. |
| `source:setEffect(name, filter)` | Задаёт эффект. |
| `source:setFilter(settings)` | Задаёт фильтр. |
| `source:setLooping(value)` | Задаёт зацикливание. |
| `source:setPitch(value)` | Задаёт высоту тона. |
| `source:setPosition(x, y, z)` | Задаёт позицию. |
| `source:setRelative(value)` | Задаёт относительность. |
| `source:setRolloff(value)` | Задаёт rolloff. |
| `source:setVelocity(x, y, z)` | Задаёт скорость. |
| `source:setVolume(value)` | Задаёт громкость. |
| `source:setVolumeLimits(min, max)` | Задаёт пределы громкости. |
| `source:stop()` | Останавливает его. |
| `source:tell(unit)` | Возвращает текущую позицию. |
| `source:type()` | Возвращает имя типа объекта. |
| `source:typeOf(name)` | Возвращает `true`, когда объект имеет заданное имя типа или происходит от него. |
