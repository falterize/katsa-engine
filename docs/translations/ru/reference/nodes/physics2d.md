# 2D-физика

Тела, коллайдеры и семейство 2D-связей (Box2D).


Указатель узлов: [BallSocketConstraint2D](#ballsocketconstraint2d), [Body2D](#body2d), [Collider2D](#collider2d), [Constraint2D](#constraint2d), [DistanceConstraint2D](#distanceconstraint2d), [FrictionConstraint2D](#frictionconstraint2d), [GearConstraint2D](#gearconstraint2d), [HingeConstraint2D](#hingeconstraint2d), [MotorConstraint2D](#motorconstraint2d), [MouseConstraint2D](#mouseconstraint2d), [PrismaticConstraint2D](#prismaticconstraint2d), [PulleyConstraint2D](#pulleyconstraint2d), [RopeConstraint2D](#ropeconstraint2d), [SpringConstraint2D](#springconstraint2d), [WeldConstraint2D](#weldconstraint2d), [WheelConstraint2D](#wheelconstraint2d)

### BallSocketConstraint2D

Скрепляет два тела в точке и позволяет им свободно вращаться.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### Body2D

Твёрдое тело 2D-физического мира. Форму ему дают дети Collider2D.

```lua
-- example
local crate = ui:create('Body2D', { name = 'Crate', position = { 400, 300 } })
ui:create('Collider2D', { shape = 'Box', size = { 64, 64 } }, crate)
crate.velocity = { 120, 0 }
```

Базовый класс и унаследованные свойства: [Node2D](spatial.md#node2d) → [Node](core.md#node).

| Свойство | Тип | По умолчанию | Диапазон / варианты | Описание |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Выкл.: тело деактивировано в симуляции. |
| `angularDamping` | number | — | 0… | Затухание угловой скорости в 1/секунду (>=0). 0 сохраняет вращение; 2 быстро успокаивает вращение. Не зависит от трения. |
| `angularVelocity` | number | — | — | Угловая скорость. |
| `autoSleep` | boolean | `true` | — | Разрешить решателю усыплять тело, когда оно покоится. |
| `bodyType` | string | — | `Static`, `Dynamic`, `Kinematic` | Static, Kinematic или Dynamic. |
| `bullet` | boolean | — | — | Непрерывное обнаружение столкновений с быстро движущимися телами. |
| `canCollide` | boolean | `true` | — | Участвует ли тело в столкновениях. |
| `canQuery` | boolean | `true` | — | Могут ли лучи и запросы пересечений попадать в него. |
| `collisionGroup` | string | `Default` | — | Имя группы столкновений; группы решают, какие тела сталкиваются. |
| `density` | number | — | 0… | Масса на площадь (2D) или объём (3D). |
| `fixedRotation` | boolean | — | — | Не даёт телу вращаться. |
| `friction` | number | — | 0… | Коэффициент трения. |
| `gravityScale` | number | `1` | — | Множитель гравитации мира для этого тела. |
| `isSleeping` | boolean | — | — | Только чтение: решатель усыпил тело. |
| `isTrigger` | boolean | — | — | Сообщает о перекрытиях, но не сталкивается. |
| `linearDamping` | number | — | 0… | Затухание линейной скорости в 1/секунду (>=0). 0 — без сопротивления; 1 замедляет свободное движение примерно до 37% за секунду. Гравитация по-прежнему действует. |
| `mass` | number | — | 0.001… | Масса тела. |
| `restitution` | number | — | 0… | Коэффициент отскока (безразмерный, >=0). Обычно 0..1; >1 добавляет энергию. Пример: 0.7 для прыгающего мяча. В контакте учитываются оба материала. |
| `velocity` | vector | — | — | Линейная скорость. |

### Collider2D

Форма столкновения Body2D: примитив, многоугольник или форма, построенная по альфа-каналу изображения.

Базовый класс и унаследованные свойства: [Node2D](spatial.md#node2d) → [Node](core.md#node).

| Свойство | Тип | По умолчанию | Диапазон / варианты | Описание |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Выкл.: тело игнорирует этот коллайдер (ни столкновений, ни запросов, ни триггера). |
| `alphaThreshold` | number | — | 0…1 | Форма по изображению: пиксели с альфой выше этого значения считаются твёрдыми (0..1). |
| `collisionLevel` | string | — | `Simple`, `Convex`, `Detailed` | Качество формы по изображению. Simple: один контур непрозрачной области; Convex: выпуклые части; Detailed: сохраняет прозрачные дыры в пределах maxFixtures. |
| `density` | number | — | 0… | Масса на площадь (2D) или объём (3D). |
| `friction` | number | — | 0… | Коэффициент трения. |
| `image` | string | — | — | Путь к изображению. |
| `imageResolution` | number | — | 1…2048 | Форма по изображению: перед построением контура изображение сэмплируется на сетке не более чем с таким числом пикселей по длинной стороне. |
| `isTrigger` | boolean | — | — | Сообщает о перекрытиях, но не сталкивается. |
| `loop` | boolean | — | — | Форма Chain: соединить последнюю вершину с первой, чтобы цепь была замкнутой. |
| `maxFixtures` | number | — | 1…16384 | Верхняя граница числа фикстур Box2D, которые может создать одно изображение или многоугольник. |
| `points` | table | — | — | Точки многоугольника в локальных координатах. |
| `radius` | number | — | 0.001… | Радиус формы Circle в мировых единицах. |
| `restitution` | number | — | 0… | Коэффициент отскока (безразмерный, >=0). Обычно 0..1; >1 добавляет энергию. Пример: 0.7 для прыгающего мяча. В контакте учитываются оба материала. |
| `shape` | string | — | `Box`, `Circle`, `Polygon`, `Image`, `Edge`, `Chain` | Форма коллайдера или эмиттера. |
| `vertices` | table | — | — | Формы Polygon, Edge и Chain: локальные точки {x, y} в мировых единицах, для многоугольника — против часовой стрелки. |

Методы:

- `Collider2D:descriptor()` — Возвращает описание формы, передаваемое в Box2D: форма, размер, смещение, плотность, трение, фильтры и, для многоугольников и изображений, вершины.
- `Collider2D:setPoints(points)` — Задаёт точки многоугольника {x, y} в локальных мировых единицах и переключает форму на Polygon.

### Constraint2D

Базовый класс 2D-связей. Конкретный класс (Hinge, Weld, ...) соединяет два крепления.

Базовый класс и унаследованные свойства: [Node](core.md#node).

| Свойство | Тип | По умолчанию | Диапазон / варианты | Описание |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Выкл.: сустав не симулируется. |
| `allowCollision` | boolean | — | — | Могут ли два соединённых тела по-прежнему сталкиваться друг с другом. |
| `angularOffset` | number | — | — | Целевое угловое смещение между телами в градусах. |
| `attachment0` | node | — | — | Крепление первого конца. |
| `attachment1` | node | — | — | Крепление второго конца. |
| `breakForce` | number | — | 0… | Сила, выше которой связь разрывается. 0 — не разрывается. |
| `breakTorque` | number | — | 0… | Момент, выше которого связь разрывается. 0 — не разрывается. |
| `correctionFactor` | number | — | 0…1 | Как быстро исправляется ошибка положения, 0..1. |
| `dampingRatio` | number | — | 0…1 | Демпфирование мягкой связи, 0 — без демпфирования, 1 — критическое. |
| `frequency` | number | — | 0… | Жёсткость мягкой связи в герцах. 0 делает её жёсткой. |
| `groundAnchor0` | vector2 | — | — | Неподвижный якорь над первым телом. |
| `groundAnchor1` | vector2 | — | — | Неподвижный якорь над вторым телом. |
| `joint0` | node | — | — | Первый сустав связки. |
| `joint1` | node | — | — | Второй сустав связки. |
| `length` | number | — | 0… | Длина покоя в мировых единицах. |
| `limitsEnabled` | boolean | — | — | Включает нижний/верхний пределы. |
| `linearOffset` | vector2 | — | — | Целевое линейное смещение между телами. |
| `lowerLimit` | number | `-45` | — | Нижний предел движения связи (градусы для вращения, единицы для перемещения). |
| `maxForce` | number | — | 0… | Наибольшая сила, которую прикладывает связь. |
| `maxLength` | number | — | 0… | Наибольшая допустимая длина в мировых единицах. |
| `maxTorque` | number | — | 0… | Наибольший момент, который прикладывает связь. |
| `motorEnabled` | boolean | — | — | Включает мотор. |
| `motorForce` | number | — | 0… | Наибольшая сила или момент, которые может приложить мотор. |
| `motorSpeed` | number | — | — | Целевая скорость мотора. |
| `ratio` | number | `1` | — | Коэффициент связки. |
| `status` | string | `Waiting for attachments` | — | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |
| `target` | vector2 | — | — | Связь-мышь: мировая точка {x, y}, к которой тянется тело, в мировых единицах. |
| `upperLimit` | number | `45` | — | Верхний предел движения связи (градусы для вращения, единицы для перемещения). |

Методы:

- `Constraint2D:checkBreak(dt)` — Разрывает сустав, когда несомая им сила или момент превышает breakForce или breakTorque; связь становится broken.
- `Constraint2D:releaseJoint()` — Уничтожает сустав Box2D связи (и связанных с ней суставов), не уничтожая узел.
- `Constraint2D:repair()` — Чинит разорванную связь: сбрасывает broken и строит сустав заново.
- `Constraint2D:step()` — Поддерживает сустав Box2D в согласии с узлом на каждом физическом шаге: создаёт его, применяет моторы и пределы и освобождает при отключении или разрыве.

### DistanceConstraint2D

Удерживает две точки на фиксированном расстоянии.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### FrictionConstraint2D

Трение сверху вниз между двумя телами (линейное и угловое).

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### GearConstraint2D

Связывает два других сустава с коэффициентом.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### HingeConstraint2D

Скрепляет два тела в точке и позволяет им вращаться, с необязательными пределами и мотором.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### MotorConstraint2D

Управляет относительным положением/вращением двух тел.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### MouseConstraint2D

Тянет тело к целевой точке.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### PrismaticConstraint2D

Ползун: относительное движение вдоль одной оси, с пределами и мотором.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### PulleyConstraint2D

Два тела, соединённые через опорные якоря; одно поднимается, пока другое опускается.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### RopeConstraint2D

Ограничивает наибольшее расстояние между двумя точками.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### SpringConstraint2D

Мягкий дистанционный сустав (частота и коэффициент демпфирования).

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### WeldConstraint2D

Склеивает два тела.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.

### WheelConstraint2D

Колёсный сустав: ось вращения плюс подвеска вдоль оси.

Базовый класс и унаследованные свойства: [Constraint2D](physics2d.md#constraint2d) → [Node](core.md#node).

Свойства: см. [Constraint2D](#constraint2d); инспектор показывает те, что применимы к этому типу.
