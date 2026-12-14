# Windows: прозрачность и дополнительные окна ОС

## Прозрачное главное окно

У фреймбуфера всегда есть альфа назначения (задайте `transparent = false` в первых флагах окна, чтобы её
убрать). Включайте прозрачность в любой момент и очищайте кадр с альфой 0:

```lua
katsa.window.setTransparent(true)               -- Windows: DWM blends with the desktop
katsa.window.setBorderless(true)                -- overlay look, no title bar
katsa.window.setAlwaysOnTop(true)
katsa.window.setOpacity(0.8)                    -- the whole window, 0..1, independent of the above
-- in a scene: scene.clearColor = { 0, 0, 0, 0 } on a camera-free scene, or
-- katsa.graphics.setBackgroundColor(0, 0, 0, 0) in a plain katsa program
```

`setTransparent` — это приём GLFW на Windows (`DwmEnableBlurBehindWindow` с пустой областью размытия); на macOS
и в композиторах Linux альфа фреймбуфера работает без помощи. Нужен композитор, и проверить это в песочнице
разработки нельзя: подтвердите на целевой системе. Если ничего не видно, `setOpacity` (всё окно) работает всегда.

## Размер, рамки, полный экран (имена из DisplayServer в Godot)

| Вызов | Значение |
| --- | --- |
| `setSize(w, h)`, `getSize()` | Размер окна в **пикселях** |
| `getMinimumSize()`, `setMode(w, h, { minwidth, minheight })` | Минимальный размер |
| `setBorderless(b)`, `isBorderless()` | Скрыть / показать заголовок и рамку |
| `setResizable(b)`, `isResizable()` | Изменение размера пользователем |
| `setFullscreen(false / true / 'exclusive')`, `isFullscreen()`, `getFullscreen()` (false / 'desktop' / 'exclusive'), `toggleFullscreen()` | Полный экран |
| `setAlwaysOnTop(b)`, `center()`, `setPosition(x, y)`, `getPosition()` | Размещение |
| `setBounds(x, y, w, h)`, `getBounds()` | Позиция и размер одной операцией. Используйте вместо `setPosition` + `setSize`, когда оба меняются каждый кадр: на Windows каждый из этих вызовов заново применяет порядок по z и оставляет окно между ними наполовину изменённым, что мерцает и заставляет кнопку панели задач появляться и пропадать |

**F11** (и Alt+Enter) переключает полный экран в каждой сцене; уберите проверку в
`source/engine/scenes/startup/bootstrap.lua` (`katsa.keypressed`), чтобы отключить, или вызывайте
`katsa.window.toggleFullscreen()` из собственного обработчика клавиш.

Пока пользователь удерживает заголовок или край, Windows и macOS останавливают обычный цикл кадров. Теперь
движок продолжает обновляться и рисовать из наблюдателя событий SDL в это время (не чаще одного кадра за 8 мс и
только пока работает цикл ОС), так что игра не замирает. Дополнительные окна, созданные через
`window:draw`, в этих кадрах тоже перерисовываются.

## Один вид окна

Главное окно и каждое окно, созданное через `katsa.window.create`, — объекты одного вида:
`katsa.window.get('main')` и `katsa.window.get(id)` имеют одинаковые методы, так что ничто из доступного окну не
зарезервировано за главным. Функция `katsa.window`, относящаяся к одному окну (`setBounds`, `setTitle`,
`setIcon`, `setFullscreen`, `hasFocus`, `showMessageBox`, `fileDialogShow`, `requestAttention`, `minimize`,
`focus`, `setOwned`, `setVisible`...), автоматически становится методом каждого окна; простой вызов действует на
**текущее** окно.

- `katsa.window.current()` — окно, на которое направлены вызовы: по умолчанию главное, а во время обработки событий окна, его сцены или `window:call(fn)` / `katsa.window.with(id, fn)` — это окно. Поэтому сцена в другом окне вызывает `katsa.window.setTitle(...)` и имеет в виду собственное окно.
- `window:runScene(source, options)` запускает сцену в любом окне, включая главное (там она переключает сцену программы). Возвращает хост окна (`getScene()`, `isOpen()`, `close()`, `handle(name, ...)`); позже `window:getHost()` возвращает его снова.
- События каждого окна доходят до его сцен через одну таблицу (`source/engine/scenes/startup/windowHost.lua`): указатель, касания, колесо, клавиатура (F11 и Alt+Enter переключают полный экран этого окна), текст, изменение размера, фокус, видимость, брошенные файлы и запросы закрытия. События контроллеров идут окну, у которого фокус.
- Закрытие окна — это запрос: `quit` сцены может вернуть `true`, чтобы отказать, точно как для главного окна. `mainWindow:close()` завершает программу.
- Реальные различия остаются только там, где они есть у системы: одно окно ждёт вертикальной синхронизации (остальные показываются сразу), а у телефона одно окно.

