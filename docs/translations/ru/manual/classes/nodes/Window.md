# Window

*Класс узла*

Окно операционной системы, показывающее вид мира; добавляйте окна для инструментов или второго экрана.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (31)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  | function | Off freezes the window: its scene is not updated or drawn and gets no input, the window keeps its last frame. Use visible to hide it. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| alwaysOnTop | boolean | false | — | — |  |  | Держать окно поверх остальных. |
| borderless | boolean | false | — | — |  |  | Скрыть строку заголовка и рамку. |
| centered | boolean | true | — | — |  |  | Разместить окно по центру его дисплея; выкл. — используются x и y. |
| clearColor | table | {0.03, 0.04, 0.06, 1} | — | — |  | function | Фон окна без сцены, r g b a в диапазоне 0..1. |
| console | boolean | false | — | — |  | function | Открыть системную консоль для этого окна (см. console = true в conf.lua). |
| contentFactor | number | 1 | 0.1 | 16 |  |  | Масштабирует содержимое: игра видит размер, делённый на это значение (режим Disabled: одна единица — столько пикселей). |
| contentHeight | number | 0 | 0 | — |  |  | Базовая высота игры (см. contentWidth). |
| contentMode | string | 'Disabled' | — | — | Disabled, CanvasItems, Viewport |  | Disabled: без растяжения; CanvasItems: базовый размер растягивается и рисуется в разрешении окна (чётко); Viewport: игра рисуется в базовом размере, и эта картинка масштабируется (пиксель-арт). |
| contentWidth | number | 0 | 0 | — |  |  | Базовая ширина игры в её единицах (0 — нет): игра раскладывается и рисуется в этом размере и масштабируется в окно, как content_scale_size в Godot. |
| display | number | 1 | 1 | — |  |  | Дисплей, на котором открывается окно (1 — первый). |
| focused | boolean | false | — | — |  |  | Есть ли у окна фокус клавиатуры. |
| fps | number | 60 | 1 | 1000 |  | function | Наибольшее число кадров в секунду, которое рисует это окно (собственной вертикальной синхронизации у него нет). |
| fullscreen | boolean | false | — | — |  |  | Полноэкранный режим рабочего стола для этого окна. |
| height | number | 480 | 1 | — |  |  | Высота клиентской области в единицах окна. |
| minHeight | number | 0 | 0 | — |  |  | Наименьшая высота, до которой игрок может изменить размер (0 — без ограничения). |
| minWidth | number | 0 | 0 | — |  |  | Наименьшая ширина, до которой игрок может изменить размер (0 — без ограничения). |
| modal | boolean | false | — | — |  | function | Пока открыто, блокирует ввод родительского окна. |
| opacity | number | 1 | 0 | 1 |  |  | Прозрачность всего окна. |
| open | boolean | true | — | — |  | function | Окно существует, пока это включено; выключите, чтобы закрыть. Закрытие окна кнопкой в заголовке выключает его. |
| parentWindow | nil | — | — | — |  | function | Окно-владелец: оно остаётся над ним и закрывается вместе с ним. Пусто — главное окно. |
| quitOnClose | boolean | false | — | — |  |  | Закрытие этого окна завершает программу (по умолчанию включено для главного окна; выключено — закрытие главного окна только скрывает его). |
| resizable | boolean | true | — | — |  |  | Игрок может перетаскивать края. |
| scene | string | '' | — | — |  | function | Идентификатор сцены, папка или пакет для запуска в окне. Пусто — рисует сам узел (сигнал draw). |
| title | string | 'Window' | — | — |  |  | Текст в строке заголовка и на панели задач. |
| uiScale | number | 1 | 0.25 | 8 |  | function | Дополнительный масштаб UI внутри этого окна поверх масштаба дисплея (который каждое окно берёт у своего дисплея). |
| width | number | 640 | 1 | — |  |  | Ширина клиентской области в единицах окна. Следует за окном, когда игрок меняет его размер. |
| windowId | string | '' | — | — |  |  | Идентификатор для katsa.window.get(id) и сообщений. Пусто — имя узла. |

## Собственные методы

- `getHost` — source/engine/nodes/core/windowNode.lua:115
- `getWindow` — source/engine/nodes/core/windowNode.lua:109
- `initialize` — source/engine/nodes/core/windowNode.lua:80
- `mount` — source/engine/nodes/core/windowNode.lua:90
- `syncView` — source/engine/nodes/core/windowNode.lua:364
- `update` — source/engine/nodes/core/windowNode.lua:422
- `view` — source/engine/nodes/core/windowNode.lua:349
<!-- generated:end -->
