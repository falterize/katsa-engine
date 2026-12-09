# Платформенный слой katsa

`source/katsa` — платформенный слой движка. Движок обращается только к глобальному API `katsa.*`.

| Модуль | Папка | Содержимое |
| --- | --- | --- |
| `katsa.filesystem`, `data`, `timer`, `math`, `window`, `keyboard`, `mouse`, `event`, `system` | `core/` | Виртуальная файловая система поверх каталогов и архивов, хеширование/кодирование, часы, ввод |
| архивы | `core/files/archive.lua`, `core/compression/{inflate,sevenZip,lzma}.lua` | ZIP/`.katsa` (DEFLATE), TAR, 7z (без сжатия, LZMA, LZMA2) |
| `katsa.graphics` | `graphics/` | Состояние, преобразования, холсты, шейдеры, меши, шрифты, спрайтовые батчи; одна категория на файл |
| `katsa.audio`, `katsa.sound` | `audio/`, `sound.lua` | Источники, слушатель, эффекты; драйвер OpenAL с тихим запасным вариантом (`KATSA_AUDIO=null`) |
| `katsa.physics` | `physics/` | Привязки Box2D: мир, тело, фикстура, форма, соединение, контакт |
| платформа | `platform/` | Окно SDL2 и контекст GL, безголовый EGL для тестов и серверов |
| хост | `host/` | Запуск программы для `katsa game.katsa` и для слитых исполняемых файлов |

Заметки о платформе: LuaJIT не может выполнить FFI-обратный вызов из скомпилированного кода, поэтому методы
физики, входящие в нативный код, который может вызвать Lua обратно (`World:update`, уничтожение тел, фикстур и
соединений), исключены из JIT. Box2D собран с `NDEBUG`; вырожденные полигоны становятся единичным боксом Box2D
вместо аварийного завершения процесса.

## Цели

| Цель | API | Для чего |
| --- | --- | --- |
| `desktop` | OpenGL 3.3 core | Windows, Linux |
| `es` | OpenGL ES 3.0 | Android |

Обе цели проверяются запусками в стиле CI через Mesa llvmpipe: `luajit validation/tests/katsa/run.lua`.

## Безголовая платформа

`source.katsa.platform.headlessEgl` создаёт внеэкранный контекст EGL (бесповерхностный дисплей, без окна,
конфигурация не требуется) для выделенных серверов, тестов и инструментов.

```lua
local Headless = require('source.katsa.platform.headlessEgl')
local platform, reason = Headless.new('desktop') -- or 'es'
assert(platform, reason)
local address = platform:getProcAddress('glCreateShader')
platform:close()
```

Объект платформы предоставляет `target`, `getProcAddress(name)` и `close()`. Оконные бэкенды (GLFW на десктопе,
EGL на Android) реализуют те же три члена плюс презентацию и ввод.

## Запуск программ { #starting-programs }

`katsa.process` запускает другую программу и следит за ней; движок использует его, чтобы снова запустить игру как
выделенный сервер.

```lua
local child = katsa.process.spawn({
    command = katsa.process.getLaunchCommand({ '--scene', 'myGame', '--server', '7777' }),
    console = true, -- Windows: the child gets its own console window
    log = 'server.log', -- POSIX: file that receives its output
})
if child and child:isRunning() then child:kill() end
```

Чтобы открыть другую сцену в собственном окне, запустите её как программу:

```lua
local child = katsa.process.openScene('myTool', {
    width = 480, height = 270,      -- the child's window, raw pixels
    x = 100, y = 80,                -- optional position
    title = 'Tools', borderless = true,
    args = { '--connect', '127.0.0.1:7777' },   -- more game arguments, if any
})
if child then print(child:isRunning()); child:kill() end
```

`source` — id сцены, папка или архив, как для `--scene`. Дочерний процесс — отдельная программа: у неё своё окно,
менеджер сцен, меню отладки, часы и пауза, и ничего не разделяется с родителем (ни контекст OpenGL, ни память),
поэтому она не может обрушить родителя и работает на другом ядре. Общайтесь с ней через `katsa.net` или файл.
Параметры окна — обычные аргументы командной строки (`--window-size 480x270`, `--window-position 100,80`,
`--window-title Tools`, `--window-borderless`), которые понимает любая программа, запущенная через
`katsa <game>`. Недоступно на телефонах. Для окна, живущего внутри программы (общий контекст GL, закрывается
вместе с ней, остаётся выше главного окна), используйте `katsa.window.create` и `window:runScene`
([Windows](windows.md)).

`getLaunchCommand(extra)` — команда, запустившая этот процесс (исполняемый файл, dev-скрипт запуска, путь
игры) плюс аргументы `extra`. `katsa.process.isSupported()` ложно на телефонах. Windows использует
`CreateProcessW`, Linux и macOS — `posix_spawnp`, оба через ffi. `katsa.process.attachConsole()` даёт консоль
рантайму, собранному без неё (`KATSA_GUI`). Пути Windows в песочнице Linux не тестируются.

## Трансляция шейдеров

`source.katsa.graphics.shader.shaderTranslator.translate(source, { target = 'desktop' | 'es', renderTargets = n })`
превращает шейдер диалекта шейдеров в отдельные вершинный и пиксельный GLSL:

