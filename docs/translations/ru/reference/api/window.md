# katsa.window

Создание окна, размер, режим и информация о дисплеях.

создание окон и запросы к ним.

## Функции

| Функция | Описание |
| --- | --- |
| `katsa.window.broadcast(name, ...)` | Отправляет сообщение каждому окну, кроме текущего (см. window:send). |
| `katsa.window.cancelAttention()` | Останавливает мигание кнопки панели задач или дока, начатое requestAttention. Возвращает false, если оконная система не умеет мигать. |
| `katsa.window.center()` | Центрирует окно на его дисплее. |
| `katsa.window.close()` | Закрывает окно. Закрытие главного окна завершает программу, если сцена не откажется выходить. |
| `katsa.window.create(width, height, flags)` | Создаёт ещё одно окно в том же графическом контексте. flags: title, x, y, resizable, borderless, alwaysontop, hidden, opacity, fullscreen, minwidth/minheight, owner (по умолчанию true: окно остаётся над главным, не будучи topmost), id (см. `get`), parent (окно или id: окно остаётся над ним и закрывается вместе с ним), modal (блокирует ввод родителю), quitonclose (программа завершается, когда пользователь его закрывает). Возвращает окно, у которого есть все методы главного окна, либо nil и сообщение. |
| `katsa.window.current()` | Окно, на которое нацелены вызовы: то, чей колбэк сейчас выполняется, названное через `with` или `window:call`, иначе главное окно. |
| `katsa.window.deliver(id, event)` | Передаёт событие другого окна (см. Platform:translateFor) этому окну: его слушатель получает `listener(name, ...)` с платформой, нацеленной на окно. Вызывается циклом кадра. |
| `katsa.window.dialogInputText(title, description, existingText, callback, password)` | DisplayServer.dialog_input_text из Godot: запрашивает строку текста в системном диалоге. Отвечает через `callback(text)` и возвращает текст; nil при отмене или недоступности. |
| `katsa.window.dialogShow(title, description, buttons, callback)` | Показывает диалог, описанный таблицей (окно сообщения, выбор файла или папки, диалог цвета или ввода), и возвращает выбор пользователя. Для типичных случаев предпочитайте помощников из katsa.dialog. |
| `katsa.window.fileDialogShow(title, directory, filename, showHidden, mode, filters, callback)` | DisplayServer.file_dialog_show из Godot: нативный файловый диалог, отвечающий через `callback(ok, paths, filterIndex)`. `mode` — 'openFile', 'openFiles', 'openDir', 'openAny' или 'saveFile'; `filters` — строки Godot вроде '*.png, *.jpg ; Images'. Вызов блокируется до закрытия диалога; колбэк необязателен, пути (список, пустой при отмене) также возвращаются. |
| `katsa.window.flushMessages()` | Доставляет поставленные в очередь сообщения окон; цикл кадра вызывает это перед обновлением сцен. |
| `katsa.window.focus()` | Выводит окно на передний план и даёт ему фокус клавиатуры. |
| `katsa.window.fromPixels(x, y)` | Переводит рисуемые пиксели обратно в логические единицы окна: делит на масштаб DPI. Nil в y возвращается как nil. |
| `katsa.window.get(id)` | Окно с этим id: id, заданный во флагах `create` (строка, число или любое другое значение), или 'main' (по умолчанию) для главного окна. У возвращаемого объекта одни и те же методы в обоих случаях (`window:setBounds(...)`, `window:getSize()`, `window:runScene(...)`...). Для неизвестного или закрытого окна возвращает nil. |
| `katsa.window.getBounds()` | Возвращает позицию и размер окна на рабочем столе в пикселях ОС: x, y, width, height. |
| `katsa.window.getCapabilities()` | Что эта система умеет с окнами, чтобы программа могла выбрать другой путь, а не упасть: multipleWindows (false на телефонах), positioning (false на Wayland, не позволяющем программе размещать окна), alwaysOnTop, transparency. |
| `katsa.window.getContentLayout()` | Геометрия масштабированного содержимого (см. contentScale.lua `layout`), nil, когда оно не масштабируется. |
| `katsa.window.getContentScale()` | Возвращает настройку масштабирования содержимого этого окна (как игровая область масштабируется в окно). |
| `katsa.window.getContentSize()` | Размер, который видит игра (размер окна, когда содержимое не масштабируется). |
| `katsa.window.getDPIScale()` | Возвращает число рисуемых пикселей на логическую единицу окна (2 на дисплее высокой плотности, 1 на обычном). |
| `katsa.window.getDesktopSize()` | Возвращает ширину и высоту основного рабочего стола в пикселях ОС. |
| `katsa.window.getDimensions()` | Возвращает логический размер окна: width, height. В этом размере сцены раскладывают свой UI (размер окна, делённый на масштаб UI). |
| `katsa.window.getDisplay()` | Индекс (с 0) дисплея, на котором находится окно; см. getDisplayBounds. |
| `katsa.window.getDisplayBounds(index)` | Возвращает x, y, width, height дисплея в пикселях ОС. Индекс 0 — основной дисплей. |
| `katsa.window.getDisplayCount()` | Дисплеи: границы дисплея `index` (с 0, по умолчанию основной) в сырых пикселях как x, y, width, height или nil для неизвестного дисплея. getDesktopSize() — ширина, высота основного дисплея. |
| `katsa.window.getFullscreen()` | Текущий режим: false, 'desktop' или 'exclusive' (истинно всегда, когда полный экран включён). |
| `katsa.window.getHeight()` | Возвращает логическую высоту окна (см. getDimensions). |
| `katsa.window.getIcon()` | Возвращает изображение иконки окна, заданной setIcon (или иконку по умолчанию). |
| `katsa.window.getIds()` | Id открытых окон, 'main' первым. |
| `katsa.window.getMinimumSize()` | Возвращает наименьший размер, до которого пользователь может изменить окно: width, height. |
| `katsa.window.getMode()` | Возвращает width, height и таблицу флагов, с которыми окно открыто (fullscreen, resizable, vsync, msaa, borderless ...). |
| `katsa.window.getNativeHandle()` | Нативный дескриптор окна в Windows (указатель HWND), в остальных системах nil. |
| `katsa.window.getOpacity()` | Возвращает непрозрачность окна: от 0 (невидимо) до 1 (непрозрачно). |
| `katsa.window.getOrientation()` | Возвращает ориентацию, которую запросила игра: 'Any', 'Landscape' или 'Portrait'. |
| `katsa.window.getOverscan()` | Возвращает overscan в пикселях, применённый к этому окну через setOverscan (0, когда выключен). |
| `katsa.window.getPosition()` | Возвращает позицию окна на рабочем столе в пикселях ОС: x, y. |
| `katsa.window.getSafeArea()` | Возвращает область окна, свободную от вырезов и системных панелей: x, y, width, height в логических единицах. На десктопных платформах — всё окно. |
| `katsa.window.getSize()` | Возвращает реальный размер окна в пикселях ОС: width, height. В отличие от getDimensions игнорирует масштаб UI. |
| `katsa.window.getTitle()` | Возвращает заголовок окна. |
| `katsa.window.getVSync()` | Возвращает интервал вертикальной синхронизации: 0 выкл., 1 вкл., -1 адаптивная. |
| `katsa.window.getWidth()` | Возвращает логическую ширину окна (см. getDimensions). |
| `katsa.window.getWindows()` | Открытые объекты окон, главное окно первым. |
| `katsa.window.hasFocus()` | Возвращает true, пока у окна есть фокус клавиатуры. |
| `katsa.window.install(p)` | Подключает оконный слой к платформенному бэкенду и начинает вести лог по окнам. Хост вызывает один раз при старте; игры это не вызывают. |
| `katsa.window.isBorderless()` | Возвращает true, когда у окна нет рамки и заголовка. |
| `katsa.window.isFullscreen()` | Возвращает true, пока окно в полноэкранном режиме. |
| `katsa.window.isOpen()` | Возвращает true, пока окно открыто (до вызова close). |
| `katsa.window.isResizable()` | Возвращает true, когда пользователь может менять размер окна, потянув за край. |
| `katsa.window.isVisible()` | Возвращает true, пока окно показано на рабочем столе. |
| `katsa.window.maximize()` | Разворачивает окно на весь рабочий стол. |
| `katsa.window.minimize()` | Сворачивает окно в панель задач или док. |
| `katsa.window.moveToDisplay(index)` | Центрирует окно на дисплее `index` (с 0, см. getDisplayBounds); false для неизвестного. |
| `katsa.window.moveWindows(moves)` | Перемещает несколько окон сразу: `moves` — список { window, x, y }, где `window` — окно из `Window.create`. Дешевле отдельных вызовов setPosition в Windows. Возвращает, использован ли пакетный вызов ОС. |
| `katsa.window.onModeSet(fn)` | Вызывается после (пере)создания окна, чтобы графика могла перестроить состояние своего фреймбуфера по умолчанию. |
| `katsa.window.requestAttention(continuous)` | Привлекает внимание игрока к окну, пока оно в фоне (Godot: DisplayServer.window_request_attention). `continuous` (по умолчанию true) длится, пока окно не получит фокус, false мигает недолго. Возвращает, принято ли системой. |
| `katsa.window.restore()` | Возвращает свёрнутое или развёрнутое окно к обычному размеру. |
| `katsa.window.setAlwaysOnTop(onTop)` | Держит окно поверх остальных (true) или позволяет ему вставать обычным образом (false). |
| `katsa.window.setBorderless(borderless)` | Заголовок и рамка; false даёт окно без рамки. |
| `katsa.window.setBounds(x, y, width, height)` | Перемещает и меняет размер окна одной операцией (позиция клиентской области, размер в пикселях). Предпочтительнее setPosition + setSize, когда оба меняются каждый кадр: два вызова оставляют окно наполовину изменённым, а в Windows каждый заново применяет z-порядок. |
| `katsa.window.setContentScale(options)` | Масштабирование содержимого по образцу Window.content_scale_* Godot: игра раскладывается и рисуется в собственном размере и показывается в окне любого размера. `options`: width, height (базовый размер; 0 — нет), mode ('Disabled' / 'CanvasItems' / 'Viewport'), aspect ('Ignore' / 'Keep' / 'KeepWidth' / 'KeepHeight' / 'Expand'), scaleMode ('Fractional' / 'Integer'), factor (зум, по умолчанию 1), filter ('Nearest' / 'Linear'). Меняются только заданные параметры. katsa.graphics.getDimensions, указатель и канвасы следуют размеру содержимого; `getDimensions`/`getSize` остаются реальным размером окна. Что делает каждый параметр, см. в contentScale.lua. |
| `katsa.window.setFullscreen(mode)` | mode: false/true или 'desktop' (без рамки размером с рабочий стол) / 'exclusive'. |
| `katsa.window.setIcon(source)` | Задаёт иконку окна из ImageData или пути к изображению (любого размера; ОС масштабирует). |
| `katsa.window.setMinimumSize(width, height)` | Задаёт наименьший размер, до которого пользователь может изменить окно. Текущий размер не меняет. |
| `katsa.window.setMode(width, height, flags)` | Открывает или меняет окно: width, height и таблица флагов (fullscreen, resizable, borderless, vsync, msaa, minwidth, minheight ...). Возвращает true либо false и сообщение. |
| `katsa.window.setOpacity(opacity)` | Непрозрачность главного окна (0..1); с флагом окна `transparent` фреймбуфер также хранит альфу, так что фон, очищенный с альфой 0, показывает рабочий стол там, где позволяет композитор. |
| `katsa.window.setOrientation(orientation)` | Закрепляет, куда телефон может поворачивать игру, или снимает блокировку: 'Landscape' (обе альбомные стороны), 'Portrait' (обе портретные) или 'Any' (любая сторона с учётом блокировки поворота у человека). Начальное значение — `app.orientation` из conf.lua. Возвращает true, когда экран сразу следует ей (Android); на ПК ничего не поворачивается, функция возвращает false и запоминает значение для getOrientation. |
| `katsa.window.setOverscan(pixels)` | Overscan по образцу полноэкранного окна Godot: окно, закрывающее свой дисплей, делается на `pixels` шире (по половине с каждой стороны, 2 при true) и обрезается обратно по дисплею, чтобы Windows не считала его эксклюзивным полноэкранным окном (чёрная рамка при начале изменения размера). Игра этого не ощущает: размер содержимого остаётся размером дисплея (картинка центрируется в более широком окне в масштабе 1, а кромка срезается setRegion), поэтому раскладка, указатель и размеры — как у дисплея. Вызывайте для окна размером с его дисплей; setOverscan(0) (или false) убирает его и восстанавливает окно и настройки содержимого. Пока он включён, заменяет настройки содержимого. Возвращает overscan в пикселях. |
| `katsa.window.setOwned(owned)` | Owned (по умолчанию у созданных окон): остаётся над главным окном и сворачивается вместе с ним. Free: независимое окно верхнего уровня. У главного окна владельца нет. |
| `katsa.window.setPlatform(p)` | Подключает оконный слой к платформенному бэкенду. Хост вызывает один раз при старте; игры это не вызывают. |
| `katsa.window.setPosition(x, y)` | Перемещает окно в x, y на рабочем столе, в пикселях ОС. |
| `katsa.window.setResizable(resizable)` | Позволяет пользователю менять размер окна, потянув за край (true), или нет (false). |
| `katsa.window.setSize(width, height)` | Состояние окна главного окна, названное по DisplayServer Godot. Размеры — сырые пиксели. |
| `katsa.window.setTitle(title)` | Задаёт заголовок окна. |
| `katsa.window.setTransparent(enabled)` | Позволяет рабочему столу просвечивать там, где кадр очищен с альфой 0 (см. docs/manual/platforms/02-windows.md). |
| `katsa.window.setVSync(interval)` | Задаёт вертикальную синхронизацию: true или 1 вкл., false или 0 выкл., -1 адаптивная. |
| `katsa.window.setVisible(visible)` | Вызовы состояния окна, общие для главного окна и каждого другого (см. object.lua). |
| `katsa.window.showMessageBox(...)` | Системное окно сообщения; обе формы см. в messageBox.lua. Привязано к главному окну, если `attach` не false (форма со списком кнопок передаёт его пятым). |
| `katsa.window.toPixels(x, y)` | Переводит логические единицы окна в рисуемые пиксели: умножает на масштаб DPI. Nil в y возвращается как nil. |
| `katsa.window.toggleFullscreen()` | Переключает между полноэкранным и оконным режимом и возвращает новое состояние. |
| `katsa.window.with(id, fn)` | Выполняет `fn`, нацелив обычные вызовы `katsa.window.*` (setBounds, getSize, setTitle...) на окно с этим id, затем возвращает цель обратно. `with` возвращает то, что вернула `fn` (до четырёх значений): katsa.window.with('tools', function() katsa.window.setBounds(300, 200, 260, 170) katsa.window.setTitle('Tools') end) То же нацеливание действует внутри `window:draw(fn)` и колбэков сцены окна, так что такая сцена вызывает katsa.window.* для своего окна. |

