# Справочник узлов

Все классы узлов движка и его встроенных плагинов, сгруппированные по областям. В таблицах свойств перечислены свойства класса из инспектора (включая унаследованные); значения по умолчанию — это значения узла, созданного без аргументов (— означает, что значение по умолчанию применяет сам движок в другом месте). Узел создаёт `world:create('Class', { property = value }, parent)`.

Типы: `boolean`, `number`, `string`, `color`, `vector2`, `vector3`, `udim2`, `table` и `node` (ссылка на другой узел; пусто, пока не задана). Значение по умолчанию `—` означает, что у свойства нет фиксированного значения: оно не задано, пока его не укажут или не вычислят из состояния узла.

Тип и диапазон свойства берутся из объявления в его классе (`Properties.define` в файле класса), описание — из подсказок редактора в плагине, которому принадлежит класс (для классов движка — `source/plugins/tools/devTools/hints`), а описания методов — из комментариев над методами; `--test-docs.reference` переписывает их, а `--test-v109.reference` проверяет, что страницы совпадают с рантаймом. Меняя или добавляя свойство узла, объявите его в классе, напишите подсказку и запустите оба теста.

## [Основные узлы](core.md)

Узлы дерева, контейнеры, рабочие узлы и окна, а также два корня мира.

`Actor`, `Folder`, `Node`, `Root`, `StorageFolder`, `Window`, `World2D`

## [Пространственные узлы и камеры](spatial.md)

Группы Node2D/Node3D, крепления и камеры.

`Attachment2D`, `Attachment3D`, `Camera2D`, `Camera3D`, `Node2D`, `Node3D`, `RemoteTransform3D`, `World3D`

## [Узлы отрисовки](rendering.md)

Меши, материалы, декали, шейдеры и поверхности UI в 3D-пространстве.

`BillboardUI`, `Decal3D`, `Mesh3D`, `Shader3D`, `SurfaceAppearance3D`, `SurfaceUI`

## [Освещение и окружение](lighting.md)

Источники света и Environment каждого мира.

`DirectionalLight3D`, `Environment`, `PointLight3D`, `SpotLight3D`

## [Частицы и ленты](effects.md)

Эмиттеры частиц и ленты.

`Beam3D`, `ParticleEmitter2D`, `ParticleEmitter3D`, `Trail3D`

## [Анимация](animation.md)

Animator, треки, графы и узел Ramp.

`AnimationGraphNode`, `AnimationTrack`, `AnimationTransition`, `AnimationTree`, `Animator`, `Bone3D`, `Ramp`

## [Звук](audio.md)

Звуки, группы, эффекты и слушатель.

`AudioListener`, `Sound`, `SoundChorus`, `SoundDistortion`, `SoundEcho`, `SoundEffect`, `SoundFilter`, `SoundGroup`, `SoundPitch`, `SoundReverb`

## [Взаимодействие](interaction.md)

Кнопки-указатели, делающие объекты сцены кликабельными.

`Button2D`, `Button3D`

## [2D-физика](physics2d.md)

Тела, коллайдеры и семейство 2D-связей (Box2D).

`BallSocketConstraint2D`, `Body2D`, `Collider2D`, `Constraint2D`, `DistanceConstraint2D`, `FrictionConstraint2D`, `GearConstraint2D`, `HingeConstraint2D`, `MotorConstraint2D`, `MouseConstraint2D`, `PrismaticConstraint2D`, `PulleyConstraint2D`, `RopeConstraint2D`, `SpringConstraint2D`, `WeldConstraint2D`, `WheelConstraint2D`

## [3D-физика](physics3d.md)

Тела, коллайдеры и семейство 3D-связей (Oimo/Jolt).

`BallSocketConstraint3D`, `Body3D`, `Collider3D`, `Constraint3D`, `CylindricalConstraint3D`, `GenericConstraint3D`, `HingeConstraint3D`, `RagdollConstraint3D`, `RopeConstraint3D`, `SliderConstraint3D`, `SpringConstraint3D`, `UniversalConstraint3D`, `WeldConstraint3D`

## [UI-узлы](ui.md)

Узлы экранного UI. Создаются через `ui:create` или `world:create` и требуют загруженного `source.engine.ui`.

`CanvasGroup`, `Frame`, `ImageRect`, `Label`, `ScrollFrame`, `Shader2D`, `Slider`, `TextBox`, `TileMap`, `UICorner`, `UINode`, `UIStroke`, `VideoFrame`, `ViewportFrame`

## [Узлы плагинов](plugins.md)

Узлы, которые добавляют плагины. Сначала включите плагин в сцене: `plugins = { name = true }`.

`ImGuiLayer`, `InverseKinematics3D`, `LODGroup`, `NavAgent3D`, `NavArea3D`, `NavLink3D`, `NavMap3D`, `NavObstacle3D`, `Ragdoll3D`, `UIStyler`

## [Сигналы](signals.md)

Все сигналы, которые испускает движок, по классам, с аргументами.