## Дополнительные окна

```lua
local window = katsa.window.create(260, 170, { title = 'Tool', x = 100, y = 100, alwaysontop = true })
window:setPosition(300, 200)
window:draw(function()
    katsa.graphics.clear(0.1, 0.1, 0.15, 1)
    katsa.graphics.print('Hello', 10, 10)
end)
if window:isCloseRequested() then window:close() end
```

По умолчанию новое окно **принадлежит главному**: оно остаётся над ним и сворачивается вместе с ним, но не
борется с другими окнами за верх порядка по z (несколько перекрывающихся окон `alwaysontop` мерцают друг над
другом). Передайте `alwaysontop = true` для окна поверх всех или `owner = false` для полностью независимого.
Каждое окно разделяет с главным контекст OpenGL (поэтому текстуры, холсты и шейдеры работают везде) и формат
пикселей. `window:draw(fn)` делает окно текущим, выполняет `fn`, показывает его и возвращается к главному окну;
состояние графики сохраняется и восстанавливается, а ошибка внутри `fn` пробрасывается заново после
восстановления главного окна. Вызывайте из `update` или `draw` главной сцены, но никогда при активном Canvas.
Дополнительные окна показываются без ожидания вертикальной синхронизации; темп кадра задаёт главный цикл.

**Стоимость.** Перемещение, изменение размера и показ окна ОС на Windows занимают несколько миллисекунд.
Обновляйте несколько окон по очереди (одно за кадр, по кругу, как делает `windowsLab`), пропускайте
`setPosition`, когда позиция не изменилась, и предпочитайте `runScene` ниже, который уже ограничивает себя
`fps` кадрами в секунду.

| Вызов | Значение |
| --- | --- |
| `katsa.window.create(w, h, flags)` | флаги: `id title x y resizable borderless alwaysontop owner hidden opacity fullscreen minwidth minheight` |
| `katsa.window.get(id)`, `katsa.window.getIds()`, `window:getId()`, `katsa.window.with(id, fn)` | Окна по id (ниже) |
| `setBounds(x, y, w, h)`, `getBounds()` | Позиция и размер одной операцией, как у главного окна |
| `window:draw(fn)` | Нарисовать в окно и показать |
| `setPosition(x, y)`, `getPosition()`, `center()` | Позиция в пикселях рабочего стола |
| `setSize(w, h)`, `getSize()`, `setMinimumSize`, `getMinimumSize` | Размер в пикселях |
| `setBorderless(b)`, `isBorderless()` | Заголовок и рамка |
| `setResizable(b)`, `isResizable()` | Изменение размера пользователем |
| `setFullscreen(false/true/'exclusive')`, `isFullscreen()`, `getFullscreen()`, `toggleFullscreen()` | Полный экран для каждого окна |
| `setAlwaysOnTop(b)`, `minimize()`, `maximize()`, `restore()`, `focus()`, `isFocused()`, `getDisplay()` | Состояние окна |
| `setTitle`, `setOpacity`, `getOpacity`, `setVisible` | Свойства окна |
| `setListener(fn)` | `fn(name, ...)` получает события этого окна под именами обратных вызовов katsa (`close`, `focus`, `visible`, `resize`, `mousemoved`, `mousepressed`, `touchpressed`, `wheelmoved`, `keypressed`, `textinput`, `filedropped`...), причём платформа направлена на него |
| `isCloseRequested()`, `close()`, `isOpen()` | Кнопка закрытия только запрашивает; вызовите `close()` |
| `window:runScene(source, options)`, `window:getHost()` | Целая сцена в окне (ниже); есть у каждого окна |

Геометрия рабочего стола для размещения окон где угодно на экране: `katsa.window.getDesktopSize()`,
`getDisplayCount()` и `getDisplayBounds(index)` (x, y, width, height). Окна можно изменять в размере и
перемещать в любой момент; программа, имитирующая всплывающее окно или «вирус», которое следует за игроком,
прыгает по рабочему столу или растёт, может просто вызывать `setPosition` / `setSize` каждый кадр (см. заметку о
стоимости выше).

