# katsa (root)

Корневая таблица: собственный API рантайма движка (графика, звук, физика, файловая система, ...). Модули загружаются лениво при первом обращении (`katsa.graphics`, `katsa.audio`, ...); тяжёлые подключаются только при первом касании. Здесь же помощники версии и аргументов.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.attachPlatform(platform)` | Связывает основные модули с платформенным бэкендом. |
| `katsa.errorhandler(message)` | Обработчик ошибок последней надежды: сообщает в stderr и завершается со статусом 1. Движок устанавливает более богатый. |
| `katsa.getVersion()` | Версия рантайма: major, minor, revision, codename. |
| `katsa.run()` | Главный цикл кадра по умолчанию (игры могут заменить katsa.run, как делает движок). |

## Колбэки игры

`katsa.run()` вызывает их, когда игра их определяет (присвойте функцию `katsa.<name>`). Собственный хост движка определяет `load`, `update`, `draw`, `resize`, `filedropped` и `quit` и пересылает их активной сцене; простой игровой скрипт может определить любой из них.

| Колбэк | Аргументы | Когда |
| --- | --- | --- |
| `katsa.load(arguments, rawArguments)` | game arguments, raw `arg` table | Один раз, перед первым кадром. |
| `katsa.update(dt)` | seconds since the last frame | Каждый кадр, перед рисованием. |
| `katsa.draw()` | — | Каждый кадр, пока окно активно. |
| `katsa.quit()` | Сцена может отказаться выходить, вернув true из своего метода `quit` (спрашивается верхняя сцена; спросите игрока в ней, например через katsa.window.showMessageBox). Окна, профиль и сцены освобождаются, только когда никто не отказывается. |
| `katsa.resize(width, height)` | new size in content units | Размер окна или содержимого изменился. |
| `katsa.focus(focused)` | boolean | Окно получило или потеряло фокус. |
| `katsa.visible(visible)` | boolean | Окно показано или скрыто (свёрнуто). |
| `katsa.lowmemory()` | — | ОС сообщает о нехватке памяти (мобильные). |
| `katsa.filedropped(path)` | file path | Файл брошен на окно. |
| `katsa.keypressed(key, scancode, isRepeat)` | key names | Клавиша нажата; повторы приходят, только пока `katsa.keyboard` их принимает. |
| `katsa.keyreleased(key, scancode)` | key names | Клавиша отпущена. |
| `katsa.textinput(text)` | UTF-8 text | Набранный текст. |
| `katsa.mousepressed(x, y, button, isTouch, clicks)` | content position, button index | Кнопка мыши нажата. |
| `katsa.mousereleased(x, y, button, isTouch, clicks)` | same | Кнопка мыши отпущена. |
| `katsa.mousemoved(x, y, dx, dy, isTouch)` | position and movement | Мышь двинулась. |
| `katsa.wheelmoved(dx, dy)` | wheel movement | Колесо повернулось. |
| `katsa.touchpressed(id, x, y, dx, dy, pressure)` | finger id, content position | Палец коснулся. |
| `katsa.touchmoved(id, x, y, dx, dy, pressure)` | same | Палец сдвинулся. |
| `katsa.touchreleased(id, x, y, dx, dy, pressure)` | same | Палец поднят. |
| `katsa.gamepadadded(id)` | gamepad id | Геймпад подключён. |
| `katsa.gamepadremoved(id)` | gamepad id | Геймпад отключён. |
| `katsa.gamepadpressed(id, button)` | gamepad id, button name | Кнопка геймпада нажата. |
| `katsa.gamepadreleased(id, button)` | same | Кнопка геймпада отпущена. |
| `katsa.gamepadaxis(id, axis, value)` | gamepad id, axis name, value | Ось геймпада сдвинулась. |

### katsa.handlers

`katsa.handlers[name](...)` — таблица, через которую цикл кадра доставляет каждое событие; он ищет `katsa[name]` и вызывает, когда оно есть. Замените запись, чтобы перехватить событие до того, как его увидит игра. События других окон приходят через `katsa.handlers.window(id, event)`.

### katsa.arg.parseGameArguments(argv)

Возвращает аргументы игры из `argv`: всё после пути игры (`katsa <game> --flag` даёт `--flag`) и всё после одиночного `--`. Параметры перед путём игры принадлежат рантайму.
