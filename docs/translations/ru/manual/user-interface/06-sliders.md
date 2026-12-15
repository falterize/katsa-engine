# Ползунки

`Slider` — перетаскиваемый элемент для числа.

**Вы узнаете**

- как создать ползунок и читать его,
- про сигнал `changed`,
- регулятор громкости как пример.

## Slider

```lua
-- example
local volume = ui:create('Slider', {
    position = { 0, 20, 0, 60 },
    size = { 0, 240, 0, 24 },
    value = 0.8,
}, ui.content)
volume.changed:connect(function(node, value)
    print('volume', value)
end)
volume.value = 0.5     -- задать из кода
print(volume.value)    -- 0.5
```

`value` идёт от 0 до 1. В нужный вам диапазон переведите его в коде: `local db = -40 + volume.value * 40`. Сигнал `changed(node, value)` срабатывает, пока перетаскивается бегунок и когда значение задаёт код.

Горизонтальный ползунок сохраняет перетаскивание, даже когда лежит внутри `ScrollFrame`, так что список не уезжает из-под пальца.

## Собираем вместе

Маленькая строка настроек: надпись, ползунок и число.

```lua
-- example
local row = ui:create('Frame', { size = { 0, 320, 0, 32 } }, ui.content)
local name = ui:create('Label', { text = 'Music', size = { 0, 80, 1, 0 } }, row)
local slider = ui:create('Slider', { position = { 0, 90, 0.5, -12 }, size = { 0, 180, 0, 24 }, value = 0.5 }, row)
local number = ui:create('Label', { position = { 0, 280, 0, 0 }, size = { 0, 40, 1, 0 }, text = '50' }, row)
slider.changed:connect(function(_, value)
    number.text = tostring(math.floor(value * 100 + 0.5))
end)
```

Сохраняйте значение через `scene.data` при изменении и задавайте его снова при старте сцены ([Сохранение данных](../core-concepts/11-saving-data.md)).

Для числа, которое игрок вводит, используйте `TextBox` ([Ввод текста](../input/04-text-input.md)).

**Дальше:** [Прокрутка](07-scrolling.md).
