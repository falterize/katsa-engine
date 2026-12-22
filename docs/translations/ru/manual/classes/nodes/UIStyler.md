# UIStyler

*Класс узла*

Узловая форма плагина UI styler: указывает на папку файлов стилей и тему.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (5)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| stylesFolder | string | '' | — | — |  |  | Папка файлов стилей (scene://styles). Файл возвращает { selector = { property = value } }. |
| theme | string | 'dark' | — | — | dark, light |  | Набор токенов, которые правила стиля читают через значения $name. Его смена перестилизует UI. |

## Собственные методы

- `bind` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:34
- `getStyler` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:56
- `initialize` — source/engine/nodes/core/specialNode.lua:56
- `scriptUpdate` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:88
- `setTheme` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:49
- `update` — source/plugins/ui/uiStyler/nodes/uiStyler.lua:88
<!-- generated:end -->
