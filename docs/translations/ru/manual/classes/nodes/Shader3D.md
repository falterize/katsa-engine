# Shader3D

*Класс узла*

Применяет собственный шейдер к мешам под ним в слое шейдеров.

<!-- generated:begin -->
Цепочка базовых классов: Folder → Node

## Свойства (11)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: шейдер не применяется. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| animated | boolean | false | — | — |  |  | Обновляет шейдер каждый кадр. |
| boundsMode | string | 'Conservative' | — | — | Conservative, Padding |  | Как вычисляются границы рендера шейдера. |
| shaderLayer | string | 'Default3D' | — | — | Default2D, Default3D |  | Слой, к которому применяется шейдер. |
| shaderPath | string | '' | — | — |  |  | Путь к файлу шейдера. |
| transparency | number | 0 | 0 | 1 |  |  | How much of what the shader is given shows through its result (0 = only the shader, 1 = as if it were not there). |
| uniforms | table | {…} | — | — |  |  | Значения, передаваемые uniform-переменным шейдера по имени. |
| zIndex | number | 0 | — | — |  |  | Порядок среди шейдеров на одной ноде; больший выполняется позже. |

## Собственные методы

- `initialize` — source/engine/nodes/render/shader3D.lua:12
- `mount` — source/engine/nodes/render/shader3D.lua:19
<!-- generated:end -->
