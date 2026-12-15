# UI styler

Таблицы стилей и темы для интерфейса, как CSS.

**Вы узнаете**

- про селекторы и специфичность,
- про токены темы и переключение темы,
- про файлы стилей.

## Таблица и тема

Включите `plugins = { uiStyler = true }`. Стилизатор работает с одним UI-миром:

```lua
-- fragment
local ui = scene.root:find('World3D/World2D')
local UIStyler = require('source.engine.plugins').require('uiStyler')
local styler = UIStyler.new(ui)

styler:defineTheme('dark', UIStyler.themes.dark)       -- токены: одна простая таблица на тему
styler:defineTheme('light', UIStyler.themes.light)
styler:sheet({
    { 'Frame.toolbar', { backgroundColor = '$toolbar', stroke = { color = '$border', thickness = 1 } } },
    { 'Button2D', { textColor = '$text', corner = '$corner' } },
    { 'Label.primary', { backgroundColor = '$accent' } },
    { '#Search', { textColor = '$muted' } },
})
styler:setTheme('dark')
styler:apply(ui.content)            -- вызывайте и для поддеревьев, созданных позже
node:addTag('primary')              -- теги выбирают правила; после тега примените снова
styler:setTheme('light')            -- все применённые корни перестилизуются сразу
```

## Селекторы

| Селектор | Совпадает с | Специфичность |
| --- | --- | --- |
| `*` | каждым узлом | 0 |
| `Label` | классом (наследование учитывается: `Frame` совпадает и с метками) | 1 |
| `.primary` | тегом | 10 |
| `Label.primary` | классом и тегом | 11 |
| `#Search` | именем узла | 100 |
| `uicorner` | простое слово в нижнем регистре — тег | 10 |

Побеждает более высокая специфичность; при равенстве — более позднее правило.

## Значения

- Простое значение, таблица (строки внутри разворачиваются рекурсивно) или `function(tokens, node)`.
- `'$name'` читает токен активной темы; неизвестный токен или тема — ошибка.
- `corner = n` (и `cornerScale`) добавляет один `UICorner`; `stroke = { color, thickness, transparency }` добавляет один `UIStroke`. Они обновляются на месте и убираются, когда правил больше нет.
- Свойство, которое задал стилизатор, возвращается к своему исходному значению, когда его больше не задаёт ни одно правило, поэтому стиль никогда не «прилипает».

## Файлы стилей

Сцена хранит стили как Lua-файлы в `assets/styles/` и загружает их одним вызовом:

```lua
-- fragment
styler:loadStyles(context.root .. '/assets/styles')
```

```lua
-- fragment
-- assets/styles/launcher.lua: карта «имя стиля — значения» или список { selector, values }
return {
    uicorner = { corner = 10, cornerScale = 0.1, backgroundColor = '$panel' },
    primary = { extends = 'uicorner', backgroundColor = '$accent' },
}
```

Один стиль задаёт много значений сразу. `extends = 'other'` (или список) подмешивает ранее заданные стили. `styler:style(selector, values)` делает то же из кода, `styler:sheet(list)` заменяет все правила, `setTheme` перестилизует каждый применённый корень.

Эталон — пример-сцена `launcherShowcase`: окно лаунчера, стилизованное только таблицей и двумя файлами тем.

**Дальше:** [Поиск пути](03-pathfinding.md).
