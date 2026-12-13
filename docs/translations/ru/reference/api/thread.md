# katsa.thread

Потоки, общие массивы и рабочие акторы.

Потоки ОС, каждый из которых запускает собственное состояние Lua («акторы»), плюс общая память.  Потоки обмениваются только сериализованными сообщениями и общими блоками; ни одно значение Lua не разделяется. На этом модуле построены узел `Actor` движка (source/engine/nodes/core/actor.lua) и `ActorPool`.  local worker = katsa.thread.spawn({ script = 'return ...source...', name = 'pathing' }) worker:on('done', function(data) ... end) worker:request('solve', { n = 1e6 }, function(ok, result) ... end) -- каждый кадр: worker:poll()  Рабочий скрипт получает глобальный `Actor` (см. worker.lua). Когда нативная библиотека или C API Lua недоступны, `katsa.thread.isSupported()` возвращает false, а `spawn` выбрасывает понятную ошибку.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.thread.destroy()` | Останавливает и освобождает поток. Рабочий, застрявший в долгом вычислении, отсоединяется и освобождается сам, когда закончит; здесь ничто не блокируется. |
| `katsa.thread.getCpuCount()` | Возвращает число логических ядер процессора. |
| `katsa.thread.getError()` | Возвращает сообщение об ошибке упавшего рабочего или nil. |
| `katsa.thread.getPending(inbox)` | Сообщения, ожидающие рабочего, и (inbox = false) ожидающие эту сторону. |
| `katsa.thread.getState()` | Возвращает состояние рабочего: 'starting', 'running', 'finished', 'failed' или 'destroyed'. |
| `katsa.thread.isAlive()` | Возвращает true, пока рабочий не завершился. |
| `katsa.thread.isSupported()` | Возвращает true, когда рабочие потоки доступны на этой платформе. |
| `katsa.thread.on(topic, handler)` | Обработчик сообщений, которые рабочий шлёт через Actor.send(topic, data). |
| `katsa.thread.poll(limit)` | Доставляет до `limit` (по умолчанию 64) ожидающих сообщений и ответов в вызывающем потоке, затем один раз сообщает об ошибке рабочего через `onError(message)`. Возвращает число доставленных. |
| `katsa.thread.request(topic, data, callback)` | Спрашивает обработчик рабочего для `topic`; callback(ok, result) выполняется из poll(). |
| `katsa.thread.send(topic, data)` | Отправить и забыть: обработчики, зарегистрированные через Actor.on(topic), получают `data` в рабочем. |
| `katsa.thread.spawn(options)` | options: script (исходный текст Lua, обязателен), name, scriptName (имя чанка для ошибок), args (простая таблица, передаваемая скрипту), modules ({ moduleName = sourceText }: предзагружаются, чтобы рабочий мог их require, в том числе из архивов). |
| `katsa.thread.stop(joinMs)` | Просит рабочего завершиться (Actor.stopped() становится true); ждёт до joinMs. |

## Actor

| Функция | Описание |
| --- | --- |
| `actor:on(topic, handler)` | Регистрирует обработчик. |
| `actor:poll(timeoutMs)` | Ждёт до таймаута следующего сообщения. |
| `actor:run()` | Запускает главный цикл. |
| `actor:send(topic, data)` | Отправляет значение. |
| `actor:sleep(milliseconds)` | Приостанавливает рабочего на несколько миллисекунд. |
| `actor:stopped()` | Возвращает, попросили ли рабочего остановиться. |

## SharedArray

| Функция | Описание |
| --- | --- |
| `sharedArray:add(index, amount)` | Добавляет запись. |
| `sharedArray:adopt(handle, ctype, count)` | Принимает блок, ссылка на который передана через giveAway() (дополнительная ссылка не добавляется). |
| `sharedArray:attach(handle, ctype, count)` | Открывает блок, которым поделился другой поток (число из getHandle()). |
| `sharedArray:compareAndSet(index, expected, desired)` | Атомарно задаёт элемент, когда он равен ожидаемому значению; возвращает, удалось ли. |
| `sharedArray:getByteSize()` | Возвращает размер в байтах. |
| `sharedArray:getHandle()` | Адрес блока как число, безопасное для отправки в сообщении. |
| `sharedArray:getReferences()` | Потоки, держащие блок. |
| `sharedArray:giveAway()` | Не даёт этому объекту освободить блок при сборке мусора и возвращает дескриптор: ссылка едет вместе с числом, чтобы принимающая сторона приняла её через adopt(). |
| `sharedArray:load(index)` | Атомарные операции над слотом `index` (с 0) массива int32_t. |
| `sharedArray:new(ctype, count)` | Заполненный нулями массив из `count` элементов C-типа `ctype` ('double', 'int32_t', 'uint8_t', ...). |
| `sharedArray:release()` | Освобождает нативные ресурсы объекта сейчас, не дожидаясь сборки мусора. |
| `sharedArray:store(index, value)` | Сохраняет значение по индексу. |
