# 3D-физика

Тела, коллайдеры и семейство 3D-связей (Oimo/Jolt).


Указатель узлов: [BallSocketConstraint3D](#ballsocketconstraint3d), [Body3D](#body3d), [Collider3D](#collider3d), [Constraint3D](#constraint3d), [CylindricalConstraint3D](#cylindricalconstraint3d), [GenericConstraint3D](#genericconstraint3d), [HingeConstraint3D](#hingeconstraint3d), [RagdollConstraint3D](#ragdollconstraint3d), [RopeConstraint3D](#ropeconstraint3d), [SliderConstraint3D](#sliderconstraint3d), [SpringConstraint3D](#springconstraint3d), [UniversalConstraint3D](#universalconstraint3d), [WeldConstraint3D](#weldconstraint3d)

### BallSocketConstraint3D

Скрепляет два тела в точке и позволяет им свободно вращаться.

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### Body3D

Твёрдое тело 3D-физического мира. Форму ему дают дети Collider3D.

```lua
-- example
local ball = world:create('Body3D', { name = 'Ball', position = { 0, 10, 0 } })
world:create('Collider3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
world:create('Mesh3D', { shape = 'Sphere', size = { 2, 2, 2 } }, ball)
ball.velocity = { 0, 5, 0 }
```

Базовый класс и унаследованные свойства: [Node3D](spatial.md#node3d) → [Node](core.md#node).

| Свойство | Тип | По умолчанию | Диапазон / варианты | Описание |
| --- | --- | --- | --- | --- |
| `bodyType` | string | `Dynamic` | `Static`, `Dynamic`, `Kinematic` | Static, Kinematic или Dynamic. |
| `autoSleep` | boolean | `true` | — | Разрешить решателю усыплять тело, когда оно покоится. |
| `bullet` | boolean | `false` | — | Непрерывное обнаружение столкновений с быстро движущимися телами. |
| `mass` | number | — | 1e-05… | Масса в кг. Показывает массу, выведенную из плотности, пока не задано явное значение; действует только для динамических тел. |
| `density` | number | `1` | 1e-05… | Масса на площадь (2D) или объём (3D). |
| `friction` | number | `0.5` | — | Коэффициент трения. |
| `restitution` | number | `0` | 0… | Коэффициент отскока (безразмерный, >=0). Обычно 0..1; >1 добавляет энергию. Пример: 0.7 для прыгающего мяча. В контакте учитываются оба материала. |
| `gravityScale` | number | `1` | — | Множитель гравитации мира для этого тела. |
| `linearDamping` | number | `0.05` | 0… | Затухание линейной скорости в 1/секунду (>=0). 0 — без сопротивления; 1 замедляет свободное движение примерно до 37% за секунду. Гравитация по-прежнему действует. |
| `angularDamping` | number | `0.05` | 0… | Затухание угловой скорости в 1/секунду (>=0). 0 сохраняет вращение; 2 быстро успокаивает вращение. Не зависит от трения. |
| `rotationFactor` | vector3 | — | — | Покоординатный множитель вращения, которое может применить решатель. |
| `velocity` | vector3 | `{0, 0, 0}` | — | Линейная скорость. |
| `angularVelocity` | vector3 | `{0, 0, 0}` | — | Угловая скорость. |
| `isSleeping` | boolean | `false` | — | Только чтение: решатель усыпил тело. |
| `navFloor` | number | `0` | 0… | Этаж NavMap3D, землёй которого служит этот коллайдер. 0 или 1 — первый этаж; пандусы, настилы и другие верхние этажи используют 2, 3... |
| `navWalkable` | boolean | `true` | — | Запекание NavMap3D учитывает этот коллайдер. Выключите, чтобы игнорировать его (объём-триггер, декорация, движущаяся платформа). |

Методы:

- `Body3D:addCollider(properties)` — Создаёт дочерний Collider3D с заданными свойствами и возвращает его: body:addCollider({ shape = 'Box', size = { 2, 1, 2 } }).
- `Body3D:applyCollision(canCollide, canQuery, isTrigger, group)` — Тело сталкивается, участвует в запросах или срабатывает как триггер, если это делает любой включённый коллайдер; первый включённый коллайдер называет группу столкновений.
- `Body3D:getCollider()` — Добавляет дочерний Collider3D с `properties` и применяет его сразу, чтобы у тела была форма до следующего физического шага. Возвращает коллайдер.
- `Body3D:update(dt)` — Поддерживает физическое тело в согласии с узлом: создаёт его из коллайдеров и настроек, передаёт изменённые настройки и читает результат обратно.

### Collider3D

Форма столкновения Body3D: примитив, выпуклые оболочки или источник геометрии меша/модели.

Базовый класс и унаследованные свойства: [Node](core.md#node).

| Свойство | Тип | По умолчанию | Диапазон / варианты | Описание |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Выкл.: тело игнорирует этот коллайдер (ни столкновений, ни запросов, ни триггера). |
| `shape` | string | `Box` | `Box`, `Sphere`, `Capsule`, `Cylinder`, `Cone`, `Geometry`, `Points` | Форма коллайдера или эмиттера. |
| `size` | table | `{1, 1, 1}` | — | Размер в мировых единицах, как у Mesh3D. Box: длины рёбер. Sphere: диаметр (берётся наибольшее из X, Y, Z). Cylinder и Cone: диаметр (большее из X и Z) и высота Y. Capsule: диаметр (большее из X и Z) и полная высота Y. Источники геометрии используют его как локальный масштаб. |
| `position` | table | `{0, 0, 0}` | — | Позиция в пространстве родителя (Y вверх). У UI-узлов см. позицию UDim2 раскладки. |
| `rotation` | table | `{0, 0, 0}` | — | Поворот в градусах. |
| `canCollide` | boolean | `true` | — | Участвует ли тело в столкновениях. |
| `canQuery` | boolean | `true` | — | Могут ли лучи и запросы пересечений попадать в него. |
| `isTrigger` | boolean | `false` | — | Сообщает о перекрытиях, но не сталкивается. |
| `collisionGroup` | string | `Default` | `Default` | Имя группы столкновений; группы решают, какие тела сталкиваются. |
| `collisionLevel` | string | `Bounding Box` | `Trimesh`, `Single Convex`, `Simplified Convex`, `Multiple Convex`, `Bounding Box` | Trimesh: точные треугольники (статические тела). Single Convex: одна оболочка на весь источник. Simplified Convex: одна оболочка с малым числом вершин. Multiple Convex: несколько оболочек, следующих за вогнутой моделью (машины, комнаты, арки). Bounding Box: один бокс. *Показывается, когда `shape` — одно из `Geometry`, `Points`.* |
| `concavity` | number | `0.02` | 0…1 | Какую долю объёма модели часть может оставить пустой внутри своей оболочки, прежде чем её разрежут снова (0.02 = 2%). Меньшие значения прилегают плотнее и дают больше частей. |
| `geometrySource` | node | — | — | Выберите Node3D / Mesh3D или введите путь к модели OBJ, GLB или glTF. Файловые источники используют Size как локальный масштаб. *Показывается при `shape` = `Geometry`.* |
| `hullPoints` | number | `32` | 4…128 | Наибольшее число вершин каждой выпуклой оболочки. |
| `indices` | table | — | — | Индексы треугольников в `points`. *Показывается при `shape` = `Points`.* |
| `maxHulls` | number | `8` | 1…64 | Наибольшее число выпуклых частей, на которые режется модель. |
| `maxTriangles` | number | `4096` | 1…100000 | Наибольшее число треугольников, которое может сохранить извлечённый коллайдер-меш. *Показывается, когда `shape` — одно из `Geometry`, `Points`.* |
| `points` | table | — | — | Точки многоугольника в локальных координатах. *Показывается при `shape` = `Points`.* |
| `resolution` | number | `32` | 8…96 | Вокселей вдоль длинной стороны для поиска вогнутых областей. Больше — медленнее. |
| `status` | string | `Ready` | — | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |

Методы:

- `Collider3D:decompositionKey()` — Настройки, меняющие оболочки, которые строит уровень Simplified / Multiple Convex.
- `Collider3D:descriptor(body)` — Возвращает описание формы коллайдера для тела: форма, размер, смещение, фильтры и точки, перестраивается при изменении входных данных.
- `Collider3D:getPointsFromMesh(source, options)` — Возвращает точки и индексы треугольников, скопированные из меша или модели (по умолчанию geometrySource), не меняя источник.
- `Collider3D:getPointsFromModel(source, options)` — Возвращает точки и индексы треугольников, скопированные из меша или модели (по умолчанию geometrySource), не меняя источник.
- `Collider3D:setPoints(points, indices)` — Задаёт точки (и необязательные индексы треугольников), из которых строится коллайдер, в локальных координатах тела.
- `Collider3D:setPointsFromMesh(source, options)` — Копирует точки из меша или модели в коллайдер (getPointsFromMesh, затем setPoints).
- `Collider3D:setPointsFromModel(source, options)` — Копирует точки из меша или модели в коллайдер (getPointsFromMesh, затем setPoints).
- `Collider3D:update(dt)` — Поддерживает описание коллайдера актуальным каждый кадр.

### Constraint3D

Базовый класс 3D-связей. Конкретный класс связи соединяет два крепления.

Базовый класс и унаследованные свойства: [Node](core.md#node).

| Свойство | Тип | По умолчанию | Диапазон / варианты | Описание |
| --- | --- | --- | --- | --- |
| `enabled` | boolean | `true` | — | Выкл.: сустав освобождён и не симулируется (status показывает Disabled). |
| `allowCollision` | boolean | — | — | Могут ли два соединённых тела по-прежнему сталкиваться друг с другом. |
| `attachment0` | node | — | — | Крепление первого конца. |
| `attachment1` | node | — | — | Крепление второго конца. |
| `breakForce` | number | `0` | 0… | Сила, выше которой связь разрывается. 0 — не разрывается. |
| `breakTorque` | number | `0` | 0… | Момент, выше которого связь разрывается. 0 — не разрывается. |
| `damping` | number | `2` | 0… | Демпфирование мягкой связи. *Показывается, когда это позволяет состояние узла.* |
| `dampingRatio` | number | `0.7` | 0… | Демпфирование мягкой связи, 0 — без демпфирования, 1 — критическое. |
| `frequency` | number | `0` | 0… | Жёсткость мягкой связи в герцах. 0 делает её жёсткой. |
| `length` | number | `30` | 0… | Длина покоя в мировых единицах. *Показывается, когда это позволяет состояние узла.* |
| `lowerLimit` | number | `-45` | — | Нижний предел движения связи (градусы для вращения, единицы для перемещения). |
| `motorForce` | number | `0` | 0… | Наибольшая сила или момент, которые может приложить мотор. |
| `motorSpeed` | number | `0` | — | Целевая скорость мотора. |
| `rotationLower` | table | `{0, 0, 0}` | — | Нижний предел вращения по каждой оси в градусах. *Показывается, когда это позволяет состояние узла.* |
| `rotationUpper` | table | `{0, 0, 0}` | — | Верхний предел вращения по каждой оси в градусах. *Показывается, когда это позволяет состояние узла.* |
| `status` | string | `Waiting for attachments` | — | Текст только для чтения, описывающий текущее состояние узла (например, почему он не работает). |
| `stiffness` | number | `15` | 0… | Жёсткость мягкой связи. *Показывается, когда это позволяет состояние узла.* |
| `translationLower` | table | `{0, 0, 0}` | — | Нижний предел перемещения по каждой оси в мировых единицах. *Показывается, когда это позволяет состояние узла.* |
| `translationUpper` | table | `{0, 0, 0}` | — | Верхний предел перемещения по каждой оси в мировых единицах. *Показывается, когда это позволяет состояние узла.* |
| `upperLimit` | number | `45` | — | Верхний предел движения связи (градусы для вращения, единицы для перемещения). |

Методы:

- `Constraint3D:releaseJoint(preserveInputs)` — Удаляет физический сустав связи, не уничтожая узел; preserveInputs сохраняет настройки для пересборки.
- `Constraint3D:step(dt)` — Поддерживает физический сустав в согласии с узлом на каждом физическом шаге: создаёт его, применяет пределы и моторы и освобождает при отключении.

### CylindricalConstraint3D

Скольжение вдоль одной оси и вращение вокруг неё.

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### GenericConstraint3D

Пределы перемещения и вращения по каждой оси.

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### HingeConstraint3D

Вращение вокруг одной оси, с пределами и мотором.

```lua
-- example
local door = world:create('Body3D', { name = 'Door', position = { 0, 2, 0 } })
local frame = world:create('Body3D', { name = 'Frame', bodyType = 'Static' })
local a = world:create('Attachment3D', { name = 'A' }, door)
local b = world:create('Attachment3D', { name = 'B' }, frame)
world:create('HingeConstraint3D', {
    attachment0 = a, attachment1 = b, lowerLimit = -90, upperLimit = 90,
})
```

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.


### RagdollConstraint3D

Конусно-скручивающий сустав для конечностей рэгдолла.

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### RopeConstraint3D

Ограничивает наибольшее расстояние между двумя точками.

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### SliderConstraint3D

Ползун вдоль одной оси, с пределами и мотором.

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### SpringConstraint3D

Мягкий дистанционный сустав (жёсткость и демпфирование).

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### UniversalConstraint3D

Две перпендикулярные оси вращения (карданов сустав).

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.

### WeldConstraint3D

Склеивает два тела.

Базовый класс и унаследованные свойства: [Constraint3D](physics3d.md#constraint3d) → [Node](core.md#node).

Свойства: см. [Constraint3D](#constraint3d); инспектор показывает те, что применимы к этому типу.