* Один исходник содержит обе стадии за `#ifdef STAGE_VERTEX` / `#ifdef STAGE_PIXEL`, как в katsa. Пользовательский код уходит в стадию, чью точку входа (`vec4 position(...)`, `vec4 effect(...)`) он определяет; другая стадия использует стандартную.
* Поддерживаются `varying`, `attribute`, `extern`, `Image`, `ArrayImage`, `CubeImage`, `VolumeImage`, `Texel` и `number`. `#pragma language glsl1` дополнительно отображает `texture2D`/`texture3D`/`textureCube`.
* Встроенные: `VertexPosition`, `VertexTexCoord`, `VertexColor` (локации 0..2), `TransformMatrix`, `ProjectionMatrix`, `TransformProjectionMatrix`, `NormalMatrix`, `ConstantColor`, `katsa_ScreenSize`, `katsa_PixelCoord`, `katsa_PointSize`, `katsa_VertexID`, `katsa_InstanceID`.
* Пользовательские объявления `attribute` получают явные локации начиная с 3 в порядке объявления; результат несёт `attributes[name] = { location, type }` и `attributeOrder`, поэтому раскладка вершин никогда не зависит от запросов к драйверу.
* На `es` каждая стадия объявляет умолчания `highp`, что избегает несовпадений точности вершинной/пиксельной стадий на драйверах GLES. Это заменяет прежнее исправление шейдеров для Android.
* `katsa_Canvases[]` (множественные цели рендера) объявляет `renderTargets` выходов (по умолчанию 4).
* Ошибки возвращают `nil, message`; ошибки компиляции драйвера сообщаются через `glShaderCheck`.

Не транслируется: гамма-коррекция цветов вершин (цветовое пространство решит оконный бэкенд) и сырой стиль
`void position()` / `void effect()`.

## Проверка

`validation/tests/katsa/run.lua` выполняет 109 проверок: модульные тесты транслятора, а также каждый шейдер
проекта, скомпилированный и слинкованный на обеих целях (подключаемые библиотеки и хуки материалов исключены).
Пятьдесят один вариант шейдера, созданный движком во время `katsa . --test`, также был скомпилирован один раз на
обеих целях без ошибок.

## katsa.mouse

API указателя (единицы окна, те же, что у `getPosition`):

| Вызов | Значение |
| --- | --- |
| `getPosition()`, `getX()`, `getY()` | Позиция указателя |
| `setPosition(x, y)`, `setX(x)`, `setY(y)` | Переместить указатель (нужен фокус указателя) |
| `getRealPosition()`, `getScreenPosition()` | Где на самом деле указатель системы: в единицах окна от угла этого окна (отрицательные или за пределами размера, пока снаружи), а на рабочем столе — в сырых пикселях. `getPosition` — лишь то, что окно видело в последний раз, и это устаревает, если указатель был вне окна или окно потеряло фокус |
| `isDown(button, ...)` | Состояние кнопки, 1 левая, 2 правая, 3 средняя |
| `move(x, y)`, `press(button, x, y)`, `release(button, x, y)`, `click(x, y, button)` | Программный ввод, см. ниже |
| `setRelativeMode(on)`, `getRelativeMode()` | Захваченный указатель; `mousemoved` несёт `dx, dy` |
| `setVisible(on)`, `isVisible()` | Видимость курсора (действительно запрашивается) |
| `setGrabbed(on)`, `isGrabbed()` | Удерживать указатель в окне |
| `getSystemCursor(name)`, `setCursor(cursor)`, `getCursor()` | Системные курсоры: `arrow ibeam wait crosshair waitarrow sizenwse sizenesw sizewe sizens sizeall no hand`; `setCursor(nil)` восстанавливает стрелку |

Обратные вызовы `mousepressed`, `mousereleased`, `mousemoved(x, y, dx, dy, istouch)` и `wheelmoved` несут
единицы окна. Пользовательские курсоры-изображения (`newCursor`) пока не реализованы.

## Программный ввод

Код может нажимать клавиши и кликать мышью так, как это сделал бы пользователь. Вызовы ставят в очередь те же
события, что и настоящее устройство (`keypressed`, `keyreleased`, `mousemoved`, `mousepressed`,
`mousereleased`), и обновляют состояние, которое читает `isDown`, так что игра не отличит разницу. Они работают
одинаково на каждой платформе и не требуют разрешений ОС.

| Вызов | Значение |
| --- | --- |
| `katsa.keyboard.press(key)` / `release(key)` | Удерживать / отпустить клавишу (`'space'`, `'return'`, `'a'`...) |
| `katsa.keyboard.tap(key)` | Нажать сейчас, отпустить в начале следующего кадра |
| `katsa.mouse.move(x, y)` | Переместить указатель в точку (он действительно туда перемещается) и поставить в очередь `mousemoved` |
| `katsa.mouse.press(button, x, y)` / `release(button, x, y)` | Кнопка 1 левая, 2 правая, 3 средняя; точка необязательна (по умолчанию: где находится указатель) |
| `katsa.mouse.click(x, y, button)` | Переместить, нажать сейчас, отпустить в следующем кадре (кнопка по умолчанию 1) |
| `katsa.event.defer(fn)` | Выполнить `fn` в начале обработки событий следующего кадра |

Точки — в единицах окна, как у `getPosition`. Указатель перемещает операционная система, которая может поставить
его не туда, куда просили (масштабирование дисплея, рамки окон); `move` проверяет через `getRealPosition` и один
раз пишет предупреждение с обеими точками, если расхождение больше 2 единиц. Чтобы кликнуть узел UI, цельтесь в
его середину:

```lua
local x, y = button:getPixelPosition()
local width, height = button:getPixelSize()
katsa.mouse.click(x + width / 2, y + height / 2)   -- the button gets a real press at its own position

katsa.keyboard.tap('escape')                       -- the same path as pressing Escape
```

Клик попадает в то, что находится в этой точке, поэтому промах ничего не нажимает. Сцена `appShowcase`
использует это: её указатель подводится к кнопке закрытия и кликает, а приложение закрывается через собственный
обработчик кнопки.
