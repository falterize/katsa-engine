# TextBox

*Класс узла*

Редактируемое текстовое поле с UTF-8-редактированием, выделением, историей и фокусом. Единый узел для строк и чисел, вводимых игроком.

```lua
-- fragment
local box = ui:create('TextBox', { size = { 0, 200, 0, 32 }, text = '' }, ui.content)
```

<!-- generated:begin -->
Цепочка базовых классов: Label → Frame → UINode → Node

## Свойства (37)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Приостановить ввод и время материала в этой ветке интерфейса; модификаторы перестают применяться. BillboardUI сохраняет последний холст. Видимое содержимое остаётся на экране. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| position | userdata | {0, 0, 0, 0} | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| size | userdata | {0, 0, 0, 0} | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| anchorPoint | userdata | Vector2(0, 0) | 0 | 1 |  |  | Точка узла в долях 0..1 его собственного размера, к которой относится `position`. |
| relativeTo | nil | — | — | — | XY, XX, YY |  | Пространство раскладки, в котором измеряются позиция и размер. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `size`. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Порядок отрисовки среди соседей; больший рисуется сверху. |
| layoutStatus | nil | — | — | — |  |  | Диагностика раскладки, только чтение. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| interactable | boolean | true | — | — |  |  | Разрешить ввод мышью/касанием в этой ветви. False отменяет захваты, не останавливая обновления визуальных материалов и работу модификаторов. |
| backgroundColor | table | {0, 0, 0} | 0 | 1 |  |  | Цвет фона. |
| backgroundTransparency | number | 1 | 0 | 1 |  |  | Прозрачность фона, 0 — непрозрачный, 1 — невидимый. |
| clip | nil | — | — | — |  |  | Обрезать UI потомков по прямоугольнику этого контейнера. False позволяет потомкам выходить за границы; отсечения предков по-прежнему действуют. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit сохраняет отсечения предков; Ignore сбрасывает их (всплывающее окно, которое может выйти из своих контейнеров), но никогда не покидает окно ScrollFrame. Узел всё равно может обрезать собственных потомков через clip. |
| capture | nil | — | — | — |  |  | Принимать ввод указателя над этим прямоугольником даже без обработчиков щелчков, чтобы ничего под ним его не получило. |
| text | string | '' | — | — |  |  | Показываемый текст. |
| textKey | nil | — | — | — |  |  | Ключ локализации. Если задан, текст следует текущему языку (Localization.get():setLocale), а `text` заполняется по ключу. |
| font | nil | — | — | — |  |  | Файл шрифта (.ttf или .otf; расширение можно не писать). Если пусто или файла нет, используется шрифт движка. |
| fontSize | number | 16 | 1 | 120 |  |  | Размер шрифта в пикселях. |
| textColor | nil | — | 0 | 1 |  |  | Цвет текста. |
| textTransparency | nil | — | 0 | 1 |  |  | Прозрачность текста, 0 — непрозрачный, 1 — невидимый. |
| textScaled | nil | — | — | — |  |  | Масштабировать текст по размеру узла. |
| richText | nil | — | — | — |  |  | Разбирать разметку в `text`. |
| minTextSize | nil | — | 1 | 200 |  |  | Наименьший размер при включённом `textScaled`. |
| maxTextSize | nil | — | 1 | 200 |  |  | Наибольший размер при включённом `textScaled`. |
| align | nil | — | — | — | Left, Center, Right, Justify |  | Горизонтальное выравнивание текста. |
| verticalAlign | nil | — | — | — | Top, Center, Bottom |  | Вертикальное выравнивание текста. |
| padding | nil | — | — | — |  |  | Пространство между краем узла и его содержимым. |
| textParams | nil | — | — | — |  |  | Значения для подстановок {name} в переведённом тексте textKey. |
| placeholderText | string | '' | — | — |  |  | Текст, показываемый, пока поле пусто. |
| readOnly | boolean | false | — | — |  |  | Текст можно выделять и копировать, но не редактировать. |
| multiline | boolean | false | — | — |  |  | Разрешить несколько строк. |
| maxLength | number | 0 | 0 | — |  |  | Наибольшая допустимая длина в мировых единицах. |

## Собственные методы

- `blur` — source/engine/ui/nodes/textBox.lua:78
- `changedText` — source/engine/ui/nodes/textBox.lua:39
- `drawSelf` — source/engine/ui/nodes/textBox.lua:186
- `focus` — source/engine/ui/nodes/textBox.lua:49
- `initialize` — source/engine/ui/nodes/textBox.lua:18
- `insertText` — source/engine/ui/nodes/textBox.lua:93
- `lines` — source/engine/ui/nodes/textBox.lua:123
- `pointer` — source/engine/ui/nodes/textBox.lua:137
- `sendKey` — source/engine/ui/nodes/textBox.lua:100
- `syncText` — source/engine/ui/nodes/textBox.lua:31
<!-- generated:end -->
