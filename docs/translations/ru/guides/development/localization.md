# Локализация

`source/engine/localization` хранит строки всех языков и выбирает нужный.

```lua
local Localization = require('source.engine.localization')
local L = Localization.get()                          -- the shared service
L:loadDirectory(scene.resources, 'scene://locales')  -- en.lua, ru.lua, de.lua
L:setLocale(L:detect())                               -- system language, else the fallback (en)
L:t('menu.play')                                      -- 'Play'
L:t('lab.items', { count = 5 })                       -- plural form + {count}
L:onChange(function(locale) end)
```

Файл языка возвращает `{ name = 'Русский', font = необязательно, strings = { ... } }`. Строки — вложенные таблицы (читаются как
ключи через точку) или плоские. Таблица с `other` — набор форм множественного числа (`one`, `few`, `many`, `other`), выбираемый по `params.count`
по правилам языка (английский и подобные, французский, русский/украинский/белорусский, польский, и
без форм для японского, китайского, корейского, вьетнамского, тайского, индонезийского; неизвестные языки используют английское правило).
Метки `{name}` заполняются из `params`.

Ключ, отсутствующий в текущем языке, берётся из запасного языка `fallback` (по умолчанию `en`), затем подставляется сам ключ.
`L:getMissing()` перечисляет ключи, которые никто не нашёл.

## В интерфейсе

У `Label` (а значит, и у `labelButton`) и `TextBox` есть `textKey` и `textParams`; задайте их, и текст будет следовать за языком,
в том числе пока игра работает:

```lua
local more = ui:labelButton({ textKey = 'lab.more' }, panel)
more:connect('click', function() print('more') end)
ui:create('Label', { textKey = 'lab.items', textParams = params }, panel)   -- change params.count in place
```

Инспектор показывает `textKey`. Шрифты: выбирайте шрифт для каждого языка сами из `L:getMeta().font`.
Горячая перезагрузка перечитывает файлы языков, пока игра работает (см. `hotReload.md`).

Пример сцены: `localizationLab`. Тесты: `validation/tests/versions/v108_7/localization.lua`.
