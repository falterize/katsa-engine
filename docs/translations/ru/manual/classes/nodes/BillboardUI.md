# BillboardUI

*Класс узла*

Помещает холст интерфейса в 3D-мир, всегда повёрнутый к камере.

<!-- generated:begin -->
Цепочка базовых классов: Node3D → Node

## Свойства (35)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | boolean | true | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| transparency | number | 0 | 0 | 1 |  |  | 0 — непрозрачно, 1 — невидимо. |
| position | userdata | Vector3(0, 0, 0) | — | — |  |  | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| rotation | userdata | Vector3(0, 0, 0) | — | — |  |  | Поворот в градусах. |
| inheritScale | boolean | false | — | — |  |  | Включить масштаб пространственного родителя в систему координат этого узла и локальный перенос. False отбрасывает масштаб родителя; потомки наследуют получившуюся систему по собственной настройке. У Attachment3D по умолчанию false. |
| layerGroup | nil | — | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| adornee | nil | — | — | — |  |  | Независимая пространственная опора в этом World3D. Узлом по-прежнему владеет Parent. Удалённая опора скрывает его, пока не выбрана новая ссылка или явное None. |
| supportStatus | string | 'Ready' | — | — |  |  | Текст только для чтения, сообщающий, может ли текущее оборудование это делать. |
| brightness | number | 1 | 0 | — |  |  | Неотрицательный множитель RGB. 1 сохраняет яркость содержимого. Не меняет альфу, не излучает свет и не даёт блум. |
| supportSize | table | {1, 1, 1} | — | — |  |  | Локальные габариты для опоры не-Mesh3D (включая Attachment3D), по умолчанию 1 x 1 x 1 мировая единица до масштаба опоры. |
| offset | userdata | Vector3(0, 0, 0) | — | — |  |  | Смещение якоря по локальным осям опоры X/Y/Z в мировых единицах. |
| offsetWorldSpace | userdata | Vector3(0, 0, 0) | — | — |  |  | Смещение якоря BillboardUI по мировым осям X/Y/Z в мировых единицах. |
| extentsOffset | userdata | Vector3(0, 0, 0) | — | — |  |  | Смещение панели вдоль осей камеры Right/Up/Forward в половинах размеров границ опоры, выровненных по камере. Якорь не двигает. |
| extentsOffsetWorldSpace | userdata | Vector3(0, 0, 0) | — | — |  |  | Смещение панели вдоль мировых осей X/Y/Z в половинах размеров границ опоры, выровненных по миру. Якорь не двигает. |
| screenPosition | userdata | {0, 0, 0, 0} | — | — |  |  | Положение на экране. |
| size | userdata | {0, 240, 0, 120} | — | — |  |  | Размер узла. UI-узлы используют UDim2 (масштаб и пиксели). |
| anchorPoint | userdata | Vector2(0.5, 0.5) | 0 | 1 |  |  | Точка узла в долях 0..1 его собственного размера, к которой относится `position`. |
| relativeTo | string | 'XY' | — | — | XY, XX, YY |  | Пространство раскладки, в котором измеряются позиция и размер. |
| positionRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `position`. |
| sizeRelativeTo | nil | — | — | — | XY, XX, YY |  | Переопределяет пространство раскладки `size`. |
| canvasSize | userdata | {0, 240, 0, 120} | — | — |  |  | UDim2 относительно рассчитанного Size. Экранная база использует логические пиксели; база World3D — мировые размеры, умноженные на canvasPixelsPerUnit. Ограничения GPU могут пропорционально уменьшить канвас. |
| canvasPixelsPerUnit | number | 16 | — | — |  |  | Логических пикселей канваса на мировую единицу в режиме World3D и в Tiles. Экранный режим напрямую использует логические пиксели Size. |
| sizeMode | string | 'Screen' | — | — | Screen, World3D |  | В чём задан `size`: в мировых единицах или в экранных пикселях. |
| debugEnabled | boolean | false | — | — |  |  | Рисовать отладочную информацию. |
| onTop | boolean | true | — | — |  |  | Рисовать поверх остальной сцены. |
| maxDistance | number | 500 | 0 | — |  |  | Дальше этого расстояния от камеры узел скрыт. 0 — без ограничения. |
| interactable | boolean | true | — | — |  |  | Разрешить ввод мышью/касанием в этой ветви. False отменяет захваты, не останавливая обновления визуальных материалов и работу модификаторов. |
| clip | boolean | false | — | — |  |  | Обрезать UI потомков по прямоугольнику этого контейнера. False позволяет потомкам выходить за границы; отсечения предков по-прежнему действуют. |
| clipMode | nil | — | — | — | Inherit, Ignore |  | Inherit сохраняет отсечения предков; Ignore сбрасывает их (всплывающее окно, которое может выйти из своих контейнеров), но никогда не покидает окно ScrollFrame. Узел всё равно может обрезать собственных потомков через clip. |
| zIndex | number | 0 | -100000 | 100000 |  |  | Порядок отрисовки среди соседей; больший рисуется сверху. |
| doubleSided | nil | — | — | — |  |  | Рисовать обе стороны каждого треугольника. |
| pixelate | nil | — | — | — |  |  | Рисовать с выборкой по ближайшему соседу вместо сглаживания. |

## Собственные методы

- `extentDimensions` — source/engine/ui/spatial/billboardCanvas.lua:45
- `getWorldMatrix` — source/engine/ui/spatial/billboardPicking.lua:41
- `hit` — source/engine/ui/spatial/billboardPicking.lua:20
- `localPoint` — source/engine/ui/spatial/billboardPicking.lua:8
- `mount` — source/engine/nodes/render/billboardUI.lua:46
- `new` — source/engine/ui/spatial/billboard.lua:14
- `refresh` — source/engine/ui/spatial/billboardCanvas.lua:59
- `resolveCanvas` — source/engine/ui/spatial/billboardCanvas.lua:7
- `resolvedSize` — source/engine/ui/spatial/billboardCanvas.lua:27
- `setAdornee` — source/engine/ui/spatial/billboardPicking.lua:73
- `update` — source/engine/ui/spatial/billboardProjection.lua:10
<!-- generated:end -->
