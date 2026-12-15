# Локализация

Храните текст игры в языковых файлах, и игра заговорит на других языках.

**Вы узнаете**

- как выглядит файл локали,
- как прочитать строку и множественное число,
- как текст интерфейса следует за языком.

## Файлы локалей

Файл локали — Lua-файл, возвращающий таблицу. Положите их в папку, например `scene://locales`: `en.lua`, `ru.lua`.

```lua
-- fragment
-- locales/ru.lua
return {
    name = 'Русский',
    strings = {
        menu = { play = 'Играть', quit = 'Выход' },
        coins = { one = '{count} монета', few = '{count} монеты', many = '{count} монет', other = '{count} монеты' },
    },
}
```

Строки — вложенные таблицы (читаются как ключи через точку) или плоские. Таблица с `other` — *набор множественных форм* (`one`, `few`, `many`, `other`): нужная форма выбирается по `count` по правилам языка.

## Чтение

```lua
-- fragment
local Localization = require('source.engine.localization')
local L = Localization.get()
L:loadDirectory(scene.resources, 'scene://locales')
L:setLocale(L:detect())            -- язык системы, иначе запасной (en)

print(L:t('menu.play'))                       -- Играть
print(L:t('coins', { count = 3 }))            -- 3 монеты
L:onChange(function(locale) print(locale) end)
```

Ключ, которого нет в текущем языке, берётся из `en`, а затем это сам ключ; `L:getMissing()` перечисляет ключи, которых нигде нет.

## В интерфейсе

У `Label` и `TextBox` есть `textKey` и `textParams`. Задайте их, и текст следует за языком, даже пока игра идёт.

```lua
-- example
local label = ui:create('Label', { textKey = 'menu.play', textParams = { count = 1 } }, ui.content)
print(label.textKey)
```

Шрифт для каждого языка выбирайте сами по `L:getMeta().font`: шрифт без кириллицы или CJK покажет пустые рамки. Остальное — в [руководстве по локализации](../../guides/development/localization.md).

!!! note
    Это единственное место руководства, где ещё показан `require` модуля движка: глобального имени для него пока нет.

**Дальше:** [Время и пауза](13-time-and-pausing.md).