## WindowObject

| Функция | Описание |
| --- | --- |
| `windowObject:call(fn)` | Выполняет `call(platform)`, нацелив оконные вызовы на это окно (без переключения GL). |
| `windowObject:deliverMessages()` | Доставляет поставленные в очередь сообщения; цикл кадра делает это перед обновлением сцен. |
| `windowObject:draw(fn)` | Рендерит `fn` в это окно и показывает; очищайте его сами через graphics.clear(). |
| `windowObject:getChildren()` | Возвращает детей. |
| `windowObject:getId()` | Id, заданный во флагах `create` ('main' для главного окна, nil без него). |
| `windowObject:getKey()` | Стабильное имя окна: его id, или 'main', или 'window-<number>' без него. Его несут записи лога (`entry.window`). |
| `windowObject:getParent()` | Возвращает родителя. |
| `windowObject:getQuitOnClose()` | Возвращает quit on close. |
| `windowObject:install(Window, p)` | Копирует пооконные функции katsa.window в класс. Вызывается, когда модуль собран. |
| `windowObject:isBlocked()` | Находится ли над этим окном модальное окно и какое. |
| `windowObject:isCloseRequested()` | True, когда пользователь попросил закрыть окно (окно остаётся открытым, пока не вызван close()). |
| `windowObject:isFocused()` | Возвращает boolean: в фокусе ли. |
| `windowObject:isMain()` | Возвращает boolean: главное ли. |
| `windowObject:isModal()` | Возвращает boolean: модальное ли. |
| `windowObject:new(record, id, title)` | Создаёт новый экземпляр. |
| `windowObject:on(name, handler)` | Возвращает функцию, снова удаляющую обработчик. |
| `windowObject:send(name, ...)` | Отправляет значение. |
| `windowObject:setListener(listener)` | `listener(name, ...)` получает события этого окна под именами колбэков katsa ('mousepressed', 'keypressed', 'textinput', 'resize', 'focus', 'close'...). Окно, запускающее сцену (`runScene`), отдаёт их сцене. |
| `windowObject:setModal(modal)` | Задаёт модальность. |
| `windowObject:setParent(parent)` | `parent` — окно или id; nil возвращает к главному окну. |
| `windowObject:setQuitOnClose(quit)` | Закрытие этого окна рукой пользователя тоже завершает программу. По умолчанию true для главного окна и false для остальных; переключить можно любое окно (nil восстанавливает значение по умолчанию). Когда у главного окна это выключено, его закрытие лишь скрывает его, а программа работает дальше, пока не закроют окно, завершающее при закрытии, или пока не останется ни одного окна. |
