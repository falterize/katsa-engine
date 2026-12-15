# Кнопки и события указателя

Как заставить виджет реагировать на мышь и палец.

**Вы узнаете**

- про `ui:labelButton` — готовую текстовую кнопку,
- про наведение, нажатие и клик,
- как построить собственную кнопку.

## labelButton

Кнопка — не отдельный класс. `ui:labelButton(settings, parent)` возвращает `Label`, который выглядит как кнопка и содержит внутри `Button2D`, делающий его кликабельным:

```lua
-- example
local play = ui:labelButton({
    text = 'Play',
    position = { 0.5, 0, 0.5, 0 },
    anchorPoint = { 0.5, 0.5 },
    size = { 0, 160, 0, 48 },
}, ui.content)
play.click:connect(function(node, x, y, pointerId)
    print('play pressed by', pointerId)
end)
play:tap()      -- запускает press, release и click из кода
```

Сигналы те же, что у любого виджета ([Указатели и выбор](../input/03-pointers-and-picking.md)): `enter`, `leave`, `press`, `release`, `click` и другие. Подключайтесь через `node.click:connect(fn)`; `connect` возвращает соединение с `:disconnect()`. Обработчик никогда не передают в таблице создания.

## Вид при наведении и нажатии

Меняйте вид в сигналах:

```lua
-- example
local normal, over, down = { 0.1, 0.2, 0.3 }, { 0.2, 0.4, 0.6 }, { 0.05, 0.1, 0.2 }
local button = ui:labelButton({ text = 'Options', size = { 0, 160, 0, 40 }, backgroundColor = normal }, ui.content)
button.enter:connect(function() button.backgroundColor = over end)
button.leave:connect(function() button.backgroundColor = normal end)
button.press:connect(function() button.backgroundColor = down end)
button.release:connect(function() button.backgroundColor = over end)
```

На сенсорном экране наведения нет: `enter` и `leave` срабатывают для пальца, пока он прижат.

## Своя кнопка

Любой виджет с подключением к `press` или `click` — кнопка. Кнопка-картинка — `ImageRect` с обработчиком; кнопка со значком и текстом — `Frame` с детьми. Чтобы вид был в одном месте, сделайте функцию:

```lua
-- fragment
local function iconButton(parent, image, onClick)
    local button = ui:create('ImageRect', { image = image, size = { 0, 48, 0, 48 } }, parent)
    button.click:connect(onClick)
    return button
end
```

Для многих кнопок с одним видом дайте им тег и стиль ([Стили](08-styling.md)) вместо повторения цветов.

## Отключение

`enabled = false` у кнопки останавливает её ввод; `interactable = false` делает это для всей ветки. Кнопка, которую нельзя нажать, должна и выглядеть отключённой, потому что ни то ни другое само цвета не меняет.

!!! warning
    Уничтоженный виджет нажать нельзя. Если обработчик может уничтожить свою кнопку (закрытие окна), делайте уничтожение в обработчике последним.

**Дальше:** [Ползунки](06-sliders.md).
