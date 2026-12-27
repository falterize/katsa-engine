# Shader2D

*Класс узла*

Узел интерфейса, рисуемый вашим фрагментным шейдером.

<!-- generated:begin -->
Цепочка базовых классов: UINode → Node

## Свойства (10)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| enabled | boolean | true | — | — |  |  | Off: the effect is not applied. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| shaderPath | string | '' | — | — |  |  | Путь к файлу шейдера. |
| transparency | number | 0 | 0 | 1 |  |  | Насколько сквозь результат шейдера видно то, что он получил (0 — только шейдер, 1 — как будто его нет: он не выполняется). |
| shaderLayer | string | 'Default2D' | — | — | Default2D, Default3D |  | Шейдер-слой: приоритет и взаимодействия (и обрабатывается ли также 3D-кадр). |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Группа слоёв эффекта: узлы интерфейса и (у эффекта на World2D, который достаёт до 3D-кадра) 3D-объекты, чья группа с ней не взаимодействует, сохраняют необработанные пиксели. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Order among the effects on the same parent; larger runs later. |
| uniforms | table | {…} | — | — |  |  | Значения, передаваемые uniform-переменным шейдера по имени. |
| viewLayers | string | '' | — | — |  |  | Группы слоёв 3D-сцены, которые шейдер видит через hint_layer_texture и hint_layer_depth_texture, через запятую (пусто: слойный проход не виден). |

## Собственные методы

- `initialize` — source/engine/ui/nodes/shader2D.lua:18
<!-- generated:end -->
