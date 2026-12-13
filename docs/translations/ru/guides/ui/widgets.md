# Узлы UI: обзор

Каждый элемент UI — узел, созданный через `ui:create(className, properties, parent)`; без родителя он попадает в
корень своего `World2D`. Все они разделяют свойства раскладки и указателя из `UINode`, так что выучите их один раз,
и каждый виджет добавит лишь своё.

## Что есть

| Класс | Для чего |
| --- | --- |
| `Frame` | Прямоугольник: цвет фона, прозрачность, обрезка, ввод указателя. Основа панелей и контейнеров. |
| `Label` | Текст: `text`, `fontSize`, `textColor`, выравнивание, `richText`, `textScaled`, локализация через `textKey`. |
| `ImageRect` | Изображение, узор из плиток, ячейка атласа или XML-спрайт ([Изображения](images.md)). |
| `CanvasGroup` | Группа, рисуемая в одну картинку, чтобы `transparency` и эффекты шейдеров действовали на неё целиком. |
| `ScrollFrame` | Прокручиваемый холст с полосами, инерцией и упругими краями ([Прокрутка](scrolling.md)). |
| `TextBox` | Редактируемое текстовое поле, одна или несколько строк ([TextBox](textBox.md)). |
| `Slider` | Перетаскиваемый регулятор `value`. |
| `TileMap` | Сетка плиток из атласа ([TileMap](tileMap.md)). |
| `VideoFrame`, `ViewportFrame` | Воспроизводимое видео; 3D-мир, отрисованный в рамку ([Видео](video.md), [ViewportFrame](viewportFrame.md)). |
| `Shader2D` | Собственный шейдер поверх области ([Шейдеры](../rendering/shaders.md)). |
| `UICorner`, `UIStroke` | Модификаторы: дочерние узлы, скругляющие углы или рисующие контур ([Модификаторы UI](uiModifiers.md)). |

Кнопка — не отдельный класс: `ui:labelButton(settings, parent)` возвращает `Label` с видом кнопки из темы и
дочерним `Button2D`, делающим его нажимаемым. Любой другой узел становится нажимаемым, если подключиться к его
сигналам указателя.

## Общие свойства

`position`, `size`, `anchorPoint` и `relativeTo` размещают узел ([Адаптивный UI](uiLayout.md)); `zIndex` упорядочивает
соседей; `backgroundColor` и `backgroundTransparency` закрашивают его; `clip` обрезает то, что рисуют потомки;
`interactable` решает, может ли указатель до него дотянуться; `layerGroup` выбирает, кто его видит. Свойства — в
camelCase, а значения-перечисления — строки PascalCase.

## Сигналы указателя

Каждый узел UI испускает `enter`, `leave`, `hover`, `press`, `move`, `release`, `cancel` и `click` (отпускание над
узлом, на который нажали). Подключайтесь через `node:connect(name, fn)`, который возвращает соединение с
`:disconnect()`; узел с соединением `press` или `click` участвует в определении попаданий. `node:click()` вызывает
те же сигналы из кода.

```lua
-- fragment
local panel = ui:create('Frame', {
    size = { 0, 320, 0, 160 },
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    backgroundColor = { 0.08, 0.12, 0.2 },
})
ui:create('UICorner', { radius = 12 }, panel)
local title = ui:create('Label', { text = 'Volume', size = { 1, 0, 0, 32 } }, panel)
local volume = ui:create('Slider', { position = { 0, 16, 0, 48 }, size = { 1, -32, 0, 24 } }, panel)
local play = ui:labelButton({ text = 'Play', position = { 0, 16, 0, 96 }, size = { 0, 120, 0, 40 } }, panel)
play:connect('click', function(node, x, y, pointerId)
    print('play at', x, y)
end)
```

## Стили и темы

Цвета, углы и контуры, повторяющиеся на многих узлах, лучше хранить в стилях, а не в каждом вызове `create`; см.
[плагин uiStyler](uiStyler.md). Текст интерфейса локализуется через `textKey`
([Локализация](../development/localization.md)).
