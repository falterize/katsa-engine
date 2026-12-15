# Сигналы узлов

Все сигналы, которые движок испускает сам, по классам узлов. Сигнал — это поле узла:
`node.click:connect(function(...) end)`; колбэк получает аргументы из столбца **Arguments**
Имя сигнала чувствительно к регистру, а чтение имени, которое класс не объявляет
(`node.clicked`), даёт nil, поэтому подключение к нему сразу падает с ошибкой. Сигнал одного атрибута, свойства или
маркера клипа берётся из `node:getAttributeSignal(name)`, `node:getPropertySignal(key)` и
`track:getMarkerSignal(name)`. Свои сигналы объявляются в классе вашего узла
(`signals = { 'opened', 'closed' }`), см. [жизненный цикл узла](../../manual/core-concepts/02-nodes-and-the-tree.md).

## Каждый узел

| Сигнал | Аргументы | Когда |
| --- | --- | --- |
| `started` | `node` | Узел начал работать (его `start` выполнился после входа в дерево) |
| `destroying` | `node` | Вызван `destroy()`; `node.parent` уже nil |
| `parentChanged` | `parent`, `oldParent` | Узел переподчинён |
| `descendantAdded` | `node` | Узел присоединился ниже этого (испускается, только пока что-то подключено) |
| `attributeChanged` | `name`, `value` | `setAttribute` изменил атрибут |
| `getAttributeSignal(name)` | `value` | То же, для одного атрибута |
| `propertyChanged` | `key`, `value`, `component` | Редактор записал свойство |
| `getPropertySignal(key)` | `value`, `component` | То же для одного свойства |

## UI и взаимодействие

| Класс | Сигнал | Аргументы | Когда |
| --- | --- | --- | --- |
| Any pressed UI node | `click` | `node`, `x`, `y`, `id` | Указатель отпущен над узлом, на котором был нажат |
| Button2D, Button3D | `press` | `node`, `id`, `target` | Кнопка нажата (указателем или `button:pointerDown()`) |
| Button2D, Button3D | `release` | `node`, `id`, `target` | Удерживаемое нажатие закончилось |
| Button2D, Button3D | `click` | `node`, `id`, `target` | Отпускание над кнопкой |
| Button2D, Button3D | `cancel` | `node`, `id`, `target` | Удерживаемое нажатие отменено без клика |
| Slider (UI) | `changed` | `value`, `slider` | Значение изменилось |
| TextBox | `textChanged` | `box`, `text` | Текст изменился |
| TextBox | `submitted` | `box`, `text` | Enter (или Ctrl+Enter в многострочном поле) |
| TextBox | `focused` | `box` | Поле получило фокус клавиатуры |
| TextBox | `focusLost` | `box` | Поле потеряло фокус |
| TileMap | `cellPointer` | `phase`, `x`, `y`, `id` | Указатель подействовал на ячейку |
| VideoFrame | `finished` | `video` | Воспроизведение дошло до конца |
| VideoFrame | `restarted` | `video` | Зацикленное видео началось заново |
| ImGuiLayer | `gui` | `ig` | Рисуйте виджеты ImGui здесь |

## Окна

| Сигнал | Аргументы | Когда |
| --- | --- | --- |
| `opened` | `window` | Окно открылось |
| `closeRequested` | — | Пользователь закрыл окно и что-то подключено: решает игра (без слушателя окно просто закрывается) |
| `closed` | — | Окно закрылось |
| `resized` | `width`, `height` | Размер изменился |
| `draw` | `window` | Окно рисует кадр |

Окно также испускает полученные им события окна под их именами katsa: `mousepressed`,
`mousemoved`, `mousereleased`, `wheelmoved`, `touchpressed`, `touchmoved`, `touchreleased`,
`textinput`, `keypressed`, `keyreleased`, `filedropped` и `gamepadadded`, `gamepadremoved`,
`gamepadpressed`, `gamepadreleased`, `gamepadaxis`. События `focus` и `visible` — это сигналы
`focusChanged` и `visibilityChanged` (у Window есть свойство `visible` и метод
`focus`); см. [окна](../../manual/platforms/02-windows.md).

## Анимация

| Класс | Сигнал | Аргументы | Когда |
| --- | --- | --- | --- |
| AnimationTrack | `started`, `stopped`, `completed` | `track` | Изменения состояния воспроизведения |
| AnimationTrack | `marker` | `name`, `value`, `track` | Пройден маркер клипа |
| AnimationTrack | `getMarkerSignal(name)` | `value`, `track` | То же, для одного маркера |
| AnimationTree | `stateChanged` | `machine`, `from`, `to` | Конечный автомат сменил состояние (имена) |
| Ramp | `started`, `completed`, `stopped`, `resumed` | `track` | Изменения состояния воспроизведения |

## Физика

| Класс | Сигнал | Аргументы | Когда |
| --- | --- | --- | --- |
| Body3D | `contactBegin`, `contactEnd` | `otherNode`, `contact` | Две формы начали или перестали касаться |
| Body3D | `triggerEnter`, `triggerExit` | `otherNode` | Тело вошло в триггер или вышло из него |
| Body2D | `collisionEnter`, `collisionExit` | `otherNode`, `contact` | Твёрдый контакт начался или закончился |
| Body2D | `collisionHit` | `otherNode`, `contact` | Удар; событие несёт импульс по нормали |
| Body2D | `triggerEnter`, `triggerExit` | `otherNode`, `contact` | В сенсор вошли или вышли из него |
| Constraints | `broken` | the constraint (2D joints: reaction force and torque) | Связь разорвалась |

## Навигация

| Класс | Сигнал | Аргументы | Когда |
| --- | --- | --- | --- |
| NavAgent3D | `arrived` | — | Агент достиг цели |
| NavAgent3D | `pathFailed` | — | Путь не найден |
| NavAgent3D | `linkReached` | `link` | Агент пересёк навигационную связь |

## Сцена

Сцена (не узел) испускает `created`, `ready`, `presentation`, `update`, `beforeUpdate`,
`afterUpdate`, `beforeUI`, `afterUI`, `afterRender`, `resize`, `pause`, `exit`, `release` и
сигналы ввода, такие как `pointerreleased`, `pointercancelled`, `keyreleased` и `mousebutton`. См.
[цикл кадра](../../manual/core-concepts/03-the-frame.md).
