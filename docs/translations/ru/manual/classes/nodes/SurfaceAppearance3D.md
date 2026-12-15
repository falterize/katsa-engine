# SurfaceAppearance3D

*Класс узла*

Материал меша: цвет, металличность, шероховатость, карты нормалей и свечения, режим альфы.

<!-- generated:begin -->
Цепочка базовых классов: Node

## Свойства (23)

| ключ | тип | по умолчанию | мин | макс | варианты | виден когда | описание |
| --- | --- | --- | --- | --- | --- | --- | --- |
| name | string | 'Probe' | — | — |  |  | Имя узла. Используется поиском в стиле `FindFirstChild` и путями; необязательно уникально. |
| visible | nil | — | — | — |  |  | Скрыть этот узел и потомков; скрытые ветви не получают ввод и не участвуют в автоматической длине прокрутки. |
| enabled | boolean | true | — | — |  |  | Выкл.: узел пропускается покадровым обновлением (update, update3D, update2D). Его дети от этого не отключаются. |
| replicated | boolean | false | — | — |  |  | Отправляется ли узел клиентам репликацией `katsa.net`. |
| alphaMode | string | 'Inherit' | — | — | Inherit, Opaque, Mask, Blend |  | Как используется альфа материала. |
| color | userdata | {1, 1, 1} | — | — |  |  | Цвет узла. |
| colorMap | string | '' | — | — |  |  | Текстура базового цвета. |
| emissionColor | userdata | {1, 1, 1} | — | — |  |  | Цвет свечения. |
| emissionMap | string | '' | — | — |  |  | Текстура свечения. |
| emissionStrength | number | 0 | 0 | — |  |  | Яркость свечения. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | Как изображение вписывается в узел (например, растянуть или замостить). |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | Как интерпретируется изображение: одиночное изображение, ячейка атласа или XML-спрайт. |
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| metalness | number | 0 | 0 | 1 |  |  | Металличность: 0 — диэлектрик, 1 — металл. |
| metalnessMap | string | '' | — | — |  |  | Текстура металличности. |
| normalMap | string | '' | — | — |  |  | Текстура карты нормалей. |
| normalScale | number | 1 | 0 | — |  |  | Сила карты нормалей. |
| occlusionMap | string | '' | — | — |  |  | Текстура ambient-окклюзии. |
| occlusionStrength | number | 1 | 0 | 1 |  |  | Сила карты окклюзии. |
| pixelate | boolean | false | — | — |  |  | Рисовать с выборкой по ближайшему соседу вместо сглаживания. |
| roughness | number | 0.6 | 0 | 1 |  |  | Шероховатость поверхности: 0 — зеркало, 1 — матовая. |
| roughnessMap | string | '' | — | — |  |  | Текстура шероховатости. |
| transparency | number | 0 | 0 | 1 |  |  | Вес смешивания материала равен 1-Transparency; активные веса нормализуются. Непрозрачность меша остаётся отдельной. |

## Собственные методы

- `initialize` — source/engine/nodes/render/surfaceAppearance3D.lua:31
- `mount` — source/engine/nodes/render/surfaceAppearance3D.lua:57
<!-- generated:end -->
