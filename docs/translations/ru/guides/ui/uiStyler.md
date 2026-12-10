# Плагин UIStyler

Таблицы стилей для узлов интерфейса с темами, переключаемыми во время работы. Включается для сцены через
`plugins = { uiStyler = true }` в `conf.lua`; сцена *Launcher UI* (`launcherShowcase`) —
образец: окно лаунчера (панель с значками, сгруппированный список, панель действий, строка состояния), оформленное
только через `scripts/styles/sheet.lua` и файлы токенов тем.

```lua
local ui = scene.root:find('World3D/World2D')
local UIStyler = require('source.engine.plugins').require('uiStyler')
local styler = UIStyler.new(ui)
styler:defineTheme('dark', UIStyler.themes.dark)     -- tokens: plugins/ui/uiStyler/themes/dark.lua
styler:defineTheme('light', UIStyler.themes.light)
styler:sheet({
    { 'Frame.toolbar', { backgroundColor = '$toolbar', stroke = { color = '$border', thickness = 1 } } },
    { 'Button2D', { textColor = '$text', corner = '$corner' } },
    { 'Label.primary', { backgroundColor = '$accent' } },
    { '#Search', { textColor = '$muted' } },
})
styler:setTheme('dark')
styler:apply(ui.content)       -- also call it for subtrees created later
node:addTag('primary')               -- tags choose rules; restyle with styler:apply(root)
styler:setTheme('light')             -- every applied root is restyled
```

## Селекторы

| Селектор | Что подходит | Специфичность |
| --- | --- | --- |
| `*` | любой узел | 0 |
| `Label` | класс (наследование учитывается, `Frame` подходит и для меток) | 1 |
| `.primary` | тег | 10 |
| `Label.primary` | класс и тег | 11 |
| `#Search` | имя узла | 100 |

Побеждает более высокая специфичность; при равной побеждает более позднее правило.

## Значения

- Простое значение, таблица (строки внутри разрешаются рекурсивно) или `function(tokens, node)`.
- `'$name'` читает токен темы `name`; неизвестные токены или темы вызывают ошибку.
- `corner = n` добавляет один `UICorner`; `stroke = { color, thickness, transparency }` добавляет одну обводку `UIStroke`.
  Оба обновляются на месте при следующих проходах и удаляются, когда ни одно правило их не требует.
- Свойство, которое задал стилизатор, возвращается к авторскому значению, когда его больше не задаёт ни одно правило.

Файлы токенов тем — обычные таблицы (по файлу на тему), поэтому новая тема — это один файл с теми же ключами.

## Файлы стилей (assets/styles)

Сцена хранит стили как файлы Lua в `assets/styles/` и загружает их одним вызовом:

```lua
styler:loadStyles(context.root .. '/assets/styles')
```

Файл возвращает таблицу (или список `{ selector, values }`). Один стиль задаёт сразу много значений; голое слово в нижнем регистре — селектор тега:

```lua
return {
    uicorner = { corner = 10, cornerScale = 0.1, backgroundColor = '$panel' },
    card = { extends = 'uicorner', backgroundTransparency = 0.2 },
}
```

Дайте узлу тег (`node:addTag('uicorner')`), и он получит все значения. `extends` сначала сливает другие стили (имя или список); собственные значения побеждают. `styler:style(selector, values)` регистрирует то же самое из кода.

## Узел UIStyler

Плагин также предоставляет узел `UIStyler` (`world:create('UIStyler', { theme = 'dark', stylesFolder = 'scene://styles' })`). `theme` — выпадающий список встроенных тем, `stylesFolder` загружается как файлы стилей, `node:bind(ui, scene.resources)` применяет стили к корню интерфейса, а `node:setTheme(name)` переключает тему во время работы.
