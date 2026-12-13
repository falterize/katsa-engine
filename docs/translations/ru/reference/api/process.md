# katsa.process

Дочерние процессы и каналы.

запускайте другую программу (обычно эту же игру как выделенный сервер) и следите за ней.  local child = katsa.process.spawn({ command = katsa.process.getLaunchCommand({ '--scene', 'myGame', '--server', '7777' }), console = true, -- Windows: потомок открывает собственное окно консоли log = 'server.log', -- POSIX: куда идёт его вывод, когда консоли нет }) if child then print(child:getPid(), child:isRunning()) end child:kill()  Поддерживается в Windows, Linux и macOS (через библиотеку C). У телефонов этого нет: там `katsa.process.isSupported()` возвращает false, а `spawn` — nil с причиной.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.process.attachConsole()` | Windows: гарантирует, что у этого процесса есть консоль и что print/io.read ею пользуются (GUI-сборка рантайма стартует без неё). Возвращает true, когда консоль доступна. |
| `katsa.process.getChannel()` | Канал, с которым запущена эта программа (`--channel name`, см. `openScene`), nil без него. Каждый раз тот же объект. |
| `katsa.process.getId()` | Возвращает идентификатор операционной системы запущенной программы. |
| `katsa.process.getLaunchCommand(extra)` | Командная строка, запускающая эту же игру снова с дополнительными игровыми аргументами `extra`. |
| `katsa.process.isAlive(pid)` | Жив ли ещё процесс с этим id (сервер использует это, чтобы следить за родителем). |
| `katsa.process.isSupported()` | Возвращает true в Windows, Linux и macOS, где можно запускать дочерние процессы; false на Android. |
| `katsa.process.openScene(source, options)` | Запускает ещё одну копию этой программы на сцене: `source` — id сцены, папка или архив, как для `--scene`. options: width, height, x, y, title, borderless (окно потомка, сырые пиксели), args (дополнительные игровые аргументы), channel (имя: потомок получает `--channel name`, а поле `channel` дескриптора — хост-конец канала сообщений, см. process/channel.lua), console и log (как для spawn). Возвращает дескриптор потомка либо nil и причину. Потомок — отдельная программа: у него с этой нет ничего общего (ни контекста OpenGL, ни памяти), и общается он с ней только через то, что доступно обоим, например katsa.net. |
| `katsa.process.setConsoleTitle(title)` | Только Windows: задаёт заголовок окна консоли и возвращает true; в других системах возвращает false. |
| `katsa.process.setLaunchBase(parts, hasGamePath)` | Вызывается один раз при старте с программой, запустившей этот процесс: исполняемый файл, скрипт запуска разработки (`luajit tools/dev/katsa.lua`) и путь источника игры. |
| `katsa.process.spawn(options)` | options: command (список строк), console (Windows: собственное окно консоли), log (POSIX: файл, принимающий вывод). Возвращает дескриптор потомка либо nil и причину. |

## Channel

| Функция | Описание |
| --- | --- |
| `channel:close()` | Закрывает его и освобождает ресурсы. |
| `channel:closeAll()` | Закрывает все открытые каналы. |
| `channel:on(name, handler)` | Вызывает `handler(...)` для каждого сообщения с именем `name`. Возвращает канал. |
| `channel:open(name, role)` | role: 'host' (начинает с чистых файлов) или 'child'. |
| `channel:poll()` | Читает то, что другая сторона добавила с прошлого вызова, и доставляет. Вызывается pollAll. |
| `channel:pollAll(dt)` | Опрашивает каждый открытый канал не чаще чем раз в POLL секунд. Вызывается из кадра загрузчиком. |
| `channel:send(name, ...)` | Отправляет сообщение другой стороне. |

## Child

| Функция | Описание |
| --- | --- |
| `child:getPid()` | Возвращает pid. |
| `child:isRunning()` | Возвращает boolean: идёт ли запись. |
| `child:kill()` | Сразу завершает потомка (сначала используйте команду завершения, если ему нужно сохраниться или попрощаться). |
