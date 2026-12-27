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
| layerGroup | string | 'Default' | — | — | Default, Player, SceneCamera |  | Именованная группа видимости, выбираемая из матрицы сцены. Прежняя внутренняя маска: camera.layers и маски теней проверяют общие биты. Не группа физических столкновений. Пример: 1, 2 или 3 (обе). |
| transparency | number | 0 | 0 | 1 |  |  | Вес смешивания материала равен 1-Transparency; активные веса нормализуются. Непрозрачность меша остаётся отдельной. |
| colorMap | string | '' | — | — |  |  | Текстура базового цвета. |
| normalMap | string | '' | — | — |  |  | Текстура карты нормалей. |
| roughnessMap | string | '' | — | — |  |  | Текстура шероховатости. |
| metalnessMap | string | '' | — | — |  |  | Текстура металличности. |
| occlusionMap | string | '' | — | — |  |  | Текстура ambient-окклюзии. |
| emissionMap | string | '' | — | — |  |  | Текстура свечения. |
| color | userdata | {1, 1, 1} | — | — |  |  | Цвет узла. |
| roughness | number | 0.6 | 0 | 1 |  |  | Шероховатость поверхности: 0 — зеркало, 1 — матовая. |
| metalness | number | 0 | 0 | 1 |  |  | Металличность: 0 — диэлектрик, 1 — металл. |
| normalScale | number | 1 | 0 | — |  |  | Сила карты нормалей. |
| occlusionStrength | number | 1 | 0 | 1 |  |  | Сила карты окклюзии. |
| emissionColor | userdata | {1, 1, 1} | — | — |  |  | Цвет свечения. |
| emissionStrength | number | 0 | 0 | — |  |  | Яркость свечения. |
| pixelate | boolean | false | — | — |  |  | Рисовать с выборкой по ближайшему соседу вместо сглаживания. |
| alphaMode | string | 'Inherit' | — | — | Inherit, Opaque, Mask, Blend |  | Как используется альфа материала. |
| fitMode | string | 'Stretch' | — | — | Fit, Crop, Stretch | imageMode in Decal/Atlas/XML | Как изображение вписывается в узел (например, растянуть или замостить). |
| imageMode | string | 'Decal' | — | — | Decal, Texture, Tiles, Atlas, XML |  | Как интерпретируется изображение: одиночное изображение, ячейка атласа или XML-спрайт. |

## Собственные методы

- `initialize` — source/engine/nodes/render/surfaceAppearance3D.lua:46
- `mount` — source/engine/nodes/render/surfaceAppearance3D.lua:72
<!-- generated:end -->
