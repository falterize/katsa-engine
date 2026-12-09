# Акторы и рабочие потоки

LuaJIT запускает по одному состоянию Lua на поток, поэтому Katsa получает параллелизм так же, как Actors в Roblox: скрипт
работает в **собственном состоянии в собственном потоке ОС**, а потоки обмениваются **копиями данных**, но не живыми
объектами. Используйте это для работы, которая тяжела и не зависит от сцены: поиск пути, процедурная
генерация, запекание мешей и шума, планирование ИИ, сжатие, массовая симуляция.

Замер в песочнице Linux (2 ядра): четыре задания по 4e7 итераций занимают 3,06 с на 1 воркере и 1,74 с на
2 воркерах. Реальное ускорение зависит от машины; главный поток продолжает рендерить, пока работают воркеры.

## Узел Actor

```lua
local brain = world:create('Actor', {
    name = 'Brain',
    script = 'scene://worker/pathing.lua',   -- file the workers run (scene:// is the scene's assets folder)
    workers = 2,                              -- threads; requests go to the least busy one
})
brain:on('progress', function(data, worker) print(data.percent) end)
brain:request('solve', { from = a, to = b }, function(ok, path)
    if ok then follow(path) else warn(path) end   -- on failure `path` is the error text
end)
brain:send('config', { agility = 3 })             -- fire and forget
brain:broadcast('reload', {})                      -- every worker
```

Свойства инспектора: `script`, `workers`, `autoStart` (запуск при создании), `messagesPerFrame`
(результатов, доставляемых на воркер за кадр). `Actor:start(source?)`, `stop(joinMs?)`, `isRunning()`,
`getStats()` (состояние, невыполненные запросы, глубина очереди, отправленные и полученные сообщения на воркер).
Дополнительные поля, задаваемые узлу при создании: `args` (простая таблица, которую каждый воркер получает как
`Actor.args`) и `modules` (`{ name = file }`, модули, которые воркер может подключать через `require`; их читает
главный поток, поэтому архивы работают). Упавший воркер сообщает через журнал ошибок мира и
`node.onError(message, worker)`.

Результаты доставляются в главном потоке, пока узел обновляется (так что мир на паузе, чья дельта равна
нулю, ничего не доставляет, пока не заработает снова).

## Как увидеть, действительно ли акторы работают в потоках

Если нативная библиотека потоков или C API Lua отсутствует (некоторые сборки Windows), пул молча выполняет
свои задания в главном потоке порциями по 4 мс (`InlineWorker`): всё работает, но кадр теряет
это время. Об этом сообщают два места: лог печатает `Actor "<name>": worker threads are unavailable
(<reason>); its jobs run on the main thread`, а панель статистики (F4, в каждом проекте) содержит
раздел **Actors**: воркеры в потоках, воркеры в ГЛАВНОМ потоке, запросы в полёте, в очереди и
всего сообщений. `voxelWorld` также печатает на экране строку `Actor:` с круговым обходом generate/mesh
и временем загрузки на кадр.

## Воксельный мир (реальное применение)

`voxelWorld` (категория Games) — мир из блоков в творческом режиме на `Actor`: воркеры генерируют
рельеф чанка 16x16x64 (`terrain.lua`) и строят его меш (`mesher.lua`), главный
поток только загружает готовые меши, по три за кадр. Mesher выдаёт **только грани рядом с
воздухом или прозрачным блоком**, поэтому скрытых граней между твёрдыми блоками не существует. Соседние грани
одного типа блока объединяются в прямоугольники (жадный меширинг), каждый угол грани несёт ambient
occlusion (объединяется только там, где все четыре угла равны), а чанк делится на секции высотой 16,
которые отсекаются отдельно. Длина нормали хранит оттенок затенения, а `u`/`v`
хранят тайл атласа плюс число повторов, которые распаковывает `assets/shaders/voxel.glsl` сцены `voxelWorld` (`Shader3D` поверх
узлов чанков). Чанк мешируется,
как только сгенерированы его четыре соседа, а правка пограничного блока перемешивает и соседа.
Данные блоков передаются строками (16 КБ на чанк), вершины — плоскими массивами чисел. Текстуры блоков —
лист 4x4 из тайлов 16x16 (`assets/textures/blocks.png`, создаётся
`tools/assets/generateBlockAtlas.py`). Управление: WASD, Space — прыжок (двойное нажатие или F: полёт), Shift —
вниз, Ctrl — спринт, левый клик — ломать, правый клик — ставить, средний клик — выбрать, колесо или 1-9 — слот,
E — выбор блока, Tab — меню. Настройки (дальность видимости, лимиты заданий воркеров в полёте) находятся в
`conf.lua`. Тест: `v108_8/voxelWorld.lua`.

## Пример-сцена

`actorLab` (категория Performance) — самый маленький полный пример: вращающийся куб, тяжёлое задание
(подсчёт простых чисел до 1,8 млн, разбитый на 8 диапазонов) и три кнопки. «Run on the main
thread» замораживает экран, пока идёт подсчёт; «Run on workers (Actor)» отправляет диапазоны через
`actor:request(...)`, и куб продолжает вращаться, пока приходят ответы. Код воркера —
`assets/worker/primes.lua` сцены `actorLab`, узел и колбэки — в `scripts/content.lua`. «Send a ping
message» показывает `actor:send` и воркера, отвечающего через `Actor.send`. Строка HUD хоста
`multiplayerCars` тоже показывает поиск маршрутов бота, идущий на воркере (`RemotePlanner`).