## Сцена в отдельной программе

`katsa.process.openScene(source, { width, height, x, y, title, borderless })` запускает ещё одну копию программы
на сцене (см. [Запуск программ](platform.md#starting-programs)). Выбирайте это, когда второе окно — инструмент
или отдельная игра: оно ничего не разделяет с главной программой, поэтому не может её замедлить или обрушить.
Выбирайте `window:runScene`, когда сцена должна жить внутри программы (общий контекст GL и ресурсы, окно
закрывается вместе с главным, остаётся над ним).

## Окна по id

Дайте окну `id` (строку, число или любое другое значение) и управляйте им откуда угодно, не храня объект:

```lua
katsa.window.create(260, 170, { id = 'tools', title = 'Tools' })
katsa.window.create(180, 120, { id = 7 })

katsa.window.get('tools'):setBounds(300, 200, 260, 170)   -- move and resize in one call
katsa.window.get(7):setTitle('Seven')
katsa.window.get('main'):setBounds(0, 0, 1280, 720)       -- the main window answers the same calls
local x, y, w, h = katsa.window.get():getBounds()          -- no id is the main window
```

Изменяющие вызовы возвращают окно, поэтому их можно цеплять, а геттер может завершить цепочку:

```lua
print(katsa.window.get('tools')
    :setBounds(300, 200, 260, 170)
    :setTitle('Seven')
    :getBounds())          --> 300  200  260  170
```

Это верно для каждого метода `set...`, `center`, `minimize`, `maximize`, `restore` и `focus` — у
дополнительных окон и у `get('main')`. Метод, сообщающий результат (`setFullscreen`, `setAlwaysOnTop`,
`setOwned`), возвращает сначала окно, вторым результат.

Чтобы поработать с одним окном какое-то время, не повторяя `get`, направьте простые вызовы `katsa.window.*` на
него на время функции:

```lua
katsa.window.with('tools', function()
    katsa.window.setBounds(300, 200, 260, 170)
    katsa.window.setTitle('Tools')
end)
```

Потом вызовы направляются обратно (в том числе когда `fn` падает), так что код движка, ожидающий главное окно,
никогда не видит переключения. То же направление уже происходит внутри `window:draw(fn)` и в сцене, работающей в
собственном окне.

`get` возвращает nil для неизвестного или закрытого id; уже занятый id `create` отвергает (возвращает nil и
сообщение), а `'main'` — id главного окна. Закрытое окно освобождает свой id. `katsa.window.getIds()`
перечисляет открытые, `'main'` первым. `setBounds` ничего не отправляет системе, если прямоугольник уже текущий.

## Сцена в собственном окне

```lua
local window = katsa.window.create(640, 400, { title = 'Mini game', resizable = true })
local second = window:runScene('platformer', { fps = 60 })
-- second:getScene(), second:isOpen(), second:close()
```

`runScene` даёт окну собственные менеджер сцен, мир, рендерер, UI и ввод, так что полноценная вторая сцена
(любой id сцены, папка или пакет, работающие как главная сцена) идёт рядом с главной: работает каждый тип узла,
события указателя, касаний, колеса, клавиатуры, текста и контроллеров этого окна доходят до сцены точно как в
главном окне, при изменении размера окна сцена подгоняется, ей сообщают о потере фокуса или скрытии окна, а
закрытие окна (или `second:close()`) освобождает сцену. Параметры: `fps` (потолок обновления, по умолчанию 60),
`clearColor`, `onClose(host)` (верните `false`, чтобы окно осталось открытым, когда пользователь нажал его
кнопку закрытия; собственный `quit` сцены тоже может отказать). Все сцены разделяют контекст GL, поэтому ресурсы
загружаются один раз на менеджер сцен, но текстуры и шейдеры совместимы. Закрытие окна главной сцены завершает
приложение и закрывает все оконные сцены.

Пример сцены `windowsLab` летает тремя окнами вокруг главного (`T` переключает непрозрачность главного окна,
`B` — заголовок, `R` изменяет размер окон, `M` открывает мини-игру в окне, `Space` ставит на паузу).

## Общение между окнами, родители, модальные окна

```lua
local tools = katsa.window.create(300, 400, { id = 'tools', title = 'Tools', parent = 'main', modal = false })
tools:on('color', function(r, g, b) print('picked', r, g, b) end) -- runs inside `tools`
katsa.window.get('main'):send('color', 1, 0, 0)  -- queued, delivered at the start of the next update
katsa.window.broadcast('theme', 'dark')           -- every window's handlers
```

- **Сообщения** (`window:send(name, ...)`, `window:on(name, fn)`, `katsa.window.broadcast(name, ...)`): ставятся в очередь для каждого окна и доставляются из `katsa.update` (`katsa.window.flushMessages()`) по порядку, при этом `katsa.window.current()` направлен на получателя. Сообщение, которое никто не слушает, отбрасывается. Обработчики получают простые значения Lua; ничего не копируется, поэтому отправляйте небольшие значения или таблицы, которыми владеете.
- **Родитель и дети**: `create(..., { parent = idOrWindow })`, `window:setParent(window)`, `getParent()`, `getChildren()`. Окно без родителя принадлежит главному. Закрытие родителя закрывает его детей; окно не может взять собственного потомка в родители.
- **Модальное**: `{ modal = true }` или `window:setModal(true)` блокирует ввод родителя (и других его предков), пока модальное окно не закроется. `isBlocked()` сообщает; заблокированные окна по-прежнему рисуются и обновляются, они лишь перестают получать события указателя, клавиатуры, касаний и текста.
- **quitOnClose**: `{ quitonclose = true }` / `setQuitOnClose(true)` завершает программу, когда это окно закрывается (запрос закрытия всё равно проходит через вето `quit` сцены). У `main` включено по умолчанию и там может быть выключено: тогда закрытие главного окна лишь скрывает его, а программа завершается, когда закрывается окно с этим флагом или уходит последнее видимое окно. `setQuitOnClose(nil)` восстанавливает умолчание.
- `katsa.window.getCapabilities()` сообщает `multipleWindows`, `positioning`, `alwaysOnTop`, `transparency` и `videoDriver` (false на телефонах или Wayland, где система этого не умеет). `window:moveToDisplay(index)` переносит окно на другой дисплей по центру.
- `katsa.scene.open(source, { width, height, title, id, parent, modal })` создаёт окно и запускает в нём сцену одним вызовом (второе имя для `create` + `runScene`).
- **Ошибки сцены**: сцена, упавшая в другом окне, оставляет окно открытым с отчётом (Ctrl+C или щелчок копирует его; закройте окно, чтобы убрать). Передайте в `runScene` `onError = function(host, message) return false end`, чтобы вместо этого закрыть его. Сцена, отвечающая `canReuseWindowFrame()` true, не перерисовывается, пока окно не изменится.

## Узел Window

`Window` (`source/engine/nodes/core/windowNode.lua`) — окно ОС как узел, для сцен, которые создают свои окна в дереве сцены и инспекторе, а не вызывают `katsa.window.create` из кода.

```lua
local tools = world:create('Window', { title = 'Tools', width = 320, height = 480, scene = 'toolsPanel', parentWindow = main })
tools.closed:connect(function() print('tools closed') end)
tools.title = 'Tools (2)'          -- applied on the next update
tools.open = false                 -- closes the window; true opens it again
```

| Свойство | Значение |
| --- | --- |
| `open` | Окно существует, пока это true; закрытие через заголовок выключает его. |
| `enabled` | Как у элементов UI: выключено **замораживает** окно. Его сцена не обновляется и не рисуется и не получает ввод, оно хранит последний кадр и ничего не стоит (запрос закрытия всё ещё работает). |
| `visible` | Выключено **скрывает** окно; его сцена продолжает работать (и не рисуется, пока скрыто). |
| `title`, `width`, `height` | Текст заголовка; размер клиентской области в единицах окна (следует за окном, когда игрок меняет его размер). |
| `centered`, `x`, `y`, `display` | Размещение: середина дисплея либо `x`/`y` в пикселях рабочего стола (показываются только когда не по центру); какой дисплей. |
| `resizable`, `borderless`, `alwaysOnTop`, `fullscreen`, `opacity`, `minWidth`, `minHeight`, `visible` | Соответствующие настройки окна. |
| `parentWindow` (узел `Window`), `modal`, `quitOnClose` | Вложенность окон, как в оконной системе. |
| `windowId` | Id для `katsa.window.get(id)` и сообщений; пусто = имя узла (дубликат имени id не получает). |
| `contentWidth`, `contentHeight`, `contentMode`, `contentAspect`, `contentScaleMode`, `contentFactor`, `contentFilter`, `contentLayoutScale`, `contentDisplayScale` | Масштабирование содержимого (ниже). |
| `uiScale` | Дополнительный масштаб UI внутри окна поверх масштаба дисплея, на котором оно находится (каждое окно следует своему дисплею, в том числе после переноса на другой). |
| `scene`, `fps`, `console` | Id сцены или пакет для запуска в окне (смена переоткрывает окно), максимум кадров в секунду, которые рисует окно, системная консоль для него. |
| `clearColor` | Фон окна без `scene`. |
| `focused` (только чтение) | Есть ли у окна фокус ввода. |

Сигналы: `opened(window)`, `closed`, `resized(w, h)`, `focusChanged`, `visibilityChanged`, `closeRequested` (когда подключён, кнопка закрытия лишь вызывает его; задайте `open = false`, чтобы закрыть), `draw(window)` для окна без `scene` (окно — цель рендера: используйте `katsa.graphics`) и каждое событие окна под именем обратного вызова katsa (`mousepressed`, `keypressed`, `textinput`, ...). Методы: `getWindow()` (объект `katsa.window`, nil пока закрыто), `getHost()` (хост сцены).

**Зачем узел.** Окно тогда ведёт себя как всё остальное в сцене: его создают один раз в файле сцены, и его свойства с подсказками видны в инспекторе; оно создаётся и закрывается вместе со сценой (уничтожение узла закрывает окно и его сцену, так что при переключении или освобождении сцены не остаётся забытых окон); его свойствами можно управлять скриптами или анимацией, и они читаются обратно, когда игрок что-то меняет (размер, закрытие), так что сказанное узлом — это то, чем является окно; вложенная ссылка `parentWindow` — обычная ссылка на узел, которую редактор проверяет и разрешает; а несколько окон — это несколько соседних узлов с обычными именами и клонами, а не id в скрипте. Рабочий API (`katsa.window`, `runScene`, `katsa.scene.open`) остаётся способом для окон из кода; узел управляет теми же вызовами, так что их можно смешивать. Свойства применяются из update узла, поэтому узел в мире, который не обновляется, не откроет окна. Код тоже может менять окно (вызовы `katsa.window`, перемещение или изменение размера игроком): узел читает эти изменения обратно, так что сказанное им — это то, чем является окно.

### UI внутри окна

У узла Window без `scene` есть собственный UI, поэтому окно можно собрать из виджетов в дереве сцены, без отдельной сцены:

```lua
local tools = world:create('Window', { title = 'Tools', width = 260, height = 320 })
local panel = world:create('Frame', { size = { 1, 0, 1, 0 }, backgroundColor = { 0.1, 0.12, 0.16 } }, tools)
local button = world:create('Frame', { position = { 0, 12, 0, 12 }, size = { 0, 120, 0, 36 } }, panel)
button.click:connect(function() print('clicked in the Tools window') end)
```

- Узел владеет дочерним `World2D` с именем `UI` (`tools.ui`, его `content` — группа HUD). Виджеты, созданные с **узлом в качестве родителя**, попадают в него (`world:create(widget, props, tools)` работает как `world:create(widget, props, tools.ui.content)`), поэтому в Explorer они находятся под окном: `Window > UI > HUD > ...`.
- UI рисуется только в это окно (никогда в главное), в масштабе 1 с размером окна в качестве размера раскладки. Он перерисовывается только при изменениях (или когда подключён сигнал `draw`), так что простаивающее окно ничего не стоит на рисовании.
- Указатель, касания, колесо и ввод текста доходят до виджетов как в UI сцены (нажатие захватывает до отпускания, scroll-фреймы берут перетаскивание, наведение входит и выходит, фокус TextBox работает). Модальное окно выше блокирует ввод, как для любого окна.
- `enabled = false` замораживает UI вместе с окном (не обновляется, не рисуется, нет ввода); `visible = false` скрывает его.
- У узла с `scene` UI нет: окно заполняет сцена.

### Окна в Explorer

Explorer рабочей области показывает окна над сценой, вложенными по родительскому окну, так что главное окно ничем не отличается от остальных:

```
▾ Main window          Window
  ▾ windowsLab         Scene
    ▾ Root ...
  ▾ Tools              Window
    ▾ toolsPanel       Scene
    ▾ Color picker     Window   (child of Tools)
      ▾ picker         Scene
```

Строки — лишь представление, собранное из реестра окон (`editor/tree/windowRows.lua`; строка окна — это узел Window, созданный `Window.view(window)`, который показывает и редактирует существующее окно и никогда не открывает и не закрывает его). Выбор окна открывает свойства узла Window; у главного окна скрыты `open`, `enabled`, `parentWindow`, `modal` и настройки сцены. Окно, созданное узлом Window в мире, появляется в этом дереве один раз, под своим родителем.

## Сообщения между программами

```lua
-- host
local child = katsa.process.openScene('viewer', { channel = 'viewer' })
child.channel:on('ready', function() child.channel:send('load', 'level1.xml') end)
-- child (the started program)
local channel = katsa.process.getChannel()
channel:on('load', function(path) openLevel(path) end)
channel:send('ready')
```

`send(name, ...)` принимает числа, строки, булевы значения и простые таблицы; обработчики `on(name, fn)` выполняются из `katsa.update` (с запозданием не более 50 мс). Нужна лишь папка сохранений (строки JSON в `ipc/<name>.host` и `.child`), поэтому работает одинаково на Windows, Linux и macOS и переживает более поздний запуск другой стороны. Сообщения между окнами внутри одной программы используют `window:send/on`.

## Одна консоль на окно

При `console = true` в `conf.lua` проекта (или сцены) каждое окно, в котором идёт сцена, получает собственную системную консоль: терминал с заголовком `Console - <window title>` (PowerShell на Windows, эмулятор терминала на Linux), который следит только за журналом этого окна и закрывается вместе с ним. Главное окно использует консоль процесса (движок просит её у Windows, если программа запущена без неё). Записи журнала помнят своё окно (`entry.window`); консоль F1 внутри окна показывает только записи этого окна, с кнопкой `Window` / `All win.` для переключения. Телефоны, тесты, дымовые запуски и `--server` их никогда не открывают. Код: `source/engine/debug/console/windowConsole.lua`.

## Окна сообщений и блокировка выхода

```lua
katsa.window.showMessageBox('Saved', 'The level was saved.')                  -- info, returns true
katsa.window.showMessageBox('Oops', 'Disk is full.', 'error')
local choice = katsa.window.showMessageBox('Quit', 'Save before leaving?',
    { 'Save', 'Discard', 'Cancel' }, 'warning', true, 1, 3)                    -- 1, 2 or 3 (nil if closed)
```

`type` — `'info'` (по умолчанию), `'warning'` или `'error'`; `attach` (по умолчанию true) привязывает окно к главному; `enter` и `escape` — индексы кнопок, которые нажимают Return и Escape. Пока окно открыто, программа ждёт, и это ожидание не считается кадром.

Чтобы не дать программе закрыться (кнопка закрытия, `katsa.event.quit()`), верните `true` из `quit` сцены:

```lua
function scene:quit()
    local choice = katsa.window.showMessageBox('Quit', 'Really leave?', { 'Yes', 'No' }, 'warning', true, 2, 2)
    return choice ~= 1 -- true keeps the program running
end
```

Пока сцена отказывает, ничего не освобождается. Спрашивают только верхнюю сцену.

## Файловые диалоги, запросы текста, внимание, уведомления

Имена и параметры следуют DisplayServer из Godot; индексы начинаются с 1, как в остальном Lua. Все вызовы ждут игрока.

```lua
-- Godot: file_dialog_show. Modes: 'openFile', 'openFiles', 'openDir', 'openAny' (a file here), 'saveFile'.
katsa.window.fileDialogShow('Open image', '', '', false, 'openFiles', { '*.png, *.jpg ; Images' },
    function(ok, paths, filterIndex) if ok then print(paths[1]) end end)

-- Godot: dialog_input_text. Returns the text too; nil when cancelled.
local name = katsa.window.dialogInputText('Name', 'Name your save', 'Slot 1')

-- Godot: dialog_show. The callback gets the number of the pressed button.
katsa.window.dialogShow('Quit', 'Save first?', { 'Save', 'Discard', 'Cancel' }, function(index) end)

katsa.window.requestAttention()   -- the taskbar button flashes until the window is focused
katsa.window.cancelAttention()
```

Без нативного диалога (телефон; Linux без zenity или kdialog) вызовы возвращают nil и причину. При сбое второй результат — причина (`paths, reason`).

```lua
if katsa.notification.requestPermission() then      -- Android 13+ asks once; true elsewhere
    katsa.notification.show('Done', 'Export finished', { type = 'info', id = 1 })
end
```

Windows показывает всплывающую подсказку в области уведомлений (её значок убирается при выходе из программы или когда его заменяет следующее уведомление), Linux требует `notify-send`, macOS использует центр уведомлений. Android публикует в строку состояния; игрок должен разрешить это в системном диалоге при первом разе (`requestPermission`, затем позже спрашивайте `hasPermission`).

## Размер содержимого и масштабирование

Каждое окно, включая главное, может рисовать игру в собственном размере и показывать её в окне любого размера, с настройками Godot `Window.content_scale_*`:

```lua
katsa.window.get('main'):setContentScale({
    width = 256, height = 320,   -- the base size the game is made for
    mode = 'Viewport',           -- 'Disabled' | 'CanvasItems' | 'Viewport'
    aspect = 'Keep',             -- 'Ignore' | 'Keep' | 'KeepWidth' | 'KeepHeight' | 'Expand'
    scaleMode = 'Integer',       -- 'Fractional' | 'Integer'
    factor = 1,                  -- zoom
    filter = 'Nearest',          -- 'Nearest' | 'Linear'
})
```

В `conf.lua`: `t.window.content = { width = 256, height = 320, mode = 'Viewport', aspect = 'Keep', scaleMode = 'Integer' }`. У узла `Window` те же настройки как свойства.

| Настройка | Значение |
| --- | --- |
| `mode = 'Disabled'` | Без растяжения. `factor = 2` делает каждую единицу 2x2 пикселя. |
| `mode = 'CanvasItems'` | Базовый размер растягивается на окно и рисуется в собственном разрешении окна (чёткие текст и 2D). |
| `mode = 'Viewport'` | Игра рисуется в базовом размере, а эта картинка масштабируется в окно; пиксель-арт сохраняет свои пиксели (используйте `Integer` и `Nearest`). |
| `aspect` | `Ignore` заполняет окно и может исказить, `Keep` сохраняет базовый размер с чёрными полосами, `KeepWidth`/`KeepHeight` сохраняют одну сторону и показывают больше по другой, `Expand` растит обе. |
| `scaleMode` | `Integer` округляет масштаб вниз (никогда ниже 1, если окно не меньше базового размера), так что у каждого пикселя один размер. |
| `factor` | Увеличивает содержимое: игра видит размер, делённый на него. |
| `displayScale` | `true` сохраняет масштаб UI дисплея (масштабирование дисплея Windows) для раскладки игры, как в обычном окне; `false` (по умолчанию) делает единицы игры собственными. Задаётся через `setOverscan`. |
| `layoutScale` | Умножает масштаб раскладки UI игры (по умолчанию 1): UI раскладывается в размере / `layoutScale` единиц, так что грубая картинка полноразмерной раскладки использует 1 / пикселизация. Это не `uiScale` узла Window, который делает UI окна крупнее или мельче на экране. |

То, что видит игра, — это размер содержимого: `katsa.graphics.getDimensions()`, холсты, созданные в плотности окна, указатель, касания и движение, `katsa.mouse.getPosition/setPosition`, события изменения размера и скриншоты холста — всё использует его (окно 1920x1080 с содержимым 256x320 `keep`: игра видит 256x320, а щелчок по картинке приходит в этих координатах). `window:getSize()` остаётся реальным размером окна, а `window:getContentSize()` — размером игры. `window:getContentLayout()` возвращает геометрию (`lw, lh` размер игры, `rx, ry, rw, rh` где находится картинка, `sx, sy` пикселей на единицу) либо nil, когда ничего не масштабируется; `katsa.graphics.getRootCanvas()` — холст, в который рисует масштабируемое окно.

Геометрия живёт в `source/katsa/platform/contentScale.lua` (без GL), рисование — в `graphics/gl/frame.lua` (`presentRoot`) и `graphics/canvas.lua` (корневой фреймбуфер). Масштаб UI дисплея (`Display.uiScale`) равен 1 в окне с масштабируемым содержимым.
