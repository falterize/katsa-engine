# Действия

Игра спрашивает «нажат ли прыжок?», а не «нажат ли пробел?». *Действие* — это имя того, что может сделать игрок; его *привязки* говорят, какие клавиши, кнопки и стики его вызывают.

**Вы узнаете**

- как объявить действия в `conf.lua`,
- как читать их каждый кадр,
- как игрок может их переназначить.

## Объявление

Действия сцены лежат в её `conf.lua`. Они существуют до запуска вашего скрипта и уходят вместе со сценой.

```lua
-- fragment
return {
    input = {
        jump = { 'key:space', 'pad:a' },
        left = { 'key:a', 'key:left', 'axis:leftx.left' },
        right = { 'key:d', 'key:right', 'axis:leftx.right' },
        forward = { 'key:w', 'key:up', 'axis:lefty.up' },
        back = { 'key:s', 'key:down', 'axis:lefty.down' },
        aim = { events = { 'axis:triggerleft' }, deadzone = 0.4 },
    },
}
```

Действие вызывает любая одна привязка. Соедините события через `+`, чтобы получить сочетание, где нужны все: `'key:ctrl+key:s'`.

| Текст привязки | Значение |
| --- | --- |
| `key:space`, `key:a`, `key:lshift` | Клавиша клавиатуры |
| `mouse:1` | Кнопка мыши (1 левая, 2 правая, 3 средняя) |
| `wheel:up`, `wheel:down` | Один щелчок колеса |
| `pad:a`, `pad:leftshoulder` | Кнопка геймпада |
| `axis:leftx.left`, `axis:lefty.up` | Стик, отклонённый в одну сторону; `rightx`, `righty` — правый стик |
| `axis:triggerleft` | Курок, от 0 до 1 |
| `pad:a@2` | То же, но только на втором геймпаде |

Опечатка в привязке — ошибка сразу при объявлении действия.

## Чтение

`scene.input.map` — это `InputMap`. Читайте его в `update`:

```lua
-- fragment
local map = scene.input.map

if map:justPressed('jump') then
    player:jump()
end
local move = map:getVector('left', 'right', 'forward', 'back') -- Vector2, стик или WASD
local turn = map:getAxis('left', 'right')                       -- от -1 до 1
local sprint = map:isDown('sprint')
```

| Вызов | Результат |
| --- | --- |
| `isDown(name)` | удерживается сейчас |
| `justPressed(name)`, `justReleased(name)` | истина один кадр после изменения, даже для нажатия короче кадра |
| `getStrength(name)` | от 0 до 1; клавиша даёт 1, стик — насколько он отклонён за мёртвой зоной |
| `getAxis(negative, positive)` | разность двух сил |
| `getVector(left, right, up, down)` | `Vector2` длиной не больше 1, **Y вниз**, как на экране |
| `getWorldVector(left, right, up, down)` | то же с **Y вверх**, для миров `Node2D` и `Node3D` |
| `onPressed(name, fn)` | вызывает `fn(name)`; возвращает соединение с `:disconnect()` |

Чтение несуществующего действия — ошибка, так что опечатка в имени никогда не читается молча как «не нажато».

## Переназначение

Карта принадлежит менеджеру сцен, поэтому изменение, сделанное в сцене настроек, остаётся и в игровой сцене.

```lua
-- fragment
map:addEvent('jump', 'key:w')        -- ещё одна привязка
map:removeEvent('jump', 'pad:a')
map:setEvents('jump', { 'key:j' })   -- заменить все привязки

-- «Нажмите клавишу для замены»: дождаться следующего события и взять его.
map:clearEvents('jump')
map:listenForEvent(function(event) map:addEvent('jump', event) end)

local saved = map:toData()           -- обычная таблица, сохраните через scene.data
map:loadData(saved)                  -- и загрузите при старте игры
```

Когда у действий общее событие, решают `priority` (по умолчанию 0) и `consume`: потребляющее действие забирает событие у всех нижестоящих, а при равном приоритете побеждает более длинное сочетание. Так `ctrl+s` не вызывает заодно действие, привязанное к `s`:

```lua
-- fragment
map:addAction('save', { 'key:ctrl+key:s' }, { consume = true, priority = 10 })
```

!!! tip
    Не читайте устройства в игровом коде (`katsa.keyboard.isDown`). Только действия можно переназначить, сохранить и упорядочить по приоритету.

**Дальше:** [Устройства](02-devices.md).