## Скрипт воркера

У воркера есть стандартная библиотека, `ffi`, `string.buffer`, предзагруженные `modules`, относительный
`require` и одна глобальная переменная, `Actor`. У него **нет** окна, графики, звука, узлов сцены и API `katsa`.

```lua
-- pathing.lua
local Grid = require('grid')                    -- listed in `modules`
Actor.on('solve', function(job)                 -- return value answers brain:request(...)
    local path = Grid.search(job.from, job.to)
    Actor.send('progress', { percent = 100 })   -- plain message to brain:on('progress')
    return path
end)
```

`Actor.on(topic, fn)`, `Actor.send(topic, data)`, `Actor.args`, `Actor.stopped()`, `Actor.sleep(ms)`,
`Actor.poll(timeoutMs)`. По умолчанию воркер обрабатывает сообщения, пока его не остановят. Для собственного
цикла задайте `Actor.manual = true` и вызывайте `Actor.poll(0)` между порциями работы, завершая, когда
`Actor.stopped()` истинно. Ошибка обработчика отвечает на запрос `ok = false`; для простого сообщения она
приходит владельцу как сообщение `$error` и `onError`.

Данные, пересекающие границу, сериализуются через `string.buffer`: таблицы чисел, строк, булевых значений и
вложенных таблиц (без функций, userdata и циклов).

## Общая память

Копировать сетку в миллион ячеек при каждом запросе расточительно; разделяйте её.

```lua
local SharedArray = katsa.thread.SharedArray
local grid = SharedArray.new('uint8_t', width * height)   -- 0-based; grid.count; grid.data
brain:broadcast('grid', { handle = grid:getHandle(), type = 'uint8_t', count = grid.count })

-- worker
Actor.on('grid', function(data)
    SharedArray = require('source.katsa.thread.sharedArray')
    GRID = SharedArray.attach(data.handle, data.type, data.count)   -- no copy
end)
```

Блоки считаются по ссылкам (сборка мусора и `release()` отпускают их). Неявных блокировок нет:
позвольте потокам писать в непересекающиеся диапазоны или используйте атомарные операции над массивами `int32_t` (`add`, `load`, `store`,
`compareAndSet`) для счётчиков, флагов и билетных блокировок. Читайте блок, пока другой поток пишет
в него, только если можете смириться с частичными результатами.

## Пулы и низкоуровневый API

`source/engine/core/resources/pool.lua` (`ActorPool.new{ script, size, name, args, modules }`) — то, что использует
узел: `request`, `send`, `broadcast`, `on`, `update`, `getStats`, `destroy`. `katsa.thread.spawn` —
один воркер с `send`, `request`, `on`, `poll`, `stop`, `destroy`, `getState`, `getError`.
`katsa.thread.isSupported()` сообщает, доступны ли нативная библиотека и C API Lua.

## Загрузка изображений вне главного потока

```lua
local loader = require('source.engine.core.resources.imageLoader').new()   -- up to 4 workers
loader:load('assets/hero.png', function(ok, image) ... end)         -- image is a katsa.image ImageData
-- every frame: loader:update()
```

Файл читается в вызывающем потоке (архивы и папка сохранений работают); декодирование идёт на
воркере и возвращается через общую память. Загрузите ImageData в текстуру в колбэке.

`SoundLoader` (`source/engine/core/resources/soundLoader.lua`) делает то же для звуков: `load(path, cb)` возвращает
SoundData из `katsa.sound`. Это важнее всего для больших файлов WAV, которые декодируются по сэмплам
на Lua, и для длинных дорожек Ogg Vorbis.

## Нативный слой и платформы

`native/source/threads/` (pthreads / потоки Win32, условные переменные, атомарные операции; `threads.h` перечисляет
файлы и правила потокобезопасности) собирается в `libkatsa_threads.so` / `katsa_threads.dll` /
`libkatsa_threads.dylib` командой `tools/native/build.py <target> threads`.
Он не линкует Lua: при запуске процесс передаёт ему `luaL_newstate`, `lua_pcall` и несколько других
точек входа через `ffi.C`, поэтому **исполняемый файл хоста должен экспортировать C API Lua** (dev
`luajit` экспортирует; поставляемый хост линкует LuaJIT статически и экспортирует его через `-rdynamic` на Linux,
`-Wl,-export_dynamic` на macOS и `-Wl,--export-all-symbols` на Windows; `build.py` добавляет их). Там, где символов нет, `isSupported()`
возвращает false, а `spawn` выдаёт ясную ошибку; больше ничто в движке от этого не зависит.

Правила, сохраняющие скорость и безопасность: отправляйте **задания** (крупные сообщения), а не тысячи мелких;
воркер кооперативен, поэтому обработчик должен вернуться за разумное время, чтобы `stop` подействовал
(не отвечающий воркер отсоединяется и освобождается сам по завершении); никогда не трогайте узлы сцены из
воркера, считайте на простых данных и применяйте результат в колбэке главного потока.

После изменения `native/source/threads` запустите `sh validation/native/threadsStress.sh` на Linux: он
собирает стресс-тест с ThreadSanitizer и AddressSanitizer (сотни акторов уничтожаются в
случайные моменты) и должен сообщить `races=0` и отсутствие ошибок ASan.
