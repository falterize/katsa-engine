# ImGuiLayer

*Класс узла*

Открывает окна Dear ImGui, которые рисует функция, подключённая к сигналу `gui`. Требует плагин `imgui`.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (7)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| scale | number | 1 | 0.5 | 3 |  |  | Размер текста и виджетов (1 — обычный; 2 для экранов высокой плотности). |
| showDemo | boolean | false | — | — |  |  | Открыть демо-окно Dear ImGui: каждый виджет с кодом в исходниках ImGui. |
| theme | string | 'Dark' | — | — | Dark, Light, Classic |  | Набор цветов всех окон ImGui в этой сцене. |

## Собственные методы

- `apply` — source/plugins/tools/imgui/nodes/imGuiLayer.lua:46
- `draw` — source/plugins/tools/imgui/nodes/imGuiLayer.lua:61
- `initialize` — source/engine/nodes/core/specialNode.lua:56
<!-- generated:end -->
